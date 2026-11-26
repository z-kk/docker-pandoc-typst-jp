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

# Makefile
COPY ./Makefile /opt/conf/Makefile

# Pandoc filters
COPY ./pandoc /usr/local/share/pandoc

# Mermaid
COPY ./mermaid /usr/local/share/mermaid
ENV PUPPETEER_CONFIG=/usr/local/share/mermaid/puppeteer-config.json
ENV MERMAID_CONFIG=/usr/local/share/mermaid/config.json

# Touying
COPY ./touying /usr/local/share/typst/packages/preview/touying/0.7.4

ENTRYPOINT [ "/usr/local/bin/pandoc", "-d", "defaults.yaml" ]
