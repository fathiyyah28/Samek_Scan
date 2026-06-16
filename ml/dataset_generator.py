import os
import random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

# Configuration
DATASET_DIR = os.path.join(os.path.dirname(__file__), 'dataset')
ASLI_DIR = os.path.join(DATASET_DIR, 'asli')
MESIN_DIR = os.path.join(DATASET_DIR, 'mesin')
IMAGE_SIZE = (224, 224)
NUM_SAMPLES = 150  # Generating 150 samples per class for training/val

# Ensure directories exist
os.makedirs(ASLI_DIR, exist_ok=True)
os.makedirs(MESIN_DIR, exist_ok=True)

def create_base_texture(color_base=(150, 40, 40)):
    """Creates a basic woven fabric background texture."""
    img = Image.new("RGB", IMAGE_SIZE, color_base)
    draw = ImageDraw.Draw(img)
    
    # Add subtle fabric weave texture lines
    for i in range(0, IMAGE_SIZE[0], 4):
        # Vertical weave lines
        draw.line([(i, 0), (i, IMAGE_SIZE[1])], fill=(color_base[0]-15, color_base[1]-10, color_base[2]-10), width=1)
        # Horizontal weave lines
        draw.line([(0, i), (IMAGE_SIZE[0], i)], fill=(color_base[0]-15, color_base[1]-10, color_base[2]-10), width=1)
        
    # Apply slight blur to make it look realistic
    img = img.filter(ImageFilter.GaussianBlur(0.8))
    return img

def generate_asli_image(index):
    """Generates a synthetic handmade 'Kapalo Samek' embroidery image.
    Handmade embroidery is characterized by irregular, clustered knots, 
    slightly variable sizes, and organic paths."""
    img = create_base_texture(color_base=(139, 0, 0)) # Deep red/maroon fabric
    draw = ImageDraw.Draw(img)
    
    # Color for the gold thread
    thread_color = (212, 175, 55) # Gold
    shadow_color = (60, 40, 10)
    
    # Draw irregular hand stitches (French knots/Kapalo Samek)
    num_knots = random.randint(15, 30)
    for _ in range(num_knots):
        # Positional jitter (clustered but irregular)
        x = random.randint(30, IMAGE_SIZE[0] - 30)
        y = random.randint(30, IMAGE_SIZE[1] - 30)
        radius = random.randint(5, 9) # Varied sizes
        
        # Draw shadow
        draw.ellipse([x - radius + 1, y - radius + 1, x + radius + 1, y + radius + 1], fill=shadow_color)
        # Draw golden knot
        draw.ellipse([x - radius, y - radius, x + radius, y + radius], fill=thread_color)
        
        # Add highlight reflecting hand thread variation
        hl_r = radius - random.randint(2, 4)
        draw.ellipse([x - hl_r, y - hl_r, x + hl_r, y + hl_r], fill=(255, 235, 150))
        
        # Irregular connecting threads (stitch lines)
        if random.random() > 0.4:
            end_x = x + random.randint(-25, 25)
            end_y = y + random.randint(-25, 25)
            draw.line([(x, y), (end_x, end_y)], fill=thread_color, width=random.randint(2, 4))

    # Apply some noise and blur
    img = img.filter(ImageFilter.GaussianBlur(0.5))
    img.save(os.path.join(ASLI_DIR, f"asli_{index:03d}.jpg"), "JPEG", quality=90)

def generate_mesin_image(index):
    """Generates a synthetic machine embroidery image.
    Machine embroidery is characterized by extremely uniform, grid-aligned, 
    consistent-sized, and parallel repetitive stitch structures."""
    img = create_base_texture(color_base=(139, 0, 0)) # Deep red/maroon fabric
    draw = ImageDraw.Draw(img)
    
    thread_color = (212, 175, 55) # Gold
    shadow_color = (60, 40, 10)
    
    # Draw highly regular machine stitches (grid aligned)
    spacing = random.choice([20, 25, 30])
    radius = 6 # Perfectly uniform size
    
    # Choose a geometric layout (e.g. perfect grid or diagonal lines)
    pattern_type = random.choice(['grid', 'lines'])
    
    if pattern_type == 'grid':
        for x in range(30, IMAGE_SIZE[0] - 20, spacing):
            for y in range(30, IMAGE_SIZE[1] - 20, spacing):
                # Draw uniform shadow
                draw.ellipse([x - radius + 1, y - radius + 1, x + radius + 1, y + radius + 1], fill=shadow_color)
                # Draw uniform knot
                draw.ellipse([x - radius, y - radius, x + radius, y + radius], fill=thread_color)
                # Uniform highlight
                draw.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(255, 235, 150))
                # Perfect horizontal and vertical connection lines (machine stitch grid)
                draw.line([(x, y), (x + spacing, y)], fill=thread_color, width=2)
                draw.line([(x, y), (x, y + spacing)], fill=thread_color, width=2)
    else:
        # Diagonal parallel machine stitches
        for i in range(-IMAGE_SIZE[0], IMAGE_SIZE[0], spacing):
            draw.line([(i, 0), (i + IMAGE_SIZE[0], IMAGE_SIZE[1])], fill=thread_color, width=3)
            # Parallel shadow line
            draw.line([(i+1, 0), (i + IMAGE_SIZE[0] + 1, IMAGE_SIZE[1])], fill=shadow_color, width=1)

    # Apply minimal blur to keep the machine stitches look very sharp/precise
    img = img.filter(ImageFilter.GaussianBlur(0.3))
    img.save(os.path.join(MESIN_DIR, f"mesin_{index:03d}.jpg"), "JPEG", quality=90)

if __name__ == "__main__":
    print(f"Generating synthetic dataset in {DATASET_DIR}...")
    for idx in range(1, NUM_SAMPLES + 1):
        generate_asli_image(idx)
        generate_mesin_image(idx)
    print(f"Successfully generated {NUM_SAMPLES} 'asli' and {NUM_SAMPLES} 'mesin' images.")
