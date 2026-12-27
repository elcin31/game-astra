"""Rebuild the original ROMA market illustrations. Only Python's standard library is needed.
All shapes are in a 192 px tile, including the ink around the silhouette.
"""
from pathlib import Path
from math import cos, sin, tau

OUTPUT = Path(__file__).resolve().parents[1] / 'art' / 'wares'
PALETTES = {
    'bronze': '8a491d ffd677 ffecac c87d32 975124 e3a74d',
    'copper': 'd89052 80391c b45a29 73351f 4d241a',
    'gold': 'fff2b0 f8ce66 d88e30 77391f',
    'ivory': 'fffae5 f9e4b7 c3996a 774127',
    'linen': 'fff8df ecd8ac c19b6b a17046',
    'tin': '637481 fff9e7 dfe9e6 a6bbc0 4c5c6e 929ca1',
    'edge': 'b4d7da fffff8 c7d7d0 8caab1 fffbed',
    'iron': '87a8b1 647f91 314452 212b38 546979',
    'case': '8e4725 602e1c 42211a 1c1717',
    'leather': '613624 bf7644 854124 542219 37201e',
    'wood': '904819 e4aa5a bb7137 9a4f24 6c3319',
    'red': '781a21 e45641 b72827 87171e 551426',
    'dye': 'dc4934 a22127 721625 420f1a',
    'blue': '204052 528499 30516e 1b304f 112238',
    'cyan': '61a59b 216665 124440 142832',
    'mint': 'b3b956 60814a 225542',
    'coin': 'f8eed3 fffdf0 c8c9bc a8a797 76695c',
    'face': '807460 b9ad90 dfceaf eee0c2 c7bea7 827c71',
}
INK = '362322'
DARK = '25212a'
GILT = 'f7c066'
GLINT = 'fff6d0'
elements = []


def color(name):
    if name in PALETTES:
        return f'url(#{name})'
    return 'none' if name is None else '#' + name


def shape(tag, attrs, fill, stroke, weight):
    line = '' if not stroke else f' stroke="{color(stroke)}" stroke-width="{weight}"'
    elements.append(f'<{tag} {attrs} fill="{color(fill)}"{line}/>')


def path(commands, fill, stroke=INK, width=2):
    shape('path', f'd="{commands}"', fill, stroke, width)


def line(commands, stroke, width=1.6):
    path(commands, None, stroke, width)


def oval(x, y, rx, ry, fill, stroke=INK, width=2):
    shape('ellipse', f'cx="{x:g}" cy="{y:g}" rx="{rx:g}" ry="{ry:g}"', fill, stroke, width)


def dot(x, y, r, fill, stroke=None, width=1):
    oval(x, y, r, r, fill, stroke, width)


def pin(x, y, r=4):
    dot(x, y, r, 'gold', '673820', 1.4)
    dot(x - .22*r, y - .28*r, .4*r, GLINT)


def box(x, y, w, h, fill, stroke=INK, width=2, r=2):
    shape('rect', f'x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}"', fill, stroke, width)


def group(ops):
    elements.append(f'<g transform="{ops}">')


def turn(angle, x=96, y=96):
    group(f'rotate({angle} {x} {y})')


def end():
    elements.append('</g>')


def save(name):
    drawing = '\n'.join(elements)
    assert drawing.count('<g ') == drawing.count('</g>'), name
    body = ['<svg xmlns="http://www.w3.org/2000/svg" width="192" height="192" viewBox="0 0 192 192">',
            '<defs>']
    vertical = {'gold', 'ivory', 'dye', 'cyan', 'mint', 'case', 'copper', 'coin'}
    for key, shades in PALETTES.items():
        if f'url(#{key})' not in drawing:
            continue
        x, y = (32, 100) if key in vertical else (100, 8)
        body.append(f'<linearGradient id="{key}" x1="0%" y1="0%" x2="{x}%" y2="{y}%">')
        colors = shades.split()
        for i, rgba in enumerate(colors):
            body.append(f'<stop offset="{i/(len(colors)-1):.3f}" stop-color="#{rgba}"/>')
        body.append('</linearGradient>')
    body.extend(['</defs>', '<g stroke-linecap="round" stroke-linejoin="round">',
                 drawing, '</g>', '</svg>'])
    (OUTPUT / (name + '.svg')).write_text('\n'.join(body) + '\n')
    elements.clear()


def star(x, y, r):
    group(f'translate({x} {y}) scale({r/10:g})')
    path('M0 -12 Q1 -1 9 0 Q1 1 0 12 Q-1 1 -9 0 Q-1 -1 0 -12', GLINT, 'b37e3c', .9)
    end()


