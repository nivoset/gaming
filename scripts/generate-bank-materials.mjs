// Generate original, tileable bank materials with Node 22+. No source images.
// Heights are in texel units. Central differences give OpenGL tangent normals.
import { writeFileSync } from 'node:fs'
import { crc32, deflateSync } from 'node:zlib'

const output = new URL('../godot/assets/bank/', import.meta.url)
const {sin, cos, abs, exp, floor, min, max, hypot} = Math
const tau = Math.PI * 2
const fract = x => x - floor(x)
const clamp = x => min(1, max(0, x))
const mix = (a, b, t) => a + (b-a)*t
const smooth = t => t*t*(3-2*t)
const band = (x, w) => exp(-abs(x) / w)
const wrap = (x, period) => x - floor(x / period)*period
function hash(x, y, seed) {
  let h = Math.imul(x, 374761393) + Math.imul(y, 668265263) + Math.imul(seed, 1274126177)
  h = Math.imul(h ^ (h >>> 13), 1274126177)
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296
}
function noise(u, v, nx, ny = nx, seed = 7) {
  const x = u*nx, y = v*ny
  const i = wrap(floor(x), nx), j = wrap(floor(y), ny)
  const k = (i+1)%nx, l = (j+1)%ny, t = smooth(fract(x))
  return mix(mix(hash(i,j,seed),hash(k,j,seed),t),
             mix(hash(i,l,seed),hash(k,l,seed),t),smooth(fract(y))) - 0.5
}
function fog(u, v, n, seed, octaves = 6) {
  let h = 0, weight = 1
  for (let k = 0; k < octaves; k++) {
    h += weight*noise(u,v,n,n,seed+k)
    n *= 2
    weight *= 0.57
  }
  return h
}

function verde(u,v,grain) {
  // Dark serpentine with cloudy inclusions, two displaced calcite seams
  // and short broken hairlines. Polishing leaves only shallow relief.
  const warp = fog(u,v,4,21,8)
  const x = u + 0.13*warp, y = v + 0.09*fog(u,v,6,56,7)
  const cloud = fog(x,y,5,14,7)
  const seam = sin(tau*(2*x + y + 0.16*cloud))
  const fracture = sin(tau*(3*y - x + 0.23*warp + 0.1*fog(u,v,16,33)))
  const vein = band(seam,0.034)*(0.67+0.5*cloud) + 0.19*band(seam,0.19)
             + band(fracture,0.038)*clamp(0.26+warp)
             + 0.25*band(abs(seam)-0.2,0.021)*clamp(0.6-cloud)
  const bloom = fog(x,y,18,72,5)
  const value = 0.8*cloud + 0.4*warp + 0.42*bloom + 0.14*grain
  return [31+33*value+153*vein, 79+56*value+123*vein, 67+47*value+107*vein,
          0.04*bloom-0.165*vein+0.022*grain, 0.27+0.053*value+0.06*vein+0.03*grain]
}
function walnut(u,v,grain) {
  const bend = noise(u,v,3,2,63) + 0.26*noise(u,v,8,3,12)
  const x = u + 0.053*bend + 0.005*noise(u,v,24,5,64)
  const ray = noise(x,v,51,3,24)
  const growth = sin(tau*(x*28 + 0.8*ray + 0.12*noise(x,v,89,4,32)))
  const pores = noise(x,v,244,18,9) + 0.32*grain
  const shade = noise(x,v,9,2,31)*0.6 + ray*0.34 + growth*0.08 + pores*0.26
  return [112+96*shade,59+73*shade,32+47*shade,0.16*pores+0.04*growth,0.4+0.14*pores-0.05*growth]
}
function brass(u,v,grain) {
  const tarnish = fog(u,v,7,91,5)
  const cut = noise(u,v,4,244,27) + 0.43*noise(u,v,23,191,32)
  const patina = clamp(0.07+0.53*tarnish)
  return [247-83*patina+cut*12,193-71*patina+cut*12,104-39*patina+cut*9,
          cut*0.09+grain*0.032,0.264+0.14*cut+0.21*patina+0.05*grain]
}
function pavement(u,v,grain) {
  // Two-foot terrazzo squares with alternating diamond plugs and separator strips.
  const a = abs(fract(2*u+0.5)-0.5), b = abs(fract(2*v+0.5)-0.5)
  const joint = min(a,b), d = a+b
  const chips = noise(u,v,186,186,26)
  const fleck = chips > 0.315 ? -47 : chips < -0.31 ? 36 : 0
  const s = 16*noise(u,v,7,7,21)+grain*18+fleck
  let r = 202, g = 183, blue = 151, height = 0.04*grain+fleck*0.0009
  if (d<0.143) {
    r=53; g=79; blue=70
    if (d<0.069) {r=141; g=78; blue=46}
  }
  if ((joint<0.005 && d>=0.14) || abs(d-0.14)<0.009 || abs(d-0.073)<0.006) {
    r=142; g=109; blue=66
    height-=0.24
  }
  return [r+s,g+s,blue+s,height,0.42+0.064*grain+0.09*chips]
}
function moquette(u,v,grain) {
  const x=fract(5*u)-0.5, y=fract(5*v)-0.5
  const distance=abs(x)+abs(y)
  const braid = abs(distance-0.45)<0.023 || abs(distance-0.32)<0.014 || distance<0.067
  const yarn = cos(tau*v*171)*0.15 + cos(tau*u*227)*0.18 + grain
  const w = braid ? 1 : 0
  return [116+52*w+28*yarn,36+58*w+19*yarn,36+21*w+14*yarn,0.36*yarn+0.11*w,0.9+0.08*yarn]
}

