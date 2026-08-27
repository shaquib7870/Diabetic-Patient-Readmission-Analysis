🏥 Diabetic Patient Readmission & Treatment Adherence

📋 Project Overview
A hospital chain is seeing a high 30-day readmission rate for diabetic patients, which results in heavy financial penalties[cite: 1]. The objective of this project is to build an automated system for the Chief Medical Officer (CMO) to identify patients who are deviating from their "Clinical Pathway" (e.g., missing follow-up exams) and to create a dashboard to monitor hospital performance[cite: 1].

🛠️ Tech Stack 
* **Python:** Data Cleaning, Quality Validation, and Outlier Detection.
* **SQL:** Advanced Patient Logic, Window Functions, Range Joins, and CTEs.
* **Power BI:** Clinical Outcomes Dashboard, DAX modeling, and Data Visualization.

📂 Repository Structure
* `Diabtic_project.ipynb`: Python notebook handling data normalization and validation.
* `SQL Patient.sql`: SQL scripts for readmission logic and adherence tracking.
* `Clinical Outcomes Command Center.pbix`: Power BI interactive dashboard file.
* `Diabetic Patient project.pptx`: Presentation slides detailing the business use case and final findings.

⚙️ Technical Implementation

1. Python: Clinical Data Quality & Normalization
Python acts as the Clinical Data Validator for messy EHR and Lab Results data[cite: 1]:
* **Outlier Detection:** Utilized `scipy.stats` to flag "Clinical Outliers" (physically impossible values) and isolate them[cite: 1].
* **Data Standardizing:** Normalized varying medical units (e.g., converting Glucose levels to mg/dL)[cite: 1].
* **Audit Logging:** Generated an automated Data Quality Scorecard to handle missing discharge dates and ensure valid patient records[cite: 1].

2. SQL: Advanced Patient Logic
Cleaned data was analyzed using advanced SQL queries[cite: 1]:
* **Window Functions:** Calculated the number of days between a patient's last discharge and their next admission. Flagged cases where the gap is < 30 days as `Is_Readmission = 1`[cite: 1].
* **Advanced CTEs & Range Joins:** Calculated the Proportion of Days Covered (PDC) by self-joining Pharmacy records to check if patients refilled their insulin before the previous supply ran out[cite: 1].

3. Power BI: Clinical Outcomes Command Center
A high-level dashboard designed for Hospital Administrators[cite: 1]:
* **Risk Score Calculation:** Built a weighted DAX measure `(HbA1c > 9.0) * 0.5 + (Readmission_Count) * 0.5` to rank high-risk patients[cite: 1].
* **Dynamic Cohorts:** Implemented toggles to view "Compliant" vs. "Non-Compliant" patient populations[cite: 1].
* **Visualizations:** 
  * **Funnel Chart:** Tracks the drop-off from Total Diabetic Patients -> Had Lab Test -> Controlled HbA1c -> No Readmission[cite: 1].
  * **Scatter Plot:** A Physician Leaderboard comparing Patient Volume vs. Average Readmission Rate[cite: 1].