def sword():
    path('M96 -12 L113 23 L111 111 L116 127 L76 127 L81 111 L79 23 Z', 'tin', DARK, 3.2)
    path('M96 -8 L96 122 L80 23 Z', 'edge', None)
    path('M96 -8 L112 23 L107 111 L96 121 Z', 'iron', None)
    path('M85 28 L96 3 L89 34 L89 96 L84 105 Z', 'ffffff', None)
    line('M96 0 V110', 'a4d6dc', 2)
    line('M107 38 L99 52 M107 53 L104 59 M106 94 L100 105', 'adced2', 1)
    path('M86 118 L96 96 L106 118 L96 122 Z', 'gold', INK, 1)
    path('M96 105 L100 116 L92 116 Z', '922623', None)
    box(86, 128, 20, 54, 'case')
    for i in range(5):
        y = 138 + 7 * i
        box(86, y, 20, 7, 'leather', INK, 1.6)
        line(f'M89 {y+1} h9', 'f4b77d', 1.5)
    path('M70 115 Q96 110 122 115 L121 127 Q116 137 96 138 Q76 137 71 127 Z', 'bronze', INK, 3)
    path('M72 121 H120 Q118 131 96 134 Q74 131 72 121', 'copper', None)
    line('M73 117 H120 M77 127 Q94 138 115 127', GLINT, 1.7)
    for x in (80, 112):
        pin(x, 123, 2.8)
    dot(96, 123, 8, 'bronze', '784221', 1.6)
    dot(96, 123, 5.3, 'red', INK, 1.1)
    dot(94, 121, 1.8, 'ffb786')
    box(83, 171, 26, 8, 'bronze')
    oval(96, 188, 16, 13, 'bronze', INK, 3)
    line('M85 185 Q96 173 108 185 M85 191 Q96 203 107 191', '974e27')
    pin(96, 188, 5)
    box(91, 201, 10, 4, 'gold', INK, 1.7)


def swords():
    turn(45)
    sword()
    end()
    save('ensis')
    turn(-37)
    path('M76 22 L116 22 Q108 62 110 110 L96 168 L82 110 Q84 62 76 22 Z','case',INK,3)
    path('M84 26 L108 26 L105 108 L96 151 L87 108 Z','dye','d89b42',1.8)
    line('M93 33 L94 107 M99 33 V105','e49547',1.6)
    for y in (22, 43, 107):
        width = 46 if y == 22 else 38
        box(96-width/2,y,width,8,'bronze')
        pin(96,y+3,4)
    pin(96,160,6.6)
    end()
    turn(48)
    path('M96 -6 Q117 28 116 49 Q111 79 120 98 H72 Q81 79 76 49 Q75 28 96 -6 Z', 'edge', DARK, 3)
    path('M96 -3 Q111 33 110 49 Q102 85 115 97 H96 Z', 'iron', None)
    line('M94 14 V88 M104 40 Q100 56 105 85', '84989b', 1.6)
    path('M97 18 L100 48 L98 89 L95 95 L95 37 Z', 'f5ede1', None)
    box(85, 108, 22, 61, 'red', INK, 3)
    line('M95 111 V165', 'f4a754', 3)
    box(67, 93, 58, 15, 'bronze', INK, 3, 5)
    path('M70 100 H122 V105 H70 Z', '612723', None)
    for y, r in [(101, 12), (137, 13), (175, 18)]:
        dot(96, y, r, 'bronze', INK, 3)
        dot(96, y, r-4, 'dye', INK)
        pin(96, y, (r-3)*.65)
    for x in (76, 116):
        pin(x, 100, 3.6)
    end()
    save('pugio')


def shafts():
    turn(44)
    box(89, 39, 14, 169, 'wood', INK, 3)
    line('M93 89 V197 M100 115 V186', 'ffe394', 1.5)
    path('M96 -15 Q100 -3 110 19 Q131 59 104 73 H88 Q61 59 82 19 Q92 -3 96 -15 Z', 'tin', DARK, 3)
    path('M96 -8 Q125 49 103 66 L96 72 Z', 'iron', None)
    path('M96 -7 C80 36 74 52 88 64 L96 1 Z', 'edge', None)
    path('M96 -3 L102 73 H90 Z', 'tin', DARK, 1)
    box(87, 67, 18, 24, 'iron')
    for y in (68, 87, 196):
        box(86, y, 20, 5, 'bronze', INK, 1.6)
    pin(96, 79, 3.8)
    for y in range(101, 133, 6):
        box(87, y, 18, 6, 'red', INK, 1)
    end()
    save('hasta')
    turn(40)
    path('M86 86 H106 L103 194 L98 204 H94 L89 194 Z', 'wood', INK, 3)
    path('M86 73 L96 59 L106 73 V107 L96 122 L86 107 Z', 'iron', INK, 2)
    path('M96 63 L96 -3', None, DARK, 11)
    line('M96 65 V1', 'iron', 7)
    line('M94 62 V10', 'c2d4d7', 2.3)
    path('M96 -16 L108 12 L96 7 L84 12 Z', 'iron', DARK, 2.8)
    path('M96 -12 L96 6 L87 9 Z', 'edge', None)
    path('M78 77 L114 77 L112 107 L102 129 H90 L80 107 Z', 'wood', INK, 2.7)
    path('M85 78 L90 108 L95 121 L101 116 L105 78 Z', 'tin', INK)
    for y in (89, 104):
        pin(95, y, 4)
    box(77, 73, 38, 8, 'iron')
    box(88, 125, 16, 9, 'bronze')
    line('M92 136 L94 188', 'f6c37c', 1.5)
    end()
    save('sal')


