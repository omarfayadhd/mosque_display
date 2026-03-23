const { Jimp } = require('jimp');
const fs = require('fs');
const path = require('path');

async function processIcons() {
  const iconsDir = 'c:/MasjidView/mosque_display/assets/images/Icons';
  const files = fs.readdirSync(iconsDir).filter(f => f.toLowerCase().endsWith('.png'));

  for (const file of files) {
    const fullPath = path.join(iconsDir, file);
    process.stdout.write(`Processing: ${file}... `);
    
    try {
      const image = await Jimp.read(fullPath);
      
      // Iterate over every pixel
      image.scan((x, y, idx) => {
        const r = image.bitmap.data[idx + 0];
        const g = image.bitmap.data[idx + 1];
        const b = image.bitmap.data[idx + 2];

        // If the pixel is very light (white or near-white), make it transparent
        if (r > 240 && g > 240 && b > 240) {
          image.bitmap.data[idx + 3] = 0;
        }
      });

      await image.write(fullPath);
      console.log('Done!');
    } catch (err) {
      console.error(`Error: ${err.message}`);
    }
  }
}

processIcons().then(() => console.log('Background removal complete.'));
