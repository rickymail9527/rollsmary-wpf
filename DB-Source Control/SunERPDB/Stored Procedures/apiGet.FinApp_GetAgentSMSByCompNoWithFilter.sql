SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentSMSByCompNoWithFilter]
(
		@pAgentCodeIns	    VARCHAR(MAX) = '[]',
		@pTel	  			VARCHAR(20),			
		@pCompNo			INT,					--公司編號

		@pFromDate		    DATETIME2(7) = '1900-01-01',	-- 發送時間 由
		@pToDate		    DATETIME2(7) = '9999-12-31',	-- 發送時間 至
		@pMsgKeywords       NVARCHAR(max) = '[]',
		@pFilterJson	    NVARCHAR(max) = '[]',
		@pAppType			VARCHAR(20),
		@pPageNum			INT = 1,
		@pPageSize			INT = 50
	/*
	   Finance App
	   2.3 Get Agent SMS By CompNo With Filter 訊息功能-訊息詳情  (可過濾內容)

		EXEC [apiGet].[FinApp_GetAgentSMSByCompNoWithFilter]  '["1000010016"]', '+853-66663300', 90, NULL, NULL,N'[]', N'[]', 1, 9999
		EXEC [apiGet].[FinApp_GetAgentSMSByCompNoWithFilter]  '["1000010016"]', '+853-62290222', 10, NULL, NULL,N'[]', N'[]', 1, 9999

		EXEC [apiGet].[FinApp_GetAgentSMSByCompNoWithFilter]  '', '+853-66660000', 10, NULL, NULL,N'[]', N'[{"smsGrp":"SMS_GRP_AGENTUPD"},{"smsGrp":"SMS_GRP_ACCOUNT"},
								{"smsGrp":"SMS_GRP_IOU"},{"smsGrp":"SMS_GRP_OTHER"},{"smsGrp":"SMS_GRP_PROMO"},{"smsGrp":"SMS_GRP_EXPENSE"},{"smsGrp":"SMS_GRP_COMMISSION"},
								{"smsGrp":"SMS_GRP_STORE"},{"smsGrp":"SMS_GRP_ROLLING"}]', 1, 10

		EXEC [apiGet].[FinApp_GetAgentSMSByCompNoWithFilter]  '', '+853-66660000', 10, NULL, NULL,N'[]', N'[]', 1, 10

	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	( 
		RowID			BIGINT,
		wAgentCodeIn	VARCHAR(14), 
		wTel			VARCHAR(500), 
		wCompNo			INT,
		wMessage		NVARCHAR(4000), 
		wMessageID		VARCHAR(14), 
		wSendDateTime	DATETIME2(7),
		wType			VARCHAR(50),
		wDesc			NVARCHAR(50),
		IsReaded        CHAR(1)
	);

	/* dbml */
	IF 1 =0 BEGIN
		SELECT * FROM @sRtnLst
	--RETURN
	END
	/* dbml */
	 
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

	SELECT DISTINCT 
		smsGrp
	INTO #sDataSet_FilterSMSGrp
	FROM OPENJSON(@pFilterJson) 
	WITH (
		smsGrp	varchar(50)
	)
	IF @@ROWCOUNT > 0 BEGIN
		DELETE FROM #sDataSet_FilterSMSType 
		WHERE wSMSGrp NOT IN (
			SELECT DISTINCT smsGrp FROM #sDataSet_FilterSMSGrp
		)
	END

	--------------------------------------------------------------------------------------------------------------------------------

	DECLARE @sDateTime VARCHAR(20),
			@sUseArchSMS VARCHAR(1);							

	SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
	EXEC RollsMary.spq.GetUseArch @pTable =    'eSMS',   -- varchar(50)
		                          @pDateTime = @sDateTime, -- varchar(20)
								  @pUseArch =  @sUseArchSMS OUTPUT;	--varchar(1)

	--------------------------------------------------------------------------------------------------------------------------------
	
	DECLARE @sFilter TABLE (
		KeywordId INT IDENTITY(1,1),
		Keyword   NVARCHAR(max)
	)

	INSERT INTO @sFilter
	(
	    Keyword
	)
	SELECT Keywords.value
	FROM OPENJSON(@pMsgKeywords) AS Keywords
	IF @@ROWCOUNT = 0 BEGIN
		INSERT INTO @sFilter (Keyword)
		VALUES               ('')
	END 

	--------------------------------------------------------------------------------------------------------------------------------
	
	IF @pToDate IS NULL BEGIN
		SET @pToDate = '9999-12-31'
	END
	ELSE IF @pToDate < '9999-12-31' BEGIN
		SET @pToDate = DATEADD(DAY, 1, @pToDate)
	END

	;WITH cteAllSMS AS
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
		UNION ALL
		Select RowID, wRefRowID, wLang, wSendDateTime, wAgentCodeIn, wTel, wSMSProvider, wSendSMS, 'ROLLSMARY' AS wDB from RollsMary.arch.vwSMSDtl WITH (nolock) WHERE @sUseArchSMS = 'Y'
		UNION ALL
        Select RowID, RefRowID AS wRefRowID, Lang AS wLang, SendDateTime AS wSendDateTime, 
			AgentCodeIn AS wAgentCodeIn, Tel AS wTel, SMSProvider AS wSMSProvider, SendSMS AS wSendSMS, 'SUNERP' AS wDB from SUNERP.dbo.SMSDtl WITH (nolock)
	),
	cteSMSMessage AS 
	(
		SELECT esm.RowID, esm.wRefRowID, esm.wLang, esm.wMessage, 'ROLLSMARY' AS wDB FROM RollsMary.dbo.eSMSMessage esm
		UNION ALL
		SELECT sm.RowID, sm.RefRowID AS wRefRowID, sm.Lang AS wLang, sm.[Message] AS wMessage, 'SUNERP' AS wDB FROM SUNERP.dbo.SMSMessage sm
	),
	cteAllSMSMessages AS 
	(
		SELECT  
			sd.wAgentCodeIn,
			sd.wSendDateTime AS wSendDateTime,
			sh.wType AS wSMSType,
			CASE WHEN sh.wType IN ('SMS_TRANSFER_CENTRE') THEN 9990 
				 WHEN sh.wType IN ('SMS_IOUWARN') THEN 9991
				 WHEN sh.wType IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
				 WHEN sh.wType IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT') THEN 9994
				 ELSE IIF(ISNULL(sh.wCompNo,0) = 0, 95, sh.wCompNo) 
			END AS wCompNo,
			--(CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END) AS wCompNo,
			sh.RowID AS wMessageId,
			c.wCName AS wCompCName,
			esm.wMessage AS wMessage,
			sd.wTel
		FROM 
			cteAllSMS sh WITH (NOLOCK)
			INNER JOIN cteAllSMSDtl sd WITH (NOLOCK) ON sh.RowID =sd.wRefRowID AND sd.wDB = sh.wDB
			INNER JOIN cteSMSMessage esm ON sh.RowID = esm.wRefRowID AND sd.wLang = esm.wLang AND esm.wDB = sd.wDB
			INNER JOIN RollsMary.dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = (CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END)		
			INNER JOIN #sDataSet_FilterSMSType sFST WITH (NOLOCK) ON sh.wType = sFST.wSMSType
		WHERE 
			sd.wTel = @pTel	
			--AND (@pCompNo = 0 OR @pCompNo = sh.wCompNo)
			AND (ISNULL(sd.wSMSProvider,'') <> 'INT')
			AND (sd.wSendSMS = 'Y')	  
			AND (ISNULL(sh.wSendType,'') <> 'MANAGE')
			AND (@pAppType = 'INTERNATIONAL' OR sh.wType NOT IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT'))
		GROUP BY sd.wAgentCodeIn, sd.wSendDateTime, sh.wType,  sh.wCompNo, sh.RowID, c.wCName, esm.wLang, esm.wMessage, sd.wTel
	), 
	cteUsrSMSGroup AS (
		SELECT DISTINCT 
			sdt.DisplayType AS wSMSType, sdt.Title AS wDesc
		FROM SUNERP.dbo.SMSDisplayType sdt
	), 
	cteFilteredSMSMessages AS (
		SELECT 
			F.KeywordId, es.*
		FROM cteAllSMSMessages es
		INNER JOIN @sFilter F ON es.wMessage LIKE '%' + F.Keyword +'%' AND F.KeywordId = 1
		UNION ALL 
		SELECT 
			F.KeywordId,
			CTE.wAgentCodeIn,
			CTE.wSendDateTime,
			CTE.wSMSType,
			CTE.wCompNo,
			CTE.wMessageId,
			CTE.wCompCName,
			CTE.wMessage,
			CTE.wTel
		FROM cteFilteredSMSMessages AS CTE
		INNER JOIN @sFilter F ON CTE.wMessage LIKE '%' + F.Keyword +'%' AND F.KeywordId = (CTE.KeywordId + 1)
	)

	INSERT @sRtnLst
	(
		RowID,
		wAgentCodeIn,
		wTel,
		wCompNo,
		wMessage,
		wMessageID,
		wSendDateTime,
		wType,
		wDesc,
		IsReaded
	)
	SELECT 
		ROW_NUMBER() OVER (ORDER BY es.wSendDateTime DESC) AS RowID, 
		es.wAgentCodeIn,
		es.wTel,
		es.wCompNo,
		es.wMessage,
		es.wMessageId,
		es.wSendDateTime,
		es.wSMSType,
		mUSG.wDesc,
		(CASE 
			WHEN ISNULL(fas.IsReaded,'') = '' THEN 'Y' 
			ELSE fas.IsReaded 
		END) AS IsReaded
	FROM cteFilteredSMSMessages es
	LEFT JOIN cteUsrSMSGroup mUSG ON es.wSMSType = mUSG.wSMSType
	LEFT JOIN dbo.FinanceAppsSMS fas ON es.wMessageId = fas.MessageId AND es.wSMSType = fas.SMSType AND (('+' + fas.DialCode + '-' + fas.Tel) = @pTel OR fas.Tel = @pTel)
	WHERE (@pAgentCodeIns = '' OR es.wAgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns)))
			AND (es.wTel = @pTel OR @pTel IS NULL)
			AND (es.wCompNo = @pCompNo OR @pCompNo IS NULL)
			AND	(ISNULL(@pFromDate, '') = ''  OR  @pFromDate <= es.wSendDateTime) 
			AND (ISNULL(@pToDate, '') = '' OR @pToDate > es.wSendDateTime)
			AND es.KeywordId IN (SELECT MAX(KeywordId) FROM @sFilter)

	--------------------------------------------------------------------------------------------------------------------------------

	--IF ((SELECT COUNT(smsGrp) FROM #sDataSet_FiterSMSGrp) > 0)
	--BEGIN
	--	SELECT * FROM (
	--		SELECT * FROM @sRtnLst r
	--			INNER JOIN #sDataSet_FiterSMSGrp sfsg ON r.wType = sfsg.smsGrp
	--		ORDER BY r.wSendDateTime DESC
	--			OFFSET @pPageSize * (@pPageNum - 1) ROWS
	--		FETCH NEXT @pPageSize ROWS ONLY    
	--	) AS Result
	--	ORDER BY Result.wSendDateTime
	--	OPTION (RECOMPILE);
	--END
	--IF ((SELECT COUNT(wSMSType) FROM #sDataSet_FilterSMSType) > 0)
	--BEGIN
	--	SELECT * FROM (
	--		SELECT * FROM @sRtnLst r
	--			INNER JOIN #sDataSet_FilterSMSType sfsg ON r.wType = sfsg.wSMSType
	--		ORDER BY r.wSendDateTime DESC
	--			OFFSET @pPageSize * (@pPageNum - 1) ROWS
	--		FETCH NEXT @pPageSize ROWS ONLY    
	--	) AS Result
	--	ORDER BY Result.wSendDateTime
	--	OPTION (RECOMPILE);
	--END
	--ELSE BEGIN
		SELECT * FROM (
			SELECT * FROM @sRtnLst r
			ORDER BY r.wSendDateTime DESC
				OFFSET @pPageSize * (@pPageNum - 1) ROWS
			FETCH NEXT @pPageSize ROWS ONLY  
		) AS Result
		ORDER BY Result.wSendDateTime
		OPTION (RECOMPILE);
	--END

	--IF object_id('tempdb..#sDataSet_FiterSMSGrp') IS NOT NULL
	--	DROP TABLE #sDataSet_FiterSMSGrp
	IF object_id('tempdb..#sDataSet_FilterSMSType') IS NOT NULL
		DROP TABLE IF EXISTS #sDataSet_FilterSMSType

	--------------------------------------------------------------------------------------------------------------------------------

END

GO
