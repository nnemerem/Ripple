# Microsoft emoji assets

This directory contains the optimized Color SVG artwork for the full supplied Microsoft emoji catalog, including distinct Unicode skin-tone variants. `lib/config/microsoft_emoji_catalog.dart` is generated from the collection metadata and keeps the glyph, localized search labels, categories, vector paths, and animated-file mappings together.

The original animated-image mappings are preserved in the generated catalog. When an animated image is absent from the active checkout or unavailable to Flutter's image codec, the UI animates the corresponding Microsoft Color SVG with lightweight, category-aware Flutter motion.

For on-demand delivery, upload the original `emoji-animated/assets/` tree to a public, read-only object-storage bucket or CDN, preserving its directory layout. Build with `--dart-define=MICROSOFT_EMOJI_CDN_BASE_URL=<public-bucket-root>`; the app URL-encodes paths and caches downloaded frames. Configure cross-origin reads for the web app if serving Flutter Web. Keep Microsoft's supplied attribution and licensing information with this catalog when distributing the app.
