USE ROLLSMARY;

--Rename mRoleFunction (AUTHORCUST -> AUTHCUST)
SELECT *
--UPDATE mrf SET wFunctionCd = REPLACE(wFunctionCd,'AUTHORCUST','AUTHCUST') 
FROM dbo.mRoleFunction mrf WHERE wFunctionCd LIKE '%AUTHORCUST%'


--Rename mRoleFunction (Habit -> AuthCustHabit)
SELECT * 
--UPDATE mrf SET wFunctionCd = REPLACE(REPLACE(wFunctionCd,'HABITDTL','AUTHCUSTHABITDTL'),'HABITLST','AUTHCUSTHABITLST')
FROM dbo.mRoleFunction AS mrf  WHERE mrf.wFunctionCd = 'HABITDTL' OR  mrf.wFunctionCd = 'HABITLST'
