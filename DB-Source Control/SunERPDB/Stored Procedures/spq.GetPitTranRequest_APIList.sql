SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitTranRequest_APIList] (
	/*
	版面：iPad查數易APPS預約LIST

	EXEC [spq].[GetPitTranRequest_APIList] 10, '1000000001'
	已過期 : 超過一個鐘的預約 -->已過期
	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		VARCHAR(14) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@sCompNo				INT				= @pCompNo,
		@sCageCodeIn			VARCHAR(14)		= @pCageCodeIn,
		@sNow					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sQueueCount			INT				= 0
	/*
		DECLARE @sResult TABLE (
		ImportRID			BIGINT,
		AgentDisplay		NVARCHAR(200),
		Title				NVARCHAR(500),
		HasTableBooking		CHAR(1),
		AppointmentDT		DATETIME2(7),
		RecStatusTitle		nvarchar(50),
		QueueCount			INT
	)
	--*/
	
	CREATE TABLE #sPitTranRequest_Api (
		ImportRID			BIGINT,
		AgentDisplay		NVARCHAR(200),
		Title				NVARCHAR(500),
		HasTableBooking		CHAR(1),
		AppointmentDT		DATETIME2(7),
		TicketNumber		varchar(10),
		RecStatusTitle		NVARCHAR(50)
	)

	CREATE TABLE #sStatusSort
	(
		RecStatus		CHAR(1),		
		StatusSort		INT,
		Title			NVARCHAR(50)
	)

	CREATE TABLE #sShowDataList 
	(
		UUID				VARCHAR(30),
		AppointmentDT		DATETIME2(7),
		MaxImportRID		BIGINT,
		LastUpdDT			DATETIME2(7),
		StatusSort			INT
	)

	CREATE TABLE #sRequestTranDisplayList
	(
		UUID				VARCHAR(30),		
		TranTypeDisplay		NVARCHAR(200)
	)

	INSERT INTO #sStatusSort (RecStatus, StatusSort, Title)	
	SELECT 
		lui.RecCode, lui.SeqNo, lui.Title
	FROM dbo.LookUpItem lui
	WHERE 
		lui.RecType = 'CAGE_QUEUE_STATUS'
		AND lui.RecStatus = 'A' 

	INSERT INTO #sShowDataList
	(
	    UUID,
	    AppointmentDT,
	    MaxImportRID,
		LastUpdDT,
		StatusSort
	)
	SELECT 
		ptra.UUID, 
		MAX(ptra.AppointmentDT),
		MAX(ptra.ImportRID),
		MAX(ptra.UpdDT),
		MAX(sss.StatusSort)
	FROM dbo.PitTranRequest_Api ptra
	INNER JOIN #sStatusSort sss
		ON sss.RecStatus = ptra.RecStatus
	WHERE 
		ptra.CompNo = @sCompNo 
		AND ptra.CageCodeIn = @sCageCodeIn
	GROUP BY ptra.UUID

	;WITH cteExpiredRequest AS (
		SELECT ssdl.UUID FROM #sShowDataList ssdl
		WHERE ssdl.LastUpdDT < DATEADD(DAY, -2, @sNow)
	)	
	DELETE ssdl
	FROM #sShowDataList ssdl
	INNER JOIN cteExpiredRequest cer
		ON cer.UUID = ssdl.UUID

	;WITH cteCompletedList AS (
	SELECT ptrapi.UUID FROM dbo.PitTranRequest_Api ptrapi
	INNER JOIN #sShowDataList sdl
	ON sdl.UUID = ptrapi.UUID
	WHERE ptrapi.RecStatus = 'C'
	),
	cteQueueList AS (
	SELECT ptrapi.UUID FROM dbo.PitTranRequest_Api ptrapi
	INNER JOIN cteCompletedList ccl
	ON ccl.UUID = ptrapi.UUID
	WHERE ptrapi.RecStatus = 'A'
	)
	--進行中status
	UPDATE sdl
	SET sdl.StatusSort = sss.StatusSort
	FROM #sShowDataList sdl
	INNER JOIN cteQueueList cql
	ON cql.UUID = sdl.UUID
	INNER JOIN #sStatusSort sss
	ON sss.RecStatus = 'P'

	--已過期status
	UPDATE sdl
	SET sdl.StatusSort = sss2.StatusSort
	FROM #sShowDataList sdl
	INNER JOIN #sStatusSort sss
	ON sss.StatusSort = sdl.StatusSort
	INNER JOIN #sStatusSort sss2
	ON sss2.RecStatus = 'O'
	WHERE 
	DATEADD(HOUR, 1,sdl.AppointmentDT ) < @sNow
	AND 
	sss.RecStatus IN ('P', 'A')

	INSERT INTO #sRequestTranDisplayList 
	( 
		UUID ,
	    TranTypeDisplay 
	)
	SELECT ssdl.UUID, STRING_AGG(lui.Title, N',') 
	FROM dbo.PitTranRequest_Api ptra
	INNER JOIN dbo.LookUpItem lui 
		ON lui.RecType = 'CAGE_QUEUE_REQ' 
		AND lui.RecCode = ptra.TranType 
		AND lui.RecStatus = 'A'
	INNER JOIN #sShowDataList ssdl
		ON ssdl.UUID = ptra.UUID
	GROUP BY ssdl.UUID

	
	INSERT INTO #sPitTranRequest_Api 
	( 
		ImportRID,								   
	    AgentDisplay ,
	    Title ,
	    HasTableBooking ,
	    AppointmentDT ,
		TicketNumber,
		RecStatusTitle
	)
	SELECT
		ptrapi.ImportRID,
		CASE WHEN ma.wAgentCodeIn IS NOT NULL 
			THEN ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE '(' + ma.wNickName + ')' END
			ELSE N'戶口/戶口名稱不符' 
		END AS AgentDisplay,    
		srtdl.TranTypeDisplay,
		CASE WHEN ptrapi.TableTranRID != 0 THEN 'Y' ELSE 'N' END,
		ptrapi.AppointmentDT ,
		ptrapi.TicketNumber,
		sss.Title
	FROM  dbo.PitTranRequest_Api ptrapi
	INNER JOIN #sShowDataList ptr
		ON ptr.UUID = ptrapi.UUID
		AND ptr.MaxImportRID = ptrapi.ImportRID
	INNER JOIN #sRequestTranDisplayList srtdl
		ON srtdl.UUID = ptr.UUID
	INNER JOIN #sStatusSort sss
		ON sss.StatusSort = ptr.StatusSort
	LEFT JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ptrapi.AgentCodeIn
	

	SELECT @sQueueCount = COUNT(api.ImportRID)
	FROM #sPitTranRequest_Api api

	SELECT
		ptrapi.ImportRID,
		ptrapi.AgentDisplay ,
		ptrapi.Title,
		ptrapi.HasTableBooking,
		ptrapi.AppointmentDT,
		ptrapi.RecStatusTitle , 
		@sQueueCount AS QueueCount 
	FROM #sPitTranRequest_Api ptrapi
	ORDER BY 
		ptrapi.AppointmentDT DESC

	IF OBJECT_ID('tempdb..#sShowDataList') IS NOT NULL
		DROP TABLE #sShowDataList

	IF OBJECT_ID('tempdb..#sRequestTranDisplayList') IS NOT NULL
		DROP TABLE #sRequestTranDisplayList

	IF OBJECT_ID('tempdb..#sStatusSort') IS NOT NULL
		DROP TABLE #sStatusSort

	IF OBJECT_ID('tempdb..#sPitTranRequest_Api') IS NOT NULL 
		DROP TABLE #sPitTranRequest_Api

END

GO
