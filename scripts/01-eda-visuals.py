import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

df = pd.read_csv('data/BankChurners.csv')

# 目标分布柱状图
plt.figure(figsize=(6,4))
sns.countplot(x='Attrition_Flag', data=df)
plt.title('Target Distribution (Attrition_Flag)')
plt.savefig('data/target_bar.png')
plt.close()

# 信用额度分布
plt.figure(figsize=(6,4))
sns.histplot(df['Credit_Limit'], bins=30, kde=True)
plt.title('Credit Limit Distribution')
plt.savefig('data/credit_limit_dist.png')
plt.close()

# 总交易金额分布
plt.figure(figsize=(6,4))
sns.histplot(df['Total_Trans_Amt'], bins=30, kde=True)
plt.title('Total Transaction Amount Distribution')
plt.savefig('data/total_trans_amt_dist.png')
plt.close()

# 总交易次数分布
plt.figure(figsize=(6,4))
sns.histplot(df['Total_Trans_Ct'], bins=30, kde=True)
plt.title('Total Transaction Count Distribution')
plt.savefig('data/total_trans_ct_dist.png')
plt.close()

# 数值特征相关性热力图
num_cols = df.select_dtypes(include=['number']).columns.tolist()
corr = df[num_cols].corr()
plt.figure(figsize=(10,8))
sns.heatmap(corr, annot=True, fmt='.2f', cmap='coolwarm')
plt.title('Correlation Heatmap (Numerical Features)')
plt.savefig('data/corr_heatmap.png')
plt.close()