def shields():
    turn(16)
    oval(96, 96, 73, 84, 'bronze', INK, 3.5)
    oval(96, 96, 65, 75, 'red', INK, 2.5)
    oval(96, 96, 58, 67, None, 'ffa952', 1.5)
    group('translate(96 96) scale(.86 1)')
    for a in range(0, 360, 30):
        turn(a, 0, 0)
        pin(0, -79, 3.4)
        path('M-7 -32 L0 -64 L7 -32 L0 -21 Z', 'bronze', '723821', 1.3)
        path('M0 -60 L5 -32 L0 -24 Z', '6f371f', None)
        end()
    dot(0, 0, 33, 'gold', INK, 3)
    dot(0, 0, 28, 'iron', INK, 2.6)
    dot(0, 0, 22, 'bronze', INK, 2)
    path('M-19 -2 Q-13 -21 7 -17 Q-9 -13 -14 0 Z', GLINT, None)
    end()
    end()
    save('parma')
    turn(22)
    path('M42 22 Q83 6 144 15 Q160 72 151 164 Q102 182 48 178 Q31 124 42 22 Z', 'bronze', INK, 3.8)
    path('M47 28 Q90 13 139 21 Q152 83 145 159 Q91 176 53 171 Q37 118 47 28 Z', 'cyan', INK, 2.4)
    for angle in (0, 180):
        turn(angle)
        path('M88 86 L74 74 L61 40 L80 60 L74 34 L91 57 L96 24 L103 57 L115 36 L112 62 L132 44 L117 77 L103 90 Z', 'gold', '382c21', 1.7)
        path('M92 82 L84 61 L93 69 L96 52 L100 69 L108 61 L100 84 Z', '6f3620', None)
        line('M57 64 L68 92 H80 M133 66 L126 91 H116', 'edb456', 3)
        for x,y in [(56,35),(132,30)]:
            pin(x,y,3)
        end()
    box(71, 83, 50, 26, 'bronze', INK, 2.4)
    oval(96, 96, 18, 22, 'tin', INK, 3)
    oval(96, 96, 11, 14, 'iron', DARK, 1.4)
    line('M89 96 Q92 85 99 86', 'eefad4', 2)
    end()
    save('levis')


def helm():
    # Tinned Montefortino. Rear skirt, rolled edge and folded cheek protection.
    path('M60 92 Q58 113 40 127 L30 146 L63 154 L97 144 L103 114 Z', 'iron', INK, 3)
    path('M112 89 L127 118 L120 147 L140 171 Q156 151 151 115 L145 90 Z', 'iron', INK, 3)
    path('M72 40 C69 27 68 18 81 13 L91 16 L102 34 Z', 'bronze', INK, 3)
    oval(81, 16, 13, 7, 'bronze', INK, 2.5)
    path('M36 115 C26 75 34 31 84 26 C139 22 161 63 159 99 L178 112 Q156 131 92 126 L50 131 Q35 135 14 127 Z', 'tin', DARK, 3.5)
    path('M36 113 Q20 31 94 27 Q39 34 54 109 Z', '30445a', None)
    path('M48 91 Q42 41 93 33 Q58 51 59 87 Z', '95afb4', None)
    path('M64 71 Q68 27 121 39 Q82 36 73 70 Z', 'fffbe8', None)
    path('M104 37 Q149 51 143 96 Q140 58 113 47 Z', 'dae8da', None)
    path('M37 99 Q73 79 161 77 L159 96 Q103 90 38 116 Z', 'bronze', INK, 2.7)
    line('M41 102 Q84 83 157 81', GLINT, 2)
    for x, y in ((51,103), (72,96), (96,91), (121,87), (147,86)):
        pin(x,y,4.2)
    path('M44 115 Q38 80 66 86 Q89 89 87 111 L113 109 L100 121 L38 135 L17 129 Z', 'iron', INK, 2.2)
    dot(65, 103, 13, 'bronze', DARK, 2.6)
    pin(65,103,7)
    path('M81 107 C113 96 130 102 161 96 L179 112 L130 110 L102 118 Z','tin', DARK, 3)
    path('M80 111 L100 108 Q114 119 110 133 Q94 138 110 157 L99 180 Q80 178 74 164 Q67 151 71 121 Z', 'tin', DARK, 3.4)
    path('M76 124 L87 122 Q78 157 100 169 L97 176 Q68 166 76 124 Z','iron',None)
    path('M71 112 Q87 107 110 109 L110 119 Q94 119 72 125 Z', 'bronze', INK, 2.3)
    pin(85,116,3.8)
    pin(98,115,3.2)
    line('M87 128 Q82 157 100 163', 'f4ce81', 3)
    pin(95,150,4.6)
    path('M30 119 Q56 114 66 117 L51 130 L15 128 Z', 'bronze', INK)
    line('M91 68 L104 54 M96 70 L101 65', '677580', 1.2)
    save('galea')


