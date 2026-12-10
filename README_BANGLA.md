# Power Plant DBMS Web Dashboard (Starter)

এই starter project Python + Flask + MySQL দিয়ে তৈরি। Dashboard-এর generation record-গুলোকে history হিসেবে দেখানো হয়েছে; এগুলোকে সরাসরি current live generation বলা হয়নি।

## 1) Folder setup
এই ZIP extract করে project folder-টি কপি করো:
`E:\PowerPlant_DBMS_Project\Part_3_Web_Dashboard`

যদি তোমার কাছে আগে থেকেই `Part_3_Dashboard` বা অন্য নামে folder থাকে, সেটি delete/rename না করে আগে তার ভেতরের file দেখে নেবে।

## 2) Python environment
VS Code-এ এই project folder open করে Terminal > New Terminal চালু করো।

```powershell
python --version
py --version
```

এরপর (যে command কাজ করে সেটি ব্যবহার করবে):

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

PowerShell activation blocked হলে Command Prompt terminal খুলে চালাও:
```cmd
.venv\Scripts\activate.bat
```

## 3) Database settings
`.env.example`-এর copy তৈরি করে নাম দাও `.env`। `.env` file-এ নিজের MySQL password বসাও। Password code-এ লিখবে না এবং GitHub-এ `.env` upload করবে না।

## 4) Run
```powershell
python app.py
```
Browser-এ খোলো: `http://127.0.0.1:5000`

MySQL Workbench-এ database `power_plant_db` এবং MySQL service running থাকতে হবে।

## Pages
- `/` Dashboard overview
- `/plants` Power plants
- `/generation` Generation history
- `/distribution` Distribution and demand
- `/maintenance` Maintenance and outage
- `/audit` Generation audit log
- `/export/generation.csv` CSV export

## Important
- Existing schema-তে table/column নাম আলাদা হলে query adjust করতে হবে।
- `generation_record`-এর একাধিক reading যোগ করে current MW দেখানো হয়নি; reading-এর অর্থ নিশ্চিত না হওয়া পর্যন্ত history হিসেবেই দেখানো হচ্ছে।
- এই starter এখন read-only pages দেয়; Add/Edit/Delete forms পরের ধাপে foreign keys এবং validation মেনে যোগ করতে হবে।
- এটি local demo app, real SCADA/live power grid monitoring নয়.
