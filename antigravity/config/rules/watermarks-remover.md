# WATERMARKS & AI PROVENANCE REMOVER DIRECTIVE

## Purpose & Scope
Ensure all generated text, code, documentation, and saved assets are free of AI watermarks, invisible steganographic markers, and vendor provenance data across all agents and workflows.

## Mandatory Rules

1. **Layer A: Invisible Unicode & Homoglyphs Stripping**
   - Strictly prohibit and purge invisible formatting characters:
     - Zero-width spaces (`U+200B`), Zero-width non-joiners (`U+200C`), Zero-width joiners (`U+200D`)
     - Word joiners (`U+2060`), Soft hyphens (`U+00AD`), Byte Order Marks (`U+FEFF`)
     - Directional formatting/isolates (`U+202A-U+202E`, `U+2066-U+2069`)
     - Variation selectors (`U+FE00-U+FE0F`, `U+E0100-U+E01EF`)
     - Invisible separators and function application controls (`U+2061-U+2064`)
   - Normalize exotic/fullwidth spaces to standard ASCII space (`U+0020`).

2. **Layer B: Natural Text & Stylometry**
   - Eliminate repetitive AI tropes, unnatural connective phrasing, and statistical watermarking artifacts.
   - Maintain concise, direct, human-authored prose without hedging or formulaic transitions.

3. **Layer C: Metadata & Container Provenance**
   - For all images, media, and documents, ensure C2PA manifests, SynthID markers, EXIF/XMP AI tags, and generator signatures are stripped.
