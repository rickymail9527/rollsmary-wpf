SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditNextFollowDateLimit]
	/*
		exec [spq].[GetCreditNextFollowDateLimit] 'ATTENTIONACC, GROUPACC, ASSETDISPOSALACC, LITIGATEACC, DISCONNECT', NULL, ''
	*/
	@pLabelCode			VARCHAR(500) = '',
	@pSolutionExpDate	DATE = NULL,
	@pSolutionStatus	VARCHAR(15) = ''
AS
BEGIN
	SET NOCOUNT ON;
	/*
		類型	跟進日期限制
		訴訟戶口		<= 10天
		有方案戶口	不能大於方案到期日
		方案不達標	<= 7天
		無方案戶口	<= 7天
		失聯戶口		<= 7天

		DECLARE @sResult TABLE
		(
			LimitType			VARCHAR(20),
			LimitDay			INT,
			NextFollowDate		DATE,
			Msg					NVARCHAR(100)
		)
	*/
		

	CREATE TABLE #sLimitList (
		LimitType			VARCHAR(20),
		LimitDay			INT,
		NextFollowDate		DATE,
		Seq					INT,
		Msg					NVARCHAR(100),
		MatchLimit			CHAR(1) DEFAULT 'N'
	)

	DECLARE
		@sNow				DATE			= dbo.fnUTC8Now(),
		@sLabelCode			VARCHAR(500)	= @pLabelCode,
		@sSolutionExpDate	DATE			= @pSolutionExpDate,
		@sSolutionStatus	VARCHAR(15)		= @pSolutionStatus,
		@sNextFollowDate	DATE


	INSERT INTO #sLimitList
	(
	    LimitType,
	    LimitDay,
	    NextFollowDate,
	    Seq,
	    Msg
	)
	VALUES
	( 'LITIGATEACC',	10,		NULL, 1, N'訴訟戶口跟進日期不能大於' ),
	( 'HAVESOLUTION',	0,		NULL, 2, N'有方案戶口跟進日期不能大於方案到期日' ),
	( 'FAILSOLUTION',	7,		NULL, 3, N'方案不達標戶口跟進日期不能大於' ),
	( 'NOSOLUTION',		7,		NULL, 4, N'無方案戶口跟進日期不能大於' ),
	( 'DISCONNECT',		7,		NULL, 5, N'失聯戶口跟進日期不能大於' )

	-- update DueDate
	UPDATE sll SET sll.NextFollowDate = DATEADD(DAY, LimitDay, @sNow)
	FROM #sLimitList sll

	-- update msg
	UPDATE sll SET sll.Msg = sll.Msg + FORMAT(sll.NextFollowDate, 'yyyy-MM-dd')
	FROM #sLimitList sll
	WHERE sll.LimitType <> 'HAVESOLUTION'

	-- Check 訴訟戶口, 失聯戶口
	UPDATE sll SET sll.MatchLimit = 'Y'
	FROM dbo.fnSplit(@pLabelCode, ',') fs
	INNER JOIN #sLimitList sll
		ON fs.item = sll.LimitType
		
	IF @sSolutionExpDate IS NULL AND @sSolutionStatus = ''
	BEGIN
		UPDATE sll SET sll.MatchLimit = 'Y'
		FROM #sLimitList sll
		WHERE LimitType = 'NOSOLUTION'
	END

	IF @sSolutionExpDate IS NOT NULL
	BEGIN
		UPDATE sll SET sll.MatchLimit = 'Y', sll.NextFollowDate = @sSolutionExpDate
		FROM #sLimitList sll
		WHERE LimitType = 'HAVESOLUTION'
	END

	IF @pSolutionStatus = 'FAIL'
	BEGIN
		UPDATE sll SET sll.MatchLimit = 'Y'
		FROM #sLimitList sll
		WHERE LimitType = 'FAILSOLUTION'
	END

	SELECT 
		@sNextFollowDate = MIN(sll.NextFollowDate)
	FROM #sLimitList sll
	WHERE sll.MatchLimit = 'Y'
	
	SELECT 
		TOP 1
		sll.LimitType,
        sll.LimitDay,
        sll.NextFollowDate,
        sll.Msg
	FROM #sLimitList sll
	WHERE 
		sll.MatchLimit = 'Y'
		AND sll.NextFollowDate = @sNextFollowDate

	IF object_id('tempdb..#sLimitList') IS NOT NULL
		DROP TABLE #sLimitList

END
GO
