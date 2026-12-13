// Stillo: play DRM video (Netflix, Disney+, Spotify) without asking first. Firefox downloads Google's Widevine
// module on its first start. These are defaults; Settings > General > Play DRM-controlled content still turns it off.
pref("media.eme.enabled", true);
pref("media.gmp-widevinecdm.visible", true);
pref("media.gmp-widevinecdm.enabled", true);
// Hardware video decoding through VA-API.
pref("media.ffmpeg.vaapi.enabled", true);
