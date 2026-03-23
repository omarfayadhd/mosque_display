import Jimp from 'jimp';
import { readdir } from 'fs/promises';
import path from 'path';

const iconsDir = './assets/images/Icons';
const files = (await readdir(iconsDir)).filter(f => f.endsWith('.png'));

for (const file of files) {
  const fullPath = path.join(iconsDir, file);
  const img = await Jimp.read(fullPath);

  img.scan(0, 0, img.bitmap.width, img.bitmap.height, function (x, y, idx) {
    const r = this.bitmap.data[idx + 0];
    const g = this.bitmap.data[idx + 1];
    const b = this.bitmap.data[idx + 2];

    // If pixel is close to white (all channels > 220), make it transparent
    if (r > 220 && g > 220 && b > 220) {
      this.bitmap.data[idx + 3] = 0; // alpha = 0
    }
  });

  await img.writeAsync(fullPath);
  console.log(`✓ Processed: ${file}`);
}

console.log('All icons processed — white backgrounds removed.');
