SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenDailyEasyBetInfo]
	@pDate date,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sNow datetime2(7) = dbo.fnUTC8Now()
	DECLARE @sFmDateTime datetime2(7), @sToDateTime datetime2(7)

	DECLARE @sExcludeAgent VARCHAR(14)

	SET @sFmDateTime = @pDate
	SET @sToDateTime = DATEADD(DAY,1, @pDate)

	SET @sFmDateTime = DATEADD(HOUR,8,@sFmDateTime)
	SET @sToDateTime = DATEADD(HOUR,8,@sToDateTime)

	DECLARE @lJson nvarchar(max) = ''
	DECLARE @smsSunPeopleUrl varchar(500)
	DECLARE @sMessage nvarchar(max) = ''
	DECLARE @sSPGroupID varchar(50)
	
	DECLARE	@sFundInAmt_Day VARCHAR(30),
		@sFundOutAmt_Day VARCHAR(30),
		@sWinLossAmt_Day VARCHAR(30),
		@sOutstandingFundIn VARCHAR(30)
	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate (
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18, 6),
		wFxRateDivide DECIMAL(18, 6),
		wFxRate_Mth DECIMAL(18, 6),
		wFxRateDivide_Mth DECIMAL(18, 6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
		)
	
	INSERT INTO #tmpCurrRate
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

	--------------------------------------------------------
	-- JJ9999 exclude 
	SELECT @sExcludeAgent = ma.wAgentCodeIn 
	FROM dbo.mAgent ma
	WHERE ma.wAgentCode_Old = 'JJ9999'
	AND ma.wType = 'AGENT'

	-- 買點存入金額 = 岩岩果日8至8 所有客人資金存入數
	SELECT @sFundInAmt_Day = [dbo].[FormatNumber] (SUM(ettd.wAmount * ISNULL(curr.wFxRate, 1))/10000, 4, 0)
	FROM dbo.eTelebetTranDtl ettd
	INNER JOIN dbo.eTelebetTran ett
		ON ett.RowID = ettd.wTelebetTranRid
	LEFT JOIN #tmpCurrRate curr
		ON ett.wCurrCode = curr.wCurrCode
	WHERE ettd.wCurDateTime BETWEEN @sFmDateTime AND @sToDateTime
		AND ettd.wType = 'FUND_IN'
		AND ett.wAgentCodeIn <> @sExcludeAgent
	
	-- 買點提取金額 = 岩岩果日8至8 所有客人離場離台數sum 總
	-- 每日上下數 = 岩岩果日8至8 所有客人離場輸贏數sum 總
	SELECT @sFundOutAmt_Day = [dbo].[FormatNumber] (SUM(ettco.wWinLoss * ISNULL(curr.wFxRate, 1))/10000, 4, 0),
		@sWinLossAmt_Day = [dbo].[FormatNumber] (SUM(ettco.wTableCheckOutAmt * ISNULL(curr.wFxRate, 1))/10000, 4, 0)
	FROM dbo.eTelebetTranCheckOut ettco
	INNER JOIN dbo.eTelebetTran ett
		ON ett.wSessionID = ettco.wSessionID
	LEFT JOIN #tmpCurrRate curr
		ON ett.wCurrCode = curr.wCurrCode
	WHERE ettco.wCurDateTime BETWEEN @sFmDateTime AND @sToDateTime
		AND ett.wAgentCodeIn <> @sExcludeAgent
	
	-- 累積點數結餘 = 現時所有在場客人 資金存入 總數sum 總
	SELECT @sOutstandingFundIn = [dbo].[FormatNumber](SUM(ettd.wAmount * ISNULL(curr.wFxRate, 1)) / 10000, 4, 0)
	FROM dbo.eTelebetTran ett
	INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wTelebetTranRid = ett.RowID
	LEFT JOIN #tmpCurrRate curr
		ON ett.wCurrCode = curr.wCurrCode
	WHERE ett.wStatus = 'O'
		AND ettd.wType = 'FUND_IN'
		AND ett.wAgentCodeIn <> @sExcludeAgent

	--SELECT @sFundInAmt_Day, @sFundOutAmt_Day, @sWinLossAmt_Day, @sOutstandingFundIn

	SELECT @sSPGroupID = eus.wTel FROM dbo.eUsrSMSTel eus WHERE eus.wSMSGrp = 'SMS_GRP_SUNPEOPLE_DAILYTELB' AND eus.wStatus <> 'T'
	
	SELECT TOP 1 @smsSunPeopleUrl = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_SUNPEOPLE_URL';
	IF @smsSunPeopleUrl = 'https://uat-sunpeopleapp.suncity-group.com/api/rtm/message' BEGIN
	 SET @smsSunPeopleUrl = 'http://sunpeople-api.suncity-group.com/api/rtm/message'
	END
	/*
	2017-08-03
	好e投每日數據:
	買點存入金額: XXX萬
	買點提取金額: XXX萬
	每日上下數: XXX萬
	累積點數結餘: XXX萬*/

	SET @sMessage = N'[' + CAST(@pDate AS nvarchar(10)) + N']
好e投每日數據:
買點存入金額: ' + @sFundInAmt_Day + N'萬
買點提取金額: ' + @sFundOutAmt_Day + N'萬
每日上下數: ' + @sWinLossAmt_Day + N'萬
累積點數結餘: ' + @sOutstandingFundIn + N'萬'

	SET @lJson = ''
	SET @lJson = @lJson + 'text='+ ISNULL(@sMessage,'') +'&group_id='+ ISNULL(@sSPGroupID, '') +'&token=4f022cc8c8b0cb221f4082b7cb2d750a&subtype=rollsmary_message';
	--+'&token=4f022cc8c8b0cb221f4082b7cb2d750a&senderName=Rollex&uuid=' + CAST(@sRowID AS VARCHAR(20));
	--SET @lJson = dbo.fn_UrlEncode(@lJson);
	
	EXEC [spa].[WriteApiLog]
	--(
		@pCompNo = 95,
		@pApiName = 'sms_sunpeople',
		@pQueryStr = @smsSunPeopleUrl,
		@pPostData = @lJson,
		@pTranType = 'O',
		@pSrc = 'MARY',
		@pResponse = '',
		@pFailCnt = 0,
		@pReferRID = 0,
		@pStatus = 'O',
		@pActionDt = @sNow,
		@pType = '',
		@pRtnCode = @pErrCode OUTPUT,
		@pErrMsg = @pErrMsg OUTPUT;
	--)
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	DROP TABLE #tmpCurrRate
END
GO
