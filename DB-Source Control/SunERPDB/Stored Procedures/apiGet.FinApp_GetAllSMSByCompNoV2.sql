SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAllSMSByCompNoV2]
(
	
		@pAgentCodeIn		VARCHAR(14), 
		
		@pCompNo				INT,					--公司編號

		@pTop					INT = 50,
		@pStartDate				DATETIME2(7) = '1900-01-01 00:00:00.0000000',
		@pEndDate				DATETIME2(7) = '9999-12-31 23:59:59.9999999',
		@pStartDateMin			CHAR(1) = 'N',
		@pEndDateMax			CHAR(1) = 'N'


	/*
		Finance App
		2.7 Get All SMS By CompNo 訊息功能-全部訊息詳情

		--OP#43131,R7315, SunFinance (OP#43131, 尊華會APPS加入查數功能)
		--20210315 R#7379 & R#7335, [API+SP] SMS V2 (By AgentCodein) , Filter SMS by AgentCodein

		EXEC [apiGet].[FinApp_GetAllSMSByCompNoV2] '1000010016', 10
		EXEC [apiGet].[FinApp_GetAllSMSByCompNoV2] '10000000015857', 10,1000
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF (@pStartDateMin = 'Y')
	BEGIN
		SET @pStartDate = '1900-01-01 00:00:00.0000000';
	END


	IF (@pEndDateMax = 'Y')
	BEGIN
		SET @pEndDate = '9999-12-31 23:59:59.9999999';
	END

	
	DECLARE @result AS TABLE (
		wSendDateTime	DATETIME2(7),
		wSMSType		VARCHAR(50) NOT NULL,
		wSMSGrp			VARCHAR(50) NOT NULL,
		wCompNo			INT,
		wMessageId		BIGINT NOT NULL,
		wCompCName		NVARCHAR(10),
		wMessage		NVARCHAR(4000),
		wDesc			NVARCHAR(50),
		wIsReaded		NVARCHAR(1)
	)

	IF 1 = 0 BEGIN
		SELECT * FROM @result r
		RETURN
	END
	-------------------------------------------------------
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchSMS VARCHAR(1);							

	SET @sTable = 'eSMS';
	SET @sDateTime = ISNULL(@pStartDate, '1900-01-01');
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchSMS OUTPUT;	--varchar(1)
	-------------------------------------------------------
	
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

	-------------------------------------------------------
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
		SELECT
			sd.wAgentCodeIn,
			sd.wSendDateTime AS wSendDateTime,
			sh.wType AS wSMSType,
			sFST.wSMSGrp AS wSMSGrp,
			(CASE WHEN ISNULL(sh.wCompNo,0) = 0 THEN 95 ELSE sh.wCompNo END)  AS wCompNo,
			sh.RowID AS wMessageId,
			c.wCName AS wCompCName,
			esm.RowID,
            esm.wRefRowID,
            esm.wDB	,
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
			--sd.wTel = @pTel	
			--AND (@pCompNo = 0 OR @pCompNo = sh.wCompNo)
			 (isnull(sd.wSMSProvider,'') !='INT')
			AND (sd.wSendSMS='Y')	  
			AND (isnull(sh.wSendType,'') !='MANAGE')
		GROUP BY sd.wAgentCodeIn, sd.wSendDateTime, sh.wType, sFST.wSMSGrp, sh.wCompNo, sh.RowID, c.wCName, esm.wLang, esm.RowID,esm.wRefRowID,esm.wDB	, sd.wTel
		--ORDER BY sd.wSendDateTime DESC
	),cteUsrSMSGroup AS 
	(
		--SELECT distinct wSMSType, wDesc
		--FROM RollsMary.dbo.mUsrSMSGroup
		--WHERE wDesc NOT LIKE '%?%' AND (@pCompNo = 0 OR @pCompNo = wCompNo)
		--GROUP BY wSMSType, wDesc

		SELECT DISTINCT sdt.DisplayType AS wSMSType, sdt.Title AS wDesc
		FROM SUNERP.dbo.SMSDisplayType sdt
	)
	INSERT @result
	(
	    wSendDateTime,
	    wSMSType,
	    wSMSGrp,
	    wCompNo,
	    wMessageId,
	    wCompCName,
	    wMessage,
		wDesc,
		wIsReaded
	)
	SELECT TOP (@pTop)
           ISNULL(casm.wSendDateTime,''),
           ISNULL(casm.wSMSType,''),
           ISNULL(casm.wSMSGrp,''),
           ISNULL(casm.wCompNo,''),
           ISNULL(casm.wMessageId,''),
           ISNULL(casm.wCompCName,''),
           ISNULL(esm.wMessage,''),
		   ISNULL(cusg.wDesc,''),
		   (CASE 
				WHEN ISNULL(fas.IsReaded,'') = '' THEN 'Y' 
				ELSE fas.IsReaded 
			END) AS IsReaded
	FROM cteAllSMSMessages casm
	LEFT JOIN cteUsrSMSGroup cusg ON cusg.wSMSType = casm.wSMSType
	LEFT JOIN dbo.FinanceAppsSMS fas ON casm.wMessageId = fas.MessageId
			AND casm.wSMSType = fas.SMSType 
			AND (('+' + fas.DialCode + '-' + fas.Tel) = casm.wTel)
		--	AND (('+' + fas.DialCode + '-' + fas.Tel) = @pTel OR fas.Tel = @pTel)
	LEFT JOIN (SELECT esm.RowID,esm.wRefRowID,esm.wMessage, 'ROLLSMARY' AS wDB FROM RollsMary.dbo.eSMSMessage esm
				UNION ALL
				SELECT sm.RowID,sm.RefRowID AS wRefRowID,sm.[Message] AS wMessage, 'SUNERP' AS wDB FROM SUNERP.dbo.SMSMessage sm
			  ) esm ON esm.wDB = casm.wDB AND esm.wRefRowID = casm.wRefRowID AND esm.RowID = casm.RowID
	WHERE (casm.wSendDateTime < @pStartDate OR @pStartDate ='1900-01-01 00:00:00.0000000')
		AND (casm.wSendDateTime > @pEndDate OR @pEndDate ='9999-12-31 23:59:59.9999999')	
		AND (@pCompNo = 0 OR @pCompNo = casm.wCompNo)
	--	AND (@pAgentCodeIns = '' OR casm.wAgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns)))
	ORDER BY
		CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate ='9999-12-31 23:59:59.9999999'  THEN casm.wSendDateTime END DESC,
		CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate <> '9999-12-31 23:59:59.9999999' THEN casm.wSendDateTime END ASC,
		CASE WHEN @pEndDate ='9999-12-31 23:59:59.9999999' AND @pStartDate <> '1900-01-01 00:00:00.0000000' THEN casm.wSendDateTime END DESC,
		CASE WHEN @pStartDate <> '1900-01-01 00:00:00.0000000' AND @pEndDate <>'9999-12-31 23:59:59.9999999'  THEN casm.wSendDateTime END DESC
	-------------------------------------------------------
	SELECT  * FROM @result r ORDER BY r.wSendDateTime ASC	
	
	DROP TABLE IF EXISTS #sDataSet_FilterSMSType

END

GO
