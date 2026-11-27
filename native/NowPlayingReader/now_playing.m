// Reads what macOS shows under Now Playing. MediaRemote answers only Apple-signed processes since
// macOS 15.4, so this library is loaded into /usr/bin/perl by now-playing.pl; it prints one JSON line.
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <ImageIO/ImageIO.h>
#import <CoreServices/CoreServices.h>

typedef void (*InfoFn)(dispatch_queue_t, void (^)(CFDictionaryRef));
typedef void (*PlayingFn)(dispatch_queue_t, void (^)(Boolean));
typedef void (*ClientFn)(dispatch_queue_t, void (^)(id));
typedef Boolean (*SendFn)(int, CFDictionaryRef);

static NSString *text(id value) { return [value isKindOfClass:NSString.class] && [value length] ? value : nil; }

// The cover, made small (at most 160 px, JPEG) so it fits in one JSON line; nil when there is none or it fails.
static NSString *smallArtwork(id value) {
  if (![value isKindOfClass:NSData.class] || [value length] == 0 || [value length] > 20 * 1024 * 1024) return nil;
  CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)value, NULL);
  if (!source) return nil;
  NSDictionary *options = @{(id)kCGImageSourceCreateThumbnailFromImageAlways: @YES, (id)kCGImageSourceThumbnailMaxPixelSize: @160,
                            (id)kCGImageSourceCreateThumbnailWithTransform: @YES};
  CGImageRef image = CGImageSourceCreateThumbnailAtIndex(source, 0, (__bridge CFDictionaryRef)options);
  CFRelease(source);
  if (!image) return nil;
  NSMutableData *jpeg = [NSMutableData data];
  CGImageDestinationRef target = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)jpeg, CFSTR("public.jpeg"), 1, NULL);
  BOOL done = NO;
  if (target) {
    CGImageDestinationAddImage(target, image, (__bridge CFDictionaryRef)@{(id)kCGImageDestinationLossyCompressionQuality: @0.72});
    done = CGImageDestinationFinalize(target);
    CFRelease(target);
  }
  CGImageRelease(image);
  return done && jpeg.length <= 24 * 1024 ? [jpeg base64EncodedStringWithOptions:0] : nil;
}

typedef struct { BOOL ok; BOOL playing; NSString *bundle; NSString *parent; NSDictionary *values; } Snapshot;

static Snapshot snapshot(void *mr, BOOL withInfo) {
  Snapshot result = {NO, NO, nil, nil, nil};
  InfoFn info = mr ? (InfoFn)dlsym(mr, "MRMediaRemoteGetNowPlayingInfo") : NULL;
  PlayingFn playing = mr ? (PlayingFn)dlsym(mr, "MRMediaRemoteGetNowPlayingApplicationIsPlaying") : NULL;
  ClientFn client = mr ? (ClientFn)dlsym(mr, "MRMediaRemoteGetNowPlayingClient") : NULL;
  if (!info || !playing || !client) return result;
  dispatch_queue_t queue = dispatch_queue_create("bar.now-playing", DISPATCH_QUEUE_SERIAL);
  dispatch_group_t group = dispatch_group_create();
  __block NSDictionary *values = nil; __block BOOL isPlaying = NO; __block NSString *bundle = nil, *parent = nil;
  if (withInfo) {
    dispatch_group_enter(group);
    info(queue, ^(CFDictionaryRef dict) { values = dict ? [(__bridge NSDictionary *)dict copy] : nil; dispatch_group_leave(group); });
  }
  dispatch_group_enter(group);
  playing(queue, ^(Boolean value) { isPlaying = value; dispatch_group_leave(group); });
  dispatch_group_enter(group);
  client(queue, ^(id value) {
    if (value && [value respondsToSelector:@selector(bundleIdentifier)]) bundle = text([value performSelector:@selector(bundleIdentifier)]);
    if (value && [value respondsToSelector:@selector(parentApplicationBundleIdentifier)]) parent = text([value performSelector:@selector(parentApplicationBundleIdentifier)]);
    dispatch_group_leave(group);
  });
  if (dispatch_group_wait(group, dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC)) != 0) return result;
  result.ok = YES; result.playing = isPlaying; result.bundle = bundle; result.parent = parent; result.values = values;
  return result;
}

