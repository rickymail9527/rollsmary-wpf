SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[RS_APP_GetAgentSMSByTelWithFilter]
(	
	/* 
		RS Apps 
		REF : 
		2.2 Get Agent SMS By Tel With Filter 訊息功能-訊息內容 (可過濾內容)
		exec apiGet.FinApp_GetAgentSMSByTelWithFilter '["10000000015857"]', '852', '91118888', '', '', 100, N'["晨麗", "麗2"]', N'[]', N'[{"compNo":34}]'

		exec [test].[RS_APP_GetAgentSMSByTelWithFilter] '852', '91118888', '1900-01-01', '9999-12-31'
	*/
	@pDialCode 		    VARCHAR(5),						        -- Dial Code
	@pTel	  		    VARCHAR(20),					        -- Telephone No. 
	@pFromDate		    DATETIME2(7) = '1900-01-01',			-- 發送時間 由
	@pToDate		    DATETIME2(7) = '9999-12-31'			-- 發送時間 至
)
AS

BEGIN
	SET NOCOUNT ON

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sResult TABLE (
			
			[wAgentCodeIn] VARCHAR(14), 
			[wSendDateTime] DATETIME2(7), 
			[wSMSType] VARCHAR(50), 
			[wSMSTypeName] NVARCHAR(50), 
			[wSMSGrp] VARCHAR(50), 
			[wCompNo] INT, 
			[wMessageId] BIGINT,
			[wCompCName] NVARCHAR(30), 
			[wMessage] NVARCHAR(4000),
			[wCompMsgCount]  INT,
			[wUnreadMsgCount] INT
	)

	-- For DBML
	IF 1 = 0 BEGIN
		SELECT * FROM @sResult
		RETURN
	END
	
	--------------------------------------------------------------------------------------------------------------------------------
	--Get all company
	SELECT
		wCompNo,
		wCName
	INTO #sDataSet_FilterCompNo
	FROM RollsMary.dbo.mCompany mC WITH (NOLOCK)

	--------------------------------------------------------------------------------------------------------------------------------
	-- PHP SMSType List
	DECLARE @sSMSTypeLst TABLE(
		wSMSType VARCHAR(50)
	)
	INSERT INTO @sSMSTypeLst ( wSMSType )
	VALUES
		('SMS_STORE'),
		('SMS_ROLLING_CASH'),
		('SMS_TRANSFER_CENTRE'),
		('SMS_AGENTUPD'),
		('SMS_IOU'),
		('SMS_IOURTN'),
		('SMS_CREDIT'),
		('SMS_WELCOME_UPAGENT_NOTICE'),
		('SMS_WELCOME'),
		('SMS_MANUAL'),
		('SMS_CHIPI'),
		('SMS_ROLLING_CASH'),
		('SMS_SETTLE_TRAN_INSTANT'),
		('SMS_MONTH_END_SETTLE_COMPLEX'),

		('TABLEROLL'),
		('PITTRAN_TABLEROLL'),

		('MTB_TELB_AGENT_WEBPW'),
		('MTB_TELB_AGENT_RESET_WEBPW'),
		('MTB_TELB_WALLET'),
		('MTB_TELB_NEWCUSTOMER'),
		('MTB_TELB_RESENDPW'),
		('MTB_TELB_RESETPW'),
		('MTB_TELB_WALLET_AGENT_ASSIGN_POINT'),
		('MTB_TELB_WALLET_CUST_FUND_OUT'),
		('MTB_TELB_STARTBET')

	--SELECT * FROM @sSMSTypeLst
	
	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sCount INT 
	DECLARE @sSMSTel VARCHAR(30) 
	SET @sSMSTel ='+' + @pDialCode +'-'+ @pTel

	-- FOR TESTING
	--SET @sSMSTel = '+852-66810848' -- FOR TESTING
	-- FOR TESTING

	IF ISNULL(@pFromDate, '') = '' BEGIN
		SET @pFromDate = '1900-01-01'
	END
	IF ISNULL(@pToDate, '') = '' BEGIN
		SET @pToDate = '2100-01-01'
	END
	ELSE IF @pToDate < '9999-12-31' BEGIN
		SET @pToDate = DATEADD(DAY, 1, @pToDate)
	END

	CREATE TABLE #sAllMsgResult ( 
		[wAgentCodeIn] varchar(14), 
		[wSendDateTime] datetime2(7), 
		[wSMSType] varchar(50), 
		[wCompNo] int, 
		[wMessageId] bigint, 
		[wCompCName] nvarchar(30), 
		[wMessage] nvarchar(max) 
	)

	INSERT INTO #sAllMsgResult
	(
	    wAgentCodeIn,
	    wSendDateTime,
	    wSMSType,
	    wCompNo,
	    wMessageId,
	    wCompCName,
	    wMessage
	)
	SELECT TOP 100
		eSD.wAgentCodeIn,
		eSD.wSendDateTime,
		eS.wType,
		eS.wCompNo,
		eS.RowID,
		mc.wCName,
		eSM.wMessage
	FROM RollsMary.dbo.eSMSDtl eSD WITH (NOLOCK)
	INNER JOIN RollsMary.dbo.eSMS eS WITH (NOLOCK) ON eSD.wRefRowID = eS.RowID
	INNER JOIN RollsMary.dbo.eSMSMessage eSM WITH (NOLOCK) ON eSM.wRefRowID = eS.RowID AND eSD.wLang = eSM.wLang
	INNER JOIN @sSMSTypeLst sFST ON eS.wType = sFST.wSMSType
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = eS.wCompNo
	WHERE 
	eSD.wTel = @sSMSTel AND 
	(ISNULL(eSD.wSMSProvider, '') <> 'INT') 
	AND eSD.wSendSMS = 'Y'
	AND (eSD.wSendDateTime >= @pFromDate) 
	AND (eSD.wSendDateTime < @pToDate)
	AND eS.wType <> 'SMS_ONETIME_PW' --AND wLineGrp = '' 
	AND (ISNULL(eS.wSendType, '') <> 'MANAGE')
	GROUP BY 
		eSD.wAgentCodeIn, 
		eSD.wSendDateTime, 
		eS.wType, 
		eS.wCompNo,
		eS.RowID, 
		mc.wCName,
		eSM.wMessage
	ORDER BY eSD.wSendDateTime DESC 

	INSERT INTO #sAllMsgResult
	(
	    wAgentCodeIn,
	    wSendDateTime,
	    wSMSType,
	    wCompNo,
	    wMessageId,
	    wCompCName,
	    wMessage
	)
	SELECT TOP 100
		SD.AgentCodeIn,
		SD.SendDateTime,
		S.[Type],
		S.CompNo,
		S.RowID,
		mc.wCName,
		SM.Message
	FROM SUNERP.dbo.SMSDtl SD WITH (NOLOCK)
	INNER JOIN SUNERP.dbo.SMS S WITH (NOLOCK) ON SD.RefRowID = S.RowID
	INNER JOIN SUNERP.dbo.SMSMessage SM WITH (NOLOCK) ON SM.RefRowID = S.RowID AND SD.Lang = SM.Lang
	INNER JOIN @sSMSTypeLst sFST ON S.[Type] = sFST.wSMSType
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = S.CompNo
	WHERE 
	SD.Tel = @sSMSTel AND 
	(ISNULL(SD.SMSProvider, '') <> 'INT') 
	AND SD.SendSMS = 'Y'
	AND (SD.SendDateTime >= @pFromDate) 
	AND (SD.SendDateTime < @pToDate)
	AND S.[Type] <> 'SMS_ONETIME_PW' --AND wLineGrp = '' 
	AND (ISNULL(S.SendType, '') <> 'MANAGE')
	GROUP BY 
		SD.AgentCodeIn,
		SD.SendDateTime,
		S.[Type],
		S.CompNo,
		S.RowID,
		mc.wCName,
		SM.Message
	ORDER BY SD.SendDateTime DESC 

	SELECT TOP 100 
		ma.wAgentCode,
		ma.wCName,
        samr.wSendDateTime,
        samr.wSMSType AS wType,
		smsty.Title AS wSMSTypeTitle,
        samr.wCompNo,
        samr.wMessageId,
        samr.wCompCName,
        samr.wMessage 
	FROM #sAllMsgResult samr
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = samr.wAgentCodeIn
	LEFT JOIN [SUNERP].[dbo].[SMSDisplayType] smsty
		ON samr.wSMSType = smsty.DisplayType
	ORDER BY samr.wSendDateTime
	
	IF object_id('tempdb..#sDataSet_FilterCompNo') IS NOT NULL
		DROP TABLE #sDataSet_FilterCompNo	
	IF object_id('tempdb..#sAllMsgResult') IS NOT NULL
		DROP TABLE #sAllMsgResult	
	

END



GO
