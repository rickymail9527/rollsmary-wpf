SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitInfoManagementByRowID]
/*
	Description:
	************
	資訊管理 - POPUP (MARY) 

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetPitInfoManagementByRowID] 100000000001
	*/
    @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		PitInfoManagementRID	BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		DocName					nvarchar(100), 
		DocDesc					NVARCHAR(100),	
		CrtTimestamp			DATETIME2(7),
		RecStatus				char(1),
		DocumentRID				NVARCHAR(MAX)
	)

	select * from @sResult
	RETURN;
	*/
	
	--DECLARE
	--@pRowID BIGINT = 100000000001

	DECLARE 
	@sRowID BIGINT = @pRowID,
	@sDocumentRIDJson NVARCHAR(MAX) = ''

	CREATE TABLE #sTmpResult (
		PitInfoManagementRID	BIGINT,
		CompNo					INT,
		CageCodeIn				VARCHAR(14),
		DocName					nvarchar(100), 
		DocDesc					NVARCHAR(100),	
		CrtTimestamp			DATETIME2(7),
		RecStatus				char(1),
		UpdDT					DATETIME2(7),
		DocumentRID				NVARCHAR(MAX)
		)
	
	
	CREATE TABLE #sDocument  (
	RecGuid		varchar(30),
	SSizeRID	BIGINT,
	OSizeRID	BIGINT
	)

	INSERT INTO #sTmpResult
	(
	    PitInfoManagementRID,
	    CompNo,
	    CageCodeIn,
	    DocName,
	    DocDesc,
	    CrtTimestamp,
	    RecStatus,
	    UpdDT,
	    DocumentRID
	)
	SELECT pim.RowID AS PitInfoManagementRID,    
		   pim.CompNo,
		   pim.CageCodeIn,
           pim.DocName,
           pim.DocDesc,
		   pim.CrtTimestamp, 
		   pim.RecStatus,
		   pim.UpdDT,
           null
		   FROM dbo.PitInfoManagement AS pim
	WHERE
	pim.RowID = @sRowID
	
	;WITH cteDocument AS (
	SELECT ed.RowID,ed.wGuid, ed.wSizeType 
	FROM RollsMary_Doc.dbo.eDocument AS ed 
	INNER JOIN #sTmpResult st
	ON ed.wRefTable = 'PitInfoManagement' AND st.PitInfoManagementRID = ed.wRefRID
	where ed.wStatus = 'A'
	AND ed.wSizeType IN ('O', 'S')
	)

	INSERT INTO #sDocument
	(
	    RecGuid,
		SSizeRID,
	    OSizeRID
	)
	SELECT  
	PivotTable.wGuid ,
	ISNULL(PivotTable.S, 0) AS SSizeRID,
	ISNULL(PivotTable.O, 0) AS OSizeRID FROM (
	SELECT cd.RowID,cd.wGuid, cd.wSizeType FROM cteDocument AS cd 
	) AS SourceTable PIVOT(MAX(RowID) FOR wSizeType IN(O,S)) AS PivotTable
	

	SET @sDocumentRIDJson = (
	SELECT  
	RecGuid,
	SSizeRID,
    OSizeRID  
	FROM #sDocument	
	FOR JSON AUTO, INCLUDE_NULL_VALUES
	);
	
	SELECT st.PitInfoManagementRID,
           st.CompNo,
           st.CageCodeIn,
           st.DocName,
           st.DocDesc,
           st.CrtTimestamp,
           st.RecStatus,
		   st.UpdDT,
		   ISNULL(@sDocumentRIDJson, '') AS DocumentRID 	     
		   FROM #sTmpResult AS st
	
	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
        DROP TABLE #sTmpResult;	

	IF OBJECT_ID('tempdb..#sDocument') IS NOT NULL
        DROP TABLE #sDocument;	

END
GO
