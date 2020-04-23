SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDailyCreditControlTagSnapshot]
	@pDeptCode		VARCHAR(30) = '',
	@pDate			DATE = NULL
AS
BEGIN	
	SET NOCOUNT ON;
	CREATE TABLE #sAgentList (
		FunctionFilterRid		BIGINT,
		AgentCodeIn				VARCHAR(14)
	)

	CREATE TABLE #sTmpAgentList (
		AgentCodeIn				VARCHAR(14)
	)

	CREATE TABLE #sFilterList (
		RowNum		INT,
		RowID		BIGINT,
		FilterJson	NVARCHAR(3000)
	)

	DECLARE 
		@sLoopStart		INT = 0,
		@sLoopCount		INT = 0,
		@sRowID			BIGINT,
		@sFilterJson	NVARCHAR(3000),
		@sDeptCode		VARCHAR(30) = @pDeptCode,
		@sDate			DATE = ISNULL(@pDate, dbo.fnUTC8Now()),
		@pBaseJson		NVARCHAR(MAX) = N'{"TestMode":0}',
		@pJson			NVARCHAR(MAX) = ''


	IF (SELECT COUNT(*) FROM dbo.CreditControlTagSnapshot ccts WHERE ccts.TagDate = @sDate) = 0
	BEGIN
		INSERT INTO #sFilterList
		(
			RowNum,
			RowID,
			FilterJson
		)
		SELECT 
			ROW_NUMBER() OVER (order by ff.RowID) AS RowNum,
			ff.RowID, 
			ff.FilterJson 
		FROM dbo.FunctionFilter ff
		WHERE 
			ff.FunctionCd = 'SUNERP_CEFCREDITCONTRLV4'
			AND ff.RecStatus = 'A'
			AND (@sDeptCode = '' OR @sDeptCode = ff.DeptCode)

		SELECT @sLoopCount = COUNT(*) FROM #sFilterList sfl


		WHILE (@sLoopStart < @sLoopCount)
		BEGIN
			SELECT 
				@sRowID = sfl.RowID,
				@sFilterJson = sfl.FilterJson 
			FROM #sFilterList sfl
			WHERE sfl.RowNum = @sLoopStart + 1;

			TRUNCATE TABLE #sTmpAgentList
			INSERT INTO #sTmpAgentList
			(
				AgentCodeIn
			)
			EXEC spq.GetCreditControlAgentFilterList @sFilterJson -- nvarchar(max)
		
			INSERT INTO #sAgentList
			(
				FunctionFilterRid,
				AgentCodeIn
			)
			SELECT 
				@sRowID,
				stal.AgentCodeIn 
			FROM #sTmpAgentList stal

			SET @sLoopStart = @sLoopStart + 1
		END
	END

	IF (SELECT COUNT(*) FROM #sAgentList sal) > 0 
	BEGIN

		SELECT @pJson = (
			SELECT 
				@sDate AS TagDate,
				sal.FunctionFilterRid,
				sal.AgentCodeIn,
				'I' AS RecordState
			FROM #sAgentList sal
			LEFT JOIN dbo.CreditControlTagSnapshot ccts
				ON ccts.AgentCodeIn = sal.AgentCodeIn
				AND ccts.FunctionFilterRid = sal.FunctionFilterRid
				AND ccts.TagDate = @sDate
			WHERE
				ccts.TagDate IS NULL
			FOR JSON AUTO)

		DECLARE
		    @pErrCode INT = 0,
		    @pErrMsg  NVARCHAR(200) = '';
		EXEC spa.SetCreditControlTagSnapshot
				@pBaseJson = @pBaseJson,             -- nvarchar(max)
				@pJson = @pJson,                 -- nvarchar(max)
				@pMainCompNo = 10,             -- int
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF (@pErrCode <> 0) BEGIN
			RAISERROR(@pErrMsg, 11, 1);
		END
	END


	IF OBJECT_ID('tempdb..#sFilterList') IS NOT NULL
		DROP TABLE #sFilterList	

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList	

	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
		DROP TABLE #sTmpAgentList
END	
GO