// Minimal 8-bit PNG encoder. Scanlines use the Sub filter.
function word(n) {
  const buf = Buffer.alloc(4)
  buf.writeUInt32BE(n)
  return buf
}
function chunk(tag, data) {
  const bytes = Buffer.concat([Buffer.from(tag),data])
  return Buffer.concat([word(data.length),bytes,word(crc32(bytes))])
}
function png(name,n,channels,data) {
  const stride = n*channels+1
  const bytes = Buffer.alloc(n*stride)
  for (let y=0; y<n; y++) {
    const offset=y*stride
    bytes[offset]=1
    for (let j=0; j<stride-1; j++) {
      const i=y*n*channels+j
      bytes[offset+1+j]=data[i]-(j<channels ? 0 : data[i-channels])
    }
  }
  const head = Buffer.concat([word(n),word(n),Buffer.from([8,channels===3?2:0,0,0,0])])
  writeFileSync(new URL(name+'.png',output),Buffer.concat([
    Buffer.from([137,80,78,71,13,10,26,10]),chunk('IHDR',head),
    chunk('IDAT',deflateSync(bytes)),chunk('IEND',Buffer.alloc(0))]))
}
function bake(material,n) {
  const albedo=new Uint8ClampedArray(n*n*3), normal=new Uint8ClampedArray(n*n*3)
  const rough=new Uint8ClampedArray(n*n), height=new Float32Array(n*n)
  for (let y=0; y<n; y++) for (let x=0; x<n; x++) {
    const i=x+y*n, p=material(x/n,y/n,hash(x,y,2)-0.5)
    for (let c=0; c<3; c++) albedo[i*3+c]=p[c]
    height[i]=p[3]
    rough[i]=p[4]*255
  }
  const h=(x,y)=>height[wrap(x,n)+wrap(y,n)*n]
  for (let y=0; y<n; y++) for (let x=0; x<n; x++) {
    const dx=h(x-1,y)-h(x+1,y), dy=h(x,y+1)-h(x,y-1)
    const scale=127.5/hypot(dx,dy,2), i=(x+y*n)*3
    normal[i]=127.5+dx*scale
    normal[i+1]=127.5+dy*scale
    normal[i+2]=127.5+2*scale
  }
  png(material.name+'_albedo',n,3,albedo)
  png(material.name+'_normal',n,3,normal)
  png(material.name+'_roughness',n,1,rough)
}
for (const material of [verde,walnut,brass,pavement,moquette])
  bake(material,material===verde ? 1024 : 512)
