"use strict";
const fs=require("node:fs");
const path=require("node:path");
const {execFileSync}=require("node:child_process");
const sharp=require("sharp");
const pngToIco=require("png-to-ico");
const root=path.resolve(__dirname,"..");
const source=path.join(root,"swiper-icon.svg");
const outputDir=path.join(root,"build");
async function main(){
 if(!fs.existsSync(source))throw new Error("Missing official Swiper logo: swiper-icon.svg");
 fs.mkdirSync(outputDir,{recursive:true});
 const svg=fs.readFileSync(source);
 const icoSizes=[16,24,32,48,64,128,256];
 const icoPngs=await Promise.all(icoSizes.map(size=>sharp(svg,{density:384}).resize(size,size,{fit:"contain",background:{r:7,g:9,b:13,alpha:1}}).png().toBuffer()));
 fs.writeFileSync(path.join(outputDir,"app.ico"),await pngToIco(icoPngs));
 const appPng=await sharp(svg,{density:384}).resize(512,512,{fit:"contain",background:{r:7,g:9,b:13,alpha:1}}).png().toBuffer();
 fs.writeFileSync(path.join(outputDir,"app.png"),appPng);
 const androidIconSizes={mdpi:48,hdpi:72,xhdpi:96,xxhdpi:144,xxxhdpi:192};
 for(const [density,size] of Object.entries(androidIconSizes)){
  const dir=path.join(root,"android","app","src","main","res",`mipmap-${density}`);
  fs.mkdirSync(dir,{recursive:true});
  const png=await sharp(svg,{density:384}).resize(size,size,{fit:"contain",background:{r:7,g:9,b:13,alpha:1}}).png().toBuffer();
  fs.writeFileSync(path.join(dir,"ic_launcher.png"),png);
 }
 if(process.platform==="darwin"){
  const iconset=path.join(outputDir,"app.iconset");
  fs.mkdirSync(iconset,{recursive:true});
  for(const size of [16,32,64,128,256,512]){
   const base=await sharp(svg,{density:384}).resize(size,size,{fit:"contain",background:{r:7,g:9,b:13,alpha:1}}).png().toBuffer();
   fs.writeFileSync(path.join(iconset,`icon_${size}x${size}.png`),base);
   if(size<=512){
    const doubled=await sharp(svg,{density:384}).resize(size*2,size*2,{fit:"contain",background:{r:7,g:9,b:13,alpha:1}}).png().toBuffer();
    fs.writeFileSync(path.join(iconset,`icon_${size}x${size}@2x.png`),doubled);
   }
  }
  execFileSync("iconutil",["-c","icns",iconset,"-o",path.join(outputDir,"app.icns")],{stdio:"inherit"});
  fs.rmSync(iconset,{recursive:true,force:true});
 }
 console.log("Created Swiper Windows ICO, Linux PNG"+(process.platform==="darwin"?" and macOS ICNS":"")+".");
}
main().catch(error=>{console.error("Icon generation failed:",error);process.exitCode=1;});
