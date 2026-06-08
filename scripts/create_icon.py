#!/usr/bin/env python3
"""生成应用图标 - 紫色渐变背景 + 书本 + 声波"""

from PIL import Image, ImageDraw, ImageFilter
import math

def create_app_icon():
    # 创建 1024x1024 图像
    size = 1024
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # 绘制渐变背景
    for y in range(size):
        # 从左上到右下的渐变
        ratio = y / size
        r = int(102 + (118 - 102) * ratio)
        g = int(126 + (75 - 126) * ratio)
        b = int(234 + (162 - 234) * ratio)
        draw.line([(0, y), (size, y)], fill=(r, g, b, 255))
    
    # 添加圆角矩形蒙版
    mask = Image.new('L', (size, size), 0)
    mask_draw = ImageDraw.Draw(mask)
    # 圆角半径
    corner_radius = 220
    mask_draw.rounded_rectangle([(0, 0), (size, size)], radius=corner_radius, fill=255)
    img.putalpha(mask)
    
    # 书本位置
    book_left = 256
    book_top = 285
    book_width = 448
    book_height = 440
    
    # 绘制书本左页
    left_page_points = [
        (book_left, book_top),
        (book_left + 200, book_top),
        (book_left + 200, book_top + book_height),
        (book_left, book_top + int(book_height * 0.95)),
    ]
    draw.polygon(left_page_points, fill=(255, 255, 255, 255))
    
    # 绘制书本右页
    right_page_points = [
        (book_left + 220, book_top),
        (book_left + book_width, book_top),
        (book_left + book_width, book_top + int(book_height * 0.95)),
        (book_left + 220, book_top + book_height),
    ]
    draw.polygon(right_page_points, fill=(255, 255, 255, 255))
    
    # 绘制书脊
    spine_x = book_left + 210
    draw.ellipse([spine_x - 15, book_top + 50, spine_x + 15, book_top + book_height - 50], 
                 fill=(232, 232, 232, 200))
    
    # 绘制声波（右侧弧线）
    wave_center_x = book_left + book_width // 2
    wave_center_y = book_top + book_height // 2
    
    wave_color = (255, 255, 255, 240)
    wave_width = 10
    
    for i in range(3):
        radius = 60 + i * 35
        # 绘制弧线（右侧半圆）
        points = []
        for angle in range(-30, 31):
            rad = math.radians(angle)
            x = wave_center_x + radius * math.sin(rad)
            y = wave_center_y - radius * math.cos(rad)
            points.append((x, y))
        
        if len(points) >= 2:
            draw.line(points, fill=wave_color, width=wave_width)
    
    # 添加装饰光点
    draw.ellipse([710, 310, 732, 332], fill=(255, 255, 255, 150))
    draw.ellipse([270, 670, 286, 686], fill=(255, 255, 255, 100))
    
    # 保存
    img.save('assets/icons/app_icon.png', 'PNG')
    print('✓ 图标已生成：assets/icons/app_icon.png')
    
    # 生成不同尺寸的图标
    sizes = [
        (512, 512),
        (192, 192),
        (144, 144),
        (96, 96),
        (72, 72),
        (48, 48),
    ]
    
    for w, h in sizes:
        resized = img.resize((w, h), Image.LANCZOS)
        resized.save(f'assets/icons/app_icon_{w}x{h}.png', 'PNG')
    
    print(f'✓ 已生成多种尺寸图标')

if __name__ == '__main__':
    create_app_icon()
