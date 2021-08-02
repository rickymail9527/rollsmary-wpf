-- insertmLookup.sql

USE [RollsMary]
IF (SELECT COUNT(1) FROM dbo.mLookUp WHERE wCode IN ('FIELD_SERVICE' , 'LANGUAGE_SERVICE'))=0 BEGIN

INSERT INTO dbo.mLookUp
(
    wType,
    wCode,
    wSeqNo,
	wTitle,
	wDescr,
	wActive,
	wUpdBy,
	wUpdDt,
	wUserLineGrp,
	wParentCode,
	wCanEdit,
	wCanSelect
)
VALUES 
( 'AG_ID_HOUSEKEEP', 'FIELD_SERVICE', 2, N'只提供現場服務', '', 'Y', 0, dbo.fnUTC8Now(), '', '', 'Y','Y'),
( 'AG_ID_HOUSEKEEP', 'LANGUAGE_SERVICE', 3, N'語言不通可接觸', '', 'Y', 0, dbo.fnUTC8Now(), '', '', 'Y','Y')

END

SELECT * 
FROM dbo.mLookUp AS lu
WHERE lu.wType = 'AG_ID_HOUSEKEEP'
ORDER BY  lu.wUpdDt


