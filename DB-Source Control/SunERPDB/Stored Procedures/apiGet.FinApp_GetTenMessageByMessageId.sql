SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetTenMessageByMessageId]
(	
	/*
		Finance Apps 
		2.10 Get Ten Messages By MessageId 訊息功能-全部訊息詳情 (上下五條)

		exec apiGet.FinApp_GetTenMessageByMessageId '[""]','853', '62290222', 90, '','',''
		exec apiGet.FinApp_GetTenMessageByMessageId '','853', '66663300', 95, '99000000116379','SFV2_ONETIME_PASSWORD'
		exec apiGet.FinApp_GetTenMessageByMessageId '[""]','852', '91118888', 0, '',''

		exec apiGet.FinApp_GetTenMessageByMessageId '["1000010856"]', '853', '66663300', 95, '99000000116379','SFV2_ONETIME_PASSWORD'
	*/
	@pAgentCodeIns	VARCHAR(MAX) = '[]',
	@pDialCode 		VARCHAR(5),		-- Dial Code
	@pTel	  		VARCHAR(20),	-- Telephone No.
	@pCompNo		INT = 0,
	@pMessageId		VARCHAR(14),
	@pSMSType	  	NVARCHAR(50),
	@pAppType			VARCHAR(20)
)
AS

BEGIN
	SET NOCOUNT ON

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
  

  	DECLARE @sResult TABLE (
			type VARCHAR(20), 
			wAgentCodeIn VARCHAR(14),
			wTel VARCHAR(500),
			[wCompNo] INT,  
			[wMessage] NVARCHAR(4000),	
			[wMessageId] BIGINT,
			wSendDateTime DATETIME2(7),
			wSMSType VARCHAR(50),
			wDesc NVARCHAR(200),
			[IsReaded] CHAR(1)
	)

	-- For DBML
	IF 1 =0 BEGIN
		SELECT * FROM @sResult
	END


	DECLARE @sCount INT 
	DECLARE @sSMSTel VARCHAR(30) 
	SET @sSMSTel ='+' + @pDialCode +'-'+ @pTel
	--------------------------------------------------------------------------------------------------------------------------------
	SELECT DISTINCT
		mUSG.wSMSType, mUSG.wSMSGrp
	INTO #sDataSet_FilterSMSType
	FROM RollsMary.dbo.mUsrSMSGroup mUSG WITH (NOLOCK) 
	WHERE mUSG.wSMSGrp <> 'SMS_GRP_TELEBET'  -- NOT Display TELEBET @20200112
	--mUSG.wDesc NOT LIKE '%?%'
	AND mUSG.wSMSGrp IN (
		SELECT wCode FROM RollsMary.dbo.mLookUp mLU WHERE mLU.wType = 'ACCT_SMSTELTYPE'
	)
	AND mUSG.wType = 'AGENT'
	--------------------------------------------------------------------------------------------------------------------------------
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFromDate, '1900-01-01'))

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchSMS VARCHAR(1);					
			
	DECLARE @sTop INT = 10;

	SET @sTable = 'eSMS';
	--SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchSMS OUTPUT;	--varchar(1)

	;With cteAllSMS AS
	(
		Select RowID, wType, wCompNo, wSendType, 'ROLLSMARY' AS wDB from RollsMary.dbo.eSMS WITH (nolock)
		WHERE --wLineGrp = '' AND 
		wType <> 'SMS_ONETIME_PW'
		UNION ALL
		Select RowID, wType, wCompNo, wSendType, 'ROLLSMARY' AS wDB from RollsMary.arch.vwSMS WITH (nolock)
		WHERE @sUseArchSMS = 'Y' --AND wLineGrp = ''
		AND wType <> 'SMS_ONETIME_PW'
		UNION ALL
		SELECT RowID, s.[Type] AS wType, s.CompNo AS wCompNo, s.SendType AS wSendType, 'SUNERP' AS wDB FROM SUNERP.dbo.SMS AS s WITH (nolock)
		WHERE --s.LineGrp = '' AND 
		s.[Type] <> 'SMS_ONETIME_PW'
	),
	cteAllSMSDtl AS
	(
		Select RowID, wRefRowID, wLang, wSendDateTime, wAgentCodeIn, wTel, wSMSProvider, wSendSMS, 'ROLLSMARY' AS wDB from RollsMary.dbo.eSMSDtl WITH (nolock)
		WHERE wTel = @sSMSTel	
		UNION ALL
		Select RowID, wRefRowID, wLang, wSendDateTime, wAgentCodeIn, wTel, wSMSProvider, wSendSMS, 'ROLLSMARY' AS wDB from RollsMary.arch.vwSMSDtl WITH (nolock) 
		WHERE @sUseArchSMS = 'Y' AND  wTel = @sSMSTel
		UNION ALL
        Select RowID, RefRowID AS wRefRowID, Lang AS wLang, SendDateTime AS wSendDateTime, 
			AgentCodeIn AS wAgentCodeIn, Tel AS wTel, SMSProvider AS wSMSProvider, SendSMS AS wSendSMS, 'SUNERP' AS wDB from SUNERP.dbo.SMSDtl WITH (nolock)
		WHERE Tel = @sSMSTel	

	),
	cteSMSMessage AS 
	(
		/* speed tuning */
		--SELECT esm.RowID,esm.wRefRowID,esm.wLang,esm.wMessage, 'ROLLSMARY' AS wDB FROM RollsMary.dbo.eSMSMessage esm
		--UNION ALL
		--SELECT sm.RowID,sm.RefRowID AS wRefRowID,sm.Lang AS wLang,sm.[Message] AS wMessage, 'SUNERP' AS wDB FROM SUNERP.dbo.SMSMessage sm
		SELECT esm.RowID,esm.wRefRowID,esm.wLang, 'ROLLSMARY' AS wDB FROM RollsMary.dbo.eSMSMessage esm
		UNION ALL
		SELECT sm.RowID,sm.RefRowID AS wRefRowID,sm.Lang AS wLang, 'SUNERP' AS wDB FROM SUNERP.dbo.SMSMessage sm

	),
	cteAllSMSMessages AS 
	(
		SELECT  DISTINCT
			sd.wAgentCodeIn,
			sd.wSendDateTime AS wSendDateTime,
			sh.wType AS wSMSType,
			--(CASE WHEN sh.wType IN ('SMS_MONTHLYINT','SMS_STORE','SMS_TRANSFER_CENTRE') THEN 9990 ELSE (CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END) END) AS wCompNo,
			CASE WHEN sh.wType IN ('SMS_TRANSFER_CENTRE') THEN 9990 
				 WHEN sh.wType IN ('SMS_IOUWARN') THEN 9991
				 WHEN sh.wType IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
				 WHEN sh.wType IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT') THEN 9994
				 ELSE IIF(ISNULL(sh.wCompNo,0) = 0, 95, sh.wCompNo) 
			END AS wCompNo,
			--(CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END) AS wCompNo,
			sh.RowID AS wMessageId,
			--(CASE WHEN sh.wType IN ('SMS_MONTHLYINT','SMS_STORE','SMS_TRANSFER_CENTRE') THEN N'戶口理財' ELSE c.wCName END) AS wCompCName,
			c.wCName AS wCompCName,
			esm.RowID AS MsgRowID,
            esm.wRefRowID AS wMsgRefRowID,
            esm.wDB  AS wMsgDB,
			sd.wTel
		FROM 
			cteAllSMS sh WITH (NOLOCK)
			INNER JOIN cteAllSMSDtl sd WITH (NOLOCK) ON sh.RowID =sd.wRefRowID AND sd.wDB = sh.wDB
			INNER JOIN cteSMSMessage esm ON sh.RowID = esm.wRefRowID AND sd.wLang = esm.wLang AND esm.wDB = sd.wDB
			INNER JOIN RollsMary.dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = (CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END)		
			--LEFT JOIN RollsMary.dbo.mUsrSMSGroup us WITH (NOLOCK) ON us.wSMSType = sh.wType AND us.wType = 'AGENT'
			INNER JOIN #sDataSet_FilterSMSType sFST WITH (NOLOCK) ON sh.wType = sFST.wSMSType
		WHERE 
			sd.wTel = @sSMSTel	
			--AND (@pCompNo = 0 OR @pCompNo = sh.wCompNo)
			AND (isnull(sd.wSMSProvider,'') !='INT')
			AND (sd.wSendSMS='Y')	  
			AND (isnull(sh.wSendType,'') !='MANAGE')
			AND (@pAppType = 'INTERNATIONAL' OR sh.wType NOT IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT'))
		GROUP BY sd.wAgentCodeIn, sd.wSendDateTime, sh.wType,  sh.wCompNo, sh.RowID, c.wCName, esm.wLang,  esm.RowID,esm.wRefRowID,esm.wDB, sd.wTel
		--ORDER BY sd.wSendDateTime DESC
	) ,cteUsrSMSGroup AS 
	(
		--SELECT distinct wSMSType, wDesc
		--FROM RollsMary.dbo.mUsrSMSGroup
		--WHERE wDesc NOT LIKE '%?%' AND (@pCompNo = 0 OR @pCompNo = wCompNo)
		--GROUP BY wSMSType, wDesc

		SELECT DISTINCT sdt.DisplayType AS wSMSType, sdt.Title AS wDesc
		FROM SUNERP.dbo.SMSDisplayType sdt
	), cteAllMsgResult AS (
		SELECT DISTINCT
			es.wAgentCodeIn,
			es.wTel,
			es.wCompNo,
			es.MsgRowID, 
			es.wMsgRefRowID,
			es.wMsgDB,
			es.wMessageId,
			es.wSendDateTime,
			es.wSMSType,
			cusg.wDesc,
			(CASE 
				WHEN ISNULL(fas.IsReaded,'') = '' THEN 'Y' 
				ELSE fas.IsReaded 
			END) AS IsReaded

		FROM cteAllSMSMessages es
		LEFT JOIN dbo.FinanceAppsSMS fas ON es.wMessageId = fas.MessageId AND es.wSMSType = fas.SMSType AND fas.DialCode = @pDialCode AND fas.Tel = @pTel
		LEFT JOIN cteUsrSMSGroup cusg ON cusg.wSMSType = es.wSMSType
		WHERE (es.wCompNo = @pCompNo OR ISNULL(@pCompNo, 0) = 0)
		AND (@pAgentCodeIns = '' OR es.wAgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns))) 
	)
	,cteFirstMsg AS (
		SELECT TOP 1 * FROM cteAllMsgResult ctamr 
		--WHERE ctamr.IsReaded = 'N'
		WHERE ctamr.wMessageId = @pMessageId AND ctamr.wSMSType = @pSMSType
		ORDER BY ctamr.wSendDateTime ASC
	)
	,cteMsgResult AS (
		SELECT TOP 5 'upper' AS type, * 
		FROM cteAllMsgResult ctamr 
		WHERE ctamr.wSendDateTime < (SELECT TOP 1 wSendDateTime FROM cteFirstMsg)
		ORDER BY ctamr.wSendDateTime Desc	
		UNION ALL 
		SELECT TOP 1 'middle' AS type, * 
		FROM cteFirstMsg
		UNION ALL 
		SELECT TOP 5 'lower' AS type, * 
		FROM cteAllMsgResult ctamr 
		WHERE ctamr.wSendDateTime > (SELECT TOP 1 wSendDateTime FROM cteFirstMsg)
		ORDER BY ctamr.wSendDateTime ASC	
	
	), cteCombinedResultLst  AS
	(
		SELECT type, wAgentCodeIn, wTel, wCompNo, wMessage, wMessageId, wSendDateTime, wSMSType, wDesc, IsReaded
		FROM cteMsgResult cmr
		LEFT JOIN (SELECT DISTINCT esm.RowID,esm.wRefRowID, esm.wMessage, 'ROLLSMARY' AS wDB FROM RollsMary.dbo.eSMSMessage esm
					UNION ALL
					SELECT DISTINCT sm.RowID,sm.RefRowID AS wRefRowID,sm.[Message] AS wMessage, 'SUNERP' AS wDB FROM SUNERP.dbo.SMSMessage sm
					) esm ON esm.wDB = cmr.wMsgDB AND esm.wRefRowID = cmr.wMsgRefRowID AND esm.RowID = cmr.MsgRowID
	)
	SELECT  * FROM cteCombinedResultLst
	ORDER BY wSendDateTime ASC 

	DROP TABLE IF EXISTS #sDataSet_FilterSMSType
END




GO
