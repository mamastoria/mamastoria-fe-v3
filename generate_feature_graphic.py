from PIL import Image, ImageDraw, ImageFont
import math

# Constants
WIDTH = 1024
HEIGHT = 500
FILENAME = "feature_graphic.png"

# Colors
PRIMARY = (120, 200, 65)     # #78C841
PRIMARY_LIGHT = (228, 244, 217) # #E4F4D9
SECONDARY = (253, 0, 76)     # #FD004C
TERTIARY = (255, 155, 47)    # #FF9B2F
WHITE = (255, 255, 255)
SHADOW = (0, 0, 0, 100)      # Transparent black

def create_gradient(width, height, start_color, end_color):
    base = Image.new('RGB', (width, height), start_color)
    top = Image.new('RGB', (width, height), end_color)
    mask = Image.new('L', (width, height))
    mask_data = []
    for y in range(height):
        for x in range(width):
            mask_data.append(int(255 * (y / height)))
    mask.putdata(mask_data)
    base.paste(top, (0, 0), mask)
    return base

def main():
    # 1. Background Gradient
    img = create_gradient(WIDTH, HEIGHT, PRIMARY, PRIMARY_LIGHT)
    draw = ImageDraw.Draw(img, 'RGBA')

    # 2. Decorations (Bubbles/Circles)
    # Pink Bubble
    draw.ellipse((800, -50, 1100, 250), fill=SECONDARY + (50,)) # Semi-transparent
    draw.ellipse((50, 350, 200, 500), fill=TERTIARY + (80,)) # Semi-transparent
    
    # Small bubbles
    draw.ellipse((900, 300, 950, 350), fill=TERTIARY + (150,)) 
    draw.ellipse((100, 100, 180, 180), fill=WHITE + (100,))
    
    # 3. Text
    # Try to load a nice font
    font_size_main = 100
    font_size_sub = 60
    
    try:
        # Try Segoe UI (Windows standard)
        font_main = ImageFont.truetype("segoeui.ttf", font_size_main)
        font_sub = ImageFont.truetype("segoeuib.ttf", font_size_sub) # Bold
    except IOError:
        try:
            font_main = ImageFont.truetype("arial.ttf", font_size_main)
            font_sub = ImageFont.truetype("arialbd.ttf", font_size_sub)
        except IOError:
            font_main = ImageFont.load_default()
            font_sub = ImageFont.load_default()

    text_main = "MamaStoria"
    text_sub = "Comics"

    # Calculate text position (Centered)
    # Pillow 10+ uses left, top, right, bottom for textbbox
    try:
        bbox_main = draw.textbbox((0, 0), text_main, font=font_main)
        w_main = bbox_main[2] - bbox_main[0]
        h_main = bbox_main[3] - bbox_main[1]
        
        bbox_sub = draw.textbbox((0, 0), text_sub, font=font_sub)
        w_sub = bbox_sub[2] - bbox_sub[0]
        h_sub = bbox_sub[3] - bbox_sub[1]
    except AttributeError:
        # Fallback for older Pillow
        w_main, h_main = draw.textsize(text_main, font=font_main)
        w_sub, h_sub = draw.textsize(text_sub, font=font_sub)

    total_h = h_main + h_sub + 10
    
    x_main = (WIDTH - w_main) / 2
    y_main = (HEIGHT - total_h) / 2 - 20 # slightly up
    
    x_sub = (WIDTH - w_sub) / 2
    y_sub = y_main + h_main + 10

    # Draw Shadow
    draw.text((x_main + 4, y_main + 4), text_main, font=font_main, fill=SHADOW)
    draw.text((x_sub + 3, y_sub + 3), text_sub, font=font_sub, fill=SHADOW)

    # Draw Text
    draw.text((x_main, y_main), text_main, font=font_main, fill=WHITE)
    draw.text((x_sub, y_sub), text_sub, font=font_sub, fill=WHITE)

    # Save
    img.save(FILENAME)
    print(f"Created {FILENAME}")

if __name__ == "__main__":
    main()
