UPDATE mf SET mf.wChkStaffCard='Y'  
--SELECT mf.wChkStaffCard 
FROM dbo.mFunction AS mf 
WHERE mf.wFunctionCd= 'POPUPPITREQUESTREMARK' AND mf.wActionType = 'REJECTREQUEST'