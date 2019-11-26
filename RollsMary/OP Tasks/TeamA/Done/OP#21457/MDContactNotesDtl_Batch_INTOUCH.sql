
BEGIN TRAN

DECLARE @pErrCode AS INT,
		@pErrMsg AS nvarchar(200),
		@curDT AS DATETIME2(7) = GETDATE(),
		@XML AS XML;


WITH cteTargetContactNotes AS (
	SELECT wMDContactNotesRid,COUNT(*) AS countrow FROM dbo.eMDContactNotesDtl 
	WHERE wCategory ='MD_TRANFOLLOW' 
	GROUP BY wMDContactNotesRid
	HAVING COUNT(*) <=4 
)
SELECT 0 AS RowID,t.wMDContactNotesRid,'MD_TRANFOLLOW' AS wCategory,'INTOUCH' AS wOption,'N' AS wValue , 'I' AS RecordState
INTO #DataSet_ContactNotesDetail
FROM cteTargetContactNotes t

SELECT * FROM #DataSet_ContactNotesDetail

SET @XML = (SELECT * FROM #DataSet_ContactNotesDetail FOR XML RAW('Record'), ROOT('DataSet'));

--EXEC [spa].[SetMDContactNotesDtl]
--	@XML, -- xml
--	99, -- int
--	0,'','N',
--	@pErrCode output, -- int
--	@pErrMsg output -- nvarchar(200)

--SELECT @pErrCode,@pErrMsg

--SELECT * FROM dbo.eMDContactNotesDtl where wCategory ='MD_TRANFOLLOW';

 IF OBJECT_ID('tempdb..#DataSet_ContactNotesDetail') IS NOT NULL
	   DROP TABLE #DataSet_ContactNotesDetail;

ROLLBACK TRAN