static void printJSON(NSDictionary *out) {
  NSData *json = [NSJSONSerialization dataWithJSONObject:out options:0 error:nil];
  fwrite(json.bytes, 1, json.length, stdout); fputc('\n', stdout); fflush(stdout);
}

// Sends play, pause, toggle or next to the app that macOS shows under Now Playing, but only when that app is the
// one the caller expects (BAR_NOW_PLAYING_EXPECT, its bundle id): anything else changed in between, so nothing is
// sent (fail-closed). Prints {status, playing} after the command.
void bar_now_playing_command(void) {
  @autoreleasepool {
    void *mr = dlopen("/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote", RTLD_LAZY);
    SendFn send = mr ? (SendFn)dlsym(mr, "MRMediaRemoteSendCommand") : NULL;
    const char *rawCommand = getenv("BAR_NOW_PLAYING_COMMAND"), *rawExpect = getenv("BAR_NOW_PLAYING_EXPECT");
    NSDictionary *commands = @{@"play": @0, @"pause": @1, @"toggle": @2, @"next": @4};
    NSNumber *command = rawCommand ? commands[@(rawCommand)] : nil;
    NSString *expect = rawExpect ? @(rawExpect) : nil;
    if (!send || !command || expect.length == 0) { printJSON(@{@"status": @"error"}); return; }
    Snapshot before = snapshot(mr, NO);
    if (!before.ok) { printJSON(@{@"status": @"error"}); return; }
    if (![expect isEqualToString:before.bundle ?: @""] && ![expect isEqualToString:before.parent ?: @""]) {
      printJSON(@{@"status": @"mismatch", @"playing": @(before.playing)}); return;
    }
    if (!send(command.intValue, NULL)) { printJSON(@{@"status": @"error"}); return; }
    // The app needs a moment to change its state; then report what macOS shows now.
    BOOL wanted = command.intValue == 0 ? YES : command.intValue == 1 ? NO : !before.playing;
    Snapshot after = before;
    for (int attempt = 0; attempt < 8; attempt++) {
      usleep(150 * 1000);
      Snapshot now = snapshot(mr, NO);
      if (!now.ok) continue;
      after = now;
      if (command.intValue == 4 || now.playing == wanted) break;
    }
    printJSON(@{@"status": @"ok", @"playing": @(after.playing)});
  }
}

void bar_now_playing(void) {
  @autoreleasepool {
    void *mr = dlopen("/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote", RTLD_LAZY);
    NSMutableDictionary *out = [NSMutableDictionary dictionaryWithObject:@"error" forKey:@"status"];
    Snapshot now = mr ? snapshot(mr, YES) : (Snapshot){NO, NO, nil, nil, nil};
    if (now.ok) {
      out[@"status"] = @"ok";
      out[@"playing"] = @(now.playing);
      if (now.bundle) out[@"bundle"] = now.bundle;
      if (now.parent) out[@"parent"] = now.parent;
      NSDictionary *keys = @{@"kMRMediaRemoteNowPlayingInfoTitle": @"title", @"kMRMediaRemoteNowPlayingInfoArtist": @"artist",
                             @"kMRMediaRemoteNowPlayingInfoAlbum": @"album", @"kMRMediaRemoteNowPlayingInfoDuration": @"duration",
                             @"kMRMediaRemoteNowPlayingInfoElapsedTime": @"elapsed", @"kMRMediaRemoteNowPlayingInfoPlaybackRate": @"rate"};
      for (NSString *key in keys) {
        id value = now.values[key];
        if (text(value) || [value isKindOfClass:NSNumber.class]) out[keys[key]] = value;
      }
      // Only when asked (--artwork): the SketchyBar pill polls every few seconds and needs no picture.
      const char *wantArtwork = getenv("BAR_NOW_PLAYING_ARTWORK");
      if (wantArtwork && strcmp(wantArtwork, "1") == 0) {
        NSString *artwork = smallArtwork(now.values[@"kMRMediaRemoteNowPlayingInfoArtworkData"]);
        if (artwork) out[@"artwork"] = artwork;
      }
    } else if (mr) out[@"status"] = @"timeout";
    printJSON(out);
  }
}
