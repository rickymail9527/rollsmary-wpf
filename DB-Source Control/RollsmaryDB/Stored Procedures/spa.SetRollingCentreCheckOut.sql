SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetRollingCentreCheckOut]

@pMainCompNo			INT,
@pMainCageCodeIn		VARCHAR(14),
@pMainCounter			VARCHAR(2),
@pRollingXML			XML,
@pTransferXML			XML,
@pNonceToken			VARCHAR(64), 
@pTryRun				CHAR(1),
@pGUID					VARCHAR(30) OUTPUT,
@pErrCode				INT = 0 OUTPUT,
@pErrMsg				NVARCHAR(200) OUTPUT
As

	/*
		版面:一條龍-離場 

		-泥碼需要退碼
		-離場按需要作 存回/存單/回M
		-需要還原本金

		/*************************************************/
		*****一週外 以日匯率還原*****
		*****一週內 以原匯率還原*****
		*****月匯率 本金連WIN 全部以月匯還原*****

		~~以原匯率還原條件~~
		1. 只有1週內離場先有		
		2. 1週內如果有任何匯率OR貨幣溝左..就只係還原本金		
		3. 只有一週內..得一個來源先有本金連WIN 一齊還原..		
		4. 1週內係以 提取本金 VS 離場時間 計算7日

		5. 還原館只需要還原該區主要場館
		6. 同區開工可以直接還原本館
		7. 客下日匯還原順序 以同區優先還原,之後最大金額地區

		/*************************************************/

		Checking
		1. 離場STATUS
		2. 離枱數VS交易數
		3. Relat存單
		4. 回M金額

		/*************************************************/

		次序
		1. 提單
		2. 存回
		3. 還原
		4. 回M
		5. 提現金
		
		/*************************************************/

		主要飛數場館	
		澳門			中央
		菲律賓		菲律賓中央
		澳洲			墨爾本
		韓國			仁川
		柬埔寨		金界
		越南			皇冠

		/*************************************************/
		
	*/
	--<Record wRunID="0" wAgentCodeIn="1000031235" wType="IOU" wAmount="20000" wPenalty="0.0000" wCurrCode="HKD" wRefNo="R155385" wRefRID="23000000028935"/>