def mail():
    path('M29 36 L68 20 Q101 11 130 20 L162 36 L178 87 L149 97 L143 92 L151 158 Q96 181 40 158 L49 91 L42 96 L13 87 Z', 'case', INK, 4)
    path('M34 38 L69 22 L123 22 L157 37 L175 81 L149 91 L138 73 L148 157 Q94 174 43 157 L53 73 L43 91 L16 81 Z','bronze',INK,2)
    # Interlocking bronze rings, batched into one path per tonal range.
    dark = bright = ''
    for row in range(13):
        y = 55 + row*8
        edge = 27 - row*2.7 if row<4 else 54-(row-4)*.7
        for i in range(-9, 10):
            x = 96 + i*9 + (row%2)*4
            if x < edge or x > 192-edge: continue
            yy = y + round(7 - abs(x-96) * .095)
            dark += f'M{x-4} {yy-2} q0 11 8 0 '
            bright += f'M{x-3} {yy-3} l2 4 '
    line(dark, '55291a', 3.9)
    line(bright, 'ffdb85', 1.7)
    path('M29 37 L66 20 L82 64 L76 86 L54 89 L47 54 L24 61 Z', 'leather', INK, 2.6)
    path('M162 37 L126 20 L111 64 L116 86 L138 89 L145 54 L168 61 Z', 'leather', INK, 2.6)
    for x in (0,1):
        if x: group('translate(192 0) scale(-1 1)')
        path('M33 39 L63 27 L76 64 L72 76 L57 78 L53 48 L30 54 Z','bronze',INK,2)
        line('M39 41 L59 33 L70 64 L62 64 L59 43 L45 49','995429',3)
        pin(59,38,5)
        pin(65,75,7)
        if x: end()
    path('M62 19 Q93 9 130 19 L116 46 Q96 61 74 46 Z','dye',INK,3)
    path('M75 22 Q97 17 117 22 L106 34 Q96 38 85 34 Z', 'case', INK)
    line('M65 76 C87 61 91 87 96 74 C109 59 111 78 127 75','492114',8)
    line('M65 74 C87 59 91 85 96 72 C109 57 111 76 127 73', GILT,4)
    pin(96,72,6)
    path('M48 112 Q92 122 142 112 L144 130 Q100 141 47 130 Z', 'case', INK,2.4)
    for x in (57,76,116,135):
        pin(x,123 if x in (57,135) else 126,3)
    box(83,116,26,19, 'bronze', INK, 2)
    box(88,121,16,8,'case',INK,1)
    line('M96 124 h14',GILT,3)
    save('hamata')


