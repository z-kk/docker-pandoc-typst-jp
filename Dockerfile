FROM pandoc/typst:latest

RUN apk --no-cache add make

RUN apk --no-cache add chromium nodejs npm \
    nss freetype harfbuzz ttf-freefont

ENV PUPPETEER_SKIP_DOWNLOAD=true
RUN npm install -g @mermaid-js/mermaid-cli

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/
RUN uv tool install watchfiles

RUN apk --no-cache add font-noto-cjk
ARG bg_ver="v0.0.4"
RUN wget https://github.com/yuru7/bizin-gothic/releases/download/${bg_ver}/BizinGothicNF_${bg_ver}.zip \
 && unzip BizinGothicNF_${bg_ver}.zip \
 && mkdir -p /usr/local/share/fonts \
 && mv BizinGothicNF_${bg_ver} /usr/local/share/fonts/ \
 && rm -f BizinGothicNF_${bg_ver}.zip
ARG bg_ver

# Pandoc filters
COPY ./filters /usr/local/share/pandoc/filters

# Mermaid
COPY ./mermaid /usr/local/share/mermaid
ENV PUPPETEER_CONFIG=/usr/local/share/mermaid/puppeteer-config.json
ENV MERMAID_CONFIG=/usr/local/share/mermaid/config.json

# Touying
COPY ./touying /usr/local/share/typst/packages/preview/touying/0.7.4
COPY ./touying-slide.typ /usr/local/share/pandoc/templates/touying-slide.typ

ENTRYPOINT [ "/usr/local/bin/pandoc", "-t", "typst", "--lua-filter", "mermaid.lua" ]
