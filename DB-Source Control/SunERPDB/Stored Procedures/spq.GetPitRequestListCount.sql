SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitRequestListCount]
/*
	Description:
	************
	This SP gets the count of 普通帳房請求 and 開工帳房請求 in MARY帳房票單管理

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetPitRequestListCount] 0, '', '', '' , NULL, NULL, '', ''
	exec [spq].[GetPitRequestListCount] 80, '8000000001', '', '' , NULL, NULL, '', ''
	exec [spq].[GetPitRequestListCount] 0, '', '', '' , NULL, '2019-01-01 00:00:00.0000000', '', ''
	exec [spq].[GetPitRequestListCount] 0, '', '', '' , '2019-10-01', NULL, '', ''
	exec [spq].[GetPitRequestListCount] 0, '', '3500030004', '' , NULL, NULL, '', ''
	exec [spq].[GetPitRequestListCount] 10, '1000000001', '', '' , NULL, NULL, '', ''
	
	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = '',
    @pAgentCodeIn		VARCHAR(14) = '',
	@pTicketNumber      VARCHAR(14) = '',
	@pFmDate			DATETIME2(7) = NULL,
	@pToDate            DATETIME2(7) = NULL,
	@pRecStatus			VARCHAR(20) = '',
	@pReferNo           VARCHAR(15) = ''


AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		NormalPitRequestCount INT, 普通帳房請求 (數量)
		WorkStartPitRequestCount INT  開工帳房請求 (數量)
	)
	--SELECT * FROM @sResult RETURN;
	*/

	-- Declare variables
	DECLARE 
		@sCompNo						INT = @pCompNo,
		@sCageCodeIn					VARCHAR(14) = @pCageCodeIn,
		@sAgentCodeIn					VARCHAR(14) = @pAgentCodeIn,
		@sTicketNumber					VARCHAR(14) = @pTicketNumber,
		@sFmDate						DATETIME2(7) = @pFmDate,
		@sToDate						DATETIME2(7) = @pToDate,
		@sRecStatus						VARCHAR(20) = @pRecStatus,
		@sReferNo						VARCHAR(15) = @pReferNo
	
	CREATE TABLE #sPitTranRequestList (
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		TicketNumber	VARCHAR(10),
		NormalCount		INT,
		CheckInCount	INT
	)

	INSERT INTO #sPitTranRequestList
	(
	    CompNo,
	    CageCodeIn,
	    TicketNumber,
	    NormalCount,
	    CheckInCount
	)
	SELECT
		ptr.CompNo,
	    ptr.CageCodeIn,
		ptr.TicketNumber,
	    MAX(CASE WHEN ptr.TranType IN ('PAYCOMM','DEPOSIT','WITHDRAWAL','TRANSFER') THEN 1 ELSE 0 END),
	    MAX(CASE WHEN ptr.TranType IN ('CHECKIN','ADDCAPITAL') THEN 1 ELSE 0 END)
	FROM dbo.PitTranRequest ptr
	INNER JOIN dbo.PitTranRequestDtl ptrd
		ON ptrd.PitTranRequestRID = ptr.RowID
	WHERE
		(ptr.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '') 
		AND (ptr.CompNo = @sCompNo OR @sCompNo = 0) 
		AND (ptr.CageCodeIn = @sCageCodeIn OR @sCageCodeIn = '') 
		AND (ptr.TicketNumber = @sTicketNumber OR @sTicketNumber = '') 
		AND (ptr.RecStatus IN (SELECT item FROM dbo.fnSplit(@sRecStatus, ',')) OR @sRecStatus = '')
		AND ((@sFmDate IS NULL AND @sToDate IS NULL) 
			OR (ptr.UpdDT BETWEEN @sFmDate AND @sToDate ))
		AND (@sReferNo = '' OR ptrd.ReferNo = @sReferNo)
	GROUP BY 
		ptr.CompNo,
		ptr.CageCodeIn,
		ptr.TicketNumber
		
	
	SELECT 		
        ISNULL(SUM(NormalCount), 0) AS NormalPitRequestCount,
        ISNULL(SUM(CheckInCount), 0) AS WorkStartPitRequestCount
	FROM #sPitTranRequestList


	IF OBJECT_ID('tempdb..#sPitTranRequestList') IS NOT NULL
        DROP TABLE #sPitTranRequestList;

END
GO
