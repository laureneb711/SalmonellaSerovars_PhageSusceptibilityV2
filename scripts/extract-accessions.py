import pandas as pd

# Define the file path
file_path = 'MasterCloneList.xlsx'
column_name = 'Accession Number' # Change to your column header

# Read all sheets at once
all_sheets = pd.read_excel(file_path, sheet_name=None)

# List to hold data
data_list = []

for sheet_name, df in all_sheets.items():
    # Ensure the column exists in the sheet
    if column_name in df.columns:
        # Extract column, add source sheet name
        subset = df[[column_name]].copy()
        subset['SourceSheet'] = sheet_name
        data_list.append(subset)

# Combine all data
combined_df = pd.concat(data_list, ignore_index=True)

# Save result
combined_df.to_excel('extracted_data.xlsx', index=False)
