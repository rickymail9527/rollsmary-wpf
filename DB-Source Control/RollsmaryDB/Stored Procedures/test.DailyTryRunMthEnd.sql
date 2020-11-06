SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[DailyTryRunMthEnd]
	/*
		exec test.DailyTryRunMthEnd 
	*/
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE @sDate AS DATETIME = GETDATE()
	DECLARE @sYearMth varchar(6)
	DECLARE @sCutYearMth varchar(6)
	DECLARE @sDefaultMainCompNo INT
	DECLARE @sLocationGrp varchar(15) = ''
	DECLARE @sCountSettle INT
	DECLARE @sYear varchar(4)
	DECLARE @sMonth varchar(2)
	DECLARE @sCutYear varchar(4)
	DECLARE @sCutMonth varchar(2)
	DECLARE @sSPRtnCode INT
	DECLARE @pSPErrMessage NVARCHAR(MAX)

	---------------------------------------------------------------------------------------
	/***** Location: All (綜合) ***************/
	---------------------------------------------------------------------------------------
	SET @sLocationGrp = 'All'
	SET @sDefaultMainCompNo = 10

	SELECT @sYearMth = wYear + wMonth,
		@sYear = wYear,
		@sMonth = wMonth
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo
		AND wStartDateTime <= @sDate
		AND wEndDateTime >= @sDate

select @sDefaultMainCompNo, @sYearMth, @sLocationGrp
/*
	EXEC spa.SetMthEndInfo @sDefaultMainCompNo,
		@sYearMth,
		'',
		'',
		'',
		'N',
		'Y',
		1,
		@sLocationGrp,
		1,
		1,
		NULL,
		1000000000,
		@sSPRtnCode OUTPUT,
		@pSPErrMessage OUTPUT

	IF (@sSPRtnCode != 0)
	BEGIN
		SET @pSPErrMessage = 'Cannot create MonthEnd ' + @sLocationGrp + ' TryRun Data: ' + @pSPErrMessage;

		EXEC spa.WriteErrorLog 0,
			0,
			N'spqGetMthEndInfo',
			@pSPErrMessage,
			0,
			''

		RETURN;
	END
*/
	--------------------
	IF (@sMonth = 1)
	BEGIN
		SET @sCutYear = @sYear - 1
		SET @sCutMonth = '12'
	END
	ELSE
	BEGIN
		SET @sCutMonth = @sMonth - 1
		SET @sCutYear = @sYear
	END

	IF LEN(@sCutMonth) = 1
	BEGIN
		SET @sCutMonth = '0' + @sCutMonth
	END

	SET @sCutYearMth = @sCutYear + @sCutMonth
	--如果上一個月未RUN月結 會Run 一次
	SELECT @sCountSettle = COUNT(*)
	FROM eSettleTran
	WHERE wSettleTranNo LIKE '%' + @sCutYearMth + '%'
		--AND wLocationGrp = @sLocationGrp

select @sCountSettle, @sCutYearMth, @sLocationGrp
/*
	IF (@sCountSettle = 0)
	BEGIN
		PRINT @sCutYearMth + '_' + @sLocationGrp

		EXEC dbo.spqGetMthEndInfo @sDefaultMainCompNo,
			@sCutYearMth,
			'',
			'',
			'',
			'N',
			'Y',
			1,
			@sLocationGrp,
			1,
			1,
			NULL,
			1000000000,
			@sSPRtnCode OUTPUT,
			@pSPErrMessage OUTPUT

		IF (@sSPRtnCode != 0)
		BEGIN
			SET @pSPErrMessage = 'Cannot create MonthEnd ' + @sLocationGrp + ' TryRun Data: ' + @pSPErrMessage;

			EXEC spa.WriteErrorLog 0,
				0,
				N'spqGetMthEndInfo',
				@pSPErrMessage,
				0,
				''

			RETURN;
		END
	END
	*/
END




GO
