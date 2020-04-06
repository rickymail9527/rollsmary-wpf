SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSDailyAccount_Galaxy_bak](
	@pDate			Date,
	@pMainCompNo	INT,
	@pUpdby			bigint,
	@pSMSType		varchar(50),
	@pSMSGrp		varchar(50),
	@pUserType		varchar(10),
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
	SET NOCOUNT ON;

	DECLARE
	    @sBeginTranCount		INT = 0

	DECLARE @sFirstDate DATETIME
	DECLARE @sLastDate DATETIME
	DECLARE @sLastDateOfMonth DATETIME
	DECLARE @sSpecialCompNo NVARCHAR(100)
	SET @sFirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @pDate), 0))
	SET @sLastDate = DATEADD(DAY, 1, @pDate)
	SET @sLastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @pDate) + 1, 0))
	SELECT @sSpecialCompNo = wValue FROM mSysTable WHERE wItemCode = 'ACCSUM_SPECIALDATE_COMP'
	
	DECLARE @sDay int, @sMonth int
	DECLARE @sMessage nvarchar(4000) = ''
	DECLARE @sUpdbyID varchar(15)

	DECLARE @sSunDailyWL numeric(18,4) = 0, @sSunMonthlyWL numeric(18,4) = 0, @sSunDailyRolling numeric(18,4) = 0, @sSunMonthlyRolling numeric(18,4) = 0
	DECLARE @sLiShengDailyWL numeric(18,4) = 0, @sLiShengMonthlyWL numeric(18,4) = 0, @sLiShengDailyRolling numeric(18,4) = 0, @sLiShengMonthlyRolling numeric(18,4) = 0
	DECLARE @sTotDailyCWL numeric(18,4) = 0, @sTotMonthlyCWL numeric(18,4) = 0, @sTotDailyRolling numeric(18,4) = 0, @sTotMonthlyRolling numeric(18,4) = 0

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	
	SET @pDate = ISNULL(@pDate, DATEADD(DAY, -1, GetDate()));

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	/*
	高姐:4月17日銀河各團上下數如下:
	(太陽城)日上1,568月上25,583日轉27,600月轉560,099;
	(利昇)日上144月上3,732日轉1,300月轉79,200;
	兩團公務數日上1,529月上27,745日轉28,900月轉639,299…會計L
	*/
	BEGIN TRY
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		;WITH cteCompWinLossTran AS (
			SELECT cwlt.wCompNo, cwlt.wDate, cwlt.wCageCodeIn,cwltd.wCompName, cwltd.wCurrCode, cwltd.wChipType,
					SUM(cwltd.wWinLossAmt ) AS wWinLossAmt, 
					SUM(cwltd.wBuyChipAmt) AS wBuyChipAmt,
					SUM(cwltd.wCasinoWinLossAmt) AS wCasinoWinLossAmt,
					--(CASE 
					--WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) > 0 
					--	AND cwlt.wDate < @sLastDateOfMonth THEN 'Y'
					--WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) = 0 
					--	AND cwlt.wDate > @sFirstDate THEN 'Y'	
					--ELSE
					--	'N'
					--END) as wIsDisplay
					(CASE 
					WHEN ((CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) > 0 
						AND cwlt.wDate < @sLastDateOfMonth AND @sLastDateOfMonth <> @pDate) OR (@pDate = @sLastDateOfMonth)) THEN 'Y'
					WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) = 0 
						AND cwlt.wDate > @sFirstDate THEN 'Y'	
					ELSE
						'N'
					END) as wIsDisplay	
			FROM eCompWinLossTran cwlt
			INNER JOIN eCompWinLossTranDtl cwltd
			ON cwlt.RowID = cwltd.wCompWLTranRowID
			INNER JOIN mCompany c
			ON c.wCompNo = cwlt.wCompNo
			WHERE cwlt.wDate >= @sFirstDate AND cwlt.wDate < @sLastDate
			AND cwlt.wCompNo IN (21,29) AND cwltd.wCompName IN ('SUNCITY','LiSheng')
			GROUP BY cwlt.wCompNo, cwlt.wDate, cwlt.wCageCodeIn,cwltd.wCompName, cwltd.wCurrCode, cwltd.wChipType
		)
		SELECT @sSunDailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SUNCITY' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sSunMonthlyWL = SUM((CASE WHEN ct.wCompName = 'SUNCITY' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sSunDailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'SUNCITY' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sSunMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'SUNCITY' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sLiShengDailyWL = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'LiSheng' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sLiShengMonthlyWL = SUM((CASE WHEN ct.wCompName = 'LiSheng' THEN ct.wWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sLiShengDailyRolling = SUM((CASE WHEN @pDate = ct.wDate AND ct.wCompName = 'LiSheng' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sLiShengMonthlyRolling = SUM((CASE WHEN ct.wCompName = 'LiSheng' THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sTotDailyCWL = SUM((CASE WHEN @pDate = ct.wDate THEN ct.wCasinoWinLossAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sTotMonthlyCWL = SUM(ct.wCasinoWinLossAmt * ISNULL(scr.wFxRate,1)),
			@sTotDailyRolling = SUM((CASE WHEN @pDate = ct.wDate THEN ct.wBuyChipAmt ELSE 0 END) * ISNULL(scr.wFxRate,1)),
			@sTotMonthlyRolling = SUM(ct.wBuyChipAmt * ISNULL(scr.wFxRate,1))
		FROM cteCompWinLossTran ct
		LEFT JOIN #sCurrRate scr ON ct.wCurrCode = scr.wCurrCode
		WHERE ct.wIsDisplay = 'Y'

		SELECT @sUpdbyID = mu.wUsrId FROM dbo.mUsr mu WHERE mu.RowID = @pUpdby

		SET @sSunDailyWL = ISNULL(@sSunDailyWL,0)
		SET @sSunMonthlyWL = ISNULL(@sSunMonthlyWL,0)
		SET @sSunDailyRolling = ISNULL(@sSunDailyRolling,0) 
		SET @sSunMonthlyRolling = ISNULL(@sSunMonthlyRolling,0)
		SET @sLiShengDailyWL = ISNULL(@sLiShengDailyWL,0)
		SET @sLiShengMonthlyWL = ISNULL(@sLiShengMonthlyWL,0)
		SET @sLiShengDailyRolling = ISNULL(@sLiShengDailyRolling,0) 
		SET @sLiShengMonthlyRolling = ISNULL(@sLiShengMonthlyRolling,0)
		SET @sTotDailyCWL = ISNULL(@sTotDailyCWL,0) 
		SET @sTotMonthlyCWL = ISNULL(@sTotMonthlyCWL,0)
		SET @sTotDailyRolling = ISNULL(@sTotDailyRolling,0)
		SET @sTotMonthlyRolling = ISNULL(@sTotMonthlyRolling,0)
		SET @sUpdbyID = ISNULL(@sUpdbyID,'')

		SET @sMessage = N'高姐:'+CAST(MONTH(@pDate) AS nvarchar(2)) + N'月'+CAST(DAY(@pDate) AS nvarchar(2))+N'日銀河各團上下數如下:'+CHAR(13)
		+ N'(太陽城)日'+(dbo.fnGetWinLossTemplate(@sSunDailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sSunMonthlyWL))+N'日轉'+CAST(@sSunDailyRolling AS nvarchar(30))+N'月轉'+CAST(@sSunMonthlyRolling AS nvarchar(30))+N';'+CHAR(13)
		+ N'(利昇)日'+(dbo.fnGetWinLossTemplate(@sLiShengDailyWL))+N'月'+(dbo.fnGetWinLossTemplate(@sLiShengMonthlyWL))+N'日轉'+CAST(@sLiShengDailyRolling AS nvarchar(30))+N'月轉'+CAST(@sLiShengMonthlyRolling AS nvarchar(30))+N';'+CHAR(13)
		+ N'兩團公務數日'+(dbo.fnGetWinLossTemplate(@sTotDailyCWL))+N'月'+(dbo.fnGetWinLossTemplate(@sTotMonthlyCWL))+N'日轉'+CAST(@sTotDailyRolling AS nvarchar(30))+N'月轉'+CAST(@sTotMonthlyRolling AS nvarchar(30))+N'…會計'+ @sUpdbyID
		
		--SELECT @sMessage

		DECLARE @sInsertXml xml

		SET @sInsertXml = 
		(SELECT 0 AS RowID, 'I' AS RecordState, @pDate AS wDate, @pSMSType AS wSMSType, @pSMSGrp AS wSMSGrp,
		'ACCOUNT' AS wUserType,'' AS wAgentCodeIn, @sMessage AS wMessage, NULL AS wSendDateTime, 'A' AS wStatus, @pUpdby AS wUpdBy,
		GetDate() AS wUpdDt
		FOR XML RAW('Record'), ROOT('DataSet'))
		
		EXEC [spa].[SetSpecialSMS]
			    @pXML		    = @sInsertXml,
			    @pMainCompNo	= 10,
			    @pNonceToken	= null, 
			    @pErrCode		= @pErrCode out,
			    @pErrMsg		= @pErrMsg out

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	       COMMIT
	    END
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
RETURN 0

GO
