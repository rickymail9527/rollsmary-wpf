SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranRequestList]
	/*
	帳房Request List 
	exec [spq].[GetPitTranRequestList] 80, '8000000001', 36000000010000
	*/
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pFollowBy			BIGINT 
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE @sCompNo INT = @pCompNo,
    @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
    @sFollowBy BIGINT = @pFollowBy

	/*
	DECLARE @sResult TABLE (
		RowID				BIGINT,	
		ReferTable			VARCHAR(30),
		ReferRID			BIGINT,	
		AgentDisplay		NVARCHAR(200),
		TranTypeDisplay		NVARCHAR(200),
		CreateTime			DATETIME2(7),
		TicketNumber		VARCHAR(10),
		TickType            VARCHAR(5), -- added on 14/11/2019
		UUID				VARCHAR(30),
		CustTel				VARCHAR(20), -- added on 10/12/2019
		AccountType			VARCHAR(10),
		TicketRecStatus		CHAR(1)
	)
	--*/

	CREATE TABLE #sTmpRtnList 
	(
		RowID				BIGINT,	
		ReferTable			VARCHAR(30),
		ReferRID			BIGINT,	
		AgentDisplay		NVARCHAR(200),
		TranTypeDisplay		NVARCHAR(200),
		CreateTime			DATETIME2(7),
		TicketNumber		VARCHAR(10),
		TickType            VARCHAR(5), -- added on 14/11/2019
		UUID				VARCHAR(30),
		CustTel				VARCHAR(20), -- added on 10/12/2019
		AccountType			VARCHAR(10),
		TicketRecStatus		CHAR(1),
		SeqNo				INT
	)
	CREATE TABLE #sTranTypeList
	(
		TranType		VARCHAR(20),
		TranTypeDesc	NVARCHAR(20),
		Sort			INT
	)

	CREATE TABLE #sStatusSort
	(
		RecStatus		CHAR(1),		
		StatusSort		INT
	)

	CREATE TABLE #sShowDataList 
	(
		UUID			VARCHAR(30),
		StatusSort		INT,
		LastUpdDT		DATETIME2(7),
		MinRowID		BIGINT
	)

	CREATE TABLE #sRequestTranDisplayList
	(
		UUID				VARCHAR(30),		
		TranTypeDisplay		NVARCHAR(200)
	)

	DECLARE
		@sNow		DATETIME2(7) = dbo.fnUTC8Now();

	

	INSERT INTO #sTranTypeList (TranType, TranTypeDesc, Sort)	
	SELECT 
		lui.RecCode, lui.Title, lui.SeqNo	 
	FROM dbo.LookUpItem lui
	WHERE 
		lui.RecType = 'CAGE_REQ'
		AND lui.RecStatus = 'A'

	INSERT INTO #sStatusSort (RecStatus, StatusSort)	
	SELECT 
		lui.RecCode, lui.SeqNo	 
	FROM dbo.LookUpItem lui
	WHERE 
		lui.RecType = 'CAGE_REQ_STATUS'
		AND lui.RecStatus = 'A' 

	INSERT INTO #sShowDataList ( UUID, StatusSort, LastUpdDT, MinRowID )
	SELECT ptr.UUID, MAX(sss.StatusSort), MAX(ptr.UpdDT), MIN(ptr.RowID)
	FROM dbo.PitTranRequest ptr
	INNER JOIN #sStatusSort sss
		ON sss.RecStatus = ptr.RecStatus
	INNER JOIN #sTranTypeList sttl
		ON sttl.TranType = ptr.TranType
	WHERE 
		(ptr.FollowBy = @sFollowBy OR @sFollowBy = 0)
		AND ptr.CompNo = @sCompNo
		AND ptr.CageCodeIn = @sCageCodeIn
	GROUP BY 
		ptr.UUID


	;WITH cteExpiredRequest AS (
		SELECT ssdl.UUID FROM #sShowDataList ssdl
		WHERE ssdl.LastUpdDT < DATEADD(DAY, -1, @sNow)
	)	
	DELETE ssdl
	FROM #sShowDataList ssdl
	INNER JOIN cteExpiredRequest cer
		ON cer.UUID = ssdl.UUID


	INSERT INTO #sRequestTranDisplayList ( UUID ,
	                                       TranTypeDisplay )
	SELECT ssdl.UUID, STRING_AGG(sttl.TranTypeDesc, N'、') FROM dbo.PitTranRequest ptr 
	INNER JOIN #sTranTypeList sttl
	ON sttl.TranType = ptr.TranType
	INNER JOIN #sShowDataList ssdl
	ON ssdl.UUID = ptr.UUID
	GROUP BY  ssdl.UUID

	
	INSERT INTO #sTmpRtnList ( RowID ,
	                           ReferTable ,
	                           ReferRID ,
	                           AgentDisplay ,
	                           TranTypeDisplay ,
	                           CreateTime ,
	                           TicketNumber ,
	                           TickType ,
	                           UUID ,
							   CustTel , -- added on 10/12/2019
	                           AccountType ,
	                           TicketRecStatus ,
	                           SeqNo )
	SELECT 
		ptr.RowID,
		ptr.ReferTable,
		ptr.ReferRID,
		ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE '(' + ma.wNickName + ')' END AS AgentDisplay,        
		srtdl.TranTypeDisplay,
        ptr.CrtTimestamp AS CreateTime,
		ptr.TicketNumber,
		ptr.TickType,
        ptr.UUID,
		ptr.CustTel, -- added on 10/12/2019
		ma.wAccountType AS AccountType,
		sss.RecStatus AS TicketRecStatus,
		CASE WHEN ptr.TickType = 'A' THEN 1 WHEN ptr.TickType = 'B' THEN 2 ELSE 0 END
	FROM dbo.PitTranRequest ptr
	INNER JOIN #sShowDataList ssdl
		ON ssdl.UUID = ptr.UUID
		AND ssdl.MinRowID = ptr.RowID
	INNER JOIN #sStatusSort sss
		ON sss.StatusSort = ssdl.StatusSort
	INNER JOIN #sRequestTranDisplayList srtdl
		ON srtdl.UUID = ptr.UUID
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ptr.AgentCodeIn

	SELECT	
		RowID,
        ReferTable,
        ReferRID,
        AgentDisplay,
        TranTypeDisplay,
        CreateTime,
        TicketNumber,
        TickType,
        UUID,
		CustTel, -- added on 10/12/2019
        AccountType,
        TicketRecStatus 
	FROM #sTmpRtnList
	ORDER BY SeqNo DESC, CreateTime DESC

	IF OBJECT_ID('tempdb..#sShowDataList') IS NOT NULL
		DROP TABLE #sShowDataList
	IF OBJECT_ID('tempdb..#sStatusSort') IS NOT NULL
		DROP TABLE #sStatusSort
	IF OBJECT_ID('tempdb..#sTranTypeList') IS NOT NULL
		DROP TABLE #sTranTypeList
	IF OBJECT_ID('tempdb..#sRequestTranDisplayList') IS NOT NULL
		DROP TABLE #sRequestTranDisplayList
	IF OBJECT_ID('tempdb..#sTmpRtnList') IS NOT NULL
		DROP TABLE #sTmpRtnList
END





GO