def clothing():
    # Indigo tunic with woven clavus bands.
    path('M68 20 Q98 15 124 20 L165 38 L183 82 L151 98 L140 80 L137 102 L149 164 Q90 187 42 164 L55 105 L51 81 L41 99 L9 82 L28 40 Z','blue',DARK,3.7)
    path('M69 21 Q97 18 123 21 L114 35 L95 43 L78 36Z','case',DARK,2.4)
    line('M66 21 Q96 66 126 21',GILT,5)
    line('M66 24 Q96 69 126 24','744124',2)
    path('M31 43 L58 28 L47 41 L21 69 Z M50 62 L56 32 L52 75 L41 93 Z M164 45 L176 72 L169 66 Z','88b4c6',None)
    path('M104 48 Q109 83 96 101 Q118 58 121 42 Z M114 95 L140 52 L136 87 L131 99 Z M53 85 L50 48 L73 92 Z M64 116 L54 161 L69 146 L80 114 Z M100 114 L115 154 L104 167 L93 161 Z M128 106 L145 157 L133 155 L117 131 Z','172238',None)
    path('M62 32 L76 25 L87 103 L80 169 L64 166 L74 103 Z M115 26 L129 31 L119 102 L131 166 L115 169 L105 103 Z','gold',INK,1.8)
    line('M69 31 L81 102 L73 166 M123 30 L112 102 L124 167','84222a',6)
    path('M14 71 L46 87 L41 99 L9 82 Z M147 88 L178 71 L183 82 L151 98 Z M45 153 Q99 170 146 153 L149 164 Q93 186 42 164 Z', 'bronze', INK, 2)
    line('M15 78 L39 91 M153 91 L177 78 M49 160 Q98 175 143 160','942428',3)
    path('M51 95 Q94 103 140 95 L139 113 Q97 123 52 112 Z','leather', INK,2.5)
    for x in (65,78,114,128):
        pin(x, 105, 2.9)
    box(85,97,23,19,'bronze')
    box(90,102,13,9,'case')
    line('M95 106h14',GILT,3)
    save('tunica')
    # Sagum, pinned on the right, with a folded diagonal edge.
    path('M31 145 Q41 91 48 46 Q67 24 96 12 Q118 8 143 35 L154 118 L173 158 Q154 163 134 159 L122 175 L70 166 L43 172 L12 158 Z','red',INK,3.2)
    path('M54 48 Q97 32 132 32 C131 68 143 116 156 153 L133 146 L125 154 L89 151 L52 147 L27 149 Z', 'dye', None)
    path('M72 33 Q94 -1 136 34 Q118 62 72 33 Z','case',INK,2)
    path('M73 33 Q88 50 131 34 Q98 72 52 69 L48 46 Z','red', INK,2)
    path('M22 150 C47 125 48 78 47 51 Q83 99 134 31 Q113 118 68 165 L43 172 L12 158 Z','red', INK,3)
    path('M43 149 Q70 140 98 77 L87 134 L65 159 Z M33 124 Q47 103 49 68 L52 102 Z M66 87 Q82 88 103 63 Q85 89 73 95 Z M81 163 Q123 111 128 65 L117 158 L107 164 Z M140 148 L136 77 L154 151 Z','651721',None)
    path('M36 144 Q56 120 69 89 Q68 115 52 144 Z M120 147 Q128 132 129 104 L131 145 Z M145 146 L145 106 L159 147 Z M57 56 Q94 71 117 43 Q96 74 53 60 Z', 'f36b47', None)
    line('M28 144 L47 154 L70 152 Q116 109 129 46 M84 149 L119 159 L131 145 L162 150', GILT,4)
    line('M24 148 L46 160 L69 158 M87 155 L122 165 L132 151 L160 155', 'e58434',2)
    for i in range(5):
        line(f'M{18+i*5} {160+i*2} l-2 6', '673321', 2.3)
    dot(132, 39, 19, 'bronze', INK, 3)
    dot(132, 39, 13, 'cyan', '90471f',2)
    for a in range(0,360,60):
        turn(a,132,39)
        path('M132 28 Q125 34 132 39 Q139 34 132 28 Z', 'gold', INK, 1)
        end()
    pin(132,39,4.3)
    save('sagum')


def plated_belt():
    turn(-15)
    path('M16 87 C8 17 180 19 175 94 L170 126 C141 156 41 156 16 127 Z M36 91 C42 71 145 65 157 95 Q93 117 36 91 Z', 'leather', INK, 3.6)
    line('M23 77 C24 26 160 25 169 79', 'f0ac62', 2)
    line('M21 81 Q102 109 172 82 L167 125 Q103 157 28 130 Z', '341f19', 6)
    path('M15 76 Q89 107 175 75 L173 123 Q91 170 18 123 Z', 'case', INK, 3)
    line('M18 82 Q92 113 172 81 M22 119 Q97 157 170 119', 'ba7540', 2)
    for angle in (-2,-1,1,2):
        x=96+angle*32
        y=115-abs(angle)**2*3
        turn(-angle*10,x,y)
        box(x-12,y-17,24,34,'bronze',INK,2.5)
        box(x-8,y-12,16,24, 'copper', '8c431d',1.2)
        pin(x,y,6)
        for dy in (-12,12):
            pin(x,y+dy,2.6)
        end()
    box(74,94,44,47,'bronze',INK,3,7)
    box(81,102,30,31,'leather',INK,2,4)
    path('M115 113 L82 114 L77 119 L86 122 L115 121 Z','gold',INK,1.7)
    for x in (78,113):
        for y in (99,136):
            pin(x,y,2.8)
    for x in (45,60,78,97,116,134,147):
        pin(x,51+(x-96)**2*.008,3.4)
    end()
    save('cingulum')


