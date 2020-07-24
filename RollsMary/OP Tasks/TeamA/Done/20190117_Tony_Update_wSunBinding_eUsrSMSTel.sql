WITH cteAgenTel AS (
	SELECT	 ust.RowID,
			 ust.wAgentCodeIn,
			 ust.wDialCode,
			 ust.wTel,'+'+ ust.wDialCode + ust.wTel AS wDialCodeAndTel 
	 FROM RollsMary.dbo.eUsrSMSTel ust  WHERE ust.wSMSGrp='TEL_GRP_TEL'
),
cteAgentExt AS (
		SELECT wAgentCodeIn, value  AS wBindingSunAppTel
		FROM RollsMary.dbo.mAgentExt  
		CROSS APPLY STRING_SPLIT(wBindingSunAppTel, ',') WHERE wBindingSunAppTel!=''
), 
cteEqualTel AS (
		SELECT ctat.RowID,ctat.wAgentCodeIn,ctat.wDialCodeAndTel,ctae.wBindingSunAppTel
		FROM cteAgentExt ctae 
		INNER JOIN cteAgenTel ctat ON ctat.wAgentCodeIn = ctae.wAgentCodeIn AND ctat.wDialCodeAndTel=ctae.wBindingSunAppTel
)
UPDATE  UST SET wSunBinding='Y' 
--SELECT cteEqualTel.RowID,cteEqualTel.wDialCodeAndTel,UST.wDialCode,UST.wTel
FROM RollsMary.dbo.eUsrSMSTel UST  INNER JOIN cteEqualTel ON cteEqualTel.RowID = UST.RowID

