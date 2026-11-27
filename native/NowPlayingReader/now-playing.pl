#!/usr/bin/perl
# Loads bin/now_playing.dylib into the Apple-signed /usr/bin/perl: since macOS 15.4 MediaRemote answers only
# Apple-signed processes, so a reader of our own sees nothing. Prints one JSON line.
# With the argument "command" it sends the command from the environment instead. 
use strict; use warnings; use DynaLoader; use File::Basename; use File::Spec;
my $lib = DynaLoader::dl_load_file(File::Spec->rel2abs(dirname(__FILE__)) . "/bin/now_playing.dylib", 0) or die DynaLoader::dl_error() . "\n";
my $name = (@ARGV && $ARGV[0] eq "command") ? "bar_now_playing_command" : "bar_now_playing";
my $symbol = DynaLoader::dl_find_symbol($lib, $name) or die "symbol\n";
DynaLoader::dl_install_xsub("main::now_playing", $symbol);
now_playing();