def sandal():
    # Side view. The open sole, broad heel strap and crossed laces read at 48 px.
    turn(-9)
    path('M23 109 L25 51 Q44 22 87 35 L99 84 L117 98 L167 119 Q187 130 169 148 Q132 166 68 147 L25 137 Z','case',INK,3.2)
    path('M29 53 Q51 18 90 36 L84 61 Q48 69 29 53 Z','leather', INK)
    path('M33 48 Q62 27 86 41 L83 53 Q54 45 33 53 Z','24191b',None)
    path('M25 121 Q85 104 99 96 L176 128 Q156 151 98 144 Z','leather', INK)
    path('M25 113 Q72 111 110 100 L133 110 Q118 115 116 131 L102 129 Q106 111 109 111 Q87 122 78 128 L33 123 Z','281b1a',None)
    path('M25 45 Q55 61 91 41 L98 73 L25 91 Z', 'case', INK, 3)
    line('M27 50 Q47 65 90 46 M29 84 L94 68', 'dba565', 2.4)
    for x,y in [(35,66),(54,68),(73,63),(86,58)]:
        pin(x,y,4)
    path('M27 90 L41 87 L45 119 L33 120 Z M43 68 L55 69 L83 121 L71 126 Z M79 62 L91 58 L59 123 L48 122 Z M80 79 Q95 70 106 86 L116 99 Q92 107 90 133 L76 128 Q80 106 91 96 Z M131 107 L143 111 Q116 119 114 140 L102 137 Q102 114 131 107 Z M157 117 L168 122 Q148 126 145 143 L132 144 Q135 123 157 117 Z', 'leather',INK,2.4)
    line('M41 70 L52 94 M78 70 L56 113 M82 126 Q85 104 106 96 M107 132 Q109 118 132 110 M138 140 Q141 125 158 120', 'e8a65a', 2.4)
    path('M20 115 C79 110 127 155 177 126 L177 140 C151 169 70 141 20 133 Z','case', INK,3.3)
    line('M23 119 Q137 149 175 132', 'dd9351', 3)
    for x,y in [(30,128),(45,130),(62,132),(80,136),(97,139),(114,143),(131,145),(148,144),(165,140)]:
        pin(x,y,3)
    for x,y in [(90,52),(96,66),(98,81),(105,93)]:
        pin(x,y,4)
    line('M91 52 L74 65 L96 66 L80 82 L98 81 L86 96 L106 93', 'e4b16a',4)
    end()
    save('caligae')


def herb(x, y, angle, scale):
    group(f'translate({x} {y}) rotate({angle}) scale({scale})')
    path('M0 0 Q-31 -28 -2 -63 Q29 -28 0 0 Z','mint','263525',2.5)
    line('M0 1 Q-6 -22 -2 -56 M-2 -18 L8 -36 M-3 -27 L-10 -40','ebe3a3',1.8)
    end()


def medicine():
    herb(76,110,-56,.98)
    herb(77,102,-24,1.08)
    path('M100 58 Q42 35 48 98 Q54 120 79 120 L81 126 C32 130 12 38 61 34 Q75 30 100 44 Z','copper', INK,3)
    path('M116 46 C147 12 173 51 149 93 Q136 112 126 116 L124 107 Q159 68 141 49 Q134 44 120 57 Z','bronze',INK,2.7)
    path('M83 28 L119 28 L122 53 C125 67 178 80 150 132 Q142 150 121 161 L124 171 Q102 184 76 171 L81 162 Q42 143 43 106 Q43 83 77 63 Z','red',INK,3.8)
    path('M114 57 Q165 87 151 119 Q139 153 113 160 Q128 139 130 104 Q136 90 114 57 Z','681c23',None)
    path('M82 64 Q54 81 53 102 Q51 118 68 135 Q53 95 87 74 Z','fd9c60',None)
    path('M80 164 H122 L125 172 Q103 183 75 172 Z', 'bronze', INK,2.5)
    box(82,12,38,21,'wood',INK,3)
    for x in (88,98,110):
        line(f'M{x} 14 l-2 10','83451c')
    box(74,25,54,15,'bronze',INK,3,6)
    box(80,45,43,9,'bronze')
    path('M44 97 Q99 117 155 93 L155 117 Q102 145 46 122 Z', 'bronze', INK,2.4)
    line('M49 105 Q100 123 149 102 M51 116 Q104 136 148 113','8a311d',2.3)
    dot(98,115,23,'bronze',INK,2.6)
    dot(98,115,18,'cyan',INK,2.1)
    path('M98 101 Q115 121 99 128 Q82 125 98 101 Z','gold',INK,1)
    dot(94,117,2.5,GLINT)
    pin(64,115,4)
    pin(135,112,4)
    herb(61,169,-78,.85)
    herb(59,168,-50,1.07)
    line('M67 172 Q43 163 31 141','394329',2)
    save('acetum')


