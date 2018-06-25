SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****35- mForeignTour ****/
CREATE PROCEDURE [spa].[SetForeignTour]
(
	@pTourNo				VARCHAR(20),		--團Number
	@pTourType				VARCHAR(10),		--外地團 FOREIGN / 本地團 LOCAL
	@pGameSite				varchar(30),				--場地 200,203,204…
	@pAgentCodeIn			VARCHAR(14),		
	@pStartDate				DATETIME2(7),		--起程日期
	@pTourRemark			NVARCHAR(1000),		--團備註
	@pXMLCustomerInfo		XML,				--客人資料
	@pRtnCode 				INT = 0 OUTPUT,
	@pErrMessage			NVARCHAR(MAX) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
    SET @pRtnCode = 0;
	SET @pErrMessage = '';

	DECLARE @sCurrentAccountDate	DATETIME2,
			@sDefaultMainCompNo		BIGINT,	
			@sCageCodeIn			VARCHAR(14),
			@sForeignTourRID		BIGINT,
			@sStartDate				DATE,
			@sCnt					INT,
			@sAction				NVARCHAR(10),
			@trancount				INT,
			@sRowID					BIGINT,
			@sShift					VARCHAR(1),
			@sForeignTranRID		BIGINT,
			@sStatusForeign			VARCHAR(5),
			@sCustExtID				NVARCHAR(50),
			@sCustomerRemark		NVARCHAR(1000),
			@sCapitalType			NVARCHAR(15),
			@sCapitalAmt			NUMERIC(18,4),
			@sForeignTranDtlXML		XML,
			@sForeignTranAgentXML	XML,
			@sForeignTranDtlInOut	XML,
			@sDocHandleCustomerInfo		INT,
			@sCurDateTime			DATETIME2,
			@sIsNewTour				VARCHAR(1),
			@sGameSiteCurrCode		VARCHAR(3),
			@sCustFxRate			NUMERIC(12,6),
			@sCustFxRateDiv			NUMERIC(12,6),
			@sPeriodCodeIn			VARCHAR(14),
			@sLogRtnCode			INT,
			@sLogErrMessage			NVARCHAR(MAX),
			@sStringCustomerInfo	NVARCHAR(MAX),
			@sGameSiteName			NVARCHAR(50),
			@sIsGameSitechanged		VARCHAR(1)

	DECLARE @sUpdForeignTourDtl TABLE
	(
		TmpID					INT,
		RowID					BIGINT,
		wForeignTourRID			BIGINT,
		wCustExtID				NVARCHAR(20),
		wCustExtName			NVARCHAR(50),
		wCapitalType			NVARCHAR(15),
		wCapitalAmt				NUMERIC(18,4),
		wRemark					NVARCHAR(1000),
		wCustomerRID			BIGINT
	)

	DECLARE @sDelForeignTranList TABLE
	(
		wForeignTranRID			BIGINT
	)

	DECLARE @sOperateTranAgentList TABLE
	(
		wAgentCode		 NVARCHAR(20),
		wAgentCode_Old	 NVARCHAR(20),
		wParticipantName NVARCHAR(40),
		wRatio			 NUMERIC(18,4),
		wParticipantType NVARCHAR(20)
	)


BEGIN TRY
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')
	SELECT @sCurrentAccountDate=wDate, @sPeriodCodeIn = wPeriodCodeIn FROM vwCompShift WHERE wCompNo = @sDefaultMainCompNo And wComplete = 0
	SELECT @sShift=wShift FROM eCompShift WHERE wCompNo = @sDefaultMainCompNo And wComplete = 0
	SELECT @sCageCodeIn = wCageCodeIn From mCage WHERE wCompNo = @sDefaultMainCompNo
	SELECT @sStartDate = CAST(@pStartDate AS DATE)
	SELECT @sForeignTranRID = 0;
	SELECT @sGameSiteCurrCode = wCurrCode, @sCustFxRate = wCustFxRate, @sCustFxRateDiv = wCustFxRateDiv FROM mForeignGameSite WHERE wGameSiteCode = @pGameSite
	SELECT @sGameSiteName = wGameSiteCName from vwForeignGameSite WHERE wGameSiteCode = @pGameSite
	SET @sCurDateTime = GETDATE();
	SET @sStringCustomerInfo = CAST(@pXMLCustomerInfo AS NVARCHAR(MAX))
	SET @sIsGameSitechanged = 'N'

	EXEC sp_xml_preparedocument @sDocHandleCustomerInfo OUTPUT, @pXMLCustomerInfo

		SELECT
			*
		INTO
			#sCustomerInfo
		FROM OPENXML (@sDocHandleCustomerInfo, 'DataSet/Record', 1)
		WITH (
			wCustExtID NVARCHAR(20), wCustExtName NVARCHAR(40), wCapitalType NVARCHAR(15), 
			wCapitalAmt NUMERIC(18, 4), wRemark NVARCHAR(1000)
		)

		--select * from #sCustomerInfo;
		

	IF (ISNULL(@pTourNo, '') = '') 
	BEGIN
		SET @pRtnCode = 2
		SET @pErrMessage = N'Must input Tour Number'
		EXEC spa.WriteApiLog @sDefaultMainCompNo, N'UpdateForeignTour', N'1', @sStringCustomerInfo, 'O', 'CRM', @pErrMessage, 0, 0, 'O', @sCurDateTime, '', @sLogRtnCode output, @sLogErrMessage output
		select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
		RETURN;
	END

	--exit if any customer ID is empty
	IF((SELECT COUNT(*) FROM #sCustomerInfo WHERE ISNULL(wCustExtID, '') = '') > 0)
	BEGIN
		SET @pRtnCode = 2
		SET @pErrMessage = N'Customer ID cannot be empty. Update terminated.'
		EXEC spa.WriteApiLog @sDefaultMainCompNo, N'UpdateForeignTour', N'1', @sStringCustomerInfo, 'O', 'CRM', @pErrMessage, 0, 0, 'O', @sCurDateTime, '', @sLogRtnCode output, @sLogErrMessage output
		select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
		RETURN;
	END

	--exit if any customer already settle or leave
	IF((SELECT COUNT(*) FROM [dbo].[vwForeignTranDtl] WHERE [wForeignTourNo] = @pTourNo AND [wStatusForeign] >=10 ) > 0)
	BEGIN
		SET @pRtnCode = 2
		SET @pErrMessage = N'One or more customer(s) has already left or settled. Update terminated.'
		EXEC spa.WriteApiLog @sDefaultMainCompNo, N'UpdateForeignTour', N'1', @sStringCustomerInfo, 'O', 'CRM', @pErrMessage, 0, 0, 'O', @sCurDateTime, '', @sLogRtnCode output, @sLogErrMessage output
		select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
		RETURN;
	END

	--exit if game site code not exist
	IF(ISNULL(@sGameSiteCurrCode, '') = '' OR ISNULL(@pGameSite, '') = '')
	BEGIN
		SET @pRtnCode = 2
		SET @pErrMessage = N'GameSite is not valid.'
		EXEC spa.WriteApiLog @sDefaultMainCompNo, 'UpdateForeignTour', '1', @sStringCustomerInfo, 'O', 'CRM', @pErrMessage, 0, 0, 'O', @sCurDateTime, '', @sLogRtnCode output, @sLogErrMessage output
		select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
		RETURN;
	END

	IF ((SELECT wGameSite FROM mForeignTour WHERE wForeignTourNo = @pTourNo) != ISNULL(@pGameSite, ''))
	BEGIN
		SET @sIsGameSiteChanged = 'Y'
	END

	BEGIN TRAN
	/*** mForeignTour ***/
	IF((SELECT COUNT(*) FROM mForeignTour WHERE wForeignTourNo = @pTourNo) = 0)
	BEGIN -- tourNo not exist, CREATE foreignTour
		SET @sIsNewTour = 'Y'
		SET @sIsGameSiteChanged = 'Y'
		EXEC dbo.spaGetRowID 10, 'mForeignTour', 1, @sRowID OUTPUT
				
		INSERT INTO mForeignTour (RowID, wCompNo,wCageCodeIn,wDate,wForeignTourNo,wTourType,wGameSite,wStartDate,wAgentCodeIn,wRemark,wUpdBy,wUpdDt,wStatus,wTerminatedDateTime)
		VALUES (@sRowID, @sDefaultMainCompNo, @sCageCodeIn, @sCurrentAccountDate, @pTourNo, @pTourType, @pGameSite, @pStartDate, @pAgentCodeIn, @pTourRemark, '1000000124', @sCurDateTime, 'O', null)
		
		SELECT @sForeignTourRID = RowID FROM mForeignTour WHERE wForeignTourNo = @pTourNo
		IF (ISNULL(@sForeignTourRID, 0) = 0) BEGIN
			SET @pRtnCode = 2
			SET @pErrMessage = N'System Error: ForeignTourRID not Exists'
			EXEC spa.WriteApiLog @sDefaultMainCompNo, N'UpdateForeignTour', N'1', @sStringCustomerInfo, 'O', 'CRM', @pErrMessage, 0, 0, 'O', @sCurDateTime, '', @sLogRtnCode output, @sLogErrMessage output
			select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
			RETURN;
		END

	END
	ELSE IF ((SELECT COUNT(*) FROM mForeignTour WHERE wForeignTourNo = @pTourNo) = 1)
	BEGIN -- tourNo exists, UPDATE foreignTour
		SET @sIsNewTour = 'N'
		SELECT @sForeignTourRID = RowID FROM mForeignTour WHERE wForeignTourNo = @pTourNo
		IF (ISNULL(@sForeignTourRID, 0) = 0) BEGIN
			SET @pRtnCode = 2
			SET @pErrMessage = N'System Error: ForeignTourRID not Exists'
			EXEC spa.WriteApiLog @sDefaultMainCompNo, N'UpdateForeignTour', N'1', @sStringCustomerInfo, 'O', 'CRM', @pErrMessage, 0, 0, 'O', @sCurDateTime, '', @sLogRtnCode output, @sLogErrMessage output
			select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
			RETURN;
		END

		UPDATE mForeignTour
		SET	wTourType = (CASE WHEN @pTourType != wTourType THEN @pTourType ELSE wTourType END),
			wStartDate = (CASE WHEN @sStartDate != CAST(wStartDate AS DATE) THEN @pStartDate ELSE wStartDate END),
			wGameSite = (CASE WHEN @pGameSite != wGameSite THEN @pGameSite ELSE wGameSite END),
			wRemark = (CASE WHEN @pTourRemark != wRemark THEN @pTourRemark ELSE wRemark END)
		WHERE wForeignTourNo = @pTourNo
		
	END
	ELSE
	BEGIN
			SET @pRtnCode = 2
			SET @pErrMessage = N'System Error: More than 1 record of same ForeignTourRID'
			EXEC spa.WriteApiLog @sDefaultMainCompNo, N'UpdateForeignTour', N'1', N'', 'O', 'CRM', @pErrMessage, 0, 0, 'O', @sCurDateTime, '', @sLogRtnCode output, @sLogErrMessage output
			select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
			RETURN;
	END
	/*** END mForeignTour ***/

	/*** mForeignTourDtl ***/
	INSERT INTO @sUpdForeignTourDtl (TmpID, RowID, wForeignTourRID, wCustExtID, wCustExtName, wCapitalType, wCapitalAmt, wRemark, wCustomerRID)
	SELECT ROW_NUMBER() OVER (ORDER BY MIN(ftd.ROWID)), MIN(ftd.RowID), ftd.wForeignTourRID, org.wCustExtID, org.wCustExtName, org.wCapitalType, org.wCapitalAmt, org.wRemark,0
	FROM mForeignTourDtl ftd  
		RIGHT JOIN #sCustomerInfo org on ftd.wCustExtID = org.wCustExtID AND ftd.wForeignTourRID = @sForeignTourRID
	WHERE wForeignTourRID = @sForeignTourRID
		OR ISNULL(ftd.wCustExtID, '') =''
	GROUP BY ftd.wForeignTourRID, org.wCustExtID, org.wCustExtName, org.wCapitalType, org.wCapitalAmt, org.wRemark


	--Update wCustomerRID
	DECLARE @sCustomerRID BIGINT, @sLoopStart INT = 1, @sXMLStr NVARCHAR(MAX)

	WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @sUpdForeignTourDtl))
	BEGIN
		SET @sXMLStr = ''

		SELECT @sXMLStr = (
		SELECT
		0 as RowID
		,@sDefaultMainCompNo AS wCompNo
		,(SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = @sDefaultMainCompNo) AS wCageCodeIn
		,@pAgentCodeIn AS wAgentCodeIn
		,wCustExtName AS wCustCName
		--,wCustEName
		--,wNickName
		--,wFeatureRemark
		--,wLikeRemark
		--,wAddress
		--,wOccupation
		--,wPost
		--,wSex
		--,wBirthDate
		--,wBirthNationality
		--,wIDType
		--,wIDNationality
		,'A' AS wStatus
		,'FOREIGN' AS wType
		,'1000000124' AS wUpdBy
		,@sCurDateTime AS wUpdDt
		,'' AS wIDNo
		--,wEliteCodeIn
		,NULL AS wGroup
		--,wImportRid
		,'N' AS wIsTelbet
		--,wTelbCustomerID
		--,wTelbPw
		--,wTelbSMS
		--,wTelbCreditType
		--,wTelbCredit
		--,wTelbExpireDate
		--,wTelbCurrCode
		--,wTelbWrittenLang
		FROM @sUpdForeignTourDtl WHERE TmpID = @sLoopStart
		FOR XML RAW('Record'), ROOT('DataSet'))

		IF (ISNULL(@sXMLStr,'') != '')
		BEGIN
			EXEC [spa].[SetCustomer] @sXMLStr,'I',@sDefaultMainCompNo,'','N',@sCustomerRID OUTPUT, @pRtnCode OUTPUT,@pErrMessage OUTPUT
		END 

		UPDATE @sUpdForeignTourDtl SET wCustomerRID = @sCustomerRID WHERE TmpID = @sLoopStart

		IF @pRtnCode > 0 BEGIN
		RAISERROR ('UPDATE CUSTOMER TRAN ERROR', 16, 1);
		END		

		SET @sLoopStart = @sLoopStart + 1
	END                   
  
    

	--select * from @sUpdForeignTourDtl; 

	--DELETE
	DELETE FROM mForeignTourDtl 
		WHERE wCustExtID not in (SELECT wCustExtID from @sUpdForeignTourDtl) 
		AND	wForeignTourRID = @sForeignTourRID

	--UPDATE
	UPDATE mForeignTourDtl
		SET wCustomerRID = (CASE WHEN ftd.wCustomerRID != s.wCustomerRID THEN s.wCustomerRID ELSE ftd.wCustomerRID END),
			wCustExtName = (CASE WHEN ftd.wCustExtName != s.wCustExtName THEN s.wCustExtName ELSE ftd.wCustExtName END),
			wCapitalType = (CASE WHEN (ftd.wCapitalType != s.wCapitalType) THEN s.wCapitalType ELSE ftd.wCapitalType END),
			wCapitalAmt = (CASE WHEN (ftd.wCapitalAmt != s.wCapitalAmt) THEN s.wCapitalAmt ELSE ftd.wCapitalAmt END),
			wRemark = (CASE WHEN ftd.wRemark != s.wRemark THEN s.wRemark ELSE ftd.wRemark END)
		FROM mForeignTourDtl ftd
		INNER JOIN @sUpdForeignTourDtl s on ftd.wForeignTourRID = s.wForeignTourRID and ftd.wCustExtID = s.wCustExtID
		WHERE ftd.wForeignTourRID = @sForeignTourRID

	--INSERT
	if (@sIsNewTour = 'Y')
	--eForeignTranInsertUpdate will handle tourdtl if not new tour
	BEGIN
	INSERT INTO mForeignTourDtl (wForeignTourRID,wCustomerRid,wCapitalType,wCapitalAmt,wRemark,wUpdBy,wUpdDt,wStatus,wTerminatedDateTime,wCustExtID,wCustExtName)
		SELECT @sForeignTourRID,wCustomerRID,wCapitalType,wCapitalAmt,wRemark,'1000000124', GETDATE(), 'O', null, wCustExtID,wCustExtName
		FROM @sUpdForeignTourDtl
		WHERE wForeignTourRID is null
	END
	/*** END mForeignTourDtl ***/

	/*** eForeignTranDtl ***/
	-- delete the tran info if customer not exist in input xml
	INSERT INTO @sDelForeignTranList
		SELECT RowID 
		FROM eForeignTran 
		WHERE wCustExtID NOT IN
			(SELECT wCustExtID FROM #sCustomerInfo)
		AND wForeignTourNo = @pTourNo

	----SELECT '@sDelForeignTranList', * from @sDelForeignTranList
	DELETE FROM eForeignTranAgent WHERE wForeignTranRID IN (SELECT wForeignTranRID FROM @sDelForeignTranList)
	DELETE FROM eForeignTranDtl WHERE wForeignTranRID IN (SELECT wForeignTranRID FROM @sDelForeignTranList)
	DELETE FROM eForeignTran WHERE RowID IN (SELECT wForeignTranRID FROM @sDelForeignTranList)
	/*** END eForeignTranDtl ***/
	
	-- set the tour to status C if no customer left
	IF((SELECT COUNT(*) FROM mForeignTourDtl WHERE wForeignTourRID = @sForeignTourRID) = 0)
	BEGIN
		UPDATE mForeignTour SET wStatus = 'C' WHERE RowID = @sForeignTourRID
		SET @pRtnCode = 2
		SET @pErrMessage = N'There is no customer left in this tour.'
		select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
		RETURN;
	END

	
	/*** build XML ****/
	INSERT INTO @sOperateTranAgentList (wAgentCode, wAgentCode_Old, wParticipantName, wRatio,wParticipantType)
		VALUES ('', '', N'公司', 100,'COMP'),
				('', '', N'海外賭場', 0,'COMP')
	INSERT INTO @sOperateTranAgentList (wAgentCode, wAgentCode_Old, wParticipantName, wRatio,wParticipantType)
		SELECT a.wAgentCode, a.wAgentCode_Old, '', 0,''
		FROM mAgent a WHERE a.wAgentCodeIn = @pAgentCodeIn AND a.wType = 'AGENT' AND a.wStatus = 'A'

	-- Old
	--SELECT @sForeignTranAgentXML = 
	--(
	--	SELECT 0 as RowID, @sForeignTranRID AS wForeignTranRID, @pAgentCodeIn AS wAgentCodeIn, ota.wRatio AS wRatio, 0 AS wCommRate, '1000000124' AS wUpdBy, GETDATE() as wUpdDt,
	--			ota.wParticipantName AS wCName, ota.wParticipantType AS wParticipantType, ota.wParticipantName AS wParticipantName, ota.wAgentCode AS wAgentCode, ota.wAgentCode_Old AS wAgentCode_Old, '' AS wSex, 'O' AS wStatus,
	--			null AS wStoreLock, null AS wStoreNegative, @sCageCodeIn AS wCageCodeIn, null AS wRemark, null AS wSort1, null AS wSort2, null AS wSort3
	--	FROM @sOperateTranAgentList ota
	--	FOR XML RAW('Record'), Root('DataSet')
	--)

	-- V2
	SELECT @sForeignTranAgentXML = 
	(
		SELECT 0 as RowID, @sForeignTranRID AS wForeignTranRID, @pAgentCodeIn AS wAgentCodeIn, ota.wRatio AS wRatio, 0 AS wCommRate, '1000000124' AS wUpdBy, GETDATE() as wUpdDt,
				ota.wParticipantName AS wCName, ota.wParticipantType AS wParticipantType, ota.wParticipantName AS wParticipantName, ota.wAgentCode AS wAgentCode, ota.wAgentCode_Old AS wAgentCode_Old, '' AS wSex, 'O' AS wStatus,
				null AS wStoreLock, null AS wStoreNegative, @sCageCodeIn AS wCageCodeIn, null AS wRemark, null AS wSort1, null AS wSort2, null AS wSort3, 'I' AS RecordState
		FROM @sOperateTranAgentList ota
		FOR XML RAW('Record'), Root('DataSet')
	)

	--SELECT @sForeignTranAgentXML =
	--(
	--SELECT 0 as RowID, @sForeignTranRID AS wForeignTranRID, @pAgentCodeIn AS wAgentCodeIn, 100 AS wRatio, 0 AS wCommRate, '1000000124' AS wUpdBy, GETDATE() as wUpdDt,
	--		'公司' AS wCName, 'COMP' AS wParticipantType, '公司' AS wParticipantName, a.wAgentCode AS wAgentCode, a.wAgentCode_Old AS wAgentCode_Old, '' AS wSex, 'O' AS wStatus,
	--		null AS wStoreLock, null AS wStoreNegative, @sCageCodeIn AS wCageCodeIn, null AS wRemark, null AS wSort1, null AS wSort2, null AS wSort3
	--FROM mAgent a
	--WHERE a.wAgentCodeIn = @pAgentCodeIn AND a.wType = 'AGENT' AND a.wStatus = 'A'
	--FOR XML RAW('Record'), Root('DataSet'))
	--SELECT @sForeignTranAgentXML;

	SELECT @sForeignTranDtlInOut =
	(
	SELECT 
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.RowID END) AS RowID,
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.[wForeignTranDtlRID] END) AS [wForeignTranDtlRID],
	(CASE WHEN vw.wForeignTourNo is null THEN @sCurDateTime ELSE vw.[wCurDateTime] END) AS [wCurDateTime],
	(CASE WHEN vw.wForeignTourNo is null THEN '' ELSE vw.[wInOutType] END) AS [wInOutType],
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.[wAmount] END) AS [wAmount],
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.[wCustFxRate] END) AS [wCustFxRate],
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.[wCustFxRateDiv] END) AS [wCustFxRateDiv],
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.[wCustToCompFxRate] END) AS [wCustToCompFxRate],
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.[wCustToCompFxRateDiv] END) AS [wCustToCompFxRateDiv],
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.[wCustToForeignSiteFxRate] END) AS [wCustToForeignSiteFxRate],
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.[wCustToForeignSiteFxRateDiv] END) AS [wCustToForeignSiteFxRateDiv],
	(CASE WHEN vw.wForeignTourNo is null THEN null ELSE vw.[wRemark] END) AS [wRemark],
	(CASE WHEN vw.wForeignTourNo is null THEN 0 ELSE vw.[wCustomerRID] END) AS [wCustomerRID],
	(CASE WHEN vw.wForeignTourNo is null THEN null ELSE vw.[wCustCName] END) AS [wCustCName],
	(upd.wCustExtID) AS [wCustExtID],
	(upd.wCustExtName) AS [wCustExtName],
	(CASE WHEN vw.wForeignTourNo is null THEN @pTourNo ELSE vw.[wForeignTourNo] END) AS [wForeignTourNo],
	(CASE WHEN vw.wForeignTourNo is null THEN '1000000124' ELSE vw.wUpdBy END) AS wUpdBy,
	(CASE WHEN vw.wForeignTourNo is null THEN @sCurDateTime ELSE vw.[wUpdDt] END) AS [wUpdDt]
	FROM vwForeignTranDtlInOut vw 
	INNER JOIN mForeignTour ft on vw.wForeignTourNo = ft.wForeignTourNo
	RIGHT JOIN @sUpdForeignTourDtl upd on ft.RowID = upd.wForeignTourRID
	where vw.wForeignTourNo = @pTourNo
	OR vw.wForeignTourNo is null
	FOR XML RAW('Record'), Root('DataSet'))
	--SELECT @sForeignTranDtlInOut;
	/* END build XML */


/************************ temp part ****/
DECLARE @sTmpXML TABLE
		(
			RowNum INT IDENTITY(1, 1) primary key,
			RowID BIGINT, wForeignTranRID BIGINT, [wForeignType] varchar(2), [wForeignTourNo] varchar(20), wSeqNo INT, wCompNo INT, wCageCodeIn VARCHAR(14), wCurDateTime DATETIME2, wDate DATE, wShift VARCHAR(1), 
			wGunterID VARCHAR(30), wPeriodCodeIn VARCHAR(14), wGameSite varchar(30),wGameSiteTax NUMERIC(18, 4), wAgentCodeIn varchar(14),  wRollTranNo VARCHAR(14),  wCommType VARCHAR(5),
			wCommRate NUMERIC(18, 4), wTableName NVARCHAR(50), wPlayType VARCHAR(10),wRemark NVARCHAR(1000), wStatusPlace VARCHAR(1), wStatusForeign VARCHAR(5), wStatusSMS VARCHAR(1),
			wCapital NUMERIC(18, 4), wCapitalTemp NUMERIC(18, 4), wCapitalTempSMS NUMERIC(18, 4), 
			wCapitalCurrCode varchar(3), 
			wCapitalFxRate NUMERIC(18, 4), wCustAmount NUMERIC(18, 4), 
			wCustCurrCode varchar(3), 
			wCustFxRate NUMERIC(18, 4),
			wSettleCurrCode varchar(3) ,
			wAmount NUMERIC(18, 4), wRolling NUMERIC(18, 4), wWinLoss NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2(7), 
			wStartBy BIGINT, wEndBy BIGINT, wSendAgentSMS VARCHAR(1), wOpenBalance NUMERIC(18, 4), wOpenBalanceRemark NVARCHAR(500), [wMainDailySeqNo] int,
    	    wGunterLogin NVARCHAR(30), wGunterPassword NVARCHAR(30), wExternalAgentCodeName NVARCHAR(100),
	        wFollowStaff NVARCHAR(100), wCapitalFxRateDiv NUMERIC(18, 4), wCustFxRateDiv NUMERIC(18, 4), wCapitalTempRemark NVARCHAR(100),
            wCustToCompFxRate NUMERIC(18, 4), wCustToCompFxRateDiv NUMERIC(18, 4),
            wCapitalToCompFxRate NUMERIC(18, 4), wCapitalToCompFxRateDiv NUMERIC(18, 4),
            wOnTableCapitalAmt NUMERIC(18, 4),
			wAgentCode NVARCHAR(20),
			wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30),  wUpdCName NVARCHAR(30), 
            [wStartByCName] NVARCHAR(30), [wEndByCName] NVARCHAR(30), [wLocation] VARCHAR(50),
			wCurrCode varchar(3),
			wGameSiteCode varchar(30),wCountryCode CHAR(3),
			wCustomerRID BIGINT, wCustCName NVARCHAR(30),wCustExtID NVARCHAR(20),wCustExtName NVARCHAR(50),
			[wTotalCurRolling] NUMERIC(22,4), [wTotalCurWinLoss] NUMERIC(22,4), [wLastSeqCapital] NUMERIC(18,4), [wLastSeqCustCurrency] VARCHAR(3), [wLastSeqCapitalCurrency] VARCHAR(3),
			[wLastSeqCustFxRate] NUMERIC(18,4), [wLastSeqCapitalFxRate] NUMERIC(18,4), [wLastSeqCommRate] NUMERIC(18,4), [wLastSeqCustCurrencyCName] NVARCHAR(20), [wLastSeqCapitalCurrencyCName] NVARCHAR(20),
			 wRefNo VARCHAR(20), wSPIOURefNo VARCHAR(15), wHRowID BIGINT,
			wCompCommRate NUMERIC(18, 4), wCompDrinkRate NUMERIC(18, 4), [wCompDiscountRebateRate] NUMERIC (18,4), [wEndDate] DATETIME2, [wLastSeqNo] int, 
			 wGameSiteName NVARCHAR(50), wNewGameSite varchar(30), [wHaveStaff] smallint, 
            wIsAdminMode VARCHAR(10), wDrinkRate NUMERIC(18, 4),wDiscountRebateRate NUMERIC(18, 4),
			wAddCustType VARCHAR(1),
			wCapitalType NVARCHAR(15),
			 wCreditDay NUMERIC(18, 4),wExpense NUMERIC(18, 4),wCashOut NUMERIC(18, 4), wAirTicketRebate NUMERIC(18, 4),
			 wInDateTime DATETIME2, wOutDateTime DATETIME2	
		)
	INSERT INTO @sTmpXML
	SELECT 
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.RowID END) AS RowID,
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.wForeignTranRID END) AS wForeignTranRID,
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 'FT' ELSE vw.wForeignType END) AS wForeignType,
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN @pTourNo ELSE vw.wForeignTourNo END) AS wForeignTourNo,
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 1 ELSE vw.wSeqNo END) AS wSeqNo,
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN @sDefaultMainCompNo ELSE vw.wCompNo END) AS wCompNo,
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN @sCageCodeIn ELSE vw.wCageCodeIn END) AS wCageCodeIn,
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN @sCurDateTime ELSE vw.wCurDateTime END) AS wCurDateTime,
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN @sCurrentAccountDate ELSE vw.wCurDateTime END) AS wDate,
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN @sShift ELSE vw.[wShift] END) AS [wShift],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wGunterID] END) AS [wGunterID],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN @sPeriodCodeIn ELSE vw.[wPeriodCodeIn] END) AS [wPeriodCodeIn],
		(@pGameSite) AS [wGameSite],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wGameSiteTax] END) AS [wGameSiteTax],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN @pAgentCodeIn ELSE vw.[wAgentCodeIn] END) AS [wAgentCodeIn],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wRollTranNo] END) AS [wRollTranNo],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 1 ELSE vw.[wCommType] END) AS [wCommType],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wCommRate] END) AS [wCommRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN '' ELSE vw.[wTableName] END) AS [wTableName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 'LIVE' ELSE vw.[wPlayType] END) AS [wPlayType],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN '' ELSE vw.wRemark END) AS [wRemark],
		'1' AS [wStatusPlace],
		'1' AS [wStatusForeign],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN '0' ELSE vw.[wStatusSMS] END) AS [wStatusSMS],
		(upd.wCapitalAmt) AS [wCapital],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wCapitalTemp] END) AS [wCapitalTemp],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wCapitalTempSMS] END) AS [wCapitalTempSMS],
		 @sGameSiteCurrCode AS [wCapitalCurrCode],
		1 AS [wCapitalFxRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wCustAmount] END) AS [wCustAmount],
		@sGameSiteCurrCode AS [wCustCurrCode],
		@sCustFxRate AS [wCustFxRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN '' ELSE vw.[wSettleCurrCode] END) AS [wSettleCurrCode],
		-- wCapitalAmt * wCapitalFxRate * wCustFxRate / wCapitalFxRateDiv / wCustFxRateDiv
		(CASE WHEN @sIsGameSiteChanged = 'Y' THEN 
				(upd.wCapitalAmt * 1 * dbo.fnZeroThanOneElseValue(@sCustFxRate) / 1 / dbo.fnZeroThanOneElseValue(@sCustFxRateDiv)) 
			ELSE isnull(vw.[wAmount],0) END) AS [wAmount],
		--(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wAmount] END) AS [wAmount],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wRolling] END) AS [wRolling],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wWinLoss] END) AS [wWinLoss],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN '1000000124' ELSE vw.[wUpdBy] END) AS [wUpdBy],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN @sCurDateTime ELSE vw.[wUpdDt] END) AS [wUpdDt],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wStartBy] END) AS [wStartBy],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wEndBy] END) AS [wEndBy],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 'Y' ELSE vw.[wSendAgentSMS] END) AS [wSendAgentSMS],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wOpenBalance] END) AS [wOpenBalance],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wOpenBalanceRemark] END) AS [wOpenBalanceRemark],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wMainDailySeqNo] END) AS [wMainDailySeqNo],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wGunterLogin] END) AS [wGunterLogin],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wGunterPassword] END) AS [wGunterPassword],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wExternalAgentCodeName] END) AS [wExternalAgentCodeName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wFollowStaff] END) AS [wFollowStaff],
		1 AS [wCapitalFxRateDiv],
		@sCustFxRateDiv AS [wCustFxRateDiv],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wCapitalTempRemark] END) AS [wCapitalTempRemark],
		@sCustFxRate AS [wCustToCompFxRate],
		@sCustFxRateDiv AS [wCustToCompFxRateDiv],
		1 AS [wCapitalToCompFxRate],
		1 AS [wCapitalToCompFxRateDiv],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wOnTableCapitalAmt] END) AS [wOnTableCapitalAmt],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wAgentCode] END) AS [wAgentCode],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wAgentCode_Display] END) AS [wAgentCode_Display],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wAgentCName] END) AS [wAgentCName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wUpdCName] END) AS [wUpdCName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wStartByCName] END) AS [wStartByCName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wEndByCName] END) AS [wEndByCName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wLocation] END) AS [wLocation],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wCurrCode] END) AS [wCurrCode],
		(@pGameSite) AS [wGameSiteCode],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wCountryCode] END) AS [wCountryCode],
		upd.wCustomerRID AS [wCustomerRID],
		upd.wCustExtName AS [wCustCName],
		(upd.wCustExtID) AS [wCustExtID],
		(upd.wCustExtName) AS [wCustExtName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wTotalCurRolling] END) AS [wTotalCurRolling],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wTotalCurWinLoss] END) AS [wTotalCurWinLoss],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wLastSeqCapital] END) AS [wLastSeqCapital],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wLastSeqCustCurrency] END) AS [wLastSeqCustCurrency],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wLastSeqCapitalCurrency] END) AS [wLastSeqCapitalCurrency],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wLastSeqCustFxRate] END) AS [wLastSeqCustFxRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wLastSeqCapitalFxRate] END) AS [wLastSeqCapitalFxRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wLastSeqCommRate] END) AS [wLastSeqCommRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wLastSeqCustCurrencyCName] END) AS [wLastSeqCustCurrencyCName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wLastSeqCapitalCurrencyCName] END) AS [wLastSeqCapitalCurrencyCName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wRefNo] END) AS [wRefNo],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wSPIOURefNo] END) AS [wSPIOURefNo],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wHRowID] END) AS [wHRowID],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wCompCommRate] END) AS [wCompCommRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wCompDrinkRate] END) AS [wCompDrinkRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wCompDiscountRebateRate] END) AS [wCompDiscountRebateRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wEndDate] END) AS [wEndDate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 1 ELSE vw.[wLastSeqNo] END) AS [wLastSeqNo],
		(@sGameSiteName) AS [wGameSiteName],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN null ELSE vw.[wNewGameSite] END) AS [wNewGameSite],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wHaveStaff] END) AS [wHaveStaff],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 'N' ELSE vw.[wIsAdminMode] END) AS [wIsAdminMode],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wDrinkRate] END) AS [wDrinkRate],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wDiscountRebateRate] END) AS [wDiscountRebateRate],
		'N' AS [wAddCustType],
		(upd.wCapitalType) AS [wCapitalType],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wExpense] END) AS [wExpense],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wCashOut] END) AS [wCashOut],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wCreditDay] END) AS [wCreditDay],
		(CASE WHEN ISNULL(vw.wCustExtID, '') = '' THEN 0 ELSE vw.[wAirTicketRebate] END) AS [wAirTicketRebate],
		(CASE WHEN ISNULL(vw.wInDateTime, '') = '' THEN null ELSE vw.[wInDateTime] END) AS [wInDateTime],
		(CASE WHEN ISNULL(vw.wOutDateTime, '') = '' THEN null ELSE vw.[wOutDateTime] END) AS [wOutDateTime]
	FROM @sUpdForeignTourDtl upd
	LEFT JOIN [dbo].[vwForeignTranDtl] vw on upd.wCustExtID = vw.wCustExtID AND vw.wForeignTourNo = @pTourNo
	OR (vw.wCustExtID is null and vw.wForeignTourNo = @pTourNo)

