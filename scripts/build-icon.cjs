"use strict";

const fs = require("node:fs");
const path = require("node:path");
const sharp = require("sharp");
const pngToIco = require("png-to-ico");

const root = path.resolve(__dirname, "..");
const source = path.join(root, "swiper-icon.svg");
const outputDir = path.join(root, "build");
const output = path.join(outputDir, "app.ico");

async function main() {
  if (!fs.existsSync(source)) {
    throw new Error("Missing official Swiper logo: swiper-icon.svg");
  }

  fs.mkdirSync(outputDir, { recursive: true });
  const svg = fs.readFileSync(source);
  const pngs = await Promise.all([16, 24, 32, 48, 64, 128, 256].map((size) =>
    sharp(svg, { density: 384 })
      .resize(size, size, { fit: "contain", background: { r: 7, g: 9, b: 13, alpha: 1 } })
      .png()
      .toBuffer()
  ));

  const ico = await pngToIco(pngs);
  fs.writeFileSync(output, ico);
  console.log("Created Windows Swiper icon:", output);
}

main().catch((error) => {
  console.error("Icon generation failed:", error);
  process.exitCode = 1;
});
