from datasets import load_dataset
import pandas as pd

# Load dataset
dataset = load_dataset("mitulshah/transaction-categorization")
train_data = dataset["train"]

# Convert to DataFrame
df = train_data.to_pandas()

# Keep only the columns you need
df = df[["transaction_description", "category"]]

# Remove unwanted categories
excluded_categories = [
    "Government & Legal",
    "Financial Services"
]

df = df[~df["category"].isin(excluded_categories)]

# Save to CSV
df.to_csv("transaction_categorization_filtered.csv", index=False)

print(f"Saved {len(df)} rows")
print("Remaining categories:")
print(df["category"].value_counts())