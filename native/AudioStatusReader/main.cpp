#include <CoreAudio/AudioHardware.h>
#include <AudioToolbox/AudioHardwareService.h>
#include <CoreFoundation/CoreFoundation.h>

#include <cmath>
#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <unistd.h>

template <typename T>
static bool read_property(AudioObjectID object,
                          AudioObjectPropertyAddress address,
                          T* value) {
  if (!AudioObjectHasProperty(object, &address)) {
    return false;
  }

  UInt32 size = sizeof(T);
  return AudioObjectGetPropertyData(object, &address, 0, nullptr, &size,
                                    value) == noErr;
}

static std::string json_escape(const std::string& input) {
  std::string output;
  for (const char character : input) {
    switch (character) {
      case '\\': output += "\\\\"; break;
      case '"': output += "\\\""; break;
      case '\n': output += "\\n"; break;
      case '\r': output += "\\r"; break;
      case '\t': output += "\\t"; break;
      default: output += character; break;
    }
  }
  return output;
}

static std::string device_name(AudioObjectID device) {
  AudioObjectPropertyAddress address{
      kAudioObjectPropertyName,
      kAudioObjectPropertyScopeGlobal,
      kAudioObjectPropertyElementMain,
  };
  CFStringRef name = nullptr;
  if (!read_property(device, address, &name) || name == nullptr) {
    return "Audio";
  }

  char buffer[512]{};
  if (!CFStringGetCString(name, buffer, sizeof(buffer),
                          kCFStringEncodingUTF8)) {
    return "Audio";
  }
  return buffer;
}

int main() {
  // Sommige USB-audiodrivers blokkeren een CoreAudio-propertycall tijdens
  // aansluiten of ontwaken. Laat zo'n driver nooit de hele menubalk ophouden.
  std::signal(SIGALRM, [](int) { std::_Exit(2); });
  alarm(2);

  AudioObjectID device = kAudioObjectUnknown;
  AudioObjectPropertyAddress default_output{
      kAudioHardwarePropertyDefaultOutputDevice,
      kAudioObjectPropertyScopeGlobal,
      kAudioObjectPropertyElementMain,
  };
  if (!read_property(kAudioObjectSystemObject, default_output, &device) ||
      device == kAudioObjectUnknown) {
    std::puts("{\"available\":false}");
    return 0;
  }

  Float32 scalar = 0.0F;
  AudioObjectPropertyAddress volume_address{
      kAudioHardwareServiceDeviceProperty_VirtualMainVolume,
      kAudioDevicePropertyScopeOutput,
      kAudioObjectPropertyElementMain,
  };
  bool has_volume = read_property(device, volume_address, &scalar);

  Float32 decibels = scalar;
  AudioObjectPropertyAddress converter_address{
      kAudioDevicePropertyVolumeScalarToDecibels,
      kAudioDevicePropertyScopeOutput,
      kAudioObjectPropertyElementMain,
  };
  bool has_decibels = has_volume &&
                      read_property(device, converter_address, &decibels) &&
                      std::isfinite(decibels);

  // Bluetooth-uitgangen publiceren de conversie soms alleen op een fysiek
  // links/rechts-kanaal. Probeer die kanalen voordat de shell een schatting
  // moet gebruiken.
  for (AudioObjectPropertyElement channel = 1;
       !has_decibels && channel <= 2; ++channel) {
    // De converter verwacht de virtuele master-scalar als invoer. De eigen
    // kanaalscalar van Bluetooth kan een vaste interne trim bevatten en zou
    // daardoor een veel te lage waarde opleveren.
    Float32 channel_decibels = scalar;
    AudioObjectPropertyAddress channel_converter{
        kAudioDevicePropertyVolumeScalarToDecibels,
        kAudioDevicePropertyScopeOutput,
        channel,
    };
    if (read_property(device, channel_converter, &channel_decibels) &&
        std::isfinite(channel_decibels)) {
      decibels = channel_decibels;
      has_decibels = true;
    }
  }

  UInt32 muted = 0;
  AudioObjectPropertyAddress mute_address{
      kAudioDevicePropertyMute,
      kAudioDevicePropertyScopeOutput,
      kAudioObjectPropertyElementMain,
  };
  const bool has_mute = read_property(device, mute_address, &muted);

  const std::string name = json_escape(device_name(device));
  std::printf("{\"available\":true,\"name\":\"%s\",", name.c_str());
  if (has_volume) {
    std::printf("\"volume\":%.6f,", scalar);
  } else {
    std::printf("\"volume\":null,");
  }
  if (has_decibels) {
    std::printf("\"decibels\":%.2f,", decibels);
  } else {
    std::printf("\"decibels\":null,");
  }
  if (has_mute) {
    std::printf("\"muted\":%s}\n", muted ? "true" : "false");
  } else {
    std::printf("\"muted\":null}\n");
  }
  alarm(0);
  return 0;
}