--	SELECT '@sTmpXML', * from @sTmpXML

	DECLARE @i	int
	DECLARE @cnt int
	SELECT @cnt = COUNT(*) from @sUpdForeignTourDtl
	SET @i = 0;

	WHILE (@i < @cnt)
	BEGIN

	-- only need pass one time if open tour
	IF (@sIsNewTour = 'Y')
	BEGIN
		UPDATE @sTmpXML SET wAddCustType = 'Y'
		SELECT @sForeignTranDtlXML = 
		(SELECT TOP 1 * FROM @sTmpXML
		FOR XML RAW('Record'), Root('DataSet'))
		SET @i = @cnt
	END
	ELSE
	BEGIN
		SELECT @sForeignTranDtlXML = 
		(SELECT * FROM 
		@sTmpXML WHERE RowNum = @i +1
		FOR XML RAW('Record'), Root('DataSet'))
	END

	--SELECT '@sForeignTranDtlXML', @sForeignTranDtlXML

	--EXEC [spa].[eForeignTranInsertUpdate]
	--	@pRtnCode = @pRtnCode OUTPUT,
	--	@pErrMessage = @pErrMessage OUTPUT,
	--	@pSessionInfo = NULL,
	--	@pMainCompNo = @sDefaultMainCompNo,
	--	@pUserLineGrp = '',
	--	@pXMLForeignTranDtl = @sForeignTranDtlXML,
	--	@pXMLForeignTranAgentLst = @sForeignTranAgentXML,
	--	@pXMLForeignTranDtlInOut = @sForeignTranDtlInOut

	-- For v2
	EXEC [spa].[SetForeignForApi]
		@pRtnCode = @pRtnCode OUTPUT,
		@pErrMessage = @pErrMessage OUTPUT,
		@pSessionInfo = NULL,
		@pMainCompNo = @sDefaultMainCompNo,
		@pUserLineGrp = '',
		@pXMLForeignTranDtl = @sForeignTranDtlXML,
		@pXMLForeignTranAgentLst = @sForeignTranAgentXML,
		@pXMLForeignTranDtlInOut = @sForeignTranDtlInOut

	SET @i = @i + 1
	END
	


/************************** end temp part ****/


	COMMIT TRAN

END TRY
BEGIN CATCH

        declare @xstate int;
		IF (@pRtnCode = 0) BEGIN
			select @pRtnCode = ERROR_NUMBER(), @pErrMessage = ERROR_MESSAGE(), @xstate = XACT_STATE();
		END
        if @xstate = -1
            rollback;
        else if @xstate = 1 and @trancount = 0
            rollback
        else if @xstate = 1 and @trancount > 0
            rollback transaction;
		EXEC spa.WriteApiLog @sDefaultMainCompNo, N'SetForeignTour', N'1', @sStringCustomerInfo, 'O', 'CRM', @pErrMessage, 0, 0, 'O', @sCurDateTime, '', @sLogRtnCode output, @sLogErrMessage output
        --raiserror ('usp_my_procedure_name: %d: %s', 16, 1, @pRtnCode, @pErrMessage) ;
		
END CATCH

select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
		
END
GO
