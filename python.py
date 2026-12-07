import urllib
import pandas as pd
import matplotlib.pyplot as plt
from sqlalchemy import create_engine, text
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score

# ==============================================================================
# 0. إعداد الاتصال بـ SQL Server ورفع كل الجداول
# ==============================================================================
server_name = r'localhost'        # تأكد من اسم السيرفر الخاص بك
database_name = 'HR_Database'
excel_path = r'D:/DEPI_5/pro/HR_Analytics.xlsx' # تأكد من وجود الملف في مجلد العمل أو ضع المسار الكامل

params = urllib.parse.quote_plus(
    f"DRIVER={{ODBC Driver 17 for SQL Server}};"
    f"SERVER={server_name};"
    f"DATABASE={database_name};"
    f"Trusted_Connection=yes;"
)
engine = create_engine(f"mssql+pyodbc:///?odbc_connect={params}")

# رفع جميع شيتات الإكسل التسعة إلى SQL Server (مع حذف القديم بأمان أولاً)
xls = pd.ExcelFile(excel_path)
with engine.begin() as conn:
    for sheet in xls.sheet_names:
        conn.execute(text(f"DROP TABLE IF EXISTS [{sheet}]"))
        df_sheet = pd.read_excel(xls, sheet_name=sheet)
        df_sheet.to_sql(sheet, conn, schema='dbo', if_exists='append', index=False)

tables_query = "SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE'"
print("All tables in SQL Server:", pd.read_sql(tables_query, engine)['TABLE_NAME'].tolist())

# ==============================================================================
# 1. قراءة الـ 3 جداول المطلوبة فقط من SQL Server ودمجها
# ==============================================================================
emp   = pd.read_sql("SELECT * FROM dbo.Employees", engine)
leave = pd.read_sql("SELECT * FROM dbo.LeaveAttendance", engine)
train = pd.read_sql("SELECT * FROM dbo.TrainingRecords", engine)

leave_agg = leave.groupby('EmployeeID')['Days'].sum().reset_index().rename(columns={'Days': 'TotalLeaveDays'})
train_agg = train.groupby('EmployeeID')['TrainingID'].count().reset_index().rename(columns={'TrainingID': 'TrainingsCompleted'})

df = emp.merge(leave_agg, on='EmployeeID', how='left')
df = df.merge(train_agg, on='EmployeeID', how='left')

df['TotalLeaveDays'] = df['TotalLeaveDays'].fillna(0)
df['TrainingsCompleted'] = df['TrainingsCompleted'].fillna(0)
df['Attrition'] = (df['Status'] == 'Terminated').astype(int)

# ==============================================================================
# 2. استكشاف وفحص البيانات (EDA)
# ==============================================================================
print("\n 1. First 5 Rows (head) ---")
print(df.head())

print("\n 2. Dataset Dimensions (shape) ---")
print(f"Rows: {df.shape[0]}, Columns: {df.shape[1]}")

print("\n 3. Columns & Data Types (info) ---")
df.info()

print("\n 4. Missing Values (isnull) ---")
print(df.isnull().sum()[df.isnull().sum() > 0])

print("\n 5. Duplicate Rows (duplicated) ---")
print("Number of duplicates:", df.duplicated().sum())

print("\n 6. Numerical Summary (describe) ---")
num_cols = ['Salary', 'PerformanceRating', 'OverallSatisfaction', 'WorkLifeBalanceScore', 'TotalLeaveDays', 'TrainingsCompleted']
print(df[num_cols].describe().round(2))

print("\n 7. Text Summary (describe object) ---")
print(df.describe(include='object'))

print("\n 8. Status & Gender Counts (value_counts) ---")
print(df['Status'].value_counts())
print("\n", df['Gender'].value_counts())

print("\n 9. Correlation with Attrition (corr) ---")
print(df[num_cols + ['Attrition']].corr()['Attrition'].round(2))

print("\n 10. Department Summary (groupby) ---")
dept_summary = df.groupby('Department').agg(
    Employees=('EmployeeID', 'count'),
    Avg_Salary=('Salary', 'mean'),
    Attrition_Rate=('Attrition', 'mean')
).round(2)
print(dept_summary)

# ==============================================================================
# 3. الرسومات البيانية (4 رسومات متنوعة)
# ==============================================================================
plt.figure(figsize=(8, 4))
dept_summary['Attrition_Rate'].sort_values().plot(kind='barh', color='#2E86C1')
plt.title('1. Attrition Rate by Department')
plt.xlabel('Attrition Rate')
plt.ylabel('Department')
plt.tight_layout()
plt.show()

plt.figure(figsize=(8, 4))
plt.hist(df['Salary'], bins=15, color='#28B463', edgecolor='black')
plt.title('2. Salary Distribution of Employees')
plt.xlabel('Annual Salary')
plt.ylabel('Number of Employees')
plt.tight_layout()
plt.show()

plt.figure(figsize=(6, 5))
status_counts = df['Status'].value_counts()
plt.pie(status_counts, labels=status_counts.index, autopct='%1.1f%%', colors=['#5DADE2', '#EC7063'], startangle=90)
plt.title('3. Employee Status Breakdown (Active vs Terminated)')
plt.tight_layout()
plt.show()

status_metrics = df.groupby('Status')[['OverallSatisfaction', 'WorkLifeBalanceScore', 'PerformanceRating']].mean()
status_metrics.plot(kind='bar', figsize=(7, 4), color=['#3498DB', '#F39C12', '#8E44AD'])
plt.title('4. Average Scores by Employee Status')
plt.xlabel('Status')
plt.ylabel('Average Score (1 to 5)')
plt.xticks(rotation=0)
plt.legend(title='Metric')
plt.tight_layout()
plt.show()

# ==============================================================================
# 4. جزء صغير (Class & Function) للـ Machine Learning وحفظ النتائج في SQL Server
# ==============================================================================
class AttritionPredictor:
    def __init__(self):
        self.model = LogisticRegression(max_iter=1000)

    def run(self, data):
        features = ['Salary', 'PerformanceRating', 'OverallSatisfaction', 
                    'WorkLifeBalanceScore', 'TotalLeaveDays', 'TrainingsCompleted']
        X = data[features]
        y = data['Attrition']

        X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
        self.model.fit(X_train, y_train)

        acc = accuracy_score(y_test, self.model.predict(X_test))
        print(f"\nModel Accuracy: {acc * 100:.1f}%")

        active = data[data['Status'] == 'Active'].copy()
        active['Leave_Risk'] = self.model.predict_proba(active[features])[:, 1].round(2)
        return active[['EmployeeID', 'FullName', 'Department', 'Leave_Risk']].sort_values(by='Leave_Risk', ascending=False)

predictor = AttritionPredictor()
predictions_df = predictor.run(df)

print("\n--- Top 5 Employees at Risk ---")
print(predictions_df.head(5).to_string(index=False))

# حفظ جدول التوقعات الجديد في SQL Server بنفس الطريقة الآمنة
with engine.begin() as conn:
    conn.execute(text("DROP TABLE IF EXISTS [Attrition_Predictions]"))
    predictions_df.to_sql('Attrition_Predictions', conn, schema='dbo', if_exists='append', index=False)

final_tables = pd.read_sql(tables_query, engine)['TABLE_NAME'].tolist()
print("\nFinal Tables in SQL Server:", final_tables)

engine.dispose()