CREATE TABLE #sLineGrpList (
	wLineGrp				NVARCHAR(10),
	wGroupID				NVARCHAR(20)
)

INSERT INTO #sLineGrpList
        ( wLineGrp, wGroupID )
SELECT DISTINCT 
	LEFT(mclgs.wGroupID,CHARINDEX('-',mclgs.wGroupID)-1) AS wLineGrp, 
	mclgs.wGroupID
FROM dbo.mCompanyLineGrpSet mclgs
WHERE mclgs.wExpireYearMth = '' AND mclgs.wLineGrp != ''
ORDER BY wLineGrp

BEGIN TRAN

SELECT	
--UPDATE ma  
--SET ma.wGroupID = ISNULL(ISNULL(slgl.wGroupID,slgl2.wGroupID),'')
	ISNULL(ISNULL(slgl.wGroupID,slgl2.wGroupID),'') AS nwGroupID, ma.wGroupID, *
FROM mAgent ma
LEFT JOIN #sLineGrpList slgl ON ma.wShareGrp = slgl.wLineGrp
LEFT JOIN #sLineGrpList slgl2 ON ma.wLineGrp = slgl2.wLineGrp

ROLLBACK

IF OBJECT_ID('tempdb..#sLineGrpList') IS NOT NULL
		DROP TABLE #sLineGrpList