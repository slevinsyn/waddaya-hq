import openpyxl

wb = openpyxl.load_workbook('ITSM_Developer_Task_Board_v0.7.xlsx', data_only=True)
sheet = wb['Phase-1 Nav-JourneyforWireframe']

for row in sheet.iter_rows(values_only=True):
    if row[0] and 'J2' in str(row[0]):
        print([str(cell) if cell is not None else '' for cell in row])
