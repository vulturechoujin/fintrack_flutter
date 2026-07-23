import joblib
import pandas as pd
from nltk.tokenize import word_tokenize
import pickle
import numpy as np
import nltk
from sklearn.linear_model import SGDClassifier
from algo.regex_extract import cleaned_dataframe
log_reg = joblib.load('utils/logistic_model.joblib')
embeddingFileLoad = open('utils/glove_embeddings', 'rb')
embeddings = pickle.load(embeddingFileLoad)
category_hardcode = ['OTHR']
category_int = ['3']
def make_word_feature(merchants,embeddings):
    vector_length  = len(embeddings['food'])
    word_feature =  np.zeros((len(merchants), vector_length)) 
    for idx,merchant in enumerate(merchants):
        num_known = 0
        words = nltk.tokenize.word_tokenize(merchant)
        words = [word.lower() for word in words]
        for word in words:
            word_vector = []
            if(word not in embeddings):
                word_vector = np.zeros(vector_length)
            else:
                word_vector = embeddings[word]
            word_feature[idx,:]+=word_vector
            num_known+=1
        word_feature[idx,:] = word_feature[idx,:] / float((max(num_known,1)))
    return word_feature

def categorize_known_transaction(df):
    merchant_df =pd.read_csv('utils/known_merchants.csv')
    merchant_df.columns =['merchant_description','category']
    merchant_df = merchant_df.dropna()
    cat_to_int(merchant_df)
    merchant_map = dict(
        zip(
            merchant_df['merchant_description'].str.lower(),
            merchant_df['cat_int']
        )
    )
    category_map = dict(
        zip(category_hardcode,
            category_int)
    )
    df['cat_int'] = None
    for index, row in df.iterrows():   
        merchant =  row['merchant_description']
        words = nltk.tokenize.word_tokenize(merchant)
        words = [word.lower() for word in words]
        for word in words:
            if word in merchant_map:
                df.at[index, 'cat_int'] = merchant_map[word]
                break
            if word in category_hardcode:
                df.at[index, 'cat_int'] = category_map[word]
                break
def unknown_idx():
    # find the category number associated with "unknown"
    cats = pd.read_csv('utils/cats.txt',header=None)
    cats.columns = ['category']
    idx = cats.index[cats['category'] == 'unknown'].tolist()[0]
    return idx
def cat_to_int(df): #df is data frame
    cats_file ='utils/cats.txt'
    with open(cats_file, "r", encoding="utf-8") as f:
        cats = [line.strip() for line in f if line.strip()]

    # map category → index
    cat_map = {cat: i for i, cat in enumerate(cats)}
    # convert using vectorized mapping (FAST)
    df['cat_int'] = df['category'].map(cat_map)   
def int_to_cat(df):
    cats_file ='utils/cats.txt'
    with open(cats_file, "r", encoding="utf-8") as f:
        cats = [line.strip() for line in f if line.strip()]
    cat_map = {i:cat  for i, cat in enumerate(cats)}
    df['category'] = df['cat_int'].map(cat_map)
def categorize(dataframe):
    cleaned_dataframe(dataframe)
    categorize_known_transaction(dataframe)
    unknown_mask = dataframe['cat_int'].isna()
    if unknown_mask.any():
        X_test = make_word_feature(dataframe.loc[unknown_mask, 'merchant_description'],embeddings)
        if hasattr(log_reg, 'predict_proba'):
            probs = log_reg.predict_proba(X_test)
        else:
            scores = log_reg.decision_function(X_test)
            if scores.ndim == 1:
                probs = np.vstack([1 - 1 / (1 + np.exp(-scores)), 1 / (1 + np.exp(-scores))]).T
            else:
                exp_scores = np.exp(scores - scores.max(axis=1, keepdims=True))
                probs = exp_scores / exp_scores.sum(axis=1, keepdims=True)
        preds = log_reg.classes_[np.argmax(probs, axis=1)]
        confidences = np.max(probs, axis=1)
        preds[confidences < 0.4] = unknown_idx()
        dataframe.loc[unknown_mask, 'cat_int'] = preds
    int_to_cat(dataframe)
    return dataframe
