# import re
# from sklearn.feature_extraction.text import TfidfVectorizer
# from sklearn.naive_bayes import MultinomialNB
# from sklearn.model_selection import train_test_split
# STOP_WORDS = {
#     "sg",
#     "singapore",
#     "payment",
#     "transfer",
#     "bedok",
#     "tpy"
# }
# def tokenized_text(text): 
#     tokens = text.split()
#     merchant_tokens = [
#         token
#         for token in tokens
#         if token not in STOP_WORDS
#     ]
#     return merchant_tokens
# def rule_based_categorization(text):
#     {
#     "mcdonalds": "Food & Drink",
#     "starbucks": "Food & Drink",
#     "grab food": "Food & Drink",
#     "ntuc": "Groceries",
#     "shopee": "Shopping",
#     }

# def train_model(merchant_names,categories):
#     merchant_names_normalized = []
#     categories_normalized = []
#     for name, cat in zip(merchant_names, categories):
#         merchant_names_cleaned = cleaned_text(name)
#         if merchant_names_cleaned != '':
#             merchant_names_normalized.append(merchant_names_cleaned)
#             categories_normalized.append(cat)
#     vectorizer = TfidfVectorizer(
#     analyzer='char',
#     ngram_range=(3,5)
#     )
#     X = vectorizer.fit_transform(merchant_names_normalized)
#     model = MultinomialNB()
#     model.fit(X,categories_normalized)
#     return model, vectorizer
# def predicition_step(model, vectorizer, merchant_names_test):
#     cleaned = []
#     for m in merchant_names_test:
#         m2 = cleaned_text(m)
#         if m2 != '':
#             cleaned.append(m2)
#     X_test = vectorizer.transform(cleaned)
#     prediction = model.predict(X_test)
#     probabilities = model.predict_proba(X_test)
#     print(prediction)
#     print(probabilities)
#     print(probabilities)
#     return prediction, probabilities