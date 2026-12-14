# CaptionDeck

Make a matching set of captioned iPhone screenshots from one tab-separated file. Run it locally on macOS with Swift and AppKit. Each input gets an opaque 1320 × 2868 PNG in sheet order, sized for one of [Apple’s accepted portrait formats](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/).

<img src="preview.png" width="230" alt="A two-line headline above a sample day planner on an indigo gradient">

## Try the sample

Download and unpack [the source ZIP](https://github.com/davghz/captiondeck/archive/refs/heads/main.zip). In Terminal, inside the extracted folder, run

```sh
swift deck.swift example/slides.tsv exports
open exports
```

Use a new output folder on each run. The included day planner is fictional. Replace it with screenshots from your own app before publishing.

## Build a set

Copy the example sheet next to your images. Each row has three fields separated by a single tab, without a header.

| Screenshot file | Bottom gradient color | Headline |
| --- | --- | --- |
| home.png | 368E96 | Plan your day |
| week.png | 9062CA | See the whole week |

Use portrait PNGs, six hex digits without a #, and one line of text per title. The tool scales the full image to fit and wraps the headline. Check each output before submission. For another language, copy the sheet, translate the titles and run again with a fresh output directory.

Run `bash test.sh` for the export and input checks. Tested on Apple silicon with Swift 6.1.2.

## License

Free for personal evaluation. A commercial license for one app, including updates and localizations, is offered at 0.05 SOL. [Request purchase instructions](https://github.com/davghz/captiondeck/issues/new?title=Commercial%20license%20request) with the public app name only. Wait for instructions from davghz before paying. See [terms](LICENSE.md).
