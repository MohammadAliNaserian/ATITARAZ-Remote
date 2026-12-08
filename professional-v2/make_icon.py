from pathlib import Path
from PIL import Image, ImageDraw

image = Image.new("RGB", (256, 256), "#102333")
draw = ImageDraw.Draw(image)
for color, rect in [
    ("#159d85", (3,5,29,24)),
    ("#102333", (6,8,26,21)),
    ("#5eead4", (10,12,22,15)),
    ("#159d85", (14,24,18,28)),
    ("#159d85", (9,28,23,30)),
]:
    x,y,r,b = rect
    draw.rectangle((x*8,y*8,r*8-1,b*8-1),fill=color)
image.save(Path(__file__).with_name("professional.ico"), sizes=[(16,16),(32,32),(48,48),(64,64),(128,128),(256,256)])
