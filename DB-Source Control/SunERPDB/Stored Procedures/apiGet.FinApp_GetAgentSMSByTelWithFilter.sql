SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentSMSByTelWithFilter]
(	
	/* 
		Finance Apps 
		2.2 Get Agent SMS By Tel With Filter 訊息功能-訊息內容 (可過濾內容)
		exec apiGet.FinApp_GetAgentSMSByTelWithFilter '["10000000015857"]', '852', '91118888', '', '', 100, N'["晨麗", "麗2"]', N'[]', N'[{"compNo":34}]'
	*/
	@pAgentCodeIns	    VARCHAR(MAX) = '[]',
	@pDialCode 		    VARCHAR(5),						        -- Dial Code
	@pTel	  		    VARCHAR(20),					        -- Telephone No. 
	@pFromDate		    DATETIME2(7) = '1900-01-01',			-- 發送時間 由
	@pToDate		    DATETIME2(7) = '9999-12-31',			-- 發送時間 至
	@pTop			    INT = 50,
	@pMsgKeywords       NVARCHAR(MAX) = N'[]',
	@pFilterJson	    NVARCHAR(MAX) = N'[]',
	@pCompanyFilterJson NVARCHAR(MAX) = N'[]'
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

	SELECT DISTINCT
		wCompNo,
		wCName
	INTO #sDataSet_FilterCompNo
	FROM RollsMary.dbo.mCompany mC WITH (NOLOCK)
	
	SELECT DISTINCT 
		compNo
	INTO #sDataSet_FilterCompNoList
	FROM OPENJSON(@pCompanyFilterJson) 
	WITH (
		compNo	INT
	) 
	IF @@ROWCOUNT > 0 BEGIN
		DELETE FROM #sDataSet_FilterCompNo 
		WHERE wCompNo NOT IN (
			SELECT DISTINCT compNo FROM #sDataSet_FilterCompNoList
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

	/* pUseArch NOT used
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchSMS VARCHAR(1);							

	SET @sTable = 'eSMS';
	--SET @sDateTime = ISNULL(@pFromDate, '1900-01-01');
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
									@pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSMS OUTPUT;	--varchar(1)
	*/

	;WITH cteAllMsgResult AS (
		SELECT 
			/*
			eSD.RowID, eSD.wRefRowID, eSD.wLang, eSD.wSendDateTime, eSD.wAgentCodeIn, eSD.wTel, eSD.wSMSProvider, eSD.wSendSMS,
			eS.RowID, eS.wType, eS.wCompNo, eS.wSendType,
			eSM.wLang, eSM.wMessage
			*/
			eSD.wAgentCodeIn, eSD.wSendDateTime, eS.wType AS wSMSType, sFST.wSMSGrp,
			--(CASE WHEN eS.wType IN ('SMS_MONTHLYINT','SMS_STORE','SMS_TRANSFER_CENTRE') THEN 9990 ELSE (CASE WHEN ISNULL(eS.wCompNo,0) = 0 THEN 95 ELSE eS.wCompNo END) END) AS wCompNo,
			(CASE WHEN ISNULL(eS.wCompNo,0) = 0 THEN 95 ELSE eS.wCompNo END) AS wCompNo,
			eS.RowID AS wMessageId,
			--(CASE WHEN eS.wType IN ('SMS_MONTHLYINT','SMS_STORE','SMS_TRANSFER_CENTRE') THEN N'戶口理財' ELSE mC.wCName END) AS wCompCName,
			mC.wCName AS wCompCName,
			eSM.wMessage
		FROM RollsMary.dbo.eSMSDtl eSD WITH (NOLOCK)
		INNER JOIN RollsMary.dbo.eSMS eS WITH (NOLOCK) ON eSD.wRefRowID = eS.RowID
		INNER JOIN RollsMary.dbo.eSMSMessage eSM WITH (NOLOCK) ON eSM.wRefRowID = eS.RowID AND eSD.wLang = eSM.wLang
		INNER JOIN #sDataSet_FilterCompNo mC WITH (NOLOCK) ON mC.wCompNo = (CASE WHEN ISNULL(eS.wCompNo, 0) = 0 THEN 95 ELSE eS.wCompNo END)
		INNER JOIN #sDataSet_FilterSMSType sFST WITH (NOLOCK) ON eS.wType = sFST.wSMSType
		WHERE eSD.wTel = @sSMSTel 
		AND (ISNULL(eSD.wSMSProvider, '') <> 'INT') 
		AND eSD.wSendSMS = 'Y' 
		AND (@pAgentCodeIns = '' OR eSD.wAgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns))) 
		AND (eSD.wSendDateTime >= @pFromDate) 
		AND (eSD.wSendDateTime < @pToDate)
		AND eS.wType <> 'SMS_ONETIME_PW' --AND wLineGrp = '' 
		AND (ISNULL(eS.wSendType, '') <> 'MANAGE')
		GROUP BY 
			eSD.wAgentCodeIn, eSD.wSendDateTime, eS.wType, sFST.wSMSGrp, eS.wCompNo, eS.RowID, mC.wCName, eSM.wLang, eSM.wMessage
		UNION ALL

		SELECT 
			/*
			eSD.RowID, eSD.wRefRowID, eSD.wLang, eSD.wSendDateTime, eSD.wAgentCodeIn, eSD.wTel, eSD.wSMSProvider, eSD.wSendSMS,
			eS.RowID, eS.wType, eS.wCompNo, eS.wSendType,
			eSM.wLang, eSM.wMessage
			*/
			SD.AgentCodeIn AS wAgentCodeIn, SD.SendDateTime AS wSendDateTime, S.[Type] AS wSMSType, sFST.wSMSGrp,
			--(CASE WHEN S.[Type] IN ('SMS_MONTHLYINT','SMS_STORE','SMS_TRANSFER_CENTRE') THEN 9990 ELSE (CASE WHEN ISNULL(S.CompNo,0) = 0 THEN 95 ELSE S.CompNo END) END) AS wCompNo,
			(CASE WHEN ISNULL(S.CompNo,0) = 0 THEN 95 ELSE S.CompNo END) AS wCompNo,
			S.RowID AS wMessageId,
			--(CASE WHEN S.[Type] IN ('SMS_MONTHLYINT','SMS_STORE','SMS_TRANSFER_CENTRE') THEN N'戶口理財' ELSE mC.wCName END) AS wCompCName,
			mC.wCName AS wCompCName,
			SM.Message AS wMessage
		FROM SUNERP.dbo.SMSDtl SD WITH (NOLOCK)
		INNER JOIN SUNERP.dbo.SMS S WITH (NOLOCK) ON SD.RefRowID = S.RowID
		INNER JOIN SUNERP.dbo.SMSMessage SM WITH (NOLOCK) ON SM.RefRowID = S.RowID AND SD.Lang = SM.Lang
		INNER JOIN #sDataSet_FilterCompNo mC WITH (NOLOCK) ON mC.wCompNo = (CASE WHEN ISNULL(S.CompNo,0) = 0 THEN 95 ELSE S.CompNo END)
		INNER JOIN #sDataSet_FilterSMSType sFST WITH (NOLOCK) ON S.[Type] = sFST.wSMSType
		WHERE SD.Tel = @sSMSTel 
		AND (ISNULL(SD.SMSProvider, '') <> 'INT') 
		AND SD.SendSMS = 'Y' 
		AND (@pAgentCodeIns = '' OR SD.AgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns)))
		AND (SD.SendDateTime >= @pFromDate) 
		AND (SD.SendDateTime < @pToDate)
		AND S.[Type] <> 'SMS_ONETIME_PW' --AND wLineGrp = '' 
		AND (ISNULL(S.SendType, '') <> 'MANAGE')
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
	), cteUsrSMSGroup AS (
		SELECT DISTINCT 
			sdt.DisplayType AS wSMSType, sdt.Title AS wDesc
		FROM SUNERP.dbo.SMSDisplayType sdt
	)
	SELECT
		wAgentCodeIn,
		wSendDateTime,
		cFMR.wSMSType,
		mUSG.wDesc AS wSMSTypeName,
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
	LEFT JOIN cteUsrSMSGroup mUSG ON cFMR.wSMSType = mUSG.wSMSType
	LEFT JOIN dbo.FinanceAppsSMS FAS ON cFMR.wMessageId = FAS.MessageId AND cFMR.wSMSType = FAS.SMSType AND fas.DialCode = @pDialCode AND fas.Tel = @pTel
	WHERE KeywordId = @sMaxKeywordId

	--------------------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #sDataSet_UnreadMsgComp (
		CompNo			INT,
		unreadCount		INT
	)

	INSERT INTO #sDataSet_UnreadMsgComp
	(
	    CompNo,
		unreadCount		
	)
	SELECT fas.CompNo, COUNT(1)
	FROM SUNERP.dbo.FinanceAppsSMS fas
	INNER JOIN #sDataSet_FilterSMSType sFST WITH (NOLOCK) ON fas.SMSType = sFST.wSMSType
	WHERE fas.IsReaded = 'N' 
		AND fas.DialCode = @pDialCode 
		AND fas.Tel = @pTel
		AND (@pAgentCodeIns = '' OR fas.AgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns)))
	GROUP BY fas.CompNo 
	--------------------------------------------------------------------------------------------------------------------------------

	INSERT @sResult
	(
		wAgentCodeIn,
		wSendDateTime,
		wSMSType,
		wSMSTypeName,
		wSMSGrp,
		wCompNo,
		wMessageId,
		wCompCName,
		wMessage,
		wCompMsgCount,
		wUnreadMsgCount
	)
	SELECT TOP(@pTop)
			wAgentCodeIn, 
			wSendDateTime, 
			wSMSType, 
			wSMSTypeName AS wSMSTypeName, 
			wSMSGrp, 
			wCompNo, 
			wMessageId, 
			wCompCName, 
			wMessage,
			wCompMsgCount,
			wUnreadMsgCount
	FROM (
		SELECT  r.wAgentCodeIn, 
				r.wSendDateTime, 
				r.wSMSType, 
				r.wSMSTypeName,
				r.wSMSGrp, 
				r.wCompNo, 
				r.wMessageId, 
				r.wCompCName, 
				r.wMessage,
				ROW_NUMBER() OVER(
					PARTITION BY wCompNo
					ORDER BY wSendDateTime DESC
				) AS rn,
				(SELECT COUNT(1) FROM #sDataSet_FilteredMsg ctr WHERE ctr.wCompNo = r.wCompNo) AS wCompMsgCount,
				ISNULL(sdsum.unreadCount,0) AS wUnreadMsgCount
				--(SELECT COUNT(1) FROM #sDataSet_FilteredMsg ctr WHERE ctr.wCompNo = r.wCompNo AND ctr.IsReaded = 'N') AS wUnreadMsgCount
		FROM #sDataSet_FilteredMsg r 
		LEFT JOIN #sDataSet_UnreadMsgComp sdsum ON sdsum.CompNo = r.wCompNo
		GROUP BY wAgentCodeIn, 
				wSendDateTime, 
				wSMSType, 
				wSMSGrp, 
				wCompNo, 
				wMessageId, 
				wCompCName, 
				wMessage,
				sdsum.unreadCount,
				r.wSMSTypeName
	) a
	WHERE rn = 1

	SELECT * FROM @sResult ORDER BY wSendDateTime DESC

	DROP TABLE IF EXISTS #sDataSet_FilterSMSGrp
	DROP TABLE IF EXISTS #sDataSet_FilterKeywords
	DROP TABLE IF EXISTS #sDataSet_FilterSMSType
	DROP TABLE IF EXISTS #sDataSet_FilteredMsg
	DROP TABLE IF EXISTS #sDataSet_FilterCompNo
	DROP TABLE IF EXISTS #sDataSet_FilterCompNoList
	DROP TABLE IF EXISTS #sDataSet_UnreadMsgComp
	

END
GO
