#!/bin/sh
if [ -e data ]; then
    echo "rm ./data before run this script"
    exit 1
fi

ln -s examples data
docker compose run --rm app -d styles.yaml -o sample.pdf sample.md
docker compose run --rm app -d styles.yaml -d slide.yaml -o sample-slide.pdf sample.md
docker compose run --rm app -d styles.yaml -o slide.pdf slide.md
rm data
