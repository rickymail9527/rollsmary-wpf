SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsWynnPointExchange]
(
/*

	OP#32175, OP#34846 Call 積分轉換(非玩家-->玩家時, 才需要積分轉換 )
	2019-12-06_11:49:30 新增

	DECLARE  @sNow   DATETIME2(7) = dbo.fnUTC8Now(), @pErrCode INT , @pErrMsg NVARCHAR(200);
	exec  [spa].[SetQueProcsWynnPointExchange] N'[{"wAgentCodeIn":"1000049328","wAccountTypeFm":"A01", "wAccountTypeTo":"G01"},{"wAgentCodeIn":"1000010253","wAccountTypeFm":"G01", "wAccountTypeTo":"G01"}]',
	'',0,
	@pErrCode = @pErrCode OUTPUT,
	@pErrMsg = @pErrMsg OUTPUT
	select @pErrCode AS ErrorCode, @pErrMsg AS ErrMsg
	SELECT 'eQueProcs',* from RollsMary.dbo.eQueProcs where wSpName = 'spa.SetWynnPointExchange' and wCrtDt >= @sNow

*/
	@pJson NVARCHAR(max),
	@pCurSnapshotYearMth VARCHAR(6),
	@pUpdBy BIGINT  = 0,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE  @sNow            DATETIME2(7) = dbo.fnUTC8Now(),
			@sActionType		VARCHAR(30) = 'NONSHARE_TO_SHARE',
			@sSpParam			VARCHAR(2000),
			@sRowID				BIGINT,
			@sAgentCodeIn		VARCHAR(14) = '',
			@sLoopAgentCount	INT = 1,
			@sLoopTotalCount	INT = 0

    IF ISNULL(@pCurSnapshotYearMth,'') = ''
	BEGIN
		SET @pCurSnapshotYearMth = FORMAT(DATEADD(DAY, 1, @sNow), 'yyyyMM');
	END

	SET @pErrCode = ISNULL(@pErrCode, 0);
	SET @pErrMsg = ISNULL(@pErrMsg,'');
	
	CREATE TABLE  #sDataSet_SetQueProcsWynnPointExchange (
		 RowNum INT IDENTITY(1,1),
		 wAgentCodeIn VARCHAR(14),
		 wAccountTypeFm VARCHAR(10),
		 wAccountTypeTo  VARCHAR(10)
	)

	CREATE TABLE #sPointExchangeList_SetQueProcsWynnPointExchange (
		 RowNum INT IDENTITY(1,1),
		 wAgentCodeIn VARCHAR(14)
	);

	INSERT #sDataSet_SetQueProcsWynnPointExchange(wAgentCodeIn, wAccountTypeFm, wAccountTypeTo)
		SELECT wAgentCodeIn, wAccountTypeFm, wAccountTypeTo
		FROM OPENJSON(@pJson)
		WITH(
			wAgentCodeIn varchar(14),
			wAccountTypeFm VARCHAR(10),
			wAccountTypeTo  VARCHAR(10)
		);

	INSERT INTO #sPointExchangeList_SetQueProcsWynnPointExchange(wAgentCodeIn)
		SELECT  ds.wAgentCodeIn 
			FROM #sDataSet_SetQueProcsWynnPointExchange AS ds
			WHERE LEFT(wAccountTypeFm, 1) <> 'G' AND LEFT(wAccountTypeTo, 1) = 'G'	
			GROUP BY ds.wAgentCodeIn

		   
	SET @sLoopAgentCount = 1
	SELECT @sLoopTotalCount = COUNT(*) FROM #sPointExchangeList_SetQueProcsWynnPointExchange

	WHILE @sLoopAgentCount <= @sLoopTotalCount 
	BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM #sPointExchangeList_SetQueProcsWynnPointExchange WHERE RowNum = @sLoopAgentCount

	   SET @sSpParam = '@pAgentCodeIn='''+ CONVERT(VARCHAR(14), @sAgentCodeIn) + '''' +
								',@pActionType=''' + CONVERT(VARCHAR(30), @sActionType) + '''' +
								',@pUpdBy=''' + CONVERT(VARCHAR(20), @pUpdBy) + '''' +
								',@pYearMth=''' + CONVERT(VARCHAR(6), ISNULL(@pCurSnapshotYearMth,'')) + '''' +
								', @pErrCode=@pErrCode OUTPUT' + 
								', @pErrMsg=@pErrMsg OUTPUT' 

		EXEC spa.GetRowID 10, 'eQueProcs', @sRowID OUTPUT;


		EXEC spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
		INSERT INTO dbo.eQueProcs
		(
			RowID,
			wCompNo,
			wProcsType,
			wSpName,
			wSpParam,
			wStatus,
			wCrtDt,
			wCrtBy,
			wUpdDt,
			wUpdBy,
			wResponse,
			wPriority
		)
		VALUES
		( 
			@sRowID,	--RowId bigint
			10,	-- wCompNo - int
			'SETWYNNPOINTEXCHANGE',	-- wProcsType - varchar(50)
			'spa.SetWynnPointExchange',	-- wSpName - varchar(50)
			@sSpParam,	--wSpParam - nvarchar(max)
			'O',	-- wStatus - varchar(1)
			SYSDATETIME(), -- wCrtDt - datetime2(7)
			@pUpdBy, -- wCrtBy - bigint
			SYSDATETIME(), -- wUpdDt - datetime2(7)
			@pUpdBy, -- wUpdBy - bigint
			N'', -- wResponse - nvarchar(max)
			5 -- wPriority - int
		)

		SET @sLoopAgentCount = @sLoopAgentCount + 1
	END
				
	IF OBJECT_ID('tempdb..#sDataSet_SetQueProcsWynnPointExchange') IS NOT NULL
		DROP TABLE #sDataSet_SetQueProcsWynnPointExchange;
	IF OBJECT_ID('tempdb..#sPointExchangeList_SetQueProcsWynnPointExchange') IS NOT NULL
		DROP TABLE #sPointExchangeList_SetQueProcsWynnPointExchange;


END

GO
