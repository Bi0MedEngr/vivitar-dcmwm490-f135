# SPDX-License-Identifier: MIT
"""Draw a 1024x600 test picture as raw ARGB8888 (B,G,R,A in memory). Needs Pillow. usage: make_testcard.py out.raw"""
import sys
from PIL import Image,ImageDraw,ImageFont
im=Image.new('RGB',(1024,600)); d=ImageDraw.Draw(im); f=ImageFont.load_default
for y in range(600): d.line((0,y,1024,y),fill=(12+y//30,18+y//20,40+y//10))
d.text((512,150),'Hello from the F135',font=f(80),fill=(255,255,255),anchor='mm')
d.text((512,240),'Our own picture, no stock firmware running',font=f(28),fill=(190,210,235),anchor='mm')
for i,(n,c) in enumerate((('RED',(255,0,0)),('GREEN',(0,255,0)),('BLUE',(0,0,255)),('YELLOW',(255,255,0)),('CYAN',(0,255,255)),('MAGENTA',(255,0,255)),('WHITE',(255,255,255)))):
    x=57+i*130; d.rectangle((x,320,x+119,430),fill=c); d.text((x+60,455),n,font=f(18),fill=(220,220,220),anchor='mm')
for x in range(1024): v=x*255//1023; d.line((x,500,x,550),fill=(v,v,v))
d.rectangle((0,0,1023,599),outline=(255,255,255)); d.rectangle((6,6,1017,593),outline=(255,120,0),width=2)
r,g,b=im.split(); open(sys.argv[1],'wb').write(Image.merge('RGBA',(b,g,r,Image.new('L',im.size,255))).tobytes())
