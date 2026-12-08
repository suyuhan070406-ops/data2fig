# Synthetic test workbook for reading Excel directly (not data). Sheet "Tumours": a tidy table;
# sheet "With title": the same table under a title row (needs SKIP <- 1). Run: python3 make_fixture.py
import openpyxl, datetime, random
random.seed(20261207)
wb = openpyxl.Workbook(); ws = wb.active; ws.title = 'Tumours'
rows = [['group', 'volume_mm3', 'measured on']]
for g, mu in [('Control', 120), ('Treated', 80), ('High dose', 55)]:
    for i in range(8): rows.append([g, round(random.gauss(mu, 15), 1), datetime.date(2026, 11, 1 + i)])
for r in rows: ws.append(r)
ws2 = wb.create_sheet('With title'); ws2.append(['Experiment 12: tumour volumes (synthetic test data)'])
for r in rows: ws2.append(r)
wb.save('test_lab.xlsx')
