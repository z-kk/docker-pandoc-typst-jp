#show raw.where(block: true): it => block(
  fill: luma(245),
  inset: 6pt,
  radius: 4pt,
  width: 100%,
  it,
)

#show raw.where(block: false): it => box(
  fill: luma(230),
  inset: (x: 3pt, y: 0pt),
  outset: (y: 3pt),
  radius: 2pt,
  it,
)
