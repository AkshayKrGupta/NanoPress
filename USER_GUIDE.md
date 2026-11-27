# NanoPress User Guide

## Table of Contents
1. [Getting Started](#getting-started)
2. [Compressing Images](#compressing-images)
3. [Optimizing PDFs](#optimizing-pdfs)
4. [Batch Processing](#batch-processing)
5. [Quality Settings & Presets](#quality-settings--presets)
6. [Output Options](#output-options)
7. [Keyboard Shortcuts](#keyboard-shortcuts)
8. [Troubleshooting & FAQs](#troubleshooting--faqs)

---

## Getting Started

### First Launch
When you open NanoPress, you are presented with the Frost liquid glassmorphism interface featuring:
- The interactive Drag-and-Drop dropzone.
- The sidebar for adjusting compression quality presets and PDF settings.
- The toolbar for adding files, triggering batch compression, and clearing queues.

### Adding Files
You can add files to NanoPress in multiple ways:
- **Drag and Drop**: Drag one or multiple files/folders onto the NanoPress window.
- **Browse Button**: Click **"Browse Files"** in the main view or toolbar.
- **Keyboard Shortcut**: Press `⌘ + O` anytime to invoke the open file dialog.

Supported Formats: `JPG`, `JPEG`, `PNG`, `HEIC`, `TIFF`, and `PDF`.

---

## Compressing Images

NanoPress uses Apple's native hardware-accelerated ImageIO and CoreGraphics engines to re-encode and optimize bitmap images.

1. Add your images to the queue.
2. Choose your **Compression Quality** from the sidebar:
   - **Low (50%)**: Maximum size reduction, great for web thumbnails and chat attachments.
   - **Medium (75%)**: Balanced compression with negligible visual difference.
   - **High (90%)**: Subtle compression preserving highest color fidelity for print and hero assets.
   - **Custom Slider**: Drag the slider from 0% to 100% for fine-grained control.
3. Click **"Start Compression"** (`⌘ + R`).
4. Watch real-time progress and view instant savings percentage badges (e.g. `-68% Saved`).

---

## Optimizing PDFs

PDF documents frequently contain heavy uncompressed scanned assets or redundant color profiles. NanoPress provides two distinct PDF optimization modes:

1. **Standard Mode (Recommended)**:
   - Preserves vector paths, text layers, metadata, and fonts.
   - Downsamples raster images to balanced web/print resolutions.
   - Ideal for documents, contracts, and presentations.
2. **Aggressive Mode**:
   - Re-encodes embedded image streams aggressively to 150 DPI JPEG.
   - Removes redundant metadata streams for maximum size reduction.
   - Ideal for large PDF reports intended for email attachments or archiving.

---

## Batch Processing

NanoPress utilizes Swift Concurrency and TaskGroups to process files in parallel across all available CPU cores on your Mac.

- You can queue dozens or hundreds of mixed images and PDFs simultaneously.
- Completed files display their original size, new size, and total reduction percentage.
- Double-click or press **Spacebar** on any item to view an interactive Quick Look preview.

---

## Output Options

In the sidebar settings:
- **Overwrite Original (Default)**: Replaces the source file directly with the optimized version.
- **Custom Output Folder**: Specify a destination directory (e.g., `~/Desktop/Compressed`) to preserve original files.

---

## Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `⌘ + N` | New Batch / Clear Session |
| `⌘ + O` | Browse Files |
| `⌘ + R` or `Return` | Start Compression |
| `Space` | Quick Look Preview |
| `⌘ + A` | Select All Files |
| `Delete` / `⌫` | Remove Selected Item |
| `⌘ + Z` | Undo Removal |
| `⌘ + ?` | Open In-App User Guide |
| `⌘ + W` | Close Window |
| `⌘ + Q` | Quit Application |

---

## Troubleshooting & FAQs

### Q: Why didn't an image file size decrease significantly?
**A:** Files that are already heavily compressed (such as already-optimized JPEGs or WebP files) may already be near theoretical minimum size. Setting a higher quality level like 90% might retain existing compression. Try Medium (75%) or Low (50%).

### Q: Are my files uploaded to the internet?
**A:** No. NanoPress is 100% offline and privacy-first. No files ever leave your machine.

### Q: How do I undo a removal from the queue?
**A:** When you remove a file or clear the list, an interactive toast notification appears allowing instant undo (`⌘ + Z`).
