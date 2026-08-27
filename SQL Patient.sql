 
 --  Readmission
 
 WITH Readmission AS (                          -- Creates a temporary table to make the query 
    SELECT
        Patient_ID,
		Admission_Date_New,
		Discharge_Date_New,
        LAG(Discharge_Date_New) OVER (                  -- Gets the previous discharge date of the same patient,  OVER clause is used to define a window of rows
 		PARTITION BY Patient_ID                         -- Separates records for each patient so different patients are not compared
		ORDER BY Admission_Date_New                     -- is used to arrange patient records from the earliest admission to the latest admission
		) AS Prev_Discharge                             -- to the previous discharge date returned by the LAG() function
        FROM EHR_Encounters
 )
 SELECT *,
        DATEDIFF(Admission_Date_New, Prev_Discharge) AS Gap_Days,          -- Calculates the number of days between the previous discharge and the next admission
       CASE                                                                -- Applies conditional logic
            WHEN DATEDIFF(Admission_Date_New, Prev_Discharge) < 30         -- Calculates the number of days     
            THEN 1                                                         -- Patient is a Readmission
            ELSE 0                                                         -- Patient is Not a Readmission
       END AS Is_Readmission                                               -- Creates the final readmission flag column
 FROM Readmission;
 
-- Medication Adherece

    WITH Medication_Refill AS (                                      -- Creates a temporary table to compare refills
    SELECT
        p1.Patient_ID,                                           -- Identifies the patient
        p1.Medication_Name,                                      -- Retrieves medication name
        p1.Fill_Date_New AS Current_Fill,                        -- Stores current refill date
        p2.Fill_Date_New AS Previous_Fill,                       -- Stores previous refill date
        p2.Days_Supply,                                          -- Gets previous supply duration

        DATEDIFF(p1.Fill_Date_New, p2.Fill_Date_New) AS Gap_Days, -- Calculates days between refills

        CASE                                                                            -- Applies adherence condition
            WHEN DATEDIFF(p1.Fill_Date_New, p2.Fill_Date_New) <= p2.Days_Supply         -- Calculates how many days passed between the previous refill date and the current refill date.
            THEN 'Adherent'                                                             -- Refilled before medicine ended
            ELSE 'Non-Adherent'                                                         -- Refilled after medicine ended
        END AS Medication_Adherence                               -- Creates adherence status column

    FROM pharmacy_claims p1                                      -- Uses pharmacy table for current refill

    JOIN pharmacy_claims p2                                      -- Self-joins pharmacy table for previous refill
        ON p1.Patient_ID = p2.Patient_ID                         -- Compares same patient records
       AND p1.Medication_Name = p2.Medication_Name               -- Compares same medication

       AND p2.Fill_Date_New = (                                  -- Finds previous refill date
            SELECT MAX(Fill_Date_New)                            -- Gets latest previous refill
            FROM pharmacy_claims
            WHERE Patient_ID = p1.Patient_ID                     -- Same patient filter
              AND Medication_Name = p1.Medication_Name           -- Same medication filter
              AND Fill_Date_New < p1.Fill_Date_New               -- Only earlier refill dates
       )
),

PDC_Calculation AS (                                              -- Creates CTE to calculate PDC
    SELECT
        Patient_ID,                                                  -- Patient identifier
        Medication_Name,                                             -- Medication name
        SUM(Days_Supply) AS Total_Covered_Days,                      -- Total days medicine was covered
        ROUND((SUM(Days_Supply) / 365) * 100, 2) AS PDC_Percentage   -- Calculates PDC percentage

    FROM pharmacy_claims                                             -- Uses pharmacy data

    GROUP BY
        Patient_ID,
        Medication_Name                                           -- Calculates PDC per patient and medication
)

SELECT
    m.Patient_ID,                                                 -- Patient ID
    m.Medication_Name,                                            -- Medication name
    m.Current_Fill,                                               -- Current refill date
    m.Previous_Fill,                                              -- Previous refill date
    m.Gap_Days,                                                   -- Gap between refills
    m.Days_Supply,                                                -- Supply days
    m.Medication_Adherence,                                       -- Adherence status
    p.Total_Covered_Days,                                         -- Total covered days
    p.PDC_Percentage                                              -- Final PDC value

FROM Medication_Refill m

JOIN PDC_Calculation p                                           -- Joins adherence and PDC results
    ON m.Patient_ID = p.Patient_ID                               -- Matches patient
   AND m.Medication_Name = p.Medication_Name;                    -- Matches medication
   
-- Range Join
   
 SELECT
    e.Patient_ID,                                      -- Identifies the patient
    e.Admission_Date_New,                              -- Retrieves admission date
    e.Discharge_Date_New,                              -- Retrieves discharge date
    l.Test_Name,                                       -- Retrieves lab test name
    l.Result_Value,                                    -- Retrieves lab result value
    l.Test_Date_New                                    -- Retrieves lab test date

FROM ehr_encounters e                                -- Uses encounter table with alias e

   INNER JOIN clean_lab_results l                        -- Joins lab results table with encounter table
   ON e.Patient_ID = l.Patient_ID                    -- Matches records of the same patient
   AND l.Test_Date_New BETWEEN 
   e.Admission_Date_New AND e.Discharge_Date_New;    -- Includes only labs performed during admission

SELECT
    Is_Readmission,                                   -- Shows readmission status (1 or 0)
    COUNT(*) AS Total                                 -- Counts total records for each status
    FROM ehr_encounters                                  -- Uses encounter table

GROUP BY Is_Readmission;                             -- Groups data by readmission status