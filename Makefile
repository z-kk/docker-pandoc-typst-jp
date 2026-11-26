SRCS := $(wildcard /data/*.md)
TGTS := $(SRCS:.md=.pdf)

all: $(TGTS)

%.pdf: %.md
	pandoc -d defaults.yaml -d styles.yaml -o $@ $<

.PHONY: clean
clean:
	rm -f /data/*.pdf
