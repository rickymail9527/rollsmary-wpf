SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitInfoManagementList]
/*
	Description:
	************
	資訊管理 - List (PITPAD/MARY)


	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetPitInfoManagementList] 0, ''
	*/
    @pCompNo INT,
	@pCageCodeIn VARCHAR(14)
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		DocName				nvarchar(100), 
		DocDesc				NVARCHAR(100),	
		RecStatus			CHAR(1),
		UpdBy				bigint,	
		UpdCName			NVARCHAR(30),			 
		UpdDT				BIGINT,  
		DocumentRID			DATETIME2(7)
	)

	select * from @sResult
	RETURN;
	*/
	
	--DECLARE
	--@pCompNo INT = 10,
	--@pCageCodeIn VARCHAR(14) = '1000000001'


	CREATE TABLE #sTmpResult (
	RowID				BIGINT,
	DocName				nvarchar(100), 
	DocDesc				NVARCHAR(100),	
	RecStatus			CHAR(1),
	UpdBy				bigint,	
	UpdCName			NVARCHAR(30),			 
	UpdDT				DATETIME2(7)
	)

		
	CREATE TABLE #sDocument  (
	PitInfoRID	BIGINT,
	RecGuid		varchar(30),
	SSizeRID	BIGINT,
	OSizeRID	BIGINT

	)

		--SELECT * FROM #sDocument
	CREATE TABLE #sJsonList (
	PitInfoRID		BIGINT,
	DocumentRIDJson NVARCHAR(MAX)
	)

	DECLARE 
	@sCompNo INT = ISNULL(@pCompNo, 0),
	@sCageCodeIn VARCHAR(14) = ISNULL(@pCageCodeIn, ''),
	@sDocumentRIDJson NVARCHAR(MAX) = ''

	INSERT INTO #sTmpResult
	(
	    RowID,
	    DocName,
	    DocDesc,
	    RecStatus,
	    UpdBy,
	    UpdCName,
	    UpdDT
	)
	SELECT pim.RowID,          
           pim.DocName,
           pim.DocDesc,
           pim.RecStatus,
           pim.UpdBy,
		   ISNULL(mu.wCName, '') AS UpdCName,
           pim.UpdDT
		   FROM dbo.PitInfoManagement AS pim
	LEFT JOIN RollsMary.dbo.mUsr AS mu
	ON pim.UpdBy = mu.RowID
	WHERE
	--(pim.CompNo = @sCompNo OR @sCompNo = 0) 
	--AND (pim.CageCodeIn = @sCageCodeIn OR @sCageCodeIn = '') --轉做全埸館
	 pim.RecStatus = 'A'

	;WITH cteDocument AS (
	SELECT st.RowID AS PitInfoRID ,ed.RowID,ed.wGuid, ed.wSizeType 
	FROM RollsMary_Doc.dbo.eDocument AS ed 
	INNER JOIN #sTmpResult st
	ON ed.wRefTable = 'PitInfoManagement' AND st.RowID = ed.wRefRID
	where ed.wStatus = 'A'
	AND ed.wSizeType IN ('O', 'S')
	)
	--SELECT * FROM cteDocument
	INSERT INTO #sDocument
	(	PitInfoRID,
	    RecGuid,
		SSizeRID,
	    OSizeRID
	)
	SELECT  
	PivotTable.PitInfoRID,
	PivotTable.wGuid,
	ISNULL(PivotTable.S, 0) AS SSizeRID,
	ISNULL(PivotTable.O, 0) AS OSizeRID FROM (
	SELECT cd.RowID,cd.wGuid, cd.wSizeType, cd.PitInfoRID FROM cteDocument AS cd 
	) AS SourceTable PIVOT(MAX(RowID) FOR wSizeType IN(O,S)) AS PivotTable
	


	INSERT INTO #sJsonList
	(
	    PitInfoRID,
	    DocumentRIDJson
	)
	SELECT DISTINCT
	sd2.PitInfoRID,
	(SELECT  
	sd.RecGuid,
    sd.SSizeRID,
    sd.OSizeRID FROM #sDocument AS sd
	WHERE sd.PitInfoRID = sd2.PitInfoRID
	FOR JSON AUTO, INCLUDE_NULL_VALUES)
	FROM #sDocument AS sd2



	SELECT st.RowID,
           st.DocName,
           st.DocDesc,
           st.RecStatus,
           st.UpdBy,
           st.UpdCName,
           st.UpdDT,
		   ISNULL(sjl.DocumentRIDJson, '') AS DocumentRID 
	FROM #sTmpResult st
	LEFT JOIN #sJsonList sjl
	ON st.RowID = sjl.PitInfoRID
	ORDER BY st.UpdDT DESC
    
	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
        DROP TABLE #sTmpResult;	

	IF OBJECT_ID('tempdb..#sDocument') IS NOT NULL
        DROP TABLE #sDocument;	

	IF OBJECT_ID('tempdb..#sJsonList') IS NOT NULL
        DROP TABLE #sJsonList;	

END
GO
