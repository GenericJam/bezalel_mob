# mob.exs — Mob project configuration: plugin activation, plugin trust,
# styles, and build settings. Commit it — a clone without it activates no
# plugins, so their NIFs are left out of the native build.
#
# Machine-specific overrides (e.g. a local `mob_dir` checkout) go in
# mob.local.exs, which is gitignored and imported at the end of this file.
#
# OTP runtimes for Android and iOS are downloaded automatically by `mix mob.install`.

import Config

config :mob_dev,
  # Path to the mob library repo (native source files for iOS/Android builds).
  mob_dir: Path.join(File.cwd!(), "deps/mob"),

  # iOS has its own bundle id (TestFlight; App Store Connect team
  # Q89CW299G8): com.example.* isn't ours to ship. Android keeps
  # com.example.bezalel for now (bezalel-lac.2). Change
  # ios/simulator_entitlements.plist with it.
  ios_bundle_id: "com.genericjam.bezalel",
  ios_team_id: "Q89CW299G8",

  # Path to your Elixir lib dir (e.g. ~/.local/share/mise/installs/elixir/1.18.4-otp-28/lib).
  elixir_lib:
    System.get_env("MOB_ELIXIR_LIB", :code.lib_dir(:elixir) |> to_string() |> Path.dirname()),

  # iOS devices and orientations, stamped into the built app's Info.plist
  # (they override ios/Info.plist). ios_target_devices: [:iphone, :ipad] runs
  # full-screen on iPad, resizes and joins Split View; [:iphone] runs iPad in
  # iPhone compatibility mode. An App Store app that has shipped iPad support
  # can't drop it in an update. ios_orientations (:all, :portrait or
  # :landscape) applies to iPhone; iPad always declares all four, since
  # iPadOS 26 rotates resizable apps freely.
  ios_target_devices: [:iphone, :ipad],
  ios_orientations: :all,

  # Open the app from <scheme>://... links: each arrives in Elixir as
  # {:link, %{url: url, source: :launch | :running}} (see Mob.Link). Takes a
  # native rebuild (mix mob.deploy --native). Schemes can't contain "_".
  # Also set android:launchMode="singleTask" on MainActivity in
  # android/app/src/main/AndroidManifest.xml (mob_dev refuses to build without it).
  # url_schemes: ["bezalel"],

  # Several windows of the app on iPad (Split View, Stage Manager, the app
  # switcher), each with its own navigation, in one BEAM. Stamped into the
  # built app's Info.plist as UIApplicationSupportsMultipleScenes. iOS only;
  # Android ignores it. The per-window navigation needs a mob release with
  # Mob.Scene (not released yet, mob#184): keep false until then.
  multi_window: false

# Activated capability plugins (the packages added in mix.exs). Each contributes
# its native code, permissions, and any demo screens at build time. Drop a name
# here to deactivate a plugin without removing the dep; remove both to drop it
# entirely (the native build shrinks and a clean rebuild prunes its artifacts).
config :mob, :plugins, [
  :mob_secure_store,
  :mob_markdown,
  # Materials: the photo library, the camera, dictation (the platform
  # recogniser), Whisper on the phone (recordings, dictation's fallback) and
  # the media helpers (compressed audio and video to PCM, a video's frames).
  :mob_photos,
  :mob_camera,
  :mob_speech,
  :mob_whisper,
  :mob_media,
  # Settings → Linked computers → Link a computer scans the website's QR
  # code (Bezalel.LinkScan); the camera permission is mob_camera's.
  :mob_scanner
]

# mob_secure_store (the Keychain / Keystore rho keeps sign-ins and API keys
# in) and mob_markdown (the native Markdown view replies render in) aren't
# released, so their checkouts are unsigned: build them anyway. Once they're
# on Hex, drop them here (they are already in :trusted_plugins below, or add
# them). mob_media is signed, from Hex.
config :mob, :acknowledge_unsafe_plugins, [:mob_secure_store, :mob_markdown]

# Style packages: the app's look. mob_bezalel is the Bezalel design plugin
# (themes, palette, fonts); boot applies its default, MobBezalel.Dark.
config :mob, :styles, [:mob_bezalel]
config :mob, :default_style, :mob_bezalel

# Trust gate for the first-party plugins. Each is signed in CI with the shared
# mob release key; this is that key's public fingerprint. The build refuses an
# ACTIVATED plugin whose signature doesn't verify against a trusted fingerprint
# (tamper protection) — entries for plugins you haven't activated are simply
# unused, so every official plugin is pre-trusted and "just works" the moment
# you add it to deps + :plugins above. For your own/third-party plugins, run
# `mix mob.plugin.trust <name>`, or `config :mob, :acknowledge_unsafe_plugins,
# [...]` for an unsigned prototype.
config :mob, :trusted_plugins, %{
  mob_audio_capture: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_camera: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_location: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_biometric: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_scanner: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_bluetooth: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_screencast: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_photos: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_notify: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_mishka: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_ash: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_speech: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_whisper: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg=",
  mob_media: "ed25519:nc56w+1Kx0gIt/4EkHxnMZCKHMzp4+S5kS/HoSzEZkg="
}

if File.exists?(Path.join(__DIR__, "mob.local.exs")), do: import_config("mob.local.exs")
