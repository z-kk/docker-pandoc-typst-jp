SRCS := $(wildcard /data/*.md)
TGTS := $(SRCS:.md=.pdf)

all: $(TGTS)

%.pdf: %.md
	pandoc -d defaults.yaml -d styles.yaml -o $@ $<

%.html: %.md
	pandoc -d html.yaml --lua-filter mermaid-js.lua -o $@ $<

.PHONY: clean
clean:
	rm -f /data/*.pdf
	rm -f /data/*.html
