# docker-pandoc-typst-jp
Pandoc docker image with typst for Japanese.

## Usage

### Basic Usage
```sh
$ docker compose run --rm app -o doc.pdf doc.md

# run "make" in data dir
$ docker compose run --rm make

# run "watchfiles make *.md" in data dir
$ docker compose up -d watchfiles
```

### Fonts
The following Japanese fonts are supported.

- NotoSansCJK
- BizinGothicNF

### Defaults
The container applies `defaults.yaml` by default. It converts the input to
Typst and enables the Mermaid filter.

Additional Pandoc default files can be specified as follows:

```sh
# Apply code style settings
$ docker compose run --rm app -d styles.yaml -o doc.pdf doc.md

# Apply code style and Touying slide settings
$ docker compose run --rm app -d styles.yaml -d slide.yaml -o slides.pdf slides.md
```

The built-in default files are:

- `defaults.yaml`: Typst output and Mermaid support
- `styles.yaml`: code block styles and link text color settings
- `slide.yaml`: Touying slide support
