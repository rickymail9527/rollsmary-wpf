SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentSMSByTelWithFilterDtl]
(	
	/* 
		Finance Apps 
		2.11 Get Agent SMS By Tel With Filter 訊息功能-訊息內容 (可過濾內容)
	

		exec apiGet.FinApp_GetAgentSMSByTelWithFilterDtl '["10000000015857"]', '852', '91118888', '', '',  N'[""]', N'[]', 0, 1,50
		exec apiGet.FinApp_GetAgentSMSByTelWithFilterDtl  '["10000000015857"]','852', '91118888', '', '',  N'["晨麗", "麗2"]', N'[]', 0, 1,50
	*/
	@pAgentCodeIns	    VARCHAR(MAX) = '[]',
	@pDialCode 		    VARCHAR(5),						        -- Dial Code
	@pTel	  		    VARCHAR(20),					        -- Telephone No. 
	@pFromDate		    DATETIME2(7) = '1900-01-01',			-- 發送時間 由
	@pToDate		    DATETIME2(7) = '9999-12-31',			-- 發送時間 至
	@pMsgKeywords       NVARCHAR(MAX) = N'[]',
	@pFilterJson	    NVARCHAR(MAX) = N'[]',
	@pCompNo			INT = 0,
	@pAppType			VARCHAR(20),
	@pPageNum			INT = 1,
	@pPageSize			INT = 50
)
AS