def linen():
    turn(16)
    path('M35 41 L148 25 L170 90 L153 117 Q147 133 169 143 L63 175 Q24 163 23 126 Z','linen',INK,3.2)
    path('M92 75 L167 80 L154 119 L45 147 L34 106 Z', 'copper',None)
    path('M34 108 L142 77 Q163 106 151 130 L42 160 Q31 149 34 108 Z','linen', INK,2)
    path('M48 154 L150 128 L168 142 L64 173 Z','ivory',INK,2)
    line('M48 146 L150 118 M68 164 L155 137','ab3732',4)
    line('M55 150 L145 127 M70 168 L157 140', GLINT,2)
    for i in range(13):
        x = 68 + i*7.7
        y = 172 - i*2.35
        line(f'M{x} {y} l4 4', '8f562c',2)
    path('M39 44 L137 26 C161 21 180 65 160 91 L55 115 Z','linen',INK,3)
    path('M43 50 L141 32 Q151 31 153 41 L51 65 Z','fff6dd',None)
    path('M39 47 L143 27 L139 37 L63 53 Z','ffffff',None)
    line('M52 72 L160 48 M61 92 L163 68 M75 106 L158 88', 'b88f59',1.2)
    path('M102 32 L119 29 Q150 45 136 96 L119 100 Q129 58 102 32 Z','red',INK,2)
    line('M108 35 Q132 52 126 96','f2b260',1.9)
    oval(46,80,31,38,'ivory', INK,3.2)
    oval(46,80,24,31,'linen','86592b',1.5)
    oval(46,80,17,23,'ivory','935f29',1.9)
    oval(46,80,10,14,'case',INK,1.6)
    path('M18 88 Q24 115 56 113 L96 105 L99 120 L50 132 Q14 136 18 88 Z','ivory',INK,2.6)
    line('M25 111 Q43 129 93 111','9a3228',3)
    end()
    save('linum')


def grain():
    path('M45 77 Q64 48 95 56 Q141 49 150 77 Q176 139 154 162 Q103 180 43 160 Q20 140 45 77 Z','wood', INK,3.4)
    path('M45 94 Q27 138 54 151 Q72 161 89 161 L43 161 Q20 139 45 94 Z M121 93 Q142 143 112 166 L155 160 Q169 127 143 92 Z','6c371e',None)
    path('M57 92 Q49 135 77 147 Q61 120 84 96 Z M105 96 L97 118 L114 147 L115 109 Z', 'f7c769',None)
    line('M59 98 L54 112 M74 156 Q91 164 112 155 M122 122 L144 107 M124 135 L148 119 M131 147 L147 134 M123 107 L132 144 M133 106 L142 132','ab5d28',2)
    oval(95,76,58,27,'ivory', INK,3)
    oval(95,73,53,21,'case',INK,2.5)
    for i in range(34):
        a = i * 2.4
        x=95+46*cos(a)*(i/34)**.5
        y=75+13*sin(a)*(i/34)**.5
        turn(i*73,x,y)
        oval(x,y,6,3,'gold','7b451c',1)
        end()
    for theta, x, y, scale in ((-45,86,78,.88),(-7,98,75,1.),(37,111,78,.94)):
        group(f'translate({x} {y}) rotate({theta}) scale({scale})')
        line('M0 0 V-61','6e3617',4)
        line('M0 0 V-61',GILT,2)
        for i in range(3):
            for mirror in [1,-1]:
                group(f'translate(0 {-12 - i*12}) scale({mirror} 1)')
                path('M0 0 Q14 -1 16 -21 Q0 -17 0 0 Z','gold','6a351c',2.1)
                line('M6 -7 L12 -15',GLINT,1.8)
                line('M15 -21 L19 -27','7c4c26',1.8)
                end()
        path('M0 -43 Q-13 -50 0 -66 Q14 -50 0 -43 Z','gold','6a351c',2.2)
        end()
    path('M34 74 Q89 109 155 71 L153 90 Q96 126 36 94 Z','linen',INK,3)
    line('M39 87 Q98 118 151 84','a03122',4)
    line('M44 87 Q89 107 141 86',GLINT,1.7)
    for i,(x,y) in enumerate([(55,166),(35,157),(74,172),(121,171),(150,156),(159,164),(146,171),(169,153),(159,148)]):
        turn(57*i,x,y)
        oval(x,y,9,5,'gold',INK,1.9)
        line(f'M{x-5} {y} h8','bf712c',1.4)
        end()
    save('far')


