SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetLatestAndUnreadSMSV2]
(
	/*
		Finance Apps 
		2.8 Get Latest And Unread SMS 訊息功能-全部訊息詳情 (最新十條和未讀加上下五條)

		--OP#43131,R7315, SunFinance (OP#43131, 尊華會APPS加入查數功能)
		--@20210315 R#7379 & R#7335, [API+SP] SMS V2 (By AgentCodein) , Filter SMS by AgentCodein

		exec apiGet.FinApp_GetLatestAndUnreadSMSV2 '10000000015857', 0

	*/

	@pAgentCodeIn	VARCHAR(14),
	@pCompNo		INT = 0
)
AS

BEGIN
	SET NOCOUNT ON

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
  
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

	-------------------------------------------------------
	DECLARE @sAgentOrAuthTelList TABLE ( 
		wAgentCodeIn	varchar(14), 
		wType			VARCHAR(50), 
		wTel			VARCHAR(20), 
		wDialCode		VARCHAR(5) ,
		wPhoneNum		VARCHAR(MAX) 
	);

	INSERT INTO	 @sAgentOrAuthTelList
	(
	    wAgentCodeIn,
	    wType,
	    wTel,
	    wDialCode,
		wPhoneNum
	)
	SELECT 
		(CASE WHEN ma.wType = 'AGENT'
			THEN ma. wAgentCodeIn
			WHEN ma.wType = 'AUTH'
			THEN ma.wUpLvlAgentCodeIn END
		) AS wAgentCodeIn,
		ma.wType,
		eust.wTel, 
		eust.wDialCode ,
		('+' + eust.wDialCode + '-' + eust.wTel) AS wPhoneNum
	FROM RollsMary.dbo.mAgent ma 
	INNER JOIN RollsMary.dbo.eUsrSMSTel eust  ON eust.wSMSGrp = 'TEL_GRP_TEL' AND eust.wAgentCodeIn = ma.wAgentCodeIn 
	WHERE ma.wType IN ('AGENT',  'AUTH')
			AND (ma.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
			AND ISNULL(eust.wTel,'') <> ''
			AND ISNULL(eust.wDialCode,'') <> ''
			AND ISNULL(ma.wAgentCodeIn,'') <> ''

	--SELECT * FROM @sAgentOrAuthTelList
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
		Select ed.RowID, ed.wRefRowID, ed.wLang, ed.wSendDateTime, ed.wAgentCodeIn, ed.wTel, ed.wSMSProvider, ed.wSendSMS, 'ROLLSMARY' AS wDB 
		FROM RollsMary.dbo.eSMSDtl ed WITH (nolock)
		INNER JOIN @sAgentOrAuthTelList saoatl ON saoatl.wAgentCodeIn = ed.wAgentCodeIn AND saoatl.wPhoneNum = ed.wTel
		--WHERE wTel = @sSMSTel
		UNION ALL
		Select sd.RowID, sd.wRefRowID, sd.wLang, sd.wSendDateTime, sd.wAgentCodeIn, sd.wTel, sd.wSMSProvider, sd.wSendSMS, 'ROLLSMARY' AS wDB 
		FROM RollsMary.arch.vwSMSDtl sd WITH (nolock) 
		INNER JOIN @sAgentOrAuthTelList saoatl ON saoatl.wAgentCodeIn = sd.wAgentCodeIn AND saoatl.wPhoneNum = sd.wTel
		--WHERE @sUseArchSMS = 'Y' AND  wTel = @sSMSTel
		UNION ALL
        Select sd.RowID, sd.RefRowID AS wRefRowID, sd.Lang AS wLang, sd.SendDateTime AS wSendDateTime, 
			AgentCodeIn AS wAgentCodeIn, Tel AS wTel, SMSProvider AS wSMSProvider, SendSMS AS wSendSMS, 'SUNERP' AS wDB 
		FROM SUNERP.dbo.SMSDtl sd WITH (nolock)
		INNER JOIN @sAgentOrAuthTelList saoatl ON saoatl.wAgentCodeIn = sd.AgentCodeIn AND saoatl.wPhoneNum = sd.Tel
		--WHERE Tel = @sSMSTel	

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
			--us.wSMSGrp AS wSMSGrp,
			--(CASE WHEN sh.wType IN ('SMS_MONTHLYINT','SMS_STORE','SMS_TRANSFER_CENTRE') THEN 9990 ELSE (CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END) END) AS wCompNo,
			(CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END) AS wCompNo,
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
			INNER JOIN @sAgentOrAuthTelList saoatl ON saoatl.wAgentCodeIn = sd.wAgentCodeIn AND saoatl.wPhoneNum = sd.wTel
		WHERE 
			--sd.wTel = @sSMSTel	
			--AND (@pCompNo = 0 OR @pCompNo = sh.wCompNo)
			 (isnull(sd.wSMSProvider,'') !='INT')
			AND (sd.wSendSMS='Y')	  
			AND (isnull(sh.wSendType,'') !='MANAGE')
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
		LEFT JOIN dbo.FinanceAppsSMS fas ON es.wMessageId = fas.MessageId AND es.wSMSType = fas.SMSType AND (('+' + fas.DialCode + '-' + fas.Tel) = es.wTel) --AND fas.DialCode = @pDialCode AND fas.Tel = @pTel
		LEFT JOIN cteUsrSMSGroup cusg ON cusg.wSMSType = es.wSMSType
		WHERE (es.wCompNo = @pCompNo OR ISNULL(@pCompNo, 0) = 0)
		---AND (@pAgentCodeIns = '' OR es.wAgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns))) 

	),cteFirstUnreadMsg AS (
		SELECT TOP 1 * FROM cteAllMsgResult ctamr 
		WHERE ctamr.IsReaded = 'N'
		ORDER BY ctamr.wSendDateTime ASC
	)
	,cteTenMsgByFirstUnread AS (
		SELECT TOP 5 'UNREAD' AS type, * 
		FROM cteAllMsgResult ctamr 
		WHERE ctamr.wSendDateTime < (SELECT TOP 1 wSendDateTime FROM cteFirstUnreadMsg)
		ORDER BY ctamr.wSendDateTime Desc	
		UNION ALL 
		SELECT TOP 1 'UNREAD' AS type, * 
		FROM cteFirstUnreadMsg
		UNION ALL 
		SELECT TOP 5 'UNREAD' AS type, * 
		FROM cteAllMsgResult ctamr 
		WHERE ctamr.wSendDateTime > (SELECT TOP 1 wSendDateTime FROM cteFirstUnreadMsg)
		ORDER BY ctamr.wSendDateTime ASC	
	), cteTOPTenMsgResult AS
	(
		SELECT TOP 10 'LATEST' AS type, * FROM cteAllMsgResult ctamr  ORDER BY ctamr.wSendDateTime DESC
	)
	, cteMsgResult AS
	(
		SELECT * FROM cteTOPTenMsgResult
		UNION ALL 
		SELECT * FROM cteTenMsgByFirstUnread 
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
	WHERE type != (CASE 
					WHEN  (SELECT COUNT(*) FROM cteCombinedResultLst WHERE type = 'LATEST' AND IsReaded = ('Y')) >= 1
					THEN 	'UNREAD' 
					ELSE 
					''
					END ) -- display unread list when first unread msg id no in top 10 msg list
	ORDER BY type ASC, wSendDateTime ASC 

	
	DROP TABLE IF EXISTS #sDataSet_FilterSMSType


END



GO