BEGIN
	SET NOCOUNT ON

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
  
	DECLARE @sCount INT 
	DECLARE @sSMSTel VARCHAR(30) 
	SET @sSMSTel ='+' + @pDialCode +'-'+ @pTel


	--------------------------------------------------------------------------------------------------------------------------------
	
	DECLARE @sResult TABLE (
			[wAgentCodeIn] VARCHAR(14), 
			[wSendDateTime] DATETIME2(7), 
			[wSMSType] VARCHAR(50),  
			[wSMSGrp] VARCHAR(50), 
			[wCompNo] INT, 
			[wMessageId] BIGINT,
			[wCompCName] NVARCHAR(30), 
			[wMessage] NVARCHAR(4000),
			[IsReaded] CHAR(1)
	)

	-- For DBML
	IF 1 = 0 BEGIN
		SELECT * FROM @sResult
	END
	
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
	
	CREATE TABLE #sDataSet_FilterKeywords (
		KeywordId INT IDENTITY(1,1),
		Keyword   NVARCHAR(max)
	)
	DECLARE @sMaxKeywordId INT = 0

	INSERT INTO #sDataSet_FilterKeywords
	(
		Keyword
	)
	SELECT Keywords.value
	FROM OPENJSON(@pMsgKeywords) AS Keywords
	IF @@ROWCOUNT = 0 BEGIN
		INSERT INTO #sDataSet_FilterKeywords (Keyword)
		VALUES                               ('')
	END 
	SELECT @sMaxKeywordId = MAX(KeywordId) FROM #sDataSet_FilterKeywords
	
	--------------------------------------------------------------------------------------------------------------------------------
	
	IF ISNULL(@pFromDate, '') = '' BEGIN
		SET @pFromDate = '1900-01-01'
	END
	IF ISNULL(@pToDate, '') = '' BEGIN
		SET @pToDate = '2100-01-01'
	END
	ELSE IF @pToDate < '9999-12-31' BEGIN
		SET @pToDate = DATEADD(DAY, 1, @pToDate)
	END


	;WITH cteAllMsgResult AS (
		SELECT 
			eSD.wAgentCodeIn, eSD.wSendDateTime, eS.wType AS wSMSType, sFST.wSMSGrp,
			CASE WHEN eS.wType IN ('SMS_TRANSFER_CENTRE') THEN 9990 
				 WHEN eS.wType IN ('SMS_IOUWARN') THEN 9991
				 WHEN eS.wType IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
				 ELSE IIF(ISNULL(eS.wCompNo,0) = 0, 95, eS.wCompNo) 
			END AS wCompNo,
			--(CASE WHEN ISNULL(eS.wCompNo,0) = 0 THEN 95 ELSE eS.wCompNo END) AS wCompNo,
			eS.RowID AS wMessageId,
			mC.wCName AS wCompCName,
			eSM.wMessage
		FROM RollsMary.dbo.eSMSDtl eSD WITH (NOLOCK)
		INNER JOIN RollsMary.dbo.eSMS eS WITH (NOLOCK) ON eSD.wRefRowID = eS.RowID
		INNER JOIN RollsMary.dbo.eSMSMessage eSM WITH (NOLOCK) ON eSM.wRefRowID = eS.RowID AND eSD.wLang = eSM.wLang
		INNER JOIN RollsMary.dbo.mCompany mC WITH (NOLOCK) ON mC.wCompNo = (CASE WHEN ISNULL(eS.wCompNo, 0) = 0 THEN 95 ELSE eS.wCompNo END)
		INNER JOIN #sDataSet_FilterSMSType sFST WITH (NOLOCK) ON eS.wType = sFST.wSMSType
		WHERE eSD.wTel = @sSMSTel 
			AND (ISNULL(eSD.wSMSProvider, '') <> 'INT') 
			AND eSD.wSendSMS = 'Y' 
			AND (@pAgentCodeIns = '' OR eSD.wAgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns))) 
			AND (eSD.wSendDateTime >= @pFromDate) 
			AND (eSD.wSendDateTime < @pToDate)
			AND eS.wType <> 'SMS_ONETIME_PW' --AND wLineGrp = '' 
			AND (ISNULL(eS.wSendType, '') <> 'MANAGE')
			AND (CASE WHEN eS.wType IN ('SMS_TRANSFER_CENTRE') THEN 9990 
						WHEN eS.wType IN ('SMS_IOUWARN') THEN 9991
						WHEN eS.wType IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
						ELSE IIF(ISNULL(eS.wCompNo,0) = 0, 95, eS.wCompNo) 
				END = @pCompNo OR @pCompNo = 0)
		GROUP BY 
			eSD.wAgentCodeIn, eSD.wSendDateTime, eS.wType, sFST.wSMSGrp, eS.wCompNo, eS.RowID, mC.wCName, eSM.wLang, eSM.wMessage
		UNION ALL

		SELECT 
			SD.AgentCodeIn AS wAgentCodeIn, SD.SendDateTime AS wSendDateTime, S.[Type] AS wSMSType, sFST.wSMSGrp,
			CASE WHEN S.[Type] IN ('SMS_TRANSFER_CENTRE') THEN 9990 
				 WHEN S.[Type] IN ('SMS_IOUWARN') THEN 9991
				 WHEN S.[Type] IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
				 WHEN S.[Type] IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT') THEN 9994
				 ELSE IIF(ISNULL(S.CompNo,0) = 0, 95, S.CompNo) 
			END AS wCompNo,
			--(CASE WHEN ISNULL(S.CompNo,0) = 0 THEN 95 ELSE S.CompNo END) AS wCompNo,
			S.RowID AS wMessageId,
			mC.wCName AS wCompCName,
			SM.Message AS wMessage
		FROM SUNERP.dbo.SMSDtl SD WITH (NOLOCK)
		INNER JOIN SUNERP.dbo.SMS S WITH (NOLOCK) ON SD.RefRowID = S.RowID
		INNER JOIN SUNERP.dbo.SMSMessage SM WITH (NOLOCK) ON SM.RefRowID = S.RowID AND SD.Lang = SM.Lang
		INNER JOIN RollsMary.dbo.mCompany mC WITH (NOLOCK) ON mC.wCompNo = (CASE WHEN ISNULL(S.CompNo,0) = 0 THEN 95 ELSE S.CompNo END)
		INNER JOIN #sDataSet_FilterSMSType sFST WITH (NOLOCK) ON S.[Type] = sFST.wSMSType
		WHERE SD.Tel = @sSMSTel 
			AND (ISNULL(SD.SMSProvider, '') <> 'INT') 
			AND SD.SendSMS = 'Y' 
		    AND (@pAgentCodeIns = '' OR SD.AgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns)))
			AND (SD.SendDateTime >= @pFromDate) 
			AND (SD.SendDateTime < @pToDate)
			AND S.[Type] <> 'SMS_ONETIME_PW' --AND wLineGrp = '' 
			AND (ISNULL(S.SendType, '') <> 'MANAGE')
			AND  (CASE WHEN S.[Type] IN ('SMS_TRANSFER_CENTRE') THEN 9990 
						WHEN S.[Type] IN ('SMS_IOUWARN') THEN 9991
						WHEN S.[Type] IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
						WHEN S.[Type] IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT') THEN 9994
						ELSE IIF(ISNULL(S.CompNo,0) = 0, 95, S.CompNo) 
				END = @pCompNo OR @pCompNo = 0)
			AND (@pAppType = 'INTERNATIONAL' OR S.[Type] NOT IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT'))
		GROUP BY 
			SD.AgentCodeIn, SD.SendDateTime, S.[Type], sFST.wSMSGrp, S.CompNo, S.RowID, mC.wCName, SM.Lang, SM.[Message]
	),
	cteFilteredMsgResult AS 
	(
		SELECT 
			F.KeywordId, cAMR.*
		FROM cteAllMsgResult cAMR
		INNER JOIN #sDataSet_FilterKeywords F ON cAMR.wMessage LIKE '%' + F.Keyword +'%' AND F.KeywordId = 1
		UNION ALL
		SELECT 
			F.KeywordId,
			CTE.wAgentCodeIn, 
			CTE.wSendDateTime, 
			CTE.wSMSType, 
			CTE.wSMSGrp, 
			CTE.wCompNo, 
			CTE.wMessageId, 
			CTE.wCompCName, 
			CTE.wMessage
		FROM cteFilteredMsgResult AS CTE
		INNER JOIN #sDataSet_FilterKeywords F ON CTE.wMessage LIKE '%' + F.Keyword +'%' AND F.KeywordId = (CTE.KeywordId + 1)
	)
	SELECT
		wAgentCodeIn,
		wSendDateTime,
		wSMSType,
		wSMSGrp,
		wCompNo,
		wMessageId,
		wCompCName,
		wMessage,
		(CASE 
			WHEN ISNULL(FAS.IsReaded, '') = '' THEN 'Y' 
			ELSE fas.IsReaded 
		END) AS IsReaded
	INTO #sDataSet_FilteredMsg
	FROM cteFilteredMsgResult cFMR
	LEFT JOIN dbo.FinanceAppsSMS FAS ON cFMR.wMessageId = FAS.MessageId AND cFMR.wSMSType = FAS.SMSType AND fas.DialCode = @pDialCode AND fas.Tel = @pTel
	WHERE KeywordId = @sMaxKeywordId

	--------------------------------------------------------------------------------------------------------------------------------

	INSERT @sResult
	(
		wAgentCodeIn,
		wSendDateTime,
		wSMSType,
		wSMSGrp,
		wCompNo,
		wMessageId,
		wCompCName,
		wMessage,
		IsReaded
	)
	SELECT 
			wAgentCodeIn, 
			wSendDateTime, 
			wSMSType, 
			wSMSGrp, 
			wCompNo, 
			wMessageId, 
			wCompCName, 
			wMessage,
			IsReaded
	FROM (
		SELECT  r.wAgentCodeIn, 
				r.wSendDateTime, 
				r.wSMSType, 
				r.wSMSGrp, 
				r.wCompNo, 
				r.wMessageId, 
				r.wCompCName, 
				r.wMessage,
				ROW_NUMBER() OVER(
					PARTITION BY wCompNo
					ORDER BY wSendDateTime DESC
				) AS rn,
				(CASE 
					WHEN ISNULL(fas.IsReaded,'') = '' THEN 'Y' 
					ELSE fas.IsReaded 
				END) AS IsReaded
		FROM #sDataSet_FilteredMsg r 
		LEFT JOIN dbo.FinanceAppsSMS fas ON r.wMessageId = fas.MessageId AND r.wSMSType = fas.SMSType AND (('+' + fas.DialCode + '-' + fas.Tel) = @pTel OR fas.Tel = @pTel)
		GROUP BY wAgentCodeIn, 
				wSendDateTime, 
				wSMSType, 
				wSMSGrp, 
				wCompNo, 
				wMessageId, 
				wCompCName, 
				wMessage,
				(CASE 
					WHEN ISNULL(fas.IsReaded,'') = '' THEN 'Y' 
					ELSE fas.IsReaded 
				END)
	) a


	SELECT * FROM (
		SELECT * FROM @sResult r
		ORDER BY r.wSendDateTime DESC
			OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY  
	) AS Result
	ORDER BY Result.wSendDateTime DESC
	OPTION (RECOMPILE);

	DROP TABLE IF EXISTS #sDataSet_FilterSMSGrp
	DROP TABLE IF EXISTS #sDataSet_FilterKeywords
	DROP TABLE IF EXISTS #sDataSet_FilterSMSType
	DROP TABLE IF EXISTS #sDataSet_FilteredMsg
	DROP TABLE IF EXISTS #sDataSet_FilterCompNo
	

END

GO
