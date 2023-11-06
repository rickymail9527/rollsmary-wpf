SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTripCentreLogList]
	/*
	
	Description:
	************


	Remarks: 
	********
	


	Example Execution:
	******************
	[spq].[GetTripCentreLogList] 1, 1, 10
	
	*/
	@pTripCentreRID	BIGINT,
	@pPageNum		INT,
	@pPageSize		INT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	

	DECLARE
	@sTripCentreRID BIGINT = @pTripCentreRID,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	


	/*
	DECLARE @sResult TABLE (
		RowID					BIGINT,
		TripCentreRID			BIGINT,
		RecTitle				NVARCHAR(50),  -- 項目
		OperationDisplay		NVARCHAR(10),
		OldContent				NVARCHAR(MAX),
		NewContent				NVARCHAR(MAX),
		UpdDT					DATETIME2(7),
		RecSource				VARCHAR(20),
		UpdByCName				NVARCHAR(30),
		RecordCount				INT

	)

	SELECT * from @sResult;
	RETURN;
	--*/
	
	CREATE TABLE #sResult (
		RowID					BIGINT,
		TripCentreRID			BIGINT,
		RecTitle				NVARCHAR(50),  -- 項目
		OperationDisplay		NVARCHAR(10),
		OldContent				NVARCHAR(MAX),
		NewContent				NVARCHAR(MAX),
		UpdDT					DATETIME2(7),
		RecSource				VARCHAR(20),
		UpdByCName				NVARCHAR(30)

	)

	INSERT INTO #sResult
	(
	    RowID,
	    TripCentreRID,
	    RecTitle,
	    OperationDisplay,
	    OldContent,
	    NewContent,
	    UpdDT,
	    RecSource,
	    UpdByCName
	)
	VALUES
	(   1,             -- RowID - bigint
	    1,             -- TripCentreRID - bigint
	    N'博彩記錄',           -- RecTitle - nvarchar(50)
	    N'增',           -- OperationDisplay - nvarchar(10)
	    N'-',           -- OldContent - nvarchar(max)
	    N'ATA234123435',           -- NewContent - nvarchar(max)
	    dbo.fnUTC8Now(), -- UpdDT - datetime2(7)
	    'ROLLSMARY',            -- RecSource - varchar(20)
	    N'系統'            -- UpdByCName - nvarchar(30)
	 ),
	 (   2,             -- RowID - bigint
	    1,             -- TripCentreRID - bigint
	    N'博彩記錄',           -- RecTitle - nvarchar(50)
	    N'增',           -- OperationDisplay - nvarchar(10)
	    N'-',           -- OldContent - nvarchar(max)
	    N'ATA234123436',           -- NewContent - nvarchar(max)
	    dbo.fnUTC8Now(), -- UpdDT - datetime2(7)
	    'ROLLSMARY',            -- RecSource - varchar(20)
	    N'系統'            -- UpdByCName - nvarchar(30)
	 )
	
	
	SELECT 
	sr.RowID,
    sr.TripCentreRID,
    sr.RecTitle,
    sr.OperationDisplay,
    sr.OldContent,
    sr.NewContent,
    sr.UpdDT,
    sr.RecSource,
    sr.UpdByCName,
	2 AS RecordCount
	FROM #sResult AS sr
	
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult

END
GO