def denarius():
    # Cast relief of a helmeted allegory of Rome with a beaded rim.
    dot(95,99,77,'iron',INK,3.5)
    dot(96,94,77,'coin','543923',3.3)
    dot(96,94,70,'face','856e4e',2.3)
    for i in range(40):
        a=tau*i/40
        x=96+66*sin(a)
        y=94+66*cos(a)
        dot(x,y,2.5,'ivory','68553a',1)
    dot(96,94,60,None,'8b744f',1.7)
    path('M63 87 Q60 45 98 47 Q130 45 134 77 L136 94 L124 91 Q136 105 121 110 Q133 123 118 126 L131 138 L85 148 L78 142 L91 123 L78 125 Q70 123 70 115 L65 113 L67 109 L63 104 L61 103 L54 101 L65 87 Z','coin','57452f',3)
    path('M68 87 L85 80 L91 87 L80 85 Z M69 90 L84 88 L73 94 Z M66 109 L82 111 L70 113 Z M122 109 Q105 92 116 69 L94 79 Q96 97 108 112 Q95 120 90 124 L112 120 L121 127 Z','807157',None)
    line('M69 94 L61 100 L67 100 M72 120 L84 119 M88 117 L98 111 M92 140 L114 129','fffbee',2.2)
    path('M56 79 Q60 50 96 45 Q127 43 135 83 L117 75 L105 87 L100 105 L91 100 L91 80 L62 85 Z','face','5a4933',2.9)
    path('M63 69 Q86 42 111 56 Q84 48 68 70 Z','fff3cd',None)
    path('M86 76 Q107 64 115 56 L127 44 L126 58 L118 62 L132 59 L122 71 L133 67 L125 77 L98 82 Z','coin','6f5e43',1.9)
    line('M66 79 L98 73 L117 62 M117 69 L102 76 M119 121 L106 110 M95 133 L103 126 M126 97 L119 89','685539',2.3)
    dot(98,76,7,'coin','645139',2)
    dot(98,76,2,'785a3a')
    star(145,46,9)
    save('coin')


def smith():
    group("translate(-10 10)")
    turn(-39)
    path('M80 36 L114 36 L114 163 Q95 173 80 163 Z', 'iron',INK,3)
    path('M80 36 L93 24 H128 L114 36 Z', 'tin',INK,2)
    path('M114 36 L128 24 V149 L114 163 Z', 'tin',INK)
    line('M87 49 L108 37 M85 57 L96 49 M86 139 L108 126 M85 149 L103 137','a0b7bc',1.4)
    end()
    turn(42)
    box(85,26,22,157,'wood',INK,3,7)
    line('M90 69 V170 M102 66 V167','83421e',1.5)
    for y in range(117,177,9):
        box(83,y,26,9,'leather',INK,1.4)
    box(82,108,28,10,'bronze')
    box(83,171,26,10,'bronze')
    path('M37 24 L76 32 L118 27 L151 19 L151 70 L116 59 L78 63 L39 53 Z','iron',DARK,3.3)
    path('M37 24 L52 12 L96 23 L136 12 L151 19 L118 35 L75 37 Z','tin',INK,2)
    path('M142 24 L151 19 V70 L142 66 Z','tin',INK,2)
    box(78,26,36,39,'bronze',INK,2.5)
    pin(96,45,9)
    line('M43 44 L55 34 M61 41 L65 36 M123 47 L136 35','a4bdc4',2)
    end()
    end()
    save('repair')
    turn(-23)
    path('M30 46 Q95 19 154 39 Q155 134 102 168 Q43 144 30 46 Z','bronze',INK,4)
    path('M39 52 Q96 26 146 46 Q146 128 101 157 Q49 133 39 52 Z','cyan',INK,3)
    path('M50 58 Q84 43 93 43 L99 143 Q57 111 50 58 Z','397e78',None)
    for x,y in [(46,57),(138,51),(102,144)]:
        pin(x,y,4.7)
    end()
    group('translate(8 8) scale(.93)')
    turn(40)
    sword()
    end()
    end()
    star(48,43,15)
    star(141,99,20)
    star(160,84,8)
    save('edge')


if __name__ == '__main__':
    OUTPUT.mkdir(exist_ok=True, parents=True)
    swords()
    shafts()
    shields()
    helm()
    mail()
    clothing()
    plated_belt()
    sandal()
    medicine()
    linen()
    grain()
    denarius()
    smith()
