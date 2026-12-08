# Synthetic test files for CSV dialects and wide tables (not data). Run: python3 make_fixture.py
import random
random.seed(20261207)
groups = [('Kontrolle', 120), ('Behandelt', 80), ('Hohe Dosis (Säule B)', 55)]
rows = [(g, round(random.gauss(mu, 15), 1)) for g, mu in groups for _ in range(8)]
rows[3] = ('Kontrolle', 1234.5)   # a value with a thousands mark in the European file
# European Excel export: semicolons, decimal commas, Windows-1252 text
with open('test_euro.csv', 'w', encoding='cp1252', newline='') as f:
    f.write('Gruppe;Volumen\r\n')
    for g, v in rows:
        s = f'{v:,.1f}'.replace(',', 'X').replace('.', ',').replace('X', '.')
        f.write(f'"{g}";{s}\r\n')
# Excel "CSV UTF-8": a byte-order mark before the header
with open('test_bom.csv', 'w', encoding='utf-8-sig', newline='') as f:
    f.write('group,volume_mm3\r\n')
    for g, v in rows: f.write(f'"{g}",{v}\r\n')
# a wide table: one column per group, one row per mouse (one missing value)
with open('test_wide.csv', 'w', encoding='utf-8', newline='') as f:
    f.write('mouse,Control,Treated,High dose\n')
    for i in range(8):
        vals = [rows[i][1], rows[8 + i][1], rows[16 + i][1]]
        if i == 5: vals[1] = ''
        f.write(f'M{i + 1},' + ','.join(str(v) for v in vals) + '\n')
