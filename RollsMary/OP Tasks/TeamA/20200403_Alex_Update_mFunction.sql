
UPDATE mf SET mf.wChkStaffCard='Y'  
--SELECT mf.wChkStaffCard 
FROM dbo.mFunction AS mf 
WHERE mf.wFunctionCd= 'AGENTLOGCHANGEDTL' AND mf.wActionType = 'LOGCHANGE'

UPDATE mf SET mf.wStatus='T'  
--SELECT mf.wStatus
FROM dbo.mFunction AS mf 
WHERE mf.wFunctionCd= 'AGENTDTL' AND mf.wActionType = 'LOGCHANGE'