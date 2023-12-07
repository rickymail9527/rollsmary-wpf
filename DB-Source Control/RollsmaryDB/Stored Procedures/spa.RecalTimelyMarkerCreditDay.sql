SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[RecalTimelyMarkerCreditDay]
(
	@pAgentCodeIn		VARCHAR(14) = '',
	@pDate				DATE = NULL,
	@pCurrCode			VARCHAR(3) = '',
	@pRealCashAmt		NUMERIC(18, 4) = 0,
	@pTryRun			VARCHAR(1) = 'Y',
	@pRtnTable			CHAR(1) = 'N',
	@pErrCode			INT				OUTPUT,
    @pErrMsg			NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@sBeginTranCount	INT = 0,
		@sAgentCodeIn		VARCHAR(14)	= @pAgentCodeIn,
		@sDate				DATE = ISNULL(@pDate, dbo.fnUTC8Now()),
		@sCurrCode			VARCHAR(3) = @pCurrCode,
		@sRealCashAmt		NUMERIC(18, 4) = @pRealCashAmt,
		@sRealCashAmtHKD	NUMERIC(18, 4) = 0,
		@sTryRun			VARCHAR(1) = @pTryRun,
		@sRtnTable			CHAR(1) = @pRtnTable

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	DECLARE @sResult TABLE  (
		wRefNo				VARCHAR(15),
		wDate				DATE,
		wCreditDay			INT,
		wNewCreditDay		INT,
		wCurrCode			VARCHAR(3),
		wAmount				NUMERIC(18, 4),
		wAmountHKD			NUMERIC(18, 4)
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	CREATE TABLE #sCurrRate
	(
		CurrCode	VARCHAR(3),
		FxRate		DECIMAL(18,6),
		ToCurrCode	VARCHAR(3)
	)

	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	-- RealCashAmt 相關用既CurrList
	INSERT INTO #sCurrRate
	(
	    CurrCode,
	    FxRate,
	    ToCurrCode
	)
	SELECT 
		wCurrCode AS CurrCode,
		wFxRate AS FxRate,
		wToCurrCode AS ToCurrCode
	FROM RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '')

	SELECT 
		@sRealCashAmtHKD = @sRealCashAmt * ISNULL(scr.FxRate, 1)
	FROM #sCurrRate scr
	WHERE 
		scr.ToCurrCode = 'HKD'
		AND scr.CurrCode = @sCurrCode


	INSERT INTO @sResult
	(
	    wRefNo,
	    wDate,
	    wCreditDay,
	    wNewCreditDay,
	    wCurrCode,
	    wAmount,
	    wAmountHKD
	)
	SELECT 
		eit.wRefNo,
		eit.wDate,
		eit.wCreditDay,
		DATEDIFF(DAY, eit.wDate, DATEADD(DAY, 30, @sDate)) AS wNewCreditDay,
		eit.wCurrCode,
		eit.wAmount,
		eit.wAmount * ISNULL(CASE WHEN mai.wRateType = 'D' THEN scr.FxRate ELSE mai.wFxRate END, 1)
	FROM dbo.mAgentIOU mai
	INNER JOIN dbo.eIOUTran eit
		ON eit.wRefNo = mai.wRefNo
	LEFT JOIN #sCurrRate_IOU scr 
		ON eit.wCurrCode = scr.CurrCode
	WHERE 
		mai.wAgentCodeIn = @sAgentCodeIn
		AND mai.wRollSource = 'TIMELY'
		AND mai.wOverdue = 'N'
		AND eit.wDate < @sDate

	-- clear 大過入場資金既及時碼
	DELETE sr
	FROM @sResult sr
	WHERE sr.wAmountHKD > @sRealCashAmt

	BEGIN TRY
		IF	@sRtnTable = 'Y'
		BEGIN
			SELECT 
				sr.wRefNo,
				sr.wDate,
				sr.wCreditDay,
				sr.wNewCreditDay 
			FROM @sResult sr
		END


		IF @sTryRun = 'N' 
		BEGIN
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

			UPDATE eit
			SET 
				eit.wCreditDay = wNewCreditDay
			FROM dbo.eIOUTran eit
			INNER JOIN @sResult sr
				ON sr.wRefNo = eit.wRefNo

			IF @sBeginTranCount = 0
				AND @@trancount > 0
			BEGIN
				COMMIT;
			END;
		END		
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum			INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate				INT,
				@sProcedureName		VARCHAR(100),
				@sRtnCodeLog		INT,
				@sErrMessageLog		NVARCHAR(4000);
        
        SET  @sErrorNum = ERROR_NUMBER();
        SET	 @sCatchErrorMessage = ERROR_MESSAGE();
		SET	 @xstate = XACT_STATE();
        SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;
        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
            IF @xstate <> 0 ROLLBACK;
		
            -- Write Log
            EXEC spa.WriteErrorLog 95, 95, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT,
		@sErrMessageLog OUTPUT;
        END;
        ELSE THROW;;
	 END CATCH

	 IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
END
GO