--DECLARE
--	@pMainCompNo			INT = 16,
--	@pMainCageCodeIn		VARCHAR(14) = '1600000001', 
--	@pMainCounter			VARCHAR(2) = '1',
--	@pRollingXML			XML = convert(xml,N'<DataSet><Record wBatchGuid="20190221113239738_1600_CRL" wCompNo="16" wCageCodeIn="1600000001" wCounter="1" wRollTranNo="16000000049643" wAgentCodeIn="1000031235" wUpdBy="1000000124" wAuthBy="0" 
--	wOutDateTime="2019-02-27 11:03:43.504362" wCurrCode="HKD" wTableCheckOutAmt="100000.0000" wTips="0" wWinLoss="50000.0000" wChip="0" wCashChip="0" wRtnType="RTN_LOCATION"/></DataSet>'),
--	@pTransferXML			XML = convert(xml,N'<DataSet><Record wRunID="0" wAgentCodeIn="1000031235" wType="CHIP_B" wAmount="100000" wPenalty="0" wCurrCode="HKD" wRefNo="" wRefRID="0"/>
--	<Record wRunID="0" wAgentCodeIn="1000031235" wType="CHIP_I" wAmount="100000.0000" wPenalty="0" wCurrCode="HKD" wRefNo="D19065978" wRefRID="0"/></DataSet>'),
--	@pNonceToken			VARCHAR(64), 
--	@pTryRun				CHAR(1) = 'Y',
--	@pGUID					VARCHAR(30),
--    @pErrCode				INT = 0,
--    @pErrMsg				NVARCHAR(200)




BEGIN
	SET NOCOUNT ON;

	--FOR EDMX
	--declare @ResulteRCCheckOut as TABLE
	--(
	--	RowID int primary key
	--	,wTranType varchar(2)
	--	,wAgentCodeIn varchar(14)
	--	,wCashChip numeric(18,9)
	--	,wRemark nvarchar(1000)
	--	,wAgentCode nvarchar(20)
	--	,wCName nvarchar(30)
	--	,wCurrCode VARCHAR(3)
	--	,wGUID	VARCHAR(30)
	--);

	--select * from @ResulteRCCheckOut
	--return

	CREATE TABLE #ResulteRCCheckOut
	(
		RowID int IDENTITY(1,1) PRIMARY key
		,wTranType varchar(2)
		,wAgentCodeIn varchar(14)
		,wCashChip numeric(18,4)
		,wRemark nvarchar(1000)
		,wAgentCode nvarchar(20)
		,wCName nvarchar(30)
		,wCurrCode VARCHAR(3)
		,wGUID	VARCHAR(30)
	);

	CREATE TABLE #tmpSetRollTranHdr(
		wTmpRowID bigint,
		wAgentCodeIn varchar(14),
		wCompNo int,
		wCageCodeIn varchar(14),
		wCounter varchar(2),
		wDate date,
		wShift char(1),
		wRollDateTime datetime2(7),
		wChipCode varchar(10),
		wCurrCode varchar(3),
		wStatus char(1),
		wCustType char(1),
		wPlayType varchar(10),
		wSettleCurrCode varchar(3),
		wUpdBy bigint,
		wUpdDt datetime2(7),
		wGuid varchar(30),
		wIsMthInterestRoll char(1),
		wIsLocalCapital char(1),
		wIsSkipNation CHAR(1),
		wPeriodCodeIn varchar(14),
		wYear varchar(4),
		wMonth varchar(2),
		wFxRate NUMERIC(12,6),
		wFxRateChip NUMERIC(12, 6),
		wIsRealCash varchar(1),
		wRealCashAmt NUMERIC(18,4),
		wCashAmt NUMERIC(18,4), 
		wCapitalAmt NUMERIC(18,4), 
		wIOUAmt NUMERIC(18,4), 
		wCIOUAmt NUMERIC(18,4), 
		wMIOUAmt NUMERIC(18,4),
		wSetType varchar(5)
	);

	CREATE TABLE #tmpSetRollTranBody(
		wTmpHdrRowID bigint,
		wAgentCodeIn varchar(14),
		wTranRowID bigint,
		wTranNo varchar(14),
		wCashAmt NUMERIC(18,4), 
		wCapitalAmt NUMERIC(18,4), 
		wCardCode nvarchar(5),
		wIOUAmt NUMERIC(18,4), 
		wCIOUAmt NUMERIC(18,4), 
		wMIOUAmt NUMERIC(18,4),
		wSettleInstantTranNo varchar(20),
		wRefNoOperate varchar(200),
		wRefNoForeign varchar(200),
		wRefNoBPlay varchar(200),
		wIOURefNo varchar(50),
		wShowType varchar(3),
		wTelbSessionID bigint,
		wRemark nvarchar(100),
		wUpdBy bigint,
		wUpdDt datetime2(7),
		wGuid varchar(30),
		wRolling NUMERIC(22, 4),
		wTotalRolling NUMERIC(22, 4),
		wTotalRollingKey NUMERIC(22, 4),
		wIsOperateTran char(1),
		wRollSource VARCHAR(15),
		wPassShowTypeCheck CHAR(1),
		wChipType varchar(3),
		wRecordStage char(1)
	);
	----------------------------------------------------------------------------------------
	
	DECLARE 
		@sTenkBase					NUMERIC(12,6) = 10000.00,
		@sReExchange				CHAR(1) = 'N',				--取消交易後...再交易..要CHECK CHECKOUT STATUS			
		@sTestTranferCentre			CHAR(1) = 'N',
		@sSelfTransfer				CHAR(1) = 'N',
		@sBeginTranCount			INT = 0,
		@sDocHandle					INT,
        @sDocHandle1				INT,
		@sRtnType					VARCHAR(15),				--RTN_ALL = 還原全部  
																--RTN_LOCATION = 還原地區  
																--獨立SP-----RTN_CURR = 還原貨幣(還原貨幣要睇條件, 只可以發生係離場時揀選還原地區)
																--RTN_R_ALL = 還原全部(取消過的交易) 
																--RTN_R_LOCATION = 還原地區(取消過的交易) 
		@sBatchGuid					VARCHAR(30),
		@sCompNo					INT,
		@sCageCodeIn				VARCHAR(14),
		@sCounter					VARCHAR(1),
		@sAgentCodeIn				VARCHAR(14),
		@sRollTranTranNo			VARCHAR(14),
		@sCurrCode					VARCHAR(3),
		@sTableCheckOutAmt			NUMERIC(22, 4),
		@sUpdBy						BIGINT,		
		@sUpdDt						DATETIME2(7) = dbo.fnUTC8Now() ,
		@sAuthBy					BIGINT,
		@sCurDateTime				DATETIME = dbo.fnUTC8Now(),
		@sDate						DATE = dbo.fnUTC8Now(),
		--@sDate_7					DATE = DATEADD(DAY,-7,dbo.fnUTC8Now()),
		@sDate_7					DATE = DATEADD(HOUR,-1,dbo.fnUTC8Now()),
		@sOver7Days					VARCHAR(1) = 'N',
		@sRateType					CHAR(1) = 'D',
		@sMthRate					NUMERIC(12,6),								--月匯 - 所有WIN錢都要轉換
		@sReturnALL					CHAR(1) = 'Y',								--本金連WIN錢還原
		@sReturnCurrCode			VARCHAR(3) = '',							--如果同@sCurrCode 唔同..要睇條件還原貨幣
		@sReturnFxRate				NUMERIC(12,6) = 1,							--還原匯率
		@sReturnAmt					NUMERIC(22,4) = 0,							--還原金額
		@sReturnCompNo				INT,										--還原公司
		@sReturnCageCodeIn			VARCHAR(14),								--還原場館
		@sReturnCounter				VARCHAR(1),									
		@sXMLStr					NVARCHAR(MAX),
		@sLoopStart					INT,
		@sLoopCount					INT,
		@sSubLoopStart				INT,
		@sSubLoopCount				INT
		

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';	

	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN dbo.fnGetGuid(@pMainCompNo,'RCO') ELSE @pGUID END

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pRollingXML
	EXEC sp_xml_preparedocument @sDocHandle1 OUTPUT, @pTransferXML

	-------------------------------------------------------------------------------------------------------------------	
	;WITH cteDefaultCage AS (
		SELECT * FROM dbo.mSysTable WHERE wItemCode LIKE '%DEFAULT_TRANSFER_%'
	)
	SELECT mc.wCompNo AS wCompNo_Fm,
	mc.wCName AS wCName_Fm,
	mc.wLocation,
	0 AS wCompNo ,
	CONVERT(NVARCHAR(30),'') AS wCName,
	dc.wValue AS wCageCodeIn
	INTO #sTranferCompMap
	FROM dbo.mCompany mc 
	INNER JOIN cteDefaultCage dc
	ON dc.wItemCode = 'DEFAULT_TRANSFER_' + UPPER(mc.wLocationGrp)
	
	UPDATE tcm SET
	tcm.wCompNo = mc.wCompNo,
	tcm.wCName = mc2.wCName
    FROM #sTranferCompMap tcm
	INNER JOIN dbo.mCage mc
	ON mc.wCageCodeIn = tcm.wCageCodeIn
	INNER JOIN dbo.mCompany mc2
	ON mc.wCompNo = mc2.wCompNo 	

	-------------------------------------------------------------------------------------------------------------------
    SELECT
    	*
    INTO
    	#sDataSet_RollingCentreCheckOut
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wBatchGuid				VARCHAR(30),
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wCounter				VARCHAR(2),
		wRollTranNo				VARCHAR(14),
		wAgentCodeIn			VARCHAR(14),
		wUpdBy					BIGINT,
		wAuthBy					BIGINT,
		wOutDateTime			DATETIME2,
		wCurrCode				VARCHAR(3),					--貨幣
		wTableCheckOutAmt		NUMERIC(22, 4),				--離枱數 = 現金碼+泥碼+存單
		wTips					NUMERIC(22, 4),				--水錢
		wWinLoss				NUMERIC(22, 4),				--上下數
		wChip					NUMERIC(22, 4),				--泥碼
		wCashChip				NUMERIC(22, 4),				--現金碼
		wRtnType				VARCHAR(15)					--還原方法
	)

	SELECT
    	*
    INTO
    	#sDataSet_RollingCentreCheckOut_Transfer
	FROM OPENXML (@sDocHandle1, 'DataSet/Record', 1)
	WITH (
		wRunID					INT,
		wAgentCodeIn			VARCHAR(14),				
		wType					VARCHAR(20),				--CHIP_B 存卡, CHIP_I 提單, IOU 回M, CASH 現金離場
		wAmount					NUMERIC(22,4),				--金額
		wPenalty				NUMERIC(22,4),				--罰息
		wCurrCode				VARCHAR(3),					--貨幣
		wRefNo					VARCHAR(15),				--回M單
		wRefRID					BIGINT 					
	)
	-------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #TransferData
	(
		-- Tran Header
		RunData CHAR(1),TranID INT, DtlID INT, wTranSeq INT,
		/*******************
		wTransferTranType
		FROM | TO | UPDATE | VOID 
		********************/
		wTransferTranType VARCHAR(6), 
		/*******************
		wTransferType
		CASH | CHIP | IOU | SPIOU | CAPITAL 
		********************/
		wTransferType VARCHAR(20),
		
		-- Tran Data
		RowID					BIGINT
		,wAgentCodeIn			VARCHAR(14)
		,wType					VARCHAR(10)
		,wCompNo				INT
		,wCageCodeIn			VARCHAR(14)
		,wCounter				VARCHAR(2)
		,wAmount				NUMERIC(18, 4)
		,wPenalty				NUMERIC(18, 4)
		,wCurrCode				VARCHAR(3)
		,wFxRate				NUMERIC(38,32)
		,wFxRateToHKD			NUMERIC(12, 6)
		,wRefNo					VARCHAR(20)
		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)
		,wLocationGrp			VARCHAR(15) 
		,wChipStoreType			VARCHAR(10)		--Special with split Store | Win	
		,wShowData				CHAR(1) DEFAULT ('Y')
	)

	CREATE TABLE #sRollingCentreDtl_Update (
		[RowID] BIGINT,
		[wCompNo] INT,
		[wCageCodeIn] VARCHAR(14),
		[wCurDateTime] DATETIME2(7),
		[wBatchGuid] VARCHAR(30),
		[wGuid] VARCHAR(30),
		[wRefRid] BIGINT,
		[wRefNo] VARCHAR(50),
		[wType] VARCHAR(20),
		[wTranType] VARCHAR(5),
		[wCurrCode] VARCHAR(3),
		[wAmount] DECIMAL(18, 4),
		[wTotSetAmt] DECIMAL(19, 4),
		[wSourceType] VARCHAR(15),
		[wStatus] VARCHAR(1),
		[wRemark] NVARCHAR(200),
		[wCurrCode_Org] VARCHAR(3),
		[wFxRate] DECIMAL(12, 6),
		[wCompNo_Org] INT,
		[wCageCodeIn_Org] VARCHAR(14),
		[wAgentCodeIn_Org] VARCHAR(14),
		[wAmount_Org] DECIMAL(18, 4),
		[wSettleRid] BIGINT,
		[wTotSetAmt_Org] DECIMAL(19, 4),
		[RecordStage] VARCHAR(1)
	)

	Create table #sCurrList
	(	
		wCurr VARCHAR(3),
		wCName NVARCHAR(20),
		wEName VARCHAR(20),
		wFxRate DECIMAL(12, 6),
		wFxRateDivide DECIMAL(12, 6),
		wFxRate_Mth DECIMAL(12, 6),
		wFxRateDivide_Mth DECIMAL(12, 6),
		wToCurr VARCHAR(3),
		wCurrCodeAvailable VARCHAR(1)	
	);

	SELECT ROW_NUMBER() OVER(PARTITION BY wType ORDER BY ercd.wCurDateTime) AS wRunID
		,ercd.RowID
		,ercd.wCompNo
		,ercd.wCageCodeIn
		,ercd.wCurDateTime
		,ercd.wBatchGuid
		,ercd.wGuid
		,ercd.wRefRid
		,ercd.wRefNo
		,ercd.wType
		,ercd.wTranType
		,ercd.wCurrCode
		,ercd.wAmount
		,ercd.wTotSetAmt
		,ercd.wAmount_Org
		,ercd.wTotSetAmt_Org
		,ercd.wSourceType
		,ercd.wStatus
		,ercd.wRemark
		,ISNULL(ercd.wCurrCode_Org,ercd.wCurrCode) AS wCurrCode_Org
		,CASE WHEN @sOver7Days = 'Y' THEN ISNULL(scl.wFxRate,1) ELSE ISNULL(ercd.wFxRate,1) END AS wFxRate
		,ISNULL(ercd.wCompNo_Org,ercd.wCompNo) AS wCompNo_Org
		,ISNULL(ercd.wCageCodeIn_Org,ercd.wCageCodeIn) AS wCageCodeIn_Org
		,ISNULL(ercd.wAgentCodeIn_Org,@sAgentCodeIn) AS wAgentCodeIn_Org
		,stcm.wLocation AS wTransferLocation
		,stcm.wCompNo AS wTransferCompNo
		,wRtnAmt = 0
		,wRtnAmt_Org = 0
		INTO #sRollingCentreDtl
		FROM dbo.eRollingCentreDtl ercd 
		INNER JOIN #sTranferCompMap stcm
		ON stcm.wCompNo_Fm = ISNULL(ercd.wCompNo_Org,ercd.wCompNo)
		INNER JOIN #sCurrList scl
		ON scl.wCurr = ercd.wCurrCode_Org
		AND scl.wToCurr = ercd.wCurrCode
		WHERE 1 <> 1

	SELECT ROW_NUMBER() OVER(ORDER BY MIN(wRunID)) AS wRunID,
		rcd.wAgentCodeIn_Org,
		rcd.wCompNo,
		mc1.wCName_Fm,
		rcd.wCageCodeIn,
		rcd.wTransferCompNo,
		mc2.wCageCodeIn AS wTransferCageCodeIn,
		mc2.wCName AS wCName_To,
		rcd.wSourceType,
		rcd.wCurrCode,
		rcd.wFxRate,
		rcd.wCurrCode_Org,
		SUM(wRtnAmt) AS wRtnAmt,
		SUM(rcd.wRtnAmt_Org) AS wRtnAmt_Org
		INTO #sRollingCentreDtl_Grp
		FROM #sRollingCentreDtl rcd
		INNER JOIN #sTranferCompMap mc1
		ON mc1.wCompNo_Fm = rcd.wCompNo
		INNER JOIN #sTranferCompMap mc2
		ON mc2.wCompNo_Fm = rcd.wTransferCompNo
		WHERE 1 <> 1
		GROUP BY rcd.wAgentCodeIn_Org,
					rcd.wCompNo,
					rcd.wCageCodeIn,
					rcd.wTransferCompNo,
					rcd.wSourceType,
					rcd.wFxRate,
					mc2.wCageCodeIn,
					rcd.wCurrCode,
					rcd.wCurrCode_Org,
					mc1.wCName_Fm,
					mc2.wCName

	SELECT *, CAST(0 AS BIGINT) wSettleRid 
	INTO #sRollingCentreDtl_IOU
	FROM #sRollingCentreDtl
	
	INSERT into #sCurrList (wCurr,wCName,wEName,wFxRate,wFxRateDivide,wFxRate_Mth,wFxRateDivide_Mth,wToCurr,wCurrCodeAvailable)
	EXEC spq.GetCurrList '', '', '', '';	

	;WITH cteTransfer AS (
		SELECT 
		ROW_NUMBER() OVER(partition by wType ORDER BY wType DESC) AS wNewRunID, *
		FROM #sDataSet_RollingCentreCheckOut_Transfer rct
	)
	UPDATE ct  SET wRunID = wNewRunID FROM cteTransfer ct
	
	SELECT @sBatchGuid = wBatchGuid,
		@sCompNo = wCompNo,
		@sCageCodeIn = wCageCodeIn,
		@sCounter = wCounter,
		@sAgentCodeIn = wAgentCodeIn,
		@sRollTranTranNo = wRollTranNo,
		@sUpdBy = wUpdBy,
		@sAuthBy = wAuthBy,
		@sCurrCode = wCurrCode,
		@sTableCheckOutAmt = wTableCheckOutAmt,
		@sRtnType = wRtnType
	FROM #sDataSet_RollingCentreCheckOut

	SELECT @sReExchange = 'Y' FROM dbo.eRollingCentreDtl WHERE wBatchGuid = @sBatchGuid AND wType = 'CHECKOUT' AND wRefNo = @sRollTranTranNo AND wStatus = 'O'

	--如果大過7日...本金用日匯還原..WIN 錢只存本地
	SELECT TOP 1 @sOver7Days = CASE WHEN @sDate_7 > wCurDateTime THEN 'Y' ELSE 'N' END 
	,@sRateType = rc.wRateType	
	FROM dbo.eRollingCentreDtl dtl
	INNER JOIN dbo.eRollingCentre rc
	ON dtl.wBatchGuid = rc.wBatchGuid
	WHERE dtl.wBatchGuid = @sBatchGuid ORDER BY wCurDateTime

	--SET @sOver7Days = 'Y'

	-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	
	--Update CompNo Map if same location then change back to local comp
	UPDATE stcm SET stcm.wCompNo = @sCompNo	,
	stcm.wCageCodeIn = @sCageCodeIn	,
	stcm.wCName = mc.wCName
	FROM #sTranferCompMap stcm
	INNER JOIN dbo.mCompany mc
	ON stcm.wLocation = mc.wLocation 
	AND mc.wCompNo = @sCompNo

	--SELECT * FROM #sDataSet_RollingCentreCheckOut
	--SELECT * FROM #sDataSet_RollingCentreCheckOut_Transfer 

	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
			--只有離場先要CHECK..
			IF (@sRtnType IN ('RTN_ALL','RTN_LOCATION')) BEGIN --Checking
				IF (SELECT COUNT(1) FROM dbo.eRollTran ert INNER JOIN #sDataSet_RollingCentreCheckOut ds ON ert.wTranNo = ds.wRollTranNo WHERE ert.wStatus = 'C' AND @sReExchange = 'N') > 0
				BEGIN
					SET @pErrCode = 888
					SET @pErrMsg = N'客人已離場,請檢查記錄'
					RAISERROR ('', 16, 1);
				END

				IF (@sTableCheckOutAmt != (SELECT SUM(wAmount+wPenalty) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType != 'CHIP_I'))
				BEGIN
					SET @pErrCode = 888
					SET @pErrMsg = N'離枱數與交易數不符'
					RAISERROR ('', 16, 1);
				END
			END 

			--退碼 
			--RTN_CURR, RTN_R_ALL, RTN_R_LOCATION 唔會有退碼
			IF (@sRtnType IN ('RTN_ALL','RTN_LOCATION'))
			BEGIN
 				IF (@pTryRun = 'Y')
				BEGIN 
					IF (SELECT SUM(rco.wChip) FROM #sDataSet_RollingCentreCheckOut rco) <> 0 BEGIN
						INSERT INTO #ResulteRCCheckOut
									( wTranType ,
										wAgentCodeIn ,
										wCashChip ,
										wRemark ,
										wAgentCode ,
										wCName ,
										wCurrCode ,
										wGUID
									)
						SELECT '',
							rco.wAgentCodeIn,
							rco.wChip,
							N'退碼 卡號 : ' + ert.wCardCode,
							ma.wAgentCode,
							ma.wCName,
							rco.wCurrCode,
							@pGUID
						FROM #sDataSet_RollingCentreCheckOut rco
						INNER JOIN dbo.mAgent ma  (NOLOCK) ON ma.wAgentCodeIn = rco.wAgentCodeIn
						INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = rco.wRollTranNo
					END
				END
				ELSE
				BEGIN
					IF (SELECT SUM(rco.wChip) FROM #sDataSet_RollingCentreCheckOut rco) <> 0 BEGIN
						;WITH cteLastRollTranDtl AS (
							SELECT TOP 1 ertd.RowID, ertd.wTranNo, ertd.wYear, ertd.wMonth, ertd.wIsMthInterestRoll, ertd.wFxRateChip, ertd.wIsLocalCapital
							FROM dbo.eRollTranDtl ertd (NOLOCK) 
							WHERE ertd.wTranNo = @sRollTranTranNo
							ORDER BY ertd.wRollDateTime DESC
						)
						INSERT INTO #tmpSetRollTranHdr
						(
							wTmpRowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wDate, wShift, wRollDateTime, wChipCode, wCurrCode,
							wStatus, wCustType, wPlayType, wSettleCurrCode, wUpdBy, wUpdDt, wGuid, wIsMthInterestRoll, wIsLocalCapital,
							wIsSkipNation, wPeriodCodeIn, wYear, wMonth, wFxRate, wFxRateChip, wIsRealCash,wRealCashAmt,wCashAmt, 
							wCapitalAmt, wIOUAmt, wCIOUAmt, wMIOUAmt,wSetType
						)
						SELECT 1, sdi.wAgentCodeIn, sdi.wCompNo, sdi.wCageCodeIn, sdi.wCounter, ert.wDate, ert.wShift, NULL, ert.wChipCode, sdi.wCurrCode,
							ert.wStatus, ert.wCustType, ert.wPlayType, ert.wSettleCurrCode, sdi.wUpdBy, NULL, @pGUID, clrtd.wIsMthInterestRoll, clrtd.wIsLocalCapital,
							erc.wIsSkipNation, ert.wPeriodCodeIn, clrtd.wYear,clrtd.wMonth,ert.wFxRate, clrtd.wFxRateChip, 'N',0 AS wRealCashAmt, 0 AS wCashAmt,
							0 AS wCapitalAmt, 0 AS wIOUAmt, 0 AS wCIOUAmt, 0 AS wMIOUAmt, 'NORM'
						FROM #sDataSet_RollingCentreCheckOut sdi 
						INNER JOIN dbo.eRollingCentre erc (NOLOCK) ON erc.wBatchGuid = sdi.wBatchGuid
						INNER JOIN dbo.eRollTran ert (NOLOCK) ON sdi.wRollTranNo = ert.wTranNo
						INNER JOIN cteLastRollTranDtl clrtd (NOLOCK) ON clrtd.wTranNo = sdi.wRollTranNo
					
						INSERT INTO #tmpSetRollTranBody
						(
							wTmpHdrRowID,wAgentCodeIn,wTranRowID,wTranNo,wCardCode,wCashAmt,wCapitalAmt,wIOUAmt,wCIOUAmt,wMIOUAmt,
							wSettleInstantTranNo,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wIOURefNo,wShowType,wTelbSessionID,wRemark,
							wUpdBy,wUpdDt,wGuid,wRolling,--wChipType,
							wRecordStage
						)
						SELECT 1, sdi.wAgentCodeIn, ert.RowID, ert.wTranNo,ert.wCardCode, 0 as wCashAmt,0 as wCapitalAmt,0 as wIOUAmt,0 as wCIOUAmt,0 as wMIOUAmt,
							'' AS wSettleInstantTranNo, '' AS wRefNoOperate, '' AS wRefNoForeign, '' AS wRefNoBPlay, '' AS wIOURefNo, ert.wShowType, '' AS wTelbSessionID, '' AS wRemark,
							sdi.wUpdBy, NULL, @pGUID, (sdi.wChip * -1) AS wRolling, 'I'
						FROM #sDataSet_RollingCentreCheckOut sdi 
						INNER JOIN dbo.eRollingCentre erc (NOLOCK) ON erc.wBatchGuid = sdi.wBatchGuid
						INNER JOIN dbo.eRollTran ert (NOLOCK) ON sdi.wRollTranNo = ert.wTranNo

						DECLARE @sRollHdr XML
						DECLARE @sRollDtl XML
					
						DECLARE @pRollTranRID bigint
					
						SET @sRollHdr = 
										(SELECT * FROM #tmpSetRollTranHdr srth
										FOR XML RAW('Record'), ROOT('DataSet'))
					
						SET @sRollDtl = 
										(SELECT 
										* FROM #tmpSetRollTranBody srtb
										FOR XML RAW('Record'), ROOT('DataSet'))
					
						--SELECT @sRollHdr
					
						--/*
						EXEC [spa].[SetRollingV2]
							@pMainCompNo			= @pMainCompNo,
							@pAgentCodeIn			= @sAgentCodeIn,
							@pBatchGuid				= @sBatchGuid,
							@pRollTranXml			= @sRollHdr,
							@pRollTranDtlXml		= @sRollDtl,
							@pPitTranXml			= null,
							@pErrCode				= @pErrCode OUTPUT,
							@pErrMsg				= @pErrMsg OUTPUT

						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 

						--=================================================
					END

					DECLARE 
						@sRollTranXML			XML,
						@sRollTranRID			BIGINT,
						@sRollTranErrorCode		INT,
						@sRollTranErrorMsg		NVARCHAR(100)
		
					SELECT @sRollTranXML = (
    					SELECT 
							ert.RowID,
							ert.wCompNo,
							ert.wCageCodeIn,
							ert.wTranNo,
							ert.wDate,
							ert.wShift,
							ert.wInDateTime,
							wOutDateTime = ds.wOutDateTime,
							ert.wCounter,
							ert.wRollCount,
							ert.wChipCode,
							ert.wAgentCodeIn,
							ert.wCurrCode,
							ert.wCardCode,
							ert.wRolling,
							ert.wRollingKey,
							ert.wCustWinLoss,
							wStatus = 'C',
							ert.wStatus_Place,
							ert.wStatus_SMS,
							ert.wPeriodCodeIn,
							ert.wUpdBy,
							ert.wUpdDt,
							ert.wAgentStaffName,
							ert.wSettleInstantTranNo,
							ert.wIsOperateTran,
							ert.wIsGrpFirst,
							ert.wIsCageFirst,
							ert.wFxRate,
							ert.wIsPotentialAgent,
							ert.wPotentialFollowUpBy,
							ert.wPotentialFollowUpDt,
							ert.wTableType,
							ert.wRefNoOperate,
							ert.wRefNoForeign,
							ert.wRefNoBPlay,
							ert.wShowType,
							ert.wTelbSessionID,
							ert.wCustType,
							ert.wPlayType,
							wTableCheckOutAmt = ds.wTableCheckOutAmt,
							wTips = ds.wTips,
							wWinLoss = ds.wWinLoss,
							wGuid = @pGUID,
							ert.wIsSkipNation,
							ert.wSettleCurrCode
						FROM #sDataSet_RollingCentreCheckOut ds  
						INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = ds.wRollTranNo 
						FOR XML RAW('Record'), ROOT('DataSet'))
	
					IF (@sReExchange = 'N')
					BEGIN
						EXEC [spa].[SetRollTran]
							@pXML = @sRollTranXML,
							@pActionType = 'U',
							@pMainCompNo = @pMainCompNo,
							@pNonceToken = '', 
							@pRtnTable = 'N',
							@pRtnRowID = @sRollTranRID OUTPUT,
							@pErrCode = @sRollTranErrorCode OUTPUT,	
							@pErrMsg = @sRollTranErrorMsg OUTPUT

							IF @sRollTranErrorCode > 0 BEGIN
								RAISERROR (@sRollTranErrorMsg, 16, 1);
							END 


					END
				END
			END
		
			BEGIN--提單 + 存回 + 還原 + 回M + 提現

				DECLARE @sTranID INT = 1, @sDtlID INT = 1

				--Header
				SELECT 
					wMainCompNo	= @pMainCompNo
					,wMainCageCodeIn = @pMainCageCodeIn
					,wMainCounter = @pMainCounter
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCounter = @sCounter 	
					,wUpdBy	= @sUpdBy
					,wAuthBy = @sAuthBy
					,wDepositor	= (SELECT wCName FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn)
					,wCustomerRid = -1
					,wIDNo = ''
					,wFuncCd = 'spa.SetRollingCentreCheckOut'	
					,wAgentCodeIn = @sAgentCodeIn
				INTO #TransferHeader

				--需要還原既SOURCE
				BEGIN
					INSERT INTO #sRollingCentreDtl
					(
						wRunID,
						RowID,
						wCompNo,
						wCageCodeIn,
						wCurDateTime,
						wBatchGuid,
						wGuid,
						wRefRid,
						wRefNo,
						wType,
						wTranType,
						wCurrCode,
						wAmount,
						wTotSetAmt,
						wAmount_Org,
						wTotSetAmt_Org,
						wSourceType,
						wStatus,
						wRemark,
						wCurrCode_Org,
						wFxRate,
						wCompNo_Org,
						wCageCodeIn_Org,
						wAgentCodeIn_Org,
						wTransferLocation,
						wTransferCompNo,
						wRtnAmt,
						wRtnAmt_Org
					)
					SELECT ROW_NUMBER() OVER(PARTITION BY wType ORDER BY ercd.wCurDateTime) AS wRunID
					,ercd.RowID
					,ercd.wCompNo
					,ercd.wCageCodeIn
					,ercd.wCurDateTime
					,ercd.wBatchGuid
					,ercd.wGuid
					,ercd.wRefRid
					,ercd.wRefNo
					,ercd.wType
					,ercd.wTranType
					,ercd.wCurrCode
					,ercd.wAmount
					,ercd.wTotSetAmt
					,ercd.wAmount_Org
					,ercd.wTotSetAmt_Org
					,ercd.wSourceType
					,ercd.wStatus
					,ercd.wRemark
					,ISNULL(ercd.wCurrCode_Org,ercd.wCurrCode) AS wCurrCode_Org
					,CASE WHEN @sOver7Days = 'Y' THEN ISNULL(scl.wFxRate,1) ELSE ISNULL(ercd.wFxRate,1) END AS wFxRate
					,ISNULL(ercd.wCompNo_Org,ercd.wCompNo) AS wCompNo_Org
					,ISNULL(ercd.wCageCodeIn_Org,ercd.wCageCodeIn) AS wCageCodeIn_Org
					,ISNULL(ercd.wAgentCodeIn_Org,@sAgentCodeIn) AS wAgentCodeIn_Org
					,stcm.wLocation AS wTransferLocation
					,stcm.wCompNo AS wTransferCompNo
					,wRtnAmt = 0
					,wRtnAmt_Org = 0
					FROM dbo.eRollingCentreDtl ercd 
					INNER JOIN #sTranferCompMap stcm
					ON stcm.wCompNo_Fm = ISNULL(ercd.wCompNo_Org,ercd.wCompNo)
					INNER JOIN #sCurrList scl
					ON scl.wCurr = ercd.wCurrCode_Org
					AND scl.wToCurr = ercd.wCurrCode
					WHERE ercd.wBatchGuid = @sBatchGuid
					AND ercd.wType IN ('ECHIP_B','CASH')
					AND (ercd.wTranType = 'CR' OR (ercd.wTranType = 'CS' AND ercd.wType = 'CASH'))
				END

				--需要還原既IOU
				BEGIN
					INSERT INTO #sRollingCentreDtl_IOU
					(
						wRunID,
						RowID,
						wCompNo,
						wCageCodeIn,
						wCurDateTime,
						wBatchGuid,
						wGuid,
						wRefRid,
						wRefNo,
						wType,
						wTranType,
						wCurrCode,
						wAmount,
						wTotSetAmt,
						wAmount_Org,
						wTotSetAmt_Org,
						wSourceType,
						wStatus,
						wRemark,
						wCurrCode_Org,
						wFxRate,
						wCompNo_Org,
						wCageCodeIn_Org,
						wAgentCodeIn_Org,
						wTransferLocation,
						wTransferCompNo,
						wRtnAmt,
						wRtnAmt_Org,
						wSettleRid
					)
					SELECT ROW_NUMBER() OVER(PARTITION BY wType ORDER BY ercd.wCurDateTime) AS wRunID
					,ercd.RowID
					,ercd.wCompNo
					,ercd.wCageCodeIn
					,ercd.wCurDateTime
					,ercd.wBatchGuid
					,ercd.wGuid
					,ercd.wRefRid
					,ercd.wRefNo
					,ercd.wType
					,ercd.wTranType
					,ercd.wCurrCode
					,ercd.wAmount
					,ercd.wTotSetAmt
					,ercd.wAmount_Org
					,ercd.wTotSetAmt_Org
					,ercd.wSourceType
					,ercd.wStatus
					,ercd.wRemark
					,ISNULL(ercd.wCurrCode_Org,ercd.wCurrCode) AS wCurrCode_Org
					,ISNULL(ercd.wFxRate,1) AS wFxRate
					,ISNULL(ercd.wCompNo_Org,ercd.wCompNo) AS wCompNo_Org
					,ISNULL(ercd.wCageCodeIn_Org,ercd.wCageCodeIn) AS wCageCodeIn_Org
					,ISNULL(ercd.wAgentCodeIn_Org,@sAgentCodeIn) AS wAgentCodeIn_Org
					,stcm.wLocation AS wTransferLocation
					,stcm.wCompNo AS wTransferCompNo
					,wRtnAmt = 0
					,wRtnAmt_Org = 0
					,ercd.wSettleRid AS wSettleRid
					FROM dbo.eRollingCentreDtl ercd 
					INNER JOIN #sTranferCompMap stcm
					ON stcm.wCompNo_Fm = ISNULL(ercd.wCompNo_Org,ercd.wCompNo)
					INNER JOIN #sCurrList scl
					ON scl.wCurr = ercd.wCurrCode_Org
					AND scl.wToCurr = ercd.wCurrCode
					WHERE ercd.wBatchGuid = @sBatchGuid
					AND ercd.wType IN ('EIOU','ESPIOU','RTN_EIOU_TMP') 
					AND ercd.wStatus = 'C'
				END

				--計算RTN_EIOU_TMP 如果之前離場有存卡預先存左做存C, 需要計成SETTLE
				IF (SELECT COUNT(*) FROM #sRollingCentreDtl_IOU WHERE wType = 'RTN_EIOU_TMP') > 0
				BEGIN
					UPDATE iou SET 
					iou.wTotSetAmt = CASE WHEN iou.wTotSetAmt + tmp.wAmount > iou.wAmount THEN iou.wAmount ELSE iou.wTotSetAmt + tmp.wAmount END
					FROM #sRollingCentreDtl_IOU iou 
					INNER JOIN #sRollingCentreDtl_IOU tmp
					ON iou.RowID = tmp.wSettleRid
					AND iou.wType IN ('EIOU','ESPIOU')
					AND tmp.wType = 'RTN_EIOU_TMP'

					DELETE FROM #sRollingCentreDtl_IOU WHERE wType = 'RTN_EIOU_TMP'
				END


				--SELECT * FROM #sRollingCentreDtl
				--SELECT * FROM #sRollingCentreDtl_IOU

				--如果只有一個來源就可以連WIN錢都回
				SELECT @sReturnALL = CASE WHEN COUNT(DISTINCT wGuid) > 1 OR @sOver7Days = 'Y' THEN 'N' ELSE 'Y' END  FROM #sRollingCentreDtl 
				IF @sReturnALL = 'Y'
				BEGIN
					--存回當地
					SELECT TOP 1 
					@sReturnCurrCode = wCurrCode_Org 
					,@sReturnFxRate = wFxRate
					,@sReturnCompNo	= map.wCompNo	
					,@sReturnCageCodeIn	= map.wCageCodeIn
					,@sReturnCounter = 1
					FROM #sRollingCentreDtl rcd
					INNER JOIN #sTranferCompMap map
					ON rcd.wCompNo_Org = map.wCompNo_Fm
					
				END
				ELSE
                BEGIN
					--存本地
					SELECT TOP 1
					@sReturnCurrCode = wCurrCode 
					,@sReturnFxRate = 1
					,@sReturnCompNo	= wCompNo	
					,@sReturnCageCodeIn	= wCageCodeIn
					,@sReturnCounter = 1
					FROM #sRollingCentreDtl
				END


				--計算還原-------------------------------------------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'CHIP_B'
				IF (@sLoopCount > 0)
				BEGIN
					WHILE (@sLoopStart <= @sLoopCount)
					BEGIN

						--Loop Source 還原
						SELECT @sReturnAmt = @sReturnAmt + rct.wAmount FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE wType = 'CHIP_B' AND rct.wRunID = @sLoopStart

						SET @sSubLoopStart = 1
						SET @sSubLoopCount = 0
						SELECT @sSubLoopCount = COUNT(*) FROM #sRollingCentreDtl WHERE wType = 'CASH'
						WHILE (@sSubLoopStart <= @sSubLoopCount)
						BEGIN
						
							IF (SELECT COUNT(1) FROM #sRollingCentreDtl WHERE wType = 'CASH' AND wRunID = @sSubLoopStart AND wStatus = 'C' AND wTotSetAmt < wAmount AND wAmount - wTotSetAmt - wRtnAmt > 0) > 0
							BEGIN
								UPDATE rcd SET 							
								rcd.wRtnAmt = CASE WHEN @sReturnAmt > wAmount - wTotSetAmt THEN  wAmount - wTotSetAmt ELSE @sReturnAmt END,
								rcd.wRtnAmt_Org = CASE WHEN @sReturnAmt > wAmount - wTotSetAmt THEN  wAmount - wTotSetAmt ELSE @sReturnAmt END * 1/rcd.wFxRate 
								FROM #sRollingCentreDtl rcd WHERE wType = 'CASH' AND wRunID = @sSubLoopStart AND wAmount - wTotSetAmt - wRtnAmt > 0

								SELECT @sReturnAmt = @sReturnAmt - wRtnAmt
								FROM #sRollingCentreDtl WHERE wType = 'CASH' AND wRunID = @sSubLoopStart AND wRtnAmt > 0

							END					
						
							SET @sSubLoopStart = @sSubLoopStart + 1 						
						END

						--SELECT * FROM #sRollingCentreDtl

						SET @sSubLoopStart = 1
						SET @sSubLoopCount = 0
						SELECT @sSubLoopCount = COUNT(*) FROM #sRollingCentreDtl WHERE wType = 'ECHIP_B'
						WHILE (@sSubLoopStart <= @sSubLoopCount)
						BEGIN
						
							IF (SELECT COUNT(1) FROM #sRollingCentreDtl WHERE wType = 'ECHIP_B' AND wRunID = @sSubLoopStart AND wStatus = 'C' AND wTotSetAmt < wAmount AND wAmount - wTotSetAmt - wRtnAmt > 0) > 0
							BEGIN
								UPDATE rcd SET 							
								rcd.wRtnAmt = CASE WHEN @sReturnAmt > wAmount - wTotSetAmt THEN  wAmount - wTotSetAmt ELSE @sReturnAmt END,
								rcd.wRtnAmt_Org = CASE WHEN @sReturnAmt > wAmount - wTotSetAmt THEN  wAmount - wTotSetAmt ELSE @sReturnAmt END * 1/rcd.wFxRate * CASE WHEN @sRtnType IN ('RTN_LOCATION', 'RTN_R_LOCATION') THEN 0 ELSE 1 END --如果只還原地區...wRtmAmt_Org = 0
								FROM #sRollingCentreDtl rcd WHERE wType = 'ECHIP_B' AND wRunID = @sSubLoopStart AND wAmount - wTotSetAmt - wRtnAmt > 0

								--調整一蚊雞
								UPDATE rcd SET 							
								rcd.wRtnAmt_Org = CASE WHEN wRtnAmt_Org > 0 AND wRtnAmt + ISNULL(wTotSetAmt,0) = wAmount THEN wAmount_Org - ISNULL(wTotSetAmt_Org,0) ELSE wRtnAmt_Org END 
								FROM #sRollingCentreDtl rcd WHERE wType = 'ECHIP_B' AND wRunID = @sSubLoopStart AND wRtnAmt_Org > 0
								

								SELECT @sReturnAmt = @sReturnAmt - wRtnAmt								
								FROM #sRollingCentreDtl WHERE wType = 'ECHIP_B' AND wRunID = @sSubLoopStart AND wRtnAmt > 0

							END					
						
							SET @sSubLoopStart = @sSubLoopStart + 1 						
						END


						INSERT INTO #sRollingCentreDtl_Grp
						(
							wRunID,
							wAgentCodeIn_Org,
							wCompNo,
							wCName_Fm,
							wCageCodeIn,
							wTransferCompNo,
							wTransferCageCodeIn,
							wCName_To,
							wSourceType,
							wCurrCode,
							wFxRate,
							wCurrCode_Org,
							wRtnAmt,
							wRtnAmt_Org
						)
						SELECT ROW_NUMBER() OVER(ORDER BY MIN(wRunID)) AS wRunID,
						rcd.wAgentCodeIn_Org,
						rcd.wCompNo,
						mc1.wCName_Fm,
						rcd.wCageCodeIn,
						rcd.wTransferCompNo,
						mc2.wCageCodeIn AS wTransferCageCodeIn,
						mc2.wCName AS wCName_To,
						rcd.wSourceType,
						rcd.wCurrCode,
						CASE WHEN @sRtnType IN ('RTN_LOCATION', 'RTN_R_LOCATION') THEN 1 ELSE rcd.wFxRate END AS wFxRate,
						CASE WHEN @sRtnType IN ('RTN_LOCATION', 'RTN_R_LOCATION') THEN rcd.wCurrCode ELSE rcd.wCurrCode_Org END AS wCurrCode_Org,
						SUM(wRtnAmt) AS wRtnAmt,
						SUM(rcd.wRtnAmt_Org) AS wRtnAmt_Org
						FROM #sRollingCentreDtl rcd
						INNER JOIN #sTranferCompMap mc1
						ON mc1.wCompNo_Fm = rcd.wCompNo
						INNER JOIN #sTranferCompMap mc2
						ON mc2.wCompNo_Fm = rcd.wTransferCompNo
						GROUP BY rcd.wAgentCodeIn_Org,
						rcd.wCompNo,
						rcd.wCageCodeIn,
						rcd.wTransferCompNo,
						rcd.wSourceType,
						rcd.wFxRate,
						mc2.wCageCodeIn,
						rcd.wCurrCode,
						rcd.wCurrCode_Org,
						mc1.wCName_Fm,
						mc2.wCName

						SET @sLoopStart = @sLoopStart + 1
					END
									
				END

				--SELECT * FROM #sRollingCentreDtl					
				--SELECT @sReturnAmt AS '未分配WIN 錢',* FROM #sRollingCentreDtl_Grp

				--提單------------------------------------------------------------------------------------------------------------------------------------------			
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'CHIP_I'
				IF (@sLoopCount > 0)
				BEGIN

					WHILE (@sLoopStart <= @sLoopCount)
					BEGIN

						TRUNCATE TABLE #TransferData
						SET @sTranID = 1
						SET @sDtlID = 1

						INSERT INTO #TransferData
						( RunData ,
							TranID ,
							DtlID ,
							wTranSeq ,
							wTransferTranType ,
							wTransferType ,
							RowID ,
							wAgentCodeIn ,
							wType ,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAmount ,
							wPenalty ,
							wCurrCode ,
							wFxRate ,
							wFxRateToHKD ,
							wRefNo ,
							wRemark ,
							wSysRemark ,
							wLocationGrp ,
							wChipStoreType
						)
						SELECT 
						RunData = 'Y'					
						,TranID = @sTranID
						,DtlID = @sDtlID
						,wTranSeq = @sDtlID
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,RowID = rct.wRefRID
						,wAgentCodeIn = @sAgentCodeIn
						,wType = 'I'
						,wCompNo = @sCompNo
						,wCageCodeIn = @sCageCodeIn
						,wCounter = @sCounter
						,wAmount = rct.wAmount
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = rct.wRefNo
						,wRemark = N'離場提單 ' + rct.wRefNo + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬 '
						,wSysRemark = N'' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'CHIP_I' AND rct.wRunID = @sLoopStart

						INSERT INTO #TransferData
						( RunData ,
							TranID ,
							DtlID ,
							wTranSeq ,
							wTransferTranType ,
							wTransferType ,
							RowID ,
							wAgentCodeIn ,
							wType ,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAmount ,
							wPenalty ,
							wCurrCode ,
							wFxRate ,
							wFxRateToHKD ,
							wRefNo ,
							wRemark ,
							wSysRemark ,
							wLocationGrp ,
							wChipStoreType
						)
						SELECT 
						RunData = 'Y'					
						,TranID = @sTranID
						,DtlID = @sDtlID + 1
						,wTranSeq = @sDtlID + 1
						,wTransferTranType = 'TO'
						,wTransferType = 'CASH'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn
						,wType = ''
						,wCompNo = @sCompNo
						,wCageCodeIn = @sCageCodeIn
						,wCounter = @sCounter
						,wAmount = rct.wAmount
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''
						,wRemark = N'離場提單 ' + rct.wRefNo + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬 '
						,wSysRemark = N'' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'CHIP_I' AND rct.wRunID = @sLoopStart

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResulteRCCheckOut
								( wTranType ,
								  wAgentCodeIn ,
								  wCashChip ,
								  wRemark ,
								  wAgentCode ,
								  wCName ,
								  wCurrCode ,
								  wGUID
								)
						SELECT wTranType = CASE WHEN wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END,
							   td.wAgentCodeIn ,
							   wCashChip = wAmount,
							   td.wRemark ,
							   wAgentCode = ma.wAgentCode,
							   wCName = ma.wCName,
							   td.wCurrCode ,
							   wGUID = @pGUID
						FROM #TransferData td
						INNER JOIN dbo.mAgent ma
						ON td.wAgentCodeIn = ma.wAgentCodeIn
						WHERE wTransferType = 'CHIP'

						--Insert TransferCentre------------------------------------------------------------------------
						IF (@pTryRun = 'N' OR @sTestTranferCentre = 'Y')
						BEGIN
							IF (SELECT COUNT(1) FROM #TransferData) > 0
							BEGIN
								SET @sXMLStr = ''

								SET @sXMLStr = (SELECT
								(SELECT * FROM #TransferHeader
								FOR XML RAW('TransferModel'), TYPE) ,
				
								(SELECT * FROM #TransferData td
								FOR XML RAW('TransferModelDtl'), TYPE), 

								(SELECT 
								DtlID = '1'
								,wStoreType = 'STORE_C'
								,wTtlAmt = rct.wAmount
								FROM #sDataSet_RollingCentreCheckOut_Transfer rct
								WHERE rct.wType = 'CHIP_I' AND rct.wRunID = @sLoopStart
								FOR XML RAW('ChipTranDtl'), TYPE) 

								FOR XML PATH('DataSet'))

								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'N', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
								IF @pErrCode > 0 BEGIN
									IF @sTestTranferCentre = 'Y'
									BEGIN
										SELECT @sXMLStr
									END
									RAISERROR (@pErrMsg, 16, 1);
								END 
							END					
						END

						--SELECT @pErrMsg
						--SELECT * FROM #TransferData td

						--------------------------------------------------------------------------
						SET @sLoopStart = @sLoopStart + 1 
					END
				END			
				
				--SELECT * FROM #sRollingCentreDtl_Grp

				--調整存入本地金額
				--離枱數需要完整存入, 如有 *存本地* 還原則部份還原成原本類型,其他存回成WIN(如果本金為M 則存回成存C), 之後再還原 原本地區/回M
				--存C 要計算...之前離場存回數字..如果出M 後離場..存回要加一條存C 記數
				BEGIN
					DECLARE @sStoreLocal NUMERIC(22,4) = 0, @sStoreLocalWin NUMERIC(22,4) = 0, @sStoreLocalStoreC NUMERIC(22,4) = 0
					SELECT @sStoreLocal = ISNULL(SUM(srcdg.wRtnAmt),0) FROM #sRollingCentreDtl_Grp srcdg 
					WHERE srcdg.wTransferCompNo = @sCompNo 
					AND srcdg.wCompNo = @sCompNo
					AND srcdg.wCurrCode = srcdg.wCurrCode_Org
					AND @sAgentCodeIn = srcdg.wAgentCodeIn_Org
					
					
					SELECT @sStoreLocalStoreC = ISNULL(SUM(wAmount - wTotSetAmt),0) FROM #sRollingCentreDtl_IOU WHERE wType IN ('EIOU','ESPIOU')
					SET @sStoreLocalStoreC = CASE WHEN @sStoreLocalStoreC > @sReturnAmt THEN @sReturnAmt ELSE @sStoreLocalStoreC END 
					SET @sStoreLocalWin = @sTableCheckOutAmt - @sStoreLocal - @sStoreLocalStoreC
					
					--SELECT @sTableCheckOutAmt AS N'離枱數', @sReturnAmt AS N'未分配WIN 錢' , @sStoreLocalWin AS N'需要本地先存WIN', @sStoreLocalStoreC AS N'需要本地先存STORE_C (未還原M單)' , @sStoreLocal AS N'本地存款'

					--存C
					IF @sStoreLocalStoreC > 0 
					BEGIN

						--計算 RTN_EIOU_TMP
						DECLARE @sRTN_EIOU_TMP NUMERIC(22,4) = @sStoreLocalStoreC, @sRTN_EIOU_AMT NUMERIC(22,4) = 0
						SET @sLoopStart = 1
						SET @sLoopCount = 0
						SELECT @sLoopCount = COUNT(*) FROM #sRollingCentreDtl_IOU 
						IF (@sLoopCount > 0)
						BEGIN

							UPDATE iou SET 							
							iou.wRtnAmt = CASE WHEN @sRTN_EIOU_TMP > (wAmount - wTotSetAmt) THEN (wAmount - wTotSetAmt) ELSE @sRTN_EIOU_TMP END 
							,@sRTN_EIOU_AMT = @sRTN_EIOU_TMP - (wAmount - wTotSetAmt)
							,@sRTN_EIOU_TMP = @sRTN_EIOU_TMP - @sRTN_EIOU_AMT
							FROM #sRollingCentreDtl_IOU iou WHERE iou.wRunID = @sLoopStart AND (wAmount - wTotSetAmt) > 0

							--SELECT * FROM #sRollingCentreDtl_IOU WHERE wRunID = @sLoopStart

							SET @sLoopStart = @sLoopStart + 1
						END


						IF (SELECT COUNT(*) FROM #sRollingCentreDtl_Grp WHERE wCompNo = @sCompNo AND wTransferCompNo = @sCompNo AND wCurrCode = wCurrCode_Org AND wSourceType = 'STORE_C') > 0
						BEGIN
							UPDATE rc SET rc.wRtnAmt = rc.wRtnAmt + @sStoreLocalStoreC
							FROM #sRollingCentreDtl_Grp rc WHERE wCompNo = @sCompNo AND wTransferCompNo = @sCompNo AND wCurrCode = wCurrCode_Org AND wSourceType = 'STORE_C'
						END
						ELSE
						BEGIN
							INSERT INTO #sRollingCentreDtl_Grp
							SELECT wRunID = (SELECT COUNT(1) + 1 FROM #sRollingCentreDtl_Grp srcdg)
							,wAgentCodeIn_Org = @sAgentCodeIn
							,stcm.wCompNo
							,stcm.wCName_Fm
							,stcm.wCageCodeIn
							,wTransferCompNo = stcm.wCompNo  
							,wTransferCageCodeIn = stcm.wCageCodeIn  
							,wCompNo_To = stcm.wCName_Fm 
							,wSourceType = 'STORE_C'
							,wCurrCode = @sCurrCode
							,wFxRate = 1
							,wCurrCode_Org = @sCurrCode
							,wRtnAmt = @sStoreLocalStoreC
							,wRtnAmt_Org = 0
							FROM #sTranferCompMap stcm
							WHERE stcm.wCompNo_Fm = @sCompNo
						
						END
					END
										
					--WIN
					IF @sStoreLocalWin > 0 
					BEGIN
						IF (SELECT COUNT(*) FROM #sRollingCentreDtl_Grp WHERE wCompNo = @sCompNo AND wTransferCompNo = @sCompNo AND wCurrCode = wCurrCode_Org AND wSourceType = 'WIN') > 0
						BEGIN
							UPDATE rc SET rc.wRtnAmt = rc.wRtnAmt + @sStoreLocalWin
							FROM #sRollingCentreDtl_Grp rc WHERE wCompNo = @sCompNo AND wTransferCompNo = @sCompNo AND wCurrCode = wCurrCode_Org AND wSourceType = 'WIN'
						END
						ELSE
						BEGIN
							INSERT INTO #sRollingCentreDtl_Grp
							SELECT wRunID = (SELECT COUNT(1) + 1 FROM #sRollingCentreDtl_Grp srcdg)
							,wAgentCodeIn_Org = @sAgentCodeIn
							,stcm.wCompNo
							,stcm.wCName_Fm
							,stcm.wCageCodeIn
							,wTransferCompNo = stcm.wCompNo  
							,wTransferCageCodeIn = stcm.wCageCodeIn  
							,wCompNo_To = stcm.wCName_Fm 
							,wSourceType = 'WIN'
							,wCurrCode = @sCurrCode
							,wFxRate = 1
							,wCurrCode_Org = @sCurrCode
							,wRtnAmt = @sStoreLocalWin
							,wRtnAmt_Org = 0
							FROM #sTranferCompMap stcm
							WHERE stcm.wCompNo_Fm = @sCompNo
						
						END
					END
				END

				--SELECT * FROM #sRollingCentreDtl_Grp

				--存回 離枱數 --先存本地------------------------------------------------------------------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sRollingCentreDtl_Grp 
				IF (@sLoopCount > 0)
				BEGIN
					WHILE (@sLoopStart <= @sLoopCount)
					BEGIN
						TRUNCATE TABLE #TransferData
						SET @sTranID = 1
						SET @sDtlID = 1

						INSERT INTO #TransferData
						( RunData ,
							TranID ,
							DtlID ,
							wTranSeq ,
							wTransferTranType ,
							wTransferType ,
							RowID ,
							wAgentCodeIn ,
							wType ,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAmount ,
							wPenalty ,
							wCurrCode ,
							wFxRate ,
							wFxRateToHKD ,
							wRefNo ,
							wRemark ,
							wSysRemark ,
							wLocationGrp ,
							wChipStoreType
						)
						SELECT 
						RunData = 'Y'					
						,TranID = @sTranID
						,DtlID = @sDtlID
						,wTranSeq = @sDtlID
						,wTransferTranType = 'FROM'
						,wTransferType = 'CASH'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn
						,wType = 'B'
						,wCompNo = @sCompNo
						,wCageCodeIn = @sCageCodeIn
						,wCounter = @sCounter
						,wAmount = rcd.wRtnAmt
						,wPenalty = 0
						,wCurrCode = rcd.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'完場存入' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬 '
						+ CASE 
								WHEN rcd.wSourceType IN ('STORE_C','CASH') THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END
						,wSysRemark = N'完場存入' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬 '
						+ CASE 
								WHEN rcd.wSourceType IN ('STORE_C','CASH') THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sRollingCentreDtl_Grp rcd 
						INNER JOIN #sCurrList cl
						ON rcd.wCurrCode = cl.wCurr
						AND cl.wToCurr = 'HKD'
						WHERE wRunID = @sLoopStart AND wRtnAmt > 0
							AND rcd.wCompNo = rcd.wTransferCompNo 
							AND rcd.wCurrCode = rcd.wCurrCode_Org
							AND rcd.wAgentCodeIn_Org = @sAgentCodeIn

						INSERT INTO #TransferData
						( RunData ,
							TranID ,
							DtlID ,
							wTranSeq ,
							wTransferTranType ,
							wTransferType ,
							RowID ,
							wAgentCodeIn ,
							wType ,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAmount ,
							wPenalty ,
							wCurrCode ,
							wFxRate ,
							wFxRateToHKD ,
							wRefNo ,
							wRemark ,
							wSysRemark ,
							wLocationGrp ,
							wChipStoreType
						)
						SELECT 
						RunData = 'Y'					
						,TranID = @sTranID
						,DtlID = @sDtlID + 1
						,wTranSeq = @sDtlID + 1
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn
						,wType = 'B'
						,wCompNo = @sCompNo
						,wCageCodeIn = @sCageCodeIn
						,wCounter = @sCounter
						,wAmount = rcd.wRtnAmt
						,wPenalty = 0
						,wCurrCode = rcd.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = cl.wFxRate
						,wRefNo = ''
						,wRemark = N'完場存入' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
						+ CASE 
								WHEN rcd.wSourceType IN ('STORE_C','CASH') THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END
						,wSysRemark = N'完場存入' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
						+ CASE 
								WHEN rcd.wSourceType IN ('STORE_C','CASH') THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sRollingCentreDtl_Grp rcd 
						INNER JOIN #sCurrList cl
						ON rcd.wCurrCode = cl.wCurr
						AND cl.wToCurr = 'HKD'
						WHERE wRunID = @sLoopStart AND wRtnAmt > 0
							AND rcd.wCompNo = rcd.wTransferCompNo 
							AND rcd.wCurrCode = rcd.wCurrCode_Org
							AND rcd.wAgentCodeIn_Org = @sAgentCodeIn

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResulteRCCheckOut
								( wTranType ,
								  wAgentCodeIn ,
								  wCashChip ,
								  wRemark ,
								  wAgentCode ,
								  wCName ,
								  wCurrCode ,
								  wGUID
								)
						SELECT wTranType = CASE WHEN wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END,
							   td.wAgentCodeIn ,
							   wCashChip = wAmount,
							   td.wRemark ,
							   wAgentCode = ma.wAgentCode,
							   wCName = ma.wCName,
							   td.wCurrCode ,
							   wGUID = @pGUID
						FROM #TransferData td
						INNER JOIN dbo.mAgent ma
						ON td.wAgentCodeIn = ma.wAgentCodeIn
						WHERE wTransferType = 'CHIP'

						--Insert TransferCentre------------------------------------------------------------------------
						IF (@pTryRun = 'N' OR @sTestTranferCentre = 'Y')
						BEGIN
							IF (SELECT COUNT(1) FROM #TransferData) > 0
							BEGIN
								SET @sXMLStr = ''

								SET @sXMLStr = (SELECT
								(SELECT * FROM #TransferHeader
								FOR XML RAW('TransferModel'), TYPE) ,
				
								(SELECT * FROM #TransferData td
								FOR XML RAW('TransferModelDtl'), TYPE), 

								(SELECT 
								DtlID = '2'
								,wStoreType = CASE WHEN rcd.wSourceType = 'CASH' THEN 'STORE_C' ELSE rcd.wSourceType END 
								FROM #sRollingCentreDtl_Grp rcd
								WHERE wRunID = @sLoopStart
								FOR XML RAW('ChipTranDtl'), TYPE) 

								FOR XML PATH('DataSet'))

								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'N', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
								IF @pErrCode > 0 BEGIN
									IF @sTestTranferCentre = 'Y'
									BEGIN
										SELECT @sXMLStr
									END
									RAISERROR (@pErrMsg, 16, 1);
								END 
							END					
						END

						--SELECT @pErrMsg
						--SELECT * FROM #TransferData td

						--------------------------------------------------------------------------

						SET @sLoopStart = @sLoopStart + 1 
					END
				END
				
				--存卡 還原本金------------------------------------------------------------------------------------------------------------------------------------------
				--只有地區/貨幣/AGENT 唔同先要還原
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sRollingCentreDtl_Grp 
				IF (@sLoopCount > 0)
				BEGIN
					WHILE (@sLoopStart <= @sLoopCount)
					BEGIN
						SET @sSelfTransfer = 'N'
						SELECT @sSelfTransfer = CASE WHEN COUNT(1) > 0 THEN 'Y' ELSE 'N' END FROM #sRollingCentreDtl_Grp WHERE wAgentCodeIn_Org = @sAgentCodeIn AND wRunID = @sLoopStart 

						TRUNCATE TABLE #TransferData
						SET @sTranID = 1
						SET @sDtlID = 1

						INSERT INTO #TransferData
							( RunData ,
								TranID ,
								DtlID ,
								wTranSeq ,
								wTransferTranType ,
								wTransferType ,
								RowID ,
								wAgentCodeIn ,
								wType ,
								wCompNo ,
								wCageCodeIn ,
								wCounter ,
								wAmount ,
								wPenalty ,
								wCurrCode ,
								wFxRate ,
								wFxRateToHKD ,
								wRefNo ,
								wRemark ,
								wSysRemark ,
								wLocationGrp ,
								wChipStoreType
							)
							SELECT 
							RunData = 'Y'					
							,TranID = @sTranID
							,DtlID = @sDtlID
							,wTranSeq = @sDtlID
							,wTransferTranType = 'FROM'
							,wTransferType = 'CHIP'
							,RowID = 0
							,wAgentCodeIn = @sAgentCodeIn
							,wType = 'B'
							,wCompNo = @sCompNo
							,wCageCodeIn = @sCageCodeIn
							,wCounter = @sCounter
							,wAmount = rcd.wRtnAmt
							,wPenalty = 0
							,wCurrCode = rcd.wCurrCode  
							,wFxRate = 1 / rcd.wFxRate
							,wFxRateToHKD = cl.wFxRate
							,wRefNo = ''
							,wRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END
							+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END
							,wSysRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END
							+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END 
							,wLocationGrp = ''
							,wChipStoreType = ''

							FROM #sRollingCentreDtl_Grp rcd 
							INNER JOIN #sCurrList cl
							ON rcd.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'
							WHERE wRunID = @sLoopStart AND wRtnAmt > 0
							AND (rcd.wCompNo <> rcd.wTransferCompNo 
							OR rcd.wCurrCode <> rcd.wCurrCode_Org
							OR rcd.wAgentCodeIn_Org <> @sAgentCodeIn)

						INSERT INTO #TransferData
							( RunData ,
								TranID ,
								DtlID ,
								wTranSeq ,
								wTransferTranType ,
								wTransferType ,
								RowID ,
								wAgentCodeIn ,
								wType ,
								wCompNo ,
								wCageCodeIn ,
								wCounter ,
								wAmount ,
								wPenalty ,
								wCurrCode ,
								wFxRate ,
								wFxRateToHKD ,
								wRefNo ,
								wRemark ,
								wSysRemark ,
								wLocationGrp ,
								wChipStoreType
							)
							SELECT 
							RunData = 'Y'					
							,TranID = @sTranID
							,DtlID = @sDtlID + 1
							,wTranSeq = @sDtlID + 1
							,wTransferTranType = 'TO'
							,wTransferType = 'CHIP'
							,RowID = 0
							,wAgentCodeIn = wAgentCodeIn_Org
							,wType = 'B'
							,wCompNo = rcd.wTransferCompNo
							,wCageCodeIn = rcd.wTransferCageCodeIn
							,wCounter = '1'
							,wAmount = CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END 
							,wPenalty = 0
							,wCurrCode = rcd.wCurrCode_Org
							,wFxRate = 1
							,wFxRateToHKD = cl.wFxRate
							,wRefNo = ''
							,wRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase) AS VARCHAR(50)) + N'萬 '
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END
							+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END
							,wSysRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase) AS VARCHAR(50)) + N'萬 '
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END
							+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END 
							,wLocationGrp = ''
							,wChipStoreType = ''

							FROM #sRollingCentreDtl_Grp rcd 
							INNER JOIN #sCurrList cl
							ON rcd.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'		
							WHERE wRunID = @sLoopStart AND wRtnAmt > 0
							AND (rcd.wCompNo <> rcd.wTransferCompNo 
							OR rcd.wCurrCode <> rcd.wCurrCode_Org
							OR rcd.wAgentCodeIn_Org <> @sAgentCodeIn)
						
						--如果自己還原比自己需要加多一條存入
						IF (@sSelfTransfer = 'Y') 
						BEGIN
							INSERT INTO #TransferData
							( RunData ,
								TranID ,
								DtlID ,
								wTranSeq ,
								wTransferTranType ,
								wTransferType ,
								RowID ,
								wAgentCodeIn ,
								wType ,
								wCompNo ,
								wCageCodeIn ,
								wCounter ,
								wAmount ,
								wPenalty ,
								wCurrCode ,
								wFxRate ,
								wFxRateToHKD ,
								wRefNo ,
								wRemark ,
								wSysRemark ,
								wLocationGrp ,
								wChipStoreType,
								wShowData
							)
							SELECT 
							RunData = 'Y'					
							,TranID = @sTranID + 1
							,DtlID = @sDtlID + 2
							,wTranSeq = @sDtlID + 2
							,wTransferTranType = 'TO'
							,wTransferType = 'CHIP'
							,RowID = 0
							,wAgentCodeIn = wAgentCodeIn_Org
							,wType = 'B'
							,wCompNo = rcd.wTransferCompNo
							,wCageCodeIn = rcd.wTransferCageCodeIn
							,wCounter = '1'
							,wAmount = CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END 
							,wPenalty = 0
							,wCurrCode = rcd.wCurrCode_Org
							,wFxRate = 1
							,wFxRateToHKD = cl.wFxRate
							,wRefNo = ''
							,wRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase) AS VARCHAR(50)) + N'萬 '
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END
							+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END
							,wSysRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase) AS VARCHAR(50)) + N'萬 '
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							END
							+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END 
							,wLocationGrp = ''
							,wChipStoreType = ''
							,'N'
							FROM #sRollingCentreDtl_Grp rcd 
							INNER JOIN #sCurrList cl
							ON rcd.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'		
							WHERE wRunID = @sLoopStart AND wRtnAmt > 0
							AND (rcd.wCompNo <> rcd.wTransferCompNo 
							OR rcd.wCurrCode <> rcd.wCurrCode_Org
							OR rcd.wAgentCodeIn_Org <> @sAgentCodeIn)
						END

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResulteRCCheckOut
								( wTranType ,
									wAgentCodeIn ,
									wCashChip ,
									wRemark ,
									wAgentCode ,
									wCName ,
									wCurrCode ,
									wGUID
								)
						SELECT wTranType = CASE WHEN wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END,
								td.wAgentCodeIn ,
								wCashChip = wAmount,
								td.wRemark ,
								wAgentCode = ma.wAgentCode,
								wCName = ma.wCName,
								td.wCurrCode ,
								wGUID = @pGUID
						FROM #TransferData td
						INNER JOIN dbo.mAgent ma
						ON td.wAgentCodeIn = ma.wAgentCodeIn
						WHERE td.wTransferType = 'CHIP'
						AND td.wShowData = 'Y'

						--Insert TransferCentre------------------------------------------------------------------------
						IF (@pTryRun = 'N' OR @sTestTranferCentre = 'Y')
						BEGIN
							IF (SELECT COUNT(1) FROM #TransferData) > 0
							BEGIN
								SET @sXMLStr = ''

								SET @sXMLStr = (SELECT
								(SELECT * , wSelfTransfer = @sSelfTransfer FROM #TransferHeader
								FOR XML RAW('TransferModel'), TYPE) ,
				
								(SELECT * FROM #TransferData td
								FOR XML RAW('TransferModelDtl'), TYPE), 

								(SELECT 
								DtlID = '1'
								,wStoreType = 'WIN'
								FOR XML RAW('ChipTranDtl'), TYPE),

								(SELECT 
								DtlID = '2'
								,wStoreType = rcd.wSourceType
								FROM #sRollingCentreDtl_Grp rcd
								WHERE wRunID = @sLoopStart
								FOR XML RAW('ChipTranDtl'), TYPE) ,
								
								(SELECT 
								DtlID = '3'
								,wStoreType = rcd.wSourceType
								FROM #sRollingCentreDtl_Grp rcd
								WHERE wRunID = @sLoopStart
								FOR XML RAW('ChipTranDtl'), TYPE) 

								FOR XML PATH('DataSet'))

								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'N', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
				
								IF @pErrCode > 0 BEGIN
									IF @sTestTranferCentre = 'Y'
									BEGIN
										SELECT @sXMLStr
									END
									RAISERROR (@pErrMsg, 16, 1);
								END 
							END					
						END

						--SELECT @pErrMsg
						--SELECT * FROM #TransferData td

						--------------------------------------------------------------------------
						
						SET @sLoopStart = @sLoopStart + 1 
					END
					
				END
				
				--如果有餘數------------------------------------------------------------------------------------------------------------------------------------------
				--1 ReturnAll = 'Y' 需要全部以WIN 及當時RATE 轉回
				--2 RateType = 'M' 全部轉走 以月匯
				--3 其餘用日RATE 轉走
				--條件
				--1.唔同貨幣
				--2.7日內

				--SELECT @sCurrCode AS '存入貨幣',
				--@sReturnCurrCode AS '原貨幣',
				--@sReturnAmt AS '需要還原金額',
				--@sReturnALL AS 'WIN 錢是否還原',
				--@sRateType AS '日月匯',
				--@sOver7Days AS '是否已過7 日',
				--@sRtnType AS '還原類',
				--@sReturnCompNo AS '還原公司',
				--@sReturnCageCodeIn AS '還原場館',
				--@sReturnCounter AS '還原櫃';
				
				IF @sReturnAmt > 0 
				AND (@sReturnALL = 'Y' OR @sRateType = 'M') 
				AND @sCurrCode != @sReturnCurrCode
				AND @sRtnType NOT IN ('RTN_LOCATION', 'RTN_R_LOCATION')
				BEGIN
					
					TRUNCATE TABLE #TransferData
					SET @sTranID = 1
					SET @sDtlID = 1

					INSERT INTO #TransferData
					( RunData ,
						TranID ,
						DtlID ,
						wTranSeq ,
						wTransferTranType ,
						wTransferType ,
						RowID ,
						wAgentCodeIn ,
						wType ,
						wCompNo ,
						wCageCodeIn ,
						wCounter ,
						wAmount ,
						wPenalty ,
						wCurrCode ,
						wFxRate ,
						wFxRateToHKD ,
						wRefNo ,
						wRemark ,
						wSysRemark ,
						wLocationGrp ,
						wChipStoreType,
						wShowData
					)
					SELECT 
					RunData = 'Y'					
					,TranID = @sTranID
					,DtlID = @sDtlID
					,wTranSeq = @sDtlID
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wType = 'B'
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCounter = @sCounter
					,wAmount = @sReturnAmt
					,wPenalty = 0
					,wCurrCode = @sCurrCode
					,wFxRate = 1 / @sReturnFxRate
					,wFxRateToHKD = (select wFxRate from #sCurrList where wCurr = @sCurrCode and wToCurr = 'HKD')
					,wRefNo = ''
					,wRemark = N'資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
					+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
					+ N'贏錢'
					+ CASE WHEN @sCurrCode <> @sReturnCurrCode THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(@sReturnFxRate,6))) AS VARCHAR(50)) ELSE '' END
					,wSysRemark = N'資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
					+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
					+ N'贏錢'
					+ CASE WHEN @sCurrCode <> @sReturnCurrCode THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(@sReturnFxRate,6))) AS VARCHAR(50)) ELSE '' END 
					,wLocationGrp = ''
					,wChipStoreType = 'WIN'
					,'Y'
					FROM dbo.mCompany mc 
					LEFT JOIN mCompany mc2 ON mc2.wCompNo = @sReturnCompNo
					WHERE mc.wCompNo = @sCompNo

					INSERT INTO #TransferData
					( RunData ,
						TranID ,
						DtlID ,
						wTranSeq ,
						wTransferTranType ,
						wTransferType ,
						RowID ,
						wAgentCodeIn ,
						wType ,
						wCompNo ,
						wCageCodeIn ,
						wCounter ,
						wAmount ,
						wPenalty ,
						wCurrCode ,
						wFxRate ,
						wFxRateToHKD ,
						wRefNo ,
						wRemark ,
						wSysRemark ,
						wLocationGrp ,
						wChipStoreType,
						wShowData
					)
					SELECT 
					RunData = 'Y'					
					,TranID = @sTranID
					,DtlID = @sDtlID + 1
					,wTranSeq = @sDtlID + 1
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,RowID = 0
					,wAgentCodeIn = @sAgentCodeIn
					,wType = 'B'
					,wCompNo = @sReturnCompNo
					,wCageCodeIn = @sReturnCageCodeIn
					,wCounter = @sReturnCounter
					,wAmount = FLOOR(@sReturnAmt / @sReturnFxRate)
					,wPenalty = 0
					,wCurrCode = @sReturnCurrCode 
					,wFxRate = 1 
					,wFxRateToHKD = (select wFxRate from #sCurrList where wCurr = @sReturnCurrCode and wToCurr = 'HKD')
					,wRefNo = ''
					,wRemark = N'資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
					+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
					+ N'贏錢'
					+ CASE WHEN @sCurrCode <> @sReturnCurrCode THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(@sReturnFxRate,6))) AS VARCHAR(50)) ELSE '' END
					,wSysRemark = N'資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
					+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
					+ N'贏錢'
					+ CASE WHEN @sCurrCode <> @sReturnCurrCode THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(@sReturnFxRate,6))) AS VARCHAR(50)) ELSE '' END 
					,wLocationGrp = ''
					,wChipStoreType = 'WIN'
					,'Y'
					FROM dbo.mCage mc 
					LEFT JOIN mCage mc2 ON mc2.wCageCodeIn = @sReturnCageCodeIn
					WHERE mc.wCageCodeIn = @sCageCodeIn

					--如果自己還原比自己需要加多一條存入
					BEGIN
						INSERT INTO #TransferData
						( RunData ,
							TranID ,
							DtlID ,
							wTranSeq ,
							wTransferTranType ,
							wTransferType ,
							RowID ,
							wAgentCodeIn ,
							wType ,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAmount ,
							wPenalty ,
							wCurrCode ,
							wFxRate ,
							wFxRateToHKD ,
							wRefNo ,
							wRemark ,
							wSysRemark ,
							wLocationGrp ,
							wChipStoreType,
							wShowData
						)
						SELECT 
						RunData = 'Y'					
						,TranID = @sTranID + 1
						,DtlID = @sDtlID + 2
						,wTranSeq = @sDtlID + 2
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn
						,wType = 'B'
						,wCompNo = @sReturnCompNo
						,wCageCodeIn = @sReturnCageCodeIn
						,wCounter = '1'
						,wAmount = FLOOR(@sReturnAmt / @sReturnFxRate)
						,wPenalty = 0
						,wCurrCode = @sReturnCurrCode
						,wFxRate = 1
						,wFxRateToHKD = (select wFxRate from #sCurrList where wCurr = @sReturnCurrCode and wToCurr = 'HKD')
						,wRefNo = ''
						,wRemark = N'資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
						+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
						+ N'贏錢'
						+ CASE WHEN @sCurrCode <> @sReturnCurrCode THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(@sReturnFxRate,6))) AS VARCHAR(50)) ELSE '' END
						,wSysRemark = N'資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
						+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
						+ N'贏錢'
						+ CASE WHEN @sCurrCode <> @sReturnCurrCode THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(@sReturnFxRate,6))) AS VARCHAR(50)) ELSE '' END 
						,wLocationGrp = ''
						,wChipStoreType = ''
						,'N'
						FROM dbo.mCage mc 
						LEFT JOIN mCage mc2 ON mc2.wCageCodeIn = @sReturnCageCodeIn
						WHERE mc.wCageCodeIn = @sCageCodeIn
					END

					--Insert Result------------------------------------------------------------------------
					INSERT INTO #ResulteRCCheckOut
							( wTranType ,
								wAgentCodeIn ,
								wCashChip ,
								wRemark ,
								wAgentCode ,
								wCName ,
								wCurrCode ,
								wGUID
							)
					SELECT wTranType = CASE WHEN wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END,
							td.wAgentCodeIn ,
							wCashChip = wAmount,
							td.wRemark ,
							wAgentCode = ma.wAgentCode,
							wCName = ma.wCName,
							td.wCurrCode ,
							wGUID = @pGUID
					FROM #TransferData td
					INNER JOIN dbo.mAgent ma
					ON td.wAgentCodeIn = ma.wAgentCodeIn
					WHERE td.wTransferType = 'CHIP'
					AND td.wShowData = 'Y'

					--Insert TransferCentre------------------------------------------------------------------------
					IF (@pTryRun = 'N' OR @sTestTranferCentre = 'Y')
					BEGIN
						IF (SELECT COUNT(1) FROM #TransferData) > 0
						BEGIN
							SET @sXMLStr = ''

							SET @sXMLStr = (SELECT
							(SELECT * , wSelfTransfer = 'Y' FROM #TransferHeader
							FOR XML RAW('TransferModel'), TYPE) ,
				
							(SELECT * FROM #TransferData td
							FOR XML RAW('TransferModelDtl'), TYPE), 

							(SELECT 
								DtlID = '1'
								,wStoreType = 'WIN'
								FOR XML RAW('ChipTranDtl'), TYPE),

							(SELECT 
								DtlID = '2'
								,wStoreType = 'WIN'
								FOR XML RAW('ChipTranDtl'), TYPE),

							(SELECT 
								DtlID = '3'
								,wStoreType = 'WIN'
								FOR XML RAW('ChipTranDtl'), TYPE)

							FOR XML PATH('DataSet'))

							exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'N', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
							IF @pErrCode > 0 BEGIN
								IF @sTestTranferCentre = 'Y'
								BEGIN
									SELECT @sXMLStr
								END
								RAISERROR (@pErrMsg, 16, 1);
							END 
						END					
					END

					--SELECT @pErrMsg
					--SELECT * FROM #TransferData td

					--------------------------------------------------------------------------
				END		

				--回M-----------------------------------------------------------------------------------------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'IOU'
				IF (@sLoopCount > 0)
				BEGIN
					WHILE (@sLoopStart <= @sLoopCount)
					BEGIN
						TRUNCATE TABLE #TransferData
						SET @sTranID = 1
						SET @sDtlID = 1

						INSERT INTO #TransferData
						( RunData ,
							TranID ,
							DtlID ,
							wTranSeq ,
							wTransferTranType ,
							wTransferType ,
							RowID ,
							wAgentCodeIn ,
							wType ,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAmount ,
							wPenalty ,
							wCurrCode ,
							wFxRate ,
							wFxRateToHKD ,
							wRefNo ,
							wRemark ,
							wSysRemark ,
							wLocationGrp ,
							wChipStoreType
						)
						SELECT 
						RunData = 'Y'					
						,TranID = @sTranID
						,DtlID = @sDtlID
						,wTranSeq = @sDtlID
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn
						,wType = 'B'
						,wCompNo = '0'
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = rct.wAmount
						,wPenalty = rct.wPenalty
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = rct.wRefNo
						,wRemark = N'離場提卡回M ' + rct.wRefNo + ' ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬'
						,wSysRemark = N'離場提卡回M ' + rct.wRefNo + ' ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'IOU' AND rct.wRunID = @sLoopStart

						INSERT INTO #TransferData
						( RunData ,
							TranID ,
							DtlID ,
							wTranSeq ,
							wTransferTranType ,
							wTransferType ,
							RowID ,
							wAgentCodeIn ,
							wType ,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAmount ,
							wPenalty ,
							wCurrCode ,
							wFxRate ,
							wFxRateToHKD ,
							wRefNo ,
							wRemark ,
							wSysRemark ,
							wLocationGrp ,
							wChipStoreType
						)
						SELECT 
						RunData = 'Y'					
						,TranID = @sTranID
						,DtlID = @sDtlID + 1
						,wTranSeq = @sDtlID + 1
						,wTransferTranType = 'TO'
						,wTransferType = 'IOU'
						,RowID = rct.wRefRID
						,wAgentCodeIn = @sAgentCodeIn
						,wType = ''
						,wCompNo = '0'
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = rct.wAmount
						,wPenalty = rct.wPenalty
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = rct.wRefNo
						,wRemark = N'離場提卡回M ' + rct.wRefNo + ' ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬' 
						,wSysRemark = N'離場提卡回M ' + rct.wRefNo + ' ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'IOU' AND rct.wRunID = @sLoopStart

						--FOR XML PATH('DataSet'))

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResulteRCCheckOut
								( wTranType ,
									wAgentCodeIn ,
									wCashChip ,
									wRemark ,
									wAgentCode ,
									wCName ,
									wCurrCode ,
									wGUID
								)
						SELECT wTranType = CASE WHEN wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END,
								td.wAgentCodeIn ,
								wCashChip = wAmount,
								td.wRemark ,
								wAgentCode = ma.wAgentCode,
								wCName = ma.wCName,
								td.wCurrCode ,
								wGUID = @pGUID
						FROM #TransferData td
						INNER JOIN dbo.mAgent ma
						ON td.wAgentCodeIn = ma.wAgentCodeIn
						WHERE td.wTransferType = 'CHIP'

						--Insert TransferCentre------------------------------------------------------------------------
						IF (@pTryRun = 'N' OR @sTestTranferCentre = 'Y')
						BEGIN
							IF (SELECT COUNT(1) FROM #TransferData) > 0
							BEGIN
								SET @sXMLStr = ''

								SET @sXMLStr = (SELECT
								(SELECT * FROM #TransferHeader
								FOR XML RAW('TransferModel'), TYPE) ,
				
								(SELECT * FROM #TransferData td
								FOR XML RAW('TransferModelDtl'), TYPE), 

								(SELECT 
								DtlID = @sDtlID 
								,wStoreType = 'STORE_C'
								FOR XML RAW('ChipTranDtl'), TYPE), 

								(SELECT 
								DtlID = @sDtlID + 1
								,wReturnType = 'C'
								,wTranType 
								,wAgentCodeInRoll
								,wCreditDay 
								,wPenaltyRate 
								,wBadDebt	
								,wBPlayRefNo	
								,wConditionType 
								,wOrgDate	
								,wCheckOutDateTime	
								FROM eIOUTran iou
								INNER JOIN #sDataSet_RollingCentreCheckOut_Transfer rct 
								ON iou.RowID = rct.wRefRID
								WHERE rct.wType = 'IOU' AND rct.wRunID = @sLoopStart
								FOR XML RAW('IOUTranDtl'), TYPE)  

								FOR XML PATH('DataSet'))

								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'N', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
								IF @pErrCode > 0 BEGIN
									RAISERROR (@pErrMsg, 16, 1);
								END 
							END					
						END

						--SELECT @pErrMsg
						--SELECT * FROM #TransferData td

						--------------------------------------------------------------------------

						SET @sLoopStart = @sLoopStart + 1 
					END
				END

				--提現金-----------------------------------------------------------------------------------------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'CASH'
				IF (@sLoopCount > 0)
				BEGIN
					WHILE (@sLoopStart <= @sLoopCount)
					BEGIN
						TRUNCATE TABLE #TransferData
						SET @sTranID = 1
						SET @sDtlID = 1

						INSERT INTO #TransferData
						( RunData ,
							TranID ,
							DtlID ,
							wTranSeq ,
							wTransferTranType ,
							wTransferType ,
							RowID ,
							wAgentCodeIn ,
							wType ,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAmount ,
							wPenalty ,
							wCurrCode ,
							wFxRate ,
							wFxRateToHKD ,
							wRefNo ,
							wRemark ,
							wSysRemark ,
							wLocationGrp ,
							wChipStoreType
						)
						SELECT 
						RunData = 'Y'					
						,TranID = @sTranID
						,DtlID = @sDtlID
						,wTranSeq = @sDtlID
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn
						,wType = 'B'
						,wCompNo = @sCompNo
						,wCageCodeIn = @sCageCodeIn
						,wCounter = @sCounter
						,wAmount = rct.wAmount
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = rct.wRefNo
						,wRemark = N'離場提取現金 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬'
						,wSysRemark = N'離場提取現金 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'CASH' AND rct.wRunID = @sLoopStart

						INSERT INTO #TransferData
						( RunData ,
							TranID ,
							DtlID ,
							wTranSeq ,
							wTransferTranType ,
							wTransferType ,
							RowID ,
							wAgentCodeIn ,
							wType ,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAmount ,
							wPenalty ,
							wCurrCode ,
							wFxRate ,
							wFxRateToHKD ,
							wRefNo ,
							wRemark ,
							wSysRemark ,
							wLocationGrp ,
							wChipStoreType
						)
						SELECT 
						RunData = 'Y'					
						,TranID = @sTranID
						,DtlID = @sDtlID + 1
						,wTranSeq = @sDtlID + 1
						,wTransferTranType = 'TO'
						,wTransferType = 'CASH'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn
						,wType = ''
						,wCompNo = @sCompNo
						,wCageCodeIn = @sCageCodeIn
						,wCounter = @sCounter
						,wAmount = rct.wAmount
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''
						,wRemark = N'離場提取現金 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬'
						,wSysRemark = N'離場提取現金 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'CASH' AND rct.wRunID = @sLoopStart

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResulteRCCheckOut
								( wTranType ,
									wAgentCodeIn ,
									wCashChip ,
									wRemark ,
									wAgentCode ,
									wCName ,
									wCurrCode ,
									wGUID
								)
						SELECT wTranType = CASE WHEN wTransferTranType = 'FROM' THEN 'CR' ELSE 'CS' END,
								td.wAgentCodeIn ,
								wCashChip = wAmount,
								td.wRemark ,
								wAgentCode = ma.wAgentCode,
								wCName = ma.wCName,
								td.wCurrCode ,
								wGUID = @pGUID
						FROM #TransferData td
						INNER JOIN dbo.mAgent ma
						ON td.wAgentCodeIn = ma.wAgentCodeIn
						WHERE td.wTransferType = 'CHIP'

						--Insert TransferCentre------------------------------------------------------------------------
						IF (@pTryRun = 'N' OR @sTestTranferCentre = 'Y')
						BEGIN
							IF (SELECT COUNT(1) FROM #TransferData) > 0
							BEGIN
								SET @sXMLStr = ''

								SET @sXMLStr = (SELECT
								(SELECT * FROM #TransferHeader
								FOR XML RAW('TransferModel'), TYPE) ,
				
								(SELECT * FROM #TransferData td
								FOR XML RAW('TransferModelDtl'), TYPE), 

								(SELECT 
								DtlID = '1'
								,wStoreType = 'WIN'
								FOR XML RAW('ChipTranDtl'), TYPE)							

								FOR XML PATH('DataSet'))

								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'N', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
				
								IF @pErrCode > 0 BEGIN
									IF @sTestTranferCentre = 'Y'
									BEGIN
										SELECT @sXMLStr
									END
									RAISERROR (@pErrMsg, 16, 1);
								END 
							END					
						END

						--SELECT @pErrMsg
						--SELECT * FROM #TransferData td

						--------------------------------------------------------------------------

						SET @sLoopStart = @sLoopStart + 1 
					END
				END
			END

			--SELECT * FROM #sRollingCentreDtl
			--SELECT * FROM #sDataSet_RollingCentreCheckOut_Transfer

			--Update RollingCentre
			IF @pTryRun = 'N'
			BEGIN

				--Chip_B		
				INSERT INTO #sRollingCentreDtl_Update
				SELECT 
				RowID = -1
				,wCompNo = srcd.wCompNo
				,wCageCodeIn = srcd.wCageCodeIn
				,wCurDateTime = @sCurDateTime
				,wBatchGuid = srcd.wBatchGuid
				,wGuid = @pGUID
				,wRefRid = 0
				,wRefNo = ''
				,wType = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN 'RTN_ECHIP_B_L' ELSE 'RTN_ECHIP_B' END 
				,wTranType = 'CS'
				,wCurrCode = srcd.wCurrCode
				,wAmount = srcd.wRtnAmt
				,wTotSetAmt = 0
				,wSourceType = srcd.wSourceType
				,wStatus = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN 'C' ELSE 'S' END 
				,wRemark = ''
				,wCurrCode_Org = CASE WHEN srcd.wRtnAmt_Org > 0 THEN srcd.wCurrCode_Org ELSE srcd.wCurrCode END 
				,wFxRate = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN 1 ELSE srcd.wFxRate END 
				,wCompNo_Org = srcd.wCompNo_Org
				,wCageCodeIn_Org = srcd.wCageCodeIn_Org
				,wAgentCodeIn_Org = srcd.wAgentCodeIn_Org
				,wAmount_Org = srcd.wRtnAmt_Org
				,wSettleRid = srcd.RowID
				,wTotSetAmt_Org = 0
				,RecordStage = 'I'
				FROM #sRollingCentreDtl srcd
				WHERE srcd.wRtnAmt > 0 OR srcd.wRtnAmt_Org > 0

				--Source
				INSERT INTO #sRollingCentreDtl_Update
            	SELECT 
				 ercd.RowID 
				,ercd.wCompNo 
				,ercd.wCageCodeIn 
				,ercd.wCurDateTime 
				,ercd.wBatchGuid 
				,ercd.wGuid
				,ercd.wRefRid
				,ercd.wRefNo 
				,ercd.wType 
				,ercd.wTranType 
				,ercd.wCurrCode
				,ercd.wAmount 
				,wTotSetAmt = ercd.wTotSetAmt + srcd.wRtnAmt
				,ercd.wSourceType 
				,wStatus = CASE WHEN ercd.wAmount = ercd.wTotSetAmt + srcd.wRtnAmt AND ercd.wAmount_Org = ISNULL(ercd.wTotSetAmt_Org,0) + CASE WHEN ercd.wCurrCode = ercd.wCurrCode_Org THEN srcd.wRtnAmt ELSE srcd.wRtnAmt_Org END THEN 'S' ELSE 'C' END 
				,ercd.wRemark
				,ercd.wCurrCode_Org 
				,ercd.wFxRate 
				,ercd.wCompNo_Org 
				,ercd.wCageCodeIn_Org 
				,ercd.wAgentCodeIn_Org 
				,ercd.wAmount_Org
				,ercd.wSettleRid
				,wTotSetAmt_Org = ISNULL(ercd.wTotSetAmt_Org,0) + CASE WHEN ercd.wCurrCode = ercd.wCurrCode_Org THEN srcd.wRtnAmt ELSE srcd.wRtnAmt_Org END 
				,RecordStage = 'U'
				FROM #sRollingCentreDtl srcd
				INNER JOIN dbo.eRollingCentreDtl ercd
				ON ercd.RowID = srcd.RowID
				WHERE srcd.wRtnAmt > 0 OR srcd.wRtnAmt_Org > 0

				--RTN_EIOU_TMP
				INSERT INTO #sRollingCentreDtl_Update
				SELECT 
				RowID = -1
				,wCompNo = srcd.wCompNo
				,wCageCodeIn = srcd.wCageCodeIn
				,wCurDateTime = @sCurDateTime
				,wBatchGuid = srcd.wBatchGuid
				,wGuid = @pGUID
				,wRefRid = srcd.wRefRid
				,wRefNo = srcd.wRefNo
				,wType = 'RTN_EIOU_TMP' 
				,wTranType = 'CS'
				,wCurrCode = srcd.wCurrCode
				,wAmount = srcd.wRtnAmt
				,wTotSetAmt = 0
				,wSourceType = srcd.wSourceType
				,wStatus = 'S' 
				,wRemark = ''
				,wCurrCode_Org = srcd.wCurrCode 
				,wFxRate = srcd.wFxRate 
				,wCompNo_Org = srcd.wCompNo_Org
				,wCageCodeIn_Org = srcd.wCageCodeIn_Org
				,wAgentCodeIn_Org = srcd.wAgentCodeIn_Org
				,wAmount_Org = srcd.wRtnAmt_Org
				,wSettleRid = srcd.RowID
				,wTotSetAmt_Org = 0
				,RecordStage = 'I'
				FROM #sRollingCentreDtl_IOU srcd
				WHERE srcd.wRtnAmt > 0 
				
				IF @sReturnAmt > 0
				BEGIN
					INSERT INTO #sRollingCentreDtl_Update
            		SELECT 
					RowID = -1
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCurDateTime = @sCurDateTime
					,wBatchGuid = @sBatchGuid
					,wGuid = @pGUID
					,wRefRid = 0
					,wRefNo = ''
					,wType = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN 'RTN_ECHIP_B_W' ELSE 'RTN_ECHIP_B' END
					,wTranType = 'CS'
					,wCurrCode = @sCurrCode
					,wAmount = @sReturnAmt
					,wTotSetAmt = 0
					,wSourceType = 'WIN'
					,wStatus = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN 'C' ELSE 'S' END 
					,wRemark = ''
					,wCurrCode_Org = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN @sCurrCode ELSE @sReturnCurrCode END 
					,wFxRate = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN 1 ELSE @sReturnFxRate END
					,wCompNo_Org = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN @sCompNo ELSE @sReturnCompNo END
					,wCageCodeIn_Org = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN @sCageCodeIn ELSE @sReturnCageCodeIn END
					,wAgentCodeIn_Org = @sAgentCodeIn
					,wAmount_Org = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION') THEN 0 ELSE FLOOR(@sReturnAmt / @sReturnFxRate) END
					,wSettleRid = NULL
					,wTotSetAmt_Org = 0
					,RecordStage = 'I'
				END

				--Chip_B END

				--Chip_I
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'CHIP_I'
				IF (@sLoopCount > 0)
				BEGIN
				
					INSERT INTO #sRollingCentreDtl_Update
					SELECT 
					ercd.RowID 
					,ercd.wCompNo 
					,ercd.wCageCodeIn 
					,ercd.wCurDateTime 
					,ercd.wBatchGuid 
					,ercd.wGuid
					,ercd.wRefRid
					,ercd.wRefNo 
					,ercd.wType 
					,ercd.wTranType 
					,ercd.wCurrCode
					,ercd.wAmount 
					,ercd.wTotSetAmt
					,ercd.wSourceType 
					,wStatus = 'C' 
					,ercd.wRemark
					,ercd.wCurrCode_Org 
					,ercd.wFxRate 
					,ercd.wCompNo_Org 
					,ercd.wCageCodeIn_Org 
					,ercd.wAgentCodeIn_Org 
					,ercd.wAmount_Org
					,ercd.wSettleRid
					,ercd.wTotSetAmt_Org
					,RecordStage = 'U'
					FROM #sDataSet_RollingCentreCheckOut_Transfer rc
					INNER JOIN dbo.eRollingCentreDtl ercd
					ON ercd.wStatus = 'O'
					AND ercd.wType= 'ECHIP_I' 
					AND ercd.wRefNo = rc.wRefNo
					WHERE rc.wType = 'CHIP_I'
					AND rc.wRunID = @sLoopStart
					
					INSERT INTO #sRollingCentreDtl_Update
					SELECT 
					RowID = -1
					,ercd.wCompNo 
					,ercd.wCageCodeIn 
					,wCurDateTime = @sCurDateTime
					,ercd.wBatchGuid 
					,wGuid = @pGUID
					,wRefRid = 0
					,ercd.wRefNo 
					,wType = 'RTN_ECHIP_I'
					,wTranType = 'CR'
					,ercd.wCurrCode
					,wAmount = rc.wAmount
					,wTotSetAmt = 0
					,ercd.wSourceType 
					,wStatus = 'S' 
					,ercd.wRemark
					,ercd.wCurrCode_Org 
					,ercd.wFxRate 
					,ercd.wCompNo_Org 
					,ercd.wCageCodeIn_Org 
					,ercd.wAgentCodeIn_Org 
					,ercd.wAmount_Org
					,wSettleRid = ercd.RowID
					,wTotSetAmt_Org = 0
					,RecordStage = 'I'
					FROM #sDataSet_RollingCentreCheckOut_Transfer rc
					INNER JOIN eRollingCentreDtl ercd
					ON ercd.wStatus = 'O'
					AND ercd.wType= 'ECHIP_I' 
					AND ercd.wRefNo = rc.wRefNo
					WHERE rc.wType = 'CHIP_I'
					AND rc.wRunID = @sLoopStart

					SET @sLoopStart = @sLoopStart + 1 
				END

				--IOU
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'IOU'
				IF (@sLoopCount > 0)
				BEGIN

					INSERT INTO #sRollingCentreDtl_Update
					SELECT 
					ercd.RowID 
					,ercd.wCompNo 
					,ercd.wCageCodeIn 
					,ercd.wCurDateTime 
					,ercd.wBatchGuid 
					,ercd.wGuid
					,ercd.wRefRid
					,ercd.wRefNo 
					,ercd.wType 
					,ercd.wTranType 
					,ercd.wCurrCode
					,ercd.wAmount 
					,wTotSetAmt = ercd.wTotSetAmt + rc.wAmount
					,ercd.wSourceType 
					,wStatus = CASE WHEN ercd.wAmount = ercd.wTotSetAmt + rc.wAmount THEN 'S' ELSE 'C' END 
					,ercd.wRemark
					,ercd.wCurrCode_Org 
					,ercd.wFxRate 
					,ercd.wCompNo_Org 
					,ercd.wCageCodeIn_Org 
					,ercd.wAgentCodeIn_Org 
					,ercd.wAmount_Org
					,ercd.wSettleRid
					,wTotSetAmt_Org = ercd.wTotSetAmt_Org + rc.wAmount
					,RecordStage = 'U'
					FROM #sDataSet_RollingCentreCheckOut_Transfer rc
					INNER JOIN dbo.eRollingCentreDtl ercd
					ON ercd.wStatus = 'C'
					AND ercd.wType= 'EIOU' 
					AND ercd.wRefRid = rc.wRefRID
					AND ercd.wRefNo = rc.wRefNo
					WHERE rc.wType = 'IOU'
					AND rc.wRunID = @sLoopStart

					INSERT INTO #sRollingCentreDtl_Update
					SELECT 
					RowID = -1
					,ercd.wCompNo 
					,ercd.wCageCodeIn 
					,wCurDateTime = @sCurDateTime
					,ercd.wBatchGuid 
					,wGuid = @pGUID
					,wRefRid = 0
					,ercd.wRefNo 
					,wType = 'RTN_EIOU'
					,wTranType = REPLACE(ercd.wTranType,'O','R')
					,ercd.wCurrCode
					,wAmount = rc.wAmount
					,wTotSetAmt = 0
					,ercd.wSourceType 
					,wStatus = 'S' 
					,ercd.wRemark
					,ercd.wCurrCode_Org 
					,ercd.wFxRate 
					,ercd.wCompNo_Org 
					,ercd.wCageCodeIn_Org 
					,ercd.wAgentCodeIn_Org 
					,ercd.wAmount_Org
					,wSettleRid = ercd.RowID
					,wTotSetAmt_Org = 0
					,RecordStage = 'I'
					FROM #sDataSet_RollingCentreCheckOut_Transfer rc
					INNER JOIN #sRollingCentreDtl_Update ercd
					ON ercd.wType= 'EIOU' 
					AND ercd.wRefRid = rc.wRefRID
					AND ercd.wRefNo = rc.wRefNo
					WHERE rc.wType = 'IOU'
					AND rc.wRunID = @sLoopStart

					SET @sLoopStart = @sLoopStart + 1 
				END

				--CASH
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'CASH'
				IF (@sLoopCount > 0)
				BEGIN

					INSERT INTO #sRollingCentreDtl_Update
            		SELECT 
					RowID = -1
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCurDateTime = @sCurDateTime
					,wBatchGuid = @sBatchGuid
					,wGuid = @pGUID
					,wRefRid = 0
					,wRefNo = ''
					,wType = 'RTN_CASH'
					,wTranType = 'CR'
					,wCurrCode = @sCurrCode
					,wAmount = rc.wAmount
					,wTotSetAmt = 0
					,wSourceType = 'CASH'
					,wStatus = 'S'
					,wRemark = ''
					,wCurrCode_Org = @sCurrCode
					,wFxRate = 1
					,wCompNo_Org = @sCompNo
					,wCageCodeIn_Org = @sCageCodeIn
					,wAgentCodeIn_Org = @sAgentCodeIn
					,wAmount_Org = rc.wAmount
					,wSettleRid = NULL
					,wTotSetAmt_Org = 0
					,RecordStage = 'I'
					FROM #sDataSet_RollingCentreCheckOut_Transfer rc
					WHERE rc.wType = 'CASH'
					AND rc.wRunID = @sLoopStart

					SET @sLoopStart = @sLoopStart + 1 
				END

				--如果ReExchange 要VOID 舊 RECORD
				IF @sReExchange = 'Y'
				BEGIN
					UPDATE dtl SET dtl.wStatus = 'V' FROM dbo.eRollingCentreDtl dtl WHERE dtl.wBatchGuid = @sBatchGuid AND dtl.wType = 'CHECKOUT' AND dtl.wRefNo = @sRollTranTranNo AND wStatus = 'O'
				END

				--CheckOut
				INSERT INTO #sRollingCentreDtl_Update
            	SELECT 
				RowID = -1
				,wCompNo = @sCompNo
				,wCageCodeIn = @sCageCodeIn
				,wCurDateTime = @sCurDateTime
				,wBatchGuid = @sBatchGuid
				,wGuid = @pGUID
				,wRefRid = 0
				,wRefNo = @sRollTranTranNo
				,wType = 'CHECKOUT'
				,wTranType = ''
				,wCurrCode = @sCurrCode
				,wAmount = @sTableCheckOutAmt
				,wTotSetAmt = 0
				,wSourceType = ''
				,wStatus = 'S'
				,wRemark = ''
				,wCurrCode_Org = @sCurrCode
				,wFxRate = 1
				,wCompNo_Org = NULL
				,wCageCodeIn_Org = NULL
				,wAgentCodeIn_Org = NULL
				,wAmount_Org = NULL
				,wSettleRid = NULL
				,wTotSetAmt_Org = 0
				,RecordStage = 'I'

				--SELECT * FROM #sRollingCentreDtl_Update

				DECLARE @sXMLStr_RollingCentreDtl	NVARCHAR(MAX)
				;WITH ctexml (xmlstr) AS (
					select  (SELECT 
					RowID 
					,wCompNo 
					,wCageCodeIn 
					,wCurDateTime 
					,wBatchGuid
					,wGuid 
					,wRefRid
					,wRefNo 
					,wType 
					,wTranType 
					,wCurrCode 
					,wAmount  
					,wTotSetAmt 
					,wSourceType 
					,wStatus 
					,wRemark 
					,wCurrCode_Org 
					,wFxRate 
					,wCompNo_Org 
					,wCageCodeIn_Org 
					,wAgentCodeIn_Org 
					,wAmount_Org
					,wSettleRid
					,wTotSetAmt_Org
					,RecordStage
					FROM #sRollingCentreDtl_Update
					FOR XML RAW('Record'), TYPE)
					FOR XML PATH('DataSet') 
				)
				
				--SELECT * FROM #sRollingCentreDtl_Update

				SELECT @sXMLStr_RollingCentreDtl = ctexml.xmlstr FROM ctexml
				EXEC spa.SetProcessRollingCentre @pRollingCentreDtlXML = @sXMLStr_RollingCentreDtl, -- xml
				@pRollingCentreRatioXML = NULL,
				@pBatchGuid = @sBatchGuid, -- varchar(30)
				@pSystage = 0, -- int
				@pStatus = 'O', -- char(1)
				@pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
				@pChipCode = null, -- varchar(10)
				@pCurrCode = null, -- varchar(3)
				@pRateType = null, -- char(1)
				@pIsSkipNation = null, -- char(1)
				@pSettleCurrCode = null, --varchar(3)
				@pCompNo = @sCompNo,
				@pMainCompNo = @pMainCompNo, -- int
				@pUpdBy=@sUpdBy,
				@pUpdDt=@sUpdDt,
				@pNonceToken = '', -- varchar(64)
				@pRefNo		= '', -- varchar(30)
				@pPlayType = '', -- varchar(15)
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END 

			END

			--Update Log
			IF @pTryRun = 'N'
			BEGIN
				INSERT INTO dbo.eRollingCentreExchangeLog (
					wSeqNo,
					wTranType,
					wAgentCodeIn,
					wCurrCode,
					wCashChip,
					wRemark,
					wAgentCode,
					wCName,
					wGuidGen,
					wGuidVoid
					)
				SELECT RowID,
					wTranType,
					wAgentCodeIn,
					wCurrCode,
					wCashChip,
					wRemark,
					wAgentCode,
					wCName,
					wGuidGen = @pGUID,
					wGuidVoid = NULL
				FROM #ResulteRCCheckOut
			END 

			--其他
			IF @pTryRun = 'N' 
			BEGIN
				BEGIN -- eQueProcs begin Agent 升降級
					/* OP#12731 唔上住, 先封
					DECLARE @vCompNo INT,
							@vRollTranNo NVARCHAR(20),
							@vAgentCodeIn varchar(14),
							@vUpdBy BIGINT,

							@vXML XML,
							@vSpName VARCHAR(50),
							@vSpParam NVARCHAR(MAX),
							@vDate DATE;


					SELECT 
						TOP 1
						@vCompNo = wCompNo, 
						@vRollTranNo = wRollTranNo, 
						@vAgentCodeIn = wAgentCodeIn, 
						@vUpdBy = wUpdBy  
					FROM #sDataSet_RollingCentreCheckOut

					SET @vDate = dbo.fnUTC8Now();
					SET @vSpName = 'spa.DailyAgentAccountTypeUpDownV3'; 
					SET @vSpParam = '@pAgentCodeIn=''' + @vAgentCodeIn + '''' + 
									', @pDate=''' + CONVERt(VARCHAR(10), @vDate) + '''' +
									', @pReGen=''Y'', @pIsDaily=''N'', @pIsUpdate=''Y'', @pIsKeepLog=''Y'''
					*/

					DECLARE @vCompNo INT,
							@vRollTranNo NVARCHAR(20),
							@vAgentCodeIn varchar(18),
							@vUpdBy BIGINT,
							@vStepCode VARCHAR(8000), --Script for running the step

							@vXML XML,
							@vSpName VARCHAR(50),
							@vSpParam NVARCHAR(MAX)


					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD FOR
					SELECT wCompNo , wRollTranNo , wAgentCodeIn , wUpdBy  FROM #sDataSet_RollingCentreCheckOut

					OPEN vRecCursor
					FETCH NEXT FROM vRecCursor
					INTO @vCompNo, @vRollTranNo, @vAgentCodeIn, @vUpdBy
					CLOSE vRecCursor
					DEALLOCATE vRecCursor

					SET @vStepCode = CONCAT('@pAgentCodeIn=''''', REPLACE(@vAgentCodeIn, '''', ''''''), '''''',
            							', @pCompNo = ', @vCompNo);

					SET @vSpName = 'spa.DailyAgentAccountTypeUpDown'; 
					SET @vSpParam = '@pAgentCodeIn=''' + @vAgentCodeIn + '''' + 
									', @pCompNo=' + CONVERT(VARCHAR(4),@vCompNo) +
									', @pRtnCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
									', @pErrMessage=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]

					SELECT @vXML = (
							SELECT @vCompNo AS wCompNo,
								'DEFAULT' AS wProcsType,
								@vSpName AS wSpName,
								@vSpParam AS wSpParam,
								@vUpdBy AS wUpdBy
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					EXEC [spa].[SetQueProcs] 'DEFAULT',
						@vXML,
						@pErrCode OUTPUT,
						@pErrMsg OUTPUT

					IF @pErrCode > 0 BEGIN
						RAISERROR ('', 16, 1);
					END	
				END
		
				BEGIN ---Sync data to CRM API

					declare @dSyncCRMUrl nvarchar(3000)
					declare @dSync_Url nvarchar(3000)		
					declare @dSyncRefRowID bigint
					declare @dErrCode int
					declare @dErrMsg  nvarchar(200)
					declare	@dCRMLicKey				AS varchar(40) = '',
							@dApiName				AS varchar(50) = 'CRM_API_',
							@dDataXml				AS xml,								
							@dDataStr				AS nvarchar(max) = '',
							@dSyncAgentCodeIn		AS varchar(14),
							@dOldStatus				AS CHAR(1),
							@dNewStatus				AS CHAR(1),
							@dShareHolderId			AS varchar(14)
					
					set @dSyncCRMUrl =null
					set @dErrCode =0
					set @dErrMsg =''				
					set @dCRMLicKey  =null
					SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
					SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
				
					IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
					BEGIN					
						SET @dSync_Url = @dSyncCRMUrl + '/api/updateCheckinCheckout'+'?key='+@dCRMLicKey	
						SET @dApiName = @dApiName + 'Rolling'

						-- Get Share Holder ID
						select  
							@dShareHolderId=al.wLvlAgentCodeIn
						from 
							mAgentLevel al with (nolock)
						inner join
							eCreditTran ct with (nolock) on ct.wAgentCodeIn=al.wLvlAgentCodeIn
						where 
							(ct.wCapitalAmt > 0 OR ct.wForeignCapitalAmt > 0)
							and ct.wStatus='O'		
							and al.wAgentLevel=3
							and al.wExpireYearMth=''
							and al.wAgentCodeIn=@sAgentCodeIn

						SET @dDataXml = (Select Top 1
										cast(e.RowID as varchar(14)) as RollexId,
										'out' as 'Action',												
										e.wAgentCodeIn as AgentId,
										@dShareHolderId as ShareholderId,
										convert(varchar(19), e.wOutDateTime, 120) as ActionDatetime,
										e.wCompNo as CompNo,												
										d.wRolling as CheckinAmount,
										e.wCurrCode as Currency
									FROM dbo.eRollTran e 
									inner join dbo.eRollTranDtl d on d.wTranNo=e.wTranNo
										where d.wSeqNo=1 and e.wTranNo=@sRollTranTranNo
													FOR XML PATH ('erolltran')
									)					
						IF (@dDataXml is not null)
						BEGIN
							SET @dDataStr= dbo.fn_XmlToJson(@dDataXml)						
							EXEC [spa].[WriteApiLog] 
								@pCompNo = @sCompNo,
								@pApiName = @dApiName,
								@pQueryStr = @dSync_Url,
								@pPostData = @dDataStr,
								@pTranType = 'O',
								@pSrc = 'MARY',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @sRollTranTranNo,
								@pStatus = 'O',
								@pActionDt = NULL,
								@pType = 'SYNC',
								@pRtnCode = @dErrCode OUTPUT,
								@pErrMsg = @dErrMsg OUTPUT					


							IF @pErrCode > 0 BEGIN
								RAISERROR ('', 16, 1);
							END	
						END
					END
				END

				BEGIN -- Recal Day staging table
				    EXEC spa.SetQueProcsRecalRollDay
					   @pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
					   @pFmDate = @sDate,			-- date
					   @pToDate = @sDate,			-- date
					   @pCompNo = @sCompNo,			-- int
					   @pCageCodeIn = @sCageCodeIn; -- varchar(14)
				END;

				BEGIN -- 市場部
					CREATE TABLE #sMDAgentLst (
					wAgentCodeIn VARCHAR(14),
					wUpdDt	  DATETIME2(7)
					);

					INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) EXEC spq.GetMDAgentLst;

					-- begin update eTripSMSTrace
					-- 市場部的戶口轉碼卡離場的時候需要update eTripSMSTrace的數據 #36728 2017-08-30
					IF(SELECT COUNT(1) FROM #sMDAgentLst WHERE wAgentCodeIn = @sAgentCodeIn) > 0
					BEGIN
						DECLARE @sTripXMLStr NVARCHAR(MAX)

						SELECT @sTripXMLStr =
						(SELECT @sAgentCodeIn AS wAgentCodeIn,'MARY' AS wFromType,rt.wInDateTime AS wStartDateTime,rt.wOutDateTime AS wEndDateTime, rt.wCompNo AS wCompNo,'' AS wExtSMSType,
							'PlaceInfoEnd' AS wExtInfoType, rt.wUpdBy AS wUpdBy, rt.wUpdDt AS wUpdDt, 'OnlyUpdateTripSMSTrace' AS wExtFlowAction
						FROM dbo.eRollTran rt WITH (NOLOCK)
						WHERE rt.wTranNo = @sRollTranTranNo
						FOR XML RAW('Record'),ROOT('DataSet'));

						EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @sCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
						IF ISNULL(@pErrMsg,'') <> ''
						BEGIN
							RAISERROR(@pErrMsg, 11, 1);
						END
					END
					--end update eTripSMSTrace

					--begin check 在場時間少於30MINS, 有效接觸 = N
														BEGIN
					DECLARE @sValidInPlaceMins int = 30;
					SELECT @sValidInPlaceMins = cast(mst.wValue AS int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'VALID_MD_INPLACE'

					IF(SELECT DATEDIFF(minute, ert.wInDateTime,ert.wOutDateTime) FROM dbo.eRollTran ert WHERE ert.wTranNo = @sRollTranTranNo) < @sValidInPlaceMins
					BEGIN
						UPDATE emn SET emn.wIsValid = 'N'
						FROM dbo.eMDContactNotes emn 
						WHERE emn.wRollTranNo = @sRollTranTranNo
					END
				END
					--end check 在場時間少於30MINS, 有效接觸 = N
				END
			END
		
		SELECT * FROM #ResulteRCCheckOut

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        	COMMIT
		END

		--Run After Commit
		IF @pTryRun = 'N' 
		BEGIN 
			------------------------
			-- set sqlDependency Notice
			Declare @sRollTranRID_Notice bigint
			SET @sRollTranRID_Notice = CONVERT(BIGINT,ISNULL(@sRollTranTranNo, 0))
			EXEC [spa].[SetSqlDependencyNotice] 'eRollTran', @sRollTranRID_Notice, NULL;
			------------------------
				  
			EXEC util.CalAgentInOutPeriod
				@pAgentCodeIn = @sAgentCodeIn,
				@pUpdBy = @sUpdBy,
				@pToDate = NULL,
				@pRtnTable = 'N',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT;

		END;		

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
  		EXEC spa.WriteErrorLog @pMainCompNo, @sCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH

	EXEC sp_xml_removedocument @sDocHandle
	EXEC sp_xml_removedocument @sDocHandle1

	IF object_id('tempdb..#sDataSet_RollingCentreCheckOut') IS NOT NULL
	DROP TABLE #sDataSet_RollingCentreCheckOut	
	IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
	DROP TABLE #sMDAgentLst;
	IF OBJECT_ID('tempdb..#TransferData') IS NOT NULL
	DROP TABLE #TransferData
	IF OBJECT_ID('tempdb..#sTranferCompMap') IS NOT NULL
	DROP TABLE #sTranferCompMap
	IF OBJECT_ID('tempdb..#sRollingCentreDtl_Grp') IS NOT NULL
	DROP TABLE #sRollingCentreDtl_Grp
	IF OBJECT_ID('tempdb..#TransferHeader') IS NOT NULL
	DROP TABLE #TransferHeader
	IF OBJECT_ID('tempdb..#sRollingCentreDtl_Update') IS NOT NULL
	DROP TABLE #sRollingCentreDtl_Update
	IF OBJECT_ID('tempdb..#ResulteRCCheckOut') IS NOT NULL
	DROP TABLE #ResulteRCCheckOut
	IF OBJECT_ID('tempdb..#tmpSetRollTranHdr') IS NOT NULL
	DROP TABLE #tmpSetRollTranHdr
	IF OBJECT_ID('tempdb..#tmpSetRollTranBody') IS NOT NULL
	DROP TABLE #tmpSetRollTranBody
	IF OBJECT_ID('tempdb..#sDataSet_RollingCentreCheckOut_Transfer') IS NOT NULL
	DROP TABLE #sDataSet_RollingCentreCheckOut_Transfer
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
	DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sRollingCentreDtl') IS NOT NULL
	DROP TABLE #sRollingCentreDtl
	IF OBJECT_ID('tempdb..#sRollingCentreDtl_IOU') IS NOT NULL
	DROP TABLE #sRollingCentreDtl_IOU

END






SELECT     @pErrCode	,@pErrMsg				
















GO
