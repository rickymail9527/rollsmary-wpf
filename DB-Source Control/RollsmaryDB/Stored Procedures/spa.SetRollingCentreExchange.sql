SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetRollingCentreExchange]
--2019-10-29,調用DailyAgentAccountTypeUpDownV4計算升降級
--2019-11-27,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
--2019-12-04_18:16:59 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format  &  Fix 中文 & UpdDataTableRid       

@pMainCompNo			INT,
@pMainCageCodeIn		VARCHAR(14),
@pMainCounter			VARCHAR(2),
@pRollingXML			XML,
@pTransferXML			XML,
@pTransferResultXML		XML OUTPUT,
@pRCExchangeResultXML	XML OUTPUT,
@pNonceToken			VARCHAR(64), 
@pTryRun				CHAR(1),
@pRtnTable				CHAR(1),
@pGUID					VARCHAR(30) OUTPUT,
@pErrCode				INT = 0 OUTPUT,
@pErrMsg				NVARCHAR(200) OUTPUT
As

	/*
		版面:一條龍-交易

		-離場交易-一條龍離場交易
		-中場存回-一條龍存回
		-中場回M-一條龍回M
		-電投交易-接還原
		-B數交易-接還原

		/*************************************************/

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
	
--DECLARE
--	@pMainCompNo			INT = 54,
--	@pMainCageCodeIn		VARCHAR(14) = '5400000001', 
--	@pMainCounter			VARCHAR(2) = '1',
--	@pRollingXML			XML = convert(xml,N'<DataSet><Record wBatchGuid="20190527164316690_1000_BPT" wCompNo="54" wCageCodeIn="5400000001" wCounter="1" wRollTranNo="" wAgentCodeIn="1000072994" wUpdBy="1000000000" wAuthBy="0" wOutDateTime="" wCurrCode="USD" wPreTableCheckOutAmt="0" wTableCheckOutAmt="170000.0000" wTips="0" wCashOut="0" wWinLoss="-15000.0000" wChip="0" wCashChip="170000.0000" wDepositor="AAA" wCustomerRid="54000000010002" wIDNo="" wRtnType="RTN_B_LOCATION"/></DataSet>'),
--	@pTransferXML			XML = convert(xml,N'<DataSet><Record wRunID="0" wAgentCodeIn="1000072994" wType="CHIP_B" wAmount="170000.0000" wPenalty="0" wCurrCode="USD" wRefNo="" wRefRID="0"/></DataSet>'),
--	@pTransferResultXML		XML = '',
--	@pRCExchangeResultXML	XML = '',
--	@pNonceToken			VARCHAR(64), 
--	@pTryRun				CHAR(1) = 'Y',
--	@pRtnTable				CHAR(1) = 'Y',
--	@pGUID					VARCHAR(30),
--	@pErrCode				INT = 0,
--	@pErrMsg				NVARCHAR(200)




BEGIN
	SET NOCOUNT ON;

	--FOR EDMX
	--declare @ResulteRCExchange as TABLE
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

	--select * from @ResulteRCExchange
	--return

	CREATE TABLE #ResulteRCExchange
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
	
	DECLARE @TransferCentreResult AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(10)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action

	)

	DECLARE @TransferCentreResult_Rolling AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(10)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action
		,wCName					NVARCHAR(30)
		,wCardCode				VARCHAR(20)
		,wRolling				NUMERIC(18,4)
		,wKey					CHAR(1)
	)


	DECLARE 
		@sTest						CHAR(1) = 'N',
		@sTestTranferCentre			CHAR(1) = 'N',
		@sTenkBase					NUMERIC(12,6) = 10000.00,
		@sReExchange				CHAR(1) = 'N',				--取消交易後...再交易..要CHECK CHECKOUT STATUS	
		@sIsSuspend					CHAR(1) = 'N',				--暫離後再交易			
		@sRtnString					NVARCHAR(100) = N'完場',
		@sSelfTransfer				CHAR(1) = 'N',
		@sBeginTranCount			INT = 0,
		@sDocHandle					INT,
        @sDocHandle1				INT,
		@sRtnType					VARCHAR(15),	
					
		/*一條龍-離場*/
		--RTN_ALL = 還原全部  
		--RTN_LOCATION = 還原地區  
		--獨立SP-----RTN_CURR = 還原貨幣(還原貨幣要睇條件, 只可以發生係離場時揀選還原地區)
		--RTN_R_ALL = 還原全部(取消過的交易) 
		--RTN_R_LOCATION = 還原地區(取消過的交易) 
		/*一條龍-存回*/
		--RTN_C_ALL = 還原全部  
		--RTN_C_LOCATION = 還原地區  
		/*一條龍-回M*/
		--RTN_IOU
		/*B數還原*/
		--RTN_B_ALL = 還原全部  
		--RTN_B_LOCATION = 還原地區 
		/*電投還原*/
		--RTN_T_ALL = 還原全部  
		--RTN_T_LOCATION = 還原地區  																  

		@sBatchGuid					VARCHAR(30),
		@sRefNo						VARCHAR(30),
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
		@sNNChip					NUMERIC(18,4),								--泥碼
		@sPokerChip					NUMERIC(18,4),								--Poker碼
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
		@sSubLoopCount				INT,
		@sDepositor					NVARCHAR(50),
		@sCustomerRid				BIGINT,
		@sCustomerIDNo				VARCHAR(30) 
	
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
		wPreTableCheckOutAmt	NUMERIC(22, 4),				--前離枱數 = 之前存入/回M
		wTableCheckOutAmt		NUMERIC(22, 4),				--離枱數 = 現金碼+泥碼+存單
		wTips					NUMERIC(22, 4),				--水錢
		wCashOut				NUMERIC(22, 4),				--K錢
		wWinLoss				NUMERIC(22, 4),				--上下數
		wChip					NUMERIC(22, 4),				--泥碼
		wCashChip				NUMERIC(22, 4),				--現金碼
		wPokerChip				NUMERIC(22, 4),				--POKER碼
		wRtnType				VARCHAR(15),				--還原方法
		wDepositor				NVARCHAR(50),
		wCustomerRid			BIGINT,
		wIDNo					VARCHAR(30)
	)

	SELECT
    	*
    INTO
    	#sDataSet_RollingCentreCheckOut_Transfer
	FROM OPENXML (@sDocHandle1, 'DataSet/Record', 1)
	WITH (
		rid						INT,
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
	--Declare Table
	BEGIN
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
			[RunID]	INT IDENTITY,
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
			[wRollingXML] NVARCHAR(4000) DEFAULT '',
			[wTransferXML] NVARCHAR(4000) DEFAULT '',
			[RecordStage] VARCHAR(1),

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

		DECLARE @sReturnSourceSeq TABLE (
			wSeqNo INT,
			wSourceType VARCHAR(10)
		)

		INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (0,'WIN')
		INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (1,'WIN_C')
		INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (2,'WIN_R')
		INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (3,'STORE_CH')
		INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (4,'STORE_CC')
		INSERT INTO @sReturnSourceSeq (wSeqNo, wSourceType) VALUES (5,'STORE_C')
	END
	
	INSERT into #sCurrList (wCurr,wCName,wEName,wFxRate,wFxRateDivide,wFxRate_Mth,wFxRateDivide_Mth,wToCurr,wCurrCodeAvailable)
	EXEC spq.GetCurrList '', '', '', '';	

	;WITH cteTransfer AS (
		SELECT 
		ROW_NUMBER() OVER(ORDER BY wType DESC) AS wNewRID,
		ROW_NUMBER() OVER(partition by wType ORDER BY wType DESC) AS wNewRunID, *
		FROM #sDataSet_RollingCentreCheckOut_Transfer rct
	)
	UPDATE ct  SET rid = wNewRID, wRunID = wNewRunID FROM cteTransfer ct
	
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
		@sRtnType = wRtnType, 
		@sNNChip = wChip,
		@sPokerChip = wPokerChip,
		@sRtnString = CASE WHEN wRtnType IN ('RTN_ALL','RTN_LOCATION','RTN_R_ALL','RTN_R_LOCATION') THEN N'完場' 
		WHEN wRtnType IN ('RTN_C_ALL','RTN_C_LOCATION') THEN N'現碼'
		ELSE ''
		END ,
		@sDepositor = wDepositor,
		@sCustomerRid = wCustomerRid,
		@sCustomerIDNo = wIDNo
	FROM #sDataSet_RollingCentreCheckOut

	SELECT @sRefNo = wRefNo
	FROM dbo.eRollingCentre erc
	WHERE erc.wBatchGuid = @sBatchGuid

	--離場交易後再交易
	SELECT @sReExchange = 'Y' FROM dbo.eRollingCentreDtl WHERE wBatchGuid = @sBatchGuid AND wType = 'CHECKOUT' AND wRefNo = @sRollTranTranNo AND wStatus = 'O' 
	AND @sRtnType IN ('RTN_R_ALL','RTN_R_LOCATION','RTN_LOCATION')
	
	----暫離後交易
	SELECT @sIsSuspend = 'Y' FROM dbo.eRollingCentreDtl WHERE wBatchGuid = @sBatchGuid AND wType = 'R_SUSPEND' AND wRefNo = @sRollTranTranNo AND wStatus = 'O' 
	
		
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

			--Checking
			--只有離場先要CHECK..
			--再交易,暫離要BYPASS
			IF (@sRtnType IN ('RTN_ALL','RTN_LOCATION')) 
			BEGIN
				IF (SELECT COUNT(1) FROM dbo.eRollTran ert INNER JOIN #sDataSet_RollingCentreCheckOut ds ON ert.wTranNo = ds.wRollTranNo WHERE ert.wStatus = 'C' AND @sReExchange = 'N') > 0
				BEGIN
					SET @pErrCode = 888
					SET @pErrMsg = N'客人已離場,請檢查記錄'
					RAISERROR ('', 16, 1);
				END

				IF (@sTableCheckOutAmt != (SELECT SUM(wAmount+wPenalty) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType != 'CHIP_I'))
				BEGIN
					SET @pErrCode = 999
					SET @pErrMsg = N'離枱數與交易數不符'
					RAISERROR ('', 16, 1);
				END
			END 
			
			--退碼 
			IF (@sRtnType IN ('RTN_ALL','RTN_LOCATION','RTN_C_ALL','RTN_C_LOCATION','RTN_IOU'))
			BEGIN

				DECLARE @sRounding NUMERIC(18,4) = 1
				DECLARE @sRoundingDiff NUMERIC(18,4) = 0

				SELECT TOP 1 @sRounding = mc.wRollingRounding FROM dbo.mChip mc
				INNER JOIN dbo.eRollTran rt ON 
				mc.wCompNo = rt.wCompNo
				--AND mc.wCageCodeIn = rt.wCageCodeIn
				AND mc.wChipCode = rt.wChipCode
				WHERE rt.wTranNo = @sRollTranTranNo

				SET @sRoundingDiff = @sNNChip % ISNULL(@sRounding,1)
				SET @sNNChip = @sNNChip - @sRoundingDiff + CASE WHEN @sRoundingDiff >  0 THEN @sRounding ELSE 0 END 

 				IF (@pTryRun = 'Y')
				BEGIN 
					IF @sNNChip <> 0 BEGIN
					
						--For Display
						BEGIN

						INSERT INTO @TransferCentreResult_Rolling
								( TranID ,
								  DtlID ,
								  wTranSeq ,
								  wTranSubSeq ,
								  wTransferTranType ,
								  wTranType ,
								  wTransferType ,
								  wType ,
								  wStoreType ,
								  wRefNo ,
								  RowID ,
								  wTranAgentCodeIn ,
								  wTranAgentCode ,
								  wTranAgentCode_Display ,
								  wRelateAgentCodeIn ,
								  wRelateAgentCode ,
								  wCompNo ,
								  wCompCName ,
								  wLocationGrp ,
								  wCageCodeIn ,
								  wCageCName ,
								  wCounter ,
								  wCurrCode ,
								  wCurDateTime ,
								  wRemark ,
								  wSysRemark ,
								  wIsInternalTran ,
								  wAmount ,
								  wAmountHKD ,
								  wFxRate ,
								  wFxRateToHKD ,
								  wPenalty ,
								  wPenaltyHKD ,
								  wAction ,
								  wCustomerRID ,
								  wCustomer ,
								  wPrtPage,
								  wCName ,
								  wCardCode ,
								  wRolling ,
								  wKey 
								)
						SELECT    0 , -- TranID - int
								  0 , -- DtlID - int
								  0 , -- wTranSeq - int
								  0 , -- wTranSubSeq - int
								  'ROLLING' , -- wTransferTranType - varchar(6)
								  '' , -- wTranType - varchar(6)
								  '' , -- wTransferType - varchar(20)
								  '' , -- wType - varchar(10)
								  '' , -- wStoreType - varchar(10)
								  '' , -- wRefNo - varchar(20)
								  0 , -- RowID - bigint
								  @sAgentCodeIn , -- wTranAgentCodeIn - varchar(14)
								  ma.wAgentCode , -- wTranAgentCode - nvarchar(20)
								  ma.wAgentCode_Display , -- wTranAgentCode_Display - nvarchar(30)
								  '' , -- wRelateAgentCodeIn - varchar(14)
								  N'' , -- wRelateAgentCode - nvarchar(20)
								  @sCompNo , -- wCompNo - int
								  mc.wCName , -- wCompCName - nvarchar(20)
								  '' , -- wLocationGrp - varchar(15)
								  @sCageCodeIn , -- wCageCodeIn - varchar(14)
								  mcg.wCName , -- wCageCName - nvarchar(30)
								  @sCounter , -- wCounter - varchar(2)
								  @sCurrCode , -- wCurrCode - varchar(3)
								  SYSDATETIME() , -- wCurDateTime - datetime2
								  '',  -- wRemark - nvarchar(1500)
								  N'' , -- wSysRemark - nvarchar(1500)
								  'N' , -- wIsInternalTran - char(1)
								  @sNNChip * -1 , -- wAmount - numeric
								  NULL , -- wAmountHKD - numeric
								  NULL , -- wFxRate - numeric
								  NULL , -- wFxRateToHKD - numeric
								  NULL , -- wPenalty - numeric
								  NULL , -- wPenaltyHKD - numeric
								  '' , -- wAction - char(1)
								  0 , -- wCustomerRID - bigint
								  N'' , -- wCustomer - nvarchar(50)
								  0,  -- wPrtPage - int
								  ma.wCName , -- wCName - NVARCHAR(30)
								  ert.wCardCode , -- wCardCode - VARCHAR(20)
								  @sNNChip * -1 , -- wRolling - NUMERIC(18,4)							  
								  'N' -- wKey - CHAR(1)
						FROM #sDataSet_RollingCentreCheckOut rcci
						INNER JOIN dbo.mAgent ma (NOLOCK) ON rcci.wAgentCodeIn = ma.wAgentCodeIn
						INNER JOIN dbo.mCompany mc (NOLOCK) ON mc.wCompNo = rcci.wCompNo
						INNER JOIN dbo.mCage mcg (NOLOCK) ON mcg.wCageCodeIn = rcci.wCageCodeIn
						INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = rcci.wRollTranNo

						--SELECT * FROM @TransferCentreResult
						END 
											
						--INSERT INTO #ResulteRCExchange
						--			( wTranType ,
						--				wAgentCodeIn ,
						--				wCashChip ,
						--				wRemark ,
						--				wAgentCode ,
						--				wCName ,
						--				wCurrCode ,
						--				wGUID
						--			)
						--SELECT '',
						--	rco.wAgentCodeIn,
						--	rco.wChip,
						--	N'退碼 卡號 : ' + ert.wCardCode,
						--	ma.wAgentCode,
						--	ma.wCName,
						--	rco.wCurrCode,
						--	@pGUID
						--FROM #sDataSet_RollingCentreCheckOut rco
						--INNER JOIN dbo.mAgent ma  (NOLOCK) ON ma.wAgentCodeIn = rco.wAgentCodeIn
						--INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = rco.wRollTranNo

					END

					IF (@sPokerChip > 0)
					BEGIN
						
						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResulteRCExchange
								( wTranType ,
									wAgentCodeIn ,
									wCashChip ,
									wRemark ,
									wAgentCode ,
									wCName ,
									wCurrCode ,
									wGUID
								)
						SELECT wTranType = '',
								@sAgentCodeIn ,
								wCashChip = @sPokerChip,
								wRemark = N'退POKER碼 ' + CAST(CONVERT(REAL ,@sPokerChip / 10000) AS VARCHAR(20)) + N' 萬',
								wAgentCode = ma.wAgentCode,
								wCName = ma.wCName,
								'' ,
								wGUID = @pGUID
						FROM dbo.mAgent ma				
						WHERE ma.wAgentCodeIn = @sAgentCodeIn

					END
				END
				ELSE
				BEGIN
					--退碼
					IF @sNNChip <> 0 
					BEGIN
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
							sdi.wUpdBy, NULL, @pGUID, (@sNNChip * -1) AS wRolling, 'I'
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
							@pOpListXML				= NULL,
							@pErrCode				= @pErrCode OUTPUT,
							@pErrMsg				= @pErrMsg OUTPUT

						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END 

						--=================================================
					END

					--退POKER 
					DECLARE @sPokerCheckOut VARCHAR(1) = CASE WHEN @sRtnType IN ('RTN_ALL','RTN_LOCATION') THEN 'Y' ELSE 'N' END

					IF EXISTS(SELECT 1 FROM SUNERP.dbo.PokerAgentRoll AS par WHERE par.RollingCentreBatchGuid = @sBatchGuid AND par.RecStatus = 'A')
						AND (@sPokerChip > 0 OR @sPokerCheckOut = 'Y')
					BEGIN

						EXEC SUNERP.spa.SetPokerRollingCentreResponse @pBatchGuid = @sBatchGuid,             -- varchar(30)
											   @pUUID = @pGUID,                  -- varchar(30)
											   @pRecType = 'FUND_OUT',               -- varchar(20)
											   @pAmount = @sPokerChip,              -- numeric(18, 4)
											   @pIsCheckOut = @sPokerCheckOut,            -- varchar(1)
											   @pUpdBy = @sUpdBy,                  -- bigint
											   @pMainCompNo = @pMainCompNo,             -- int
											   @pTestMode = 0,               -- int
											   @pNonceToken = '',            -- varchar(64)
											   @pErrCode = @pErrCode OUTPUT, -- int
											   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

						IF @pErrCode > 0 BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END	

					END

					--離場
					IF @sRtnType IN ('RTN_ALL','RTN_LOCATION')
					BEGIN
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

							-- Hold SMS
							BEGIN
							    DECLARE @wRowID BIGINT,
										@sNow	DATETIME2	  = dbo.fnUTC8Now();

								CREATE TABLE #tmpSMSQueProcs
								(
									RowNum INT,
									RowID BIGINT,
									RollTranNo VARCHAR(14)
								);
						
								INSERT INTO #tmpSMSQueProcs
								(
									RowNum,
									RowID,
									RollTranNo
								)
								SELECT ROW_NUMBER() OVER (ORDER BY qp.CrtDT) AS RowNum, qp.RowID, sdscros.wRollTranNo
								FROM #sDataSet_RollingCentreCheckOut sdscros
								INNER JOIN SUNERP.dbo.PitTran AS pt ON sdscros.wRollTranNo = pt.RollTranNo
								INNER JOIN SUNERP.dbo.SMSQueProcs qp ON qp.ReferRID = pt.RowID AND qp.RecStatus IN ('H') AND qp.SMSType IN ('PITTRAN', 'PITTRAN_TRIP')  
						
								UPDATE qp SET
									RecStatus = 'E', 
									UpdDT = DATEADD(SECOND,RowNum * 20, (DATEADD(MINUTE,IIF(DATEPART(HOUR, @sNow) BETWEEN 0 AND 7, 240, 120),@sNow))),
									ActionDT = DATEADD(SECOND,RowNum * 20, (DATEADD(MINUTE,IIF(DATEPART(HOUR, @sNow) BETWEEN 0 AND 7, 240, 120),@sNow)))
								FROM #tmpSMSQueProcs cqp 
								INNER JOIN SUNERP.dbo.SMSQueProcs qp ON cqp.RowID = qp.RowID
						
								--SELECT * FROM #tmpApiLog;
						
								--new send sms logic
								DECLARE cusorMDCNApiLog CURSOR FORWARD_ONLY FOR
								SELECT RollTranNo
								FROM #tmpSMSQueProcs AS tal
								GROUP BY RollTranNo
						
								OPEN cusorMDCNApiLog;
						
								FETCH NEXT FROM cusorMDCNApiLog
								INTO @wRowID;
						
						
								WHILE (@@FETCH_STATUS = 0)
								BEGIN
									DECLARE @vXMLQue XML;
									SELECT @vXMLQue
										=
									(
										SELECT ISNULL(@pMainCompNo, 99) AS wCompNo,
											   'HOLDSMS' AS wProcsType,
											   'spa.SetHoldSMSToAPILog' AS wSpName,
											   DATEADD(MINUTE,IIF(DATEPART(HOUR, @sNow) BETWEEN 0 AND 7, 240, 120),@sNow) AS wUpdDt,
											   @sNow AS wCrtDt,
											   '@pTableRowID=' + CONVERT(VARCHAR(255), @wRowID) + ',@pCompNo='
											   + CONVERT(VARCHAR(255), ISNULL(@pMainCompNo, 99))+ ',@pIsExpired=''Y'''
											   + ', @pErrCode=@pErrCode OUTPUT, @pErrMsg=@pErrMsg OUTPUT' AS wSpParam,
											   NULL AS wUpdBy
										FOR XML RAW('Record'), ROOT('DataSet')
									);
						
									EXEC [spa].[SetQueProcs] 'HOLDSMS',
															 @vXMLQue,
															 @pErrCode OUTPUT,
															 @pErrMsg OUTPUT;
						
									FETCH NEXT FROM cusorMDCNApiLog
									INTO @wRowID;
						
								END;
						
								CLOSE cusorMDCNApiLog;
								DEALLOCATE cusorMDCNApiLog;
							END

                            --2019-10-29,調用DailyAgentAccountTypeUpDownV4計算升降級
							--2019-11-27,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
							BEGIN
								DECLARE     @vCompNo INT,
											@vAgentCodeIn varchar(14),
											@vUpdBy BIGINT,
											@vXML XML,
											@vSpName VARCHAR(50),
											@vSpParam NVARCHAR(MAX),
											@vDate DATE,
											@vSpJson NVARCHAR(max),
											@vRollTranNo VARCHAR(14),
											@vRid BIGINT;
								SELECT 
									TOP 1
									@vCompNo = wCompNo, 
									@vAgentCodeIn = wAgentCodeIn, 
									@vUpdBy = wUpdBy,
									@vRollTranNo = wRollTranNo  
								FROM #sDataSet_RollingCentreCheckOut
								--2019-12-02 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format  &  Fix 中文 & UpdDataTableRid 
								SELECT 
								TOP 1
								   @vRid = ert.RowID
									FROM dbo.eRollTran ert 
									INNER JOIN #sDataSet_RollingCentreCheckOut ds ON ert.wTranNo = ds.wRollTranNo;

								SET @vDate = dbo.fnUTC8Now();
								SET @vSpName = 'spa.ImmediatelyAgentAccountTypeUpDownV4'; 

								SELECT @vSpJson = (
									SELECT pDate = @vDate, TestModel = 0, UpdDataSource = 'spa.SetRollingCentreExchange',
											UpdDataAction = 'CHECKOUT', UpdDataTableName = 'eRollTran', UpdDataTableRid = @vRid,
											Remark = N'離場升級',SysRemark = CONCAT(N'#RF103 一條龍離場 Ref#', @vRollTranNo) ,UpdBy = @vUpdBy,
											ReturnResultSet = 'Y'
											FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
								);
								SET @vSpParam = CONCAT('@pAgentList=''', @vAgentCodeIn,'''', ', @pJson=N''',@vSpJson,  '''');

								--SET @vSpParam = '@pAgentList=''' + @vAgentCodeIn + '''' + 
								--				', @pJson=' +'''{"Data":"'+CONVERT(VARCHAR(10), @vDate)+'",
								--					"TestModel":0,
								--					"UpdDataSource":"spa.SetRollingCentreExchange",
								--					"UpdDataAction": "CHECKOUT",
								--					"UpdDataTableName":"eRollTran",
								--					"UpdDataTableRid":'+ @vRollTranNo+N',
								--					"Remark":"離場升級",
								--					"SysRemark":"離場升級Ref#'+@vRollTranNo+'",
								--					"UpdBy":'+CONVERT(VARCHAR(20), @vUpdBy)+',
								--					"ReturnResultSet":"Y"}''' 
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
									RAISERROR (@pErrMsg, 16, 1);
								END	
							END
						END
					END 
				END
			END

			/*--------------------------------------------------------------------------------------------------------------------------------------------------*/
		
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
					,wDepositor	= @sDepositor
					,wCustomerRid = @sCustomerRid
					,wIDNo = @sCustomerIDNo
					,wFuncCd = 'spa.SetRollingCentreExchange'	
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
					--INNER JOIN @sReturnSourceSeq rs
					--ON ercd.wSourceType = rs.wSourceType
					WHERE ercd.wBatchGuid = @sBatchGuid
					AND ercd.wType IN ('ECHIP_B','CASH')
					AND (ercd.wTranType = 'CR' OR (ercd.wTranType = 'CS' AND ercd.wType IN ('CASH')))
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


				--SELECT * FROM #sDataSet_RollingCentreCheckOut_Transfer
				--SELECT * FROM #sRollingCentreDtl	

				--計算還原-------------------------------------------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType IN ('CHIP_B','CHIP_I','IOU')
				IF (@sLoopCount > 0)
				BEGIN

					DECLARE
					@sMarkerHoldCashAmt NUMERIC(18,6) = 0,  --最後HOLD 起數字
					@sMarkerHoldCashAmt_Org NUMERIC(18,6) = 0, --需要HOLD 起數字
					@sMarkerHoldCashAmt_tmp NUMERIC(18,6) = 0

					--Hold Return Amt For Return Marker
					--如果回M而M又未還原需要預留金額去存C
					IF (@sRtnType = 'RTN_IOU')
					BEGIN
						SELECT @sMarkerHoldCashAmt_Org = SUM(wAmount - wTotSetAmt) FROM #sRollingCentreDtl_IOU						
					END 

					WHILE (@sLoopStart <= @sLoopCount)
					BEGIN
						IF (SELECT wType FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE rid = @sLoopStart) != 'CHIP_I'
						BEGIN
							--Loop Source 還原
							SELECT @sReturnAmt = @sReturnAmt + rct.wAmount + rct.wPenalty FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE wType IN ('CHIP_B','IOU') AND rct.rid = @sLoopStart

							--先HOLD 起最後補回
							IF @sMarkerHoldCashAmt_Org > 0 
							BEGIN
								SET @sMarkerHoldCashAmt_tmp = CASE WHEN @sMarkerHoldCashAmt_Org > @sReturnAmt THEN @sReturnAmt ELSE @sMarkerHoldCashAmt_Org END 

								SET @sMarkerHoldCashAmt_Org = @sMarkerHoldCashAmt_Org - @sMarkerHoldCashAmt_tmp
								SET @sReturnAmt = @sReturnAmt - @sMarkerHoldCashAmt_tmp

								SET @sMarkerHoldCashAmt = @sMarkerHoldCashAmt + @sMarkerHoldCashAmt_tmp
								SET @sMarkerHoldCashAmt_tmp = 0
							END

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
						
								IF (SELECT COUNT(1) FROM #sRollingCentreDtl WHERE wType = 'ECHIP_B' AND wRunID = @sSubLoopStart AND wTotSetAmt < wAmount AND wAmount - wTotSetAmt - wRtnAmt > 0 AND (wStatus = 'C' OR (wStatus = 'O' AND @sRtnType IN ('RTN_B_ALL','RTN_B_LOCATION')))) > 0
								BEGIN
									UPDATE rcd SET 							
									rcd.wRtnAmt = CASE WHEN @sReturnAmt > wAmount - wTotSetAmt THEN  wAmount - wTotSetAmt ELSE @sReturnAmt END,
									rcd.wRtnAmt_Org = CASE WHEN @sReturnAmt > wAmount - wTotSetAmt THEN  wAmount - wTotSetAmt ELSE @sReturnAmt END * 1/rcd.wFxRate * CASE WHEN @sRtnType IN ('RTN_LOCATION', 'RTN_R_LOCATION','RTN_C_LOCATION','RTN_B_LOCATION','RTN_T_LOCATION') THEN 0 ELSE 1 END --如果只還原地區...wRtmAmt_Org = 0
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
											
						END

						SET @sLoopStart = @sLoopStart + 1
					END
						
					--加回成未能還原數字
					SET @sReturnAmt = @sReturnAmt + @sMarkerHoldCashAmt

					--Grp Result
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
					CASE WHEN @sRtnType IN ('RTN_LOCATION', 'RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_IOU', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN 1 ELSE rcd.wFxRate END AS wFxRate,
					CASE WHEN @sRtnType IN ('RTN_LOCATION', 'RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_IOU', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN rcd.wCurrCode ELSE rcd.wCurrCode_Org END AS wCurrCode_Org,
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
					CASE WHEN @sRtnType IN ('RTN_LOCATION', 'RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_IOU', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN 1 ELSE rcd.wFxRate END,
					mc2.wCageCodeIn,
					rcd.wCurrCode,
					CASE WHEN @sRtnType IN ('RTN_LOCATION', 'RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_IOU', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN rcd.wCurrCode ELSE rcd.wCurrCode_Org END,
					mc1.wCName_Fm,
					mc2.wCName				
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
						,wRemark = N''
						,wSysRemark = @sRefNo + N' 離場提單 ' + rct.wRefNo + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase,128) AS VARCHAR(50)) + N'萬 '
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
						,wRemark = N''
						,wSysRemark =  @sRefNo + N' 離場提單 ' + rct.wRefNo + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'CHIP_I' AND rct.wRunID = @sLoopStart

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResulteRCExchange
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
							   td.wSysRemark AS wRemark,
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

								INSERT INTO @TransferCentreResult
								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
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
				

				--調整存入本地金額
				--離枱數需要完整存入, 如有 *存本地* 還原則部份還原成原本類型,其他存回成WIN(如果本金為M 則存回成存C), 之後再還原 原本地區/回M
				--存C 要計算...之前離場存回數字..如果出M 後離場..存回要加一條存C 記數
				BEGIN
					DECLARE @sStoreLocal NUMERIC(22,4) = 0, @sStoreLocalWin NUMERIC(22,4) = 0, @sStoreLocalStoreC NUMERIC(22,4) = 0
					
					--分配左金額
					SELECT @sStoreLocal = ISNULL(SUM(srcdg.wRtnAmt),0) FROM #sRollingCentreDtl_Grp srcdg 
					WHERE srcdg.wTransferCompNo = @sCompNo 
					AND srcdg.wCompNo = @sCompNo
					AND srcdg.wCurrCode = srcdg.wCurrCode_Org
					AND @sAgentCodeIn = srcdg.wAgentCodeIn_Org
					
					--未還原M單金額
					SELECT @sStoreLocalStoreC = ISNULL(SUM(wAmount - wTotSetAmt),0) FROM #sRollingCentreDtl_IOU WHERE wType IN ('EIOU','ESPIOU')
					SET @sStoreLocalStoreC = CASE WHEN @sStoreLocalStoreC > @sReturnAmt THEN @sReturnAmt ELSE @sStoreLocalStoreC END 
					SET @sStoreLocalWin = @sTableCheckOutAmt - @sStoreLocal - @sStoreLocalStoreC
					
					--未分配WIN 錢 需要減去回M 及因為出M 而HOLD 數字 
					SET @sReturnAmt = @sReturnAmt - @sStoreLocalStoreC -
					ISNULL((SELECT SUM(rc.wAmount) FROM #sDataSet_RollingCentreCheckOut_Transfer rc 
					LEFT JOIN #sRollingCentreDtl_IOU iou
					ON rc.wRefNo = iou.wRefNo
					WHERE iou.wRunID IS NULL
					AND rc.wType = 'IOU'),0)


					IF @sTest = 'Y'
					BEGIN
						SELECT @sTableCheckOutAmt AS N'離枱數', @sReturnAmt AS N'未分配WIN 錢' , @sStoreLocalWin AS N'需要本地先存WIN', @sStoreLocalStoreC AS N'需要本地先存STORE_C (未還原M單)' , @sStoreLocal AS N'本地存款'
					END
										
					--存C
					IF @sStoreLocalStoreC > 0 
					BEGIN

						--計算 RTN_EIOU_TMP
						DECLARE @sRTN_EIOU_TMP NUMERIC(22,4) = @sStoreLocalStoreC, @sRTN_EIOU_AMT NUMERIC(22,4) = 0
						SET @sLoopStart = 1
						SET @sLoopCount = 0
						SELECT @sLoopCount = COUNT(*) FROM #sRollingCentreDtl_IOU 
						WHILE (@sLoopStart <= @sLoopCount )
						BEGIN

							UPDATE iou SET 							
							iou.wRtnAmt = CASE WHEN @sRTN_EIOU_TMP > (wAmount - wTotSetAmt) THEN (wAmount - wTotSetAmt) ELSE @sRTN_EIOU_TMP END 
							,@sRTN_EIOU_TMP = @sRTN_EIOU_TMP - @sRTN_EIOU_AMT 
							,@sRTN_EIOU_AMT = CASE WHEN @sRTN_EIOU_TMP > (wAmount - wTotSetAmt) THEN (wAmount - wTotSetAmt) ELSE @sRTN_EIOU_TMP END 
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
				--SELECT SUM(wRtnAmt) FROM #sRollingCentreDtl_Grp WHERE wCompNo = @sCompNo AND wTransferCompNo = @sCompNo AND wCurrCode = wCurrCode_Org

				----CHECKING RTN AMT > @sTableCheckOutAmt
				--*****本地存入只可能係CHECK OUT 數字
				IF ((SELECT SUM(wRtnAmt) FROM #sRollingCentreDtl_Grp WHERE wCompNo = @sCompNo AND wTransferCompNo = @sCompNo AND wCurrCode = wCurrCode_Org) > @sTableCheckOutAmt)
				BEGIN 
					SET @pErrCode = 9999
					SET @pErrMsg = N'存回金額有誤'
					RAISERROR ('', 16, 1);
				END

				--存回 離枱數 --先存本地------------------------------------------------------------------------------------------------------------------------------------------
				--B數會自己存回金額所以SKIP存回
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sRollingCentreDtl_Grp WHERE @sRtnType NOT IN ('RTN_B_ALL','RTN_B_LOCATION')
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
						,wRemark = ''
						--N'' + @sRtnString + N'存入' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬 '
						--+ CASE 
						--		WHEN rcd.wSourceType IN ('STORE_C','CASH') THEN N'現金'
						--		WHEN rcd.wSourceType IN ('STORE_CC','CASH_CHIP') THEN N'現金碼'
						--		WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
						--		WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
						--		WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
						--		WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
						--	END
						,wSysRemark = @sRefNo + N' ' + @sRtnString + N'存入' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬 '
						+ CASE 
								WHEN rcd.wSourceType IN ('STORE_C','CASH') THEN N'現金'
								WHEN rcd.wSourceType IN ('STORE_CC','CASH_CHIP') THEN N'現金碼'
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
						,wRemark = ''
						--N'' + @sRtnString + N'存入' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
						--+ CASE 
						--		WHEN rcd.wSourceType IN ('STORE_C','CASH') THEN N'現金'
						--		WHEN rcd.wSourceType IN ('STORE_CC','CASH_CHIP') THEN N'現金碼'
						--		WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
						--		WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
						--		WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
						--		WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
						--	END
						,wSysRemark = @sRefNo + N' ' + @sRtnString + N'存入' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' 
						+ CASE 
								WHEN rcd.wSourceType IN ('STORE_C','CASH') THEN N'現金'
								WHEN rcd.wSourceType IN ('STORE_CC','CASH_CHIP') THEN N'現金碼'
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
						INSERT INTO #ResulteRCExchange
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
							   td.wSysRemark AS wRemark,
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
								,wStoreType = CASE WHEN rcd.wSourceType = 'CASH' THEN 'STORE_C' WHEN rcd.wSourceType = 'CASH_CHIP' THEN 'STORE_CC' ELSE rcd.wSourceType END 
								FROM #sRollingCentreDtl_Grp rcd
								WHERE wRunID = @sLoopStart
								FOR XML RAW('ChipTranDtl'), TYPE) 

								FOR XML PATH('DataSet'))

								INSERT INTO @TransferCentreResult
								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
 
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
							,wRemark = N''
							--N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
							--+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
							--+ CASE 
							--	WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
							--	WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
							--	WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
							--	WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
							--	WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
							--	WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							--END
							--+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END
							,wSysRemark = @sRefNo + N' 資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' 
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
							,wRemark = ''
							--N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
							--+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase) AS VARCHAR(50)) + N'萬 '
							--+ CASE 
							--	WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
							--	WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
							--	WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
							--	WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
							--	WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
							--	WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							--END
							--+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END
							,wSysRemark = @sRefNo + N' 資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase,128) AS VARCHAR(50)) + N'萬 '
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
							,wRemark = N''
							--N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
							--+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase) AS VARCHAR(50)) + N'萬 '
							--+ CASE 
							--	WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
							--	WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
							--	WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
							--	WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
							--	WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
							--	WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'
							--END
							--+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END
							,wSysRemark = @sRefNo + N' 資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, CASE WHEN rcd.wRtnAmt_Org > 0 THEN rcd.wRtnAmt_Org ELSE rcd.wRtnAmt END /@sTenkBase,128) AS VARCHAR(50)) + N'萬 '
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
						INSERT INTO #ResulteRCExchange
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
								td.wSysRemark AS wRemark,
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
								(SELECT * , 
								wSelfTransfer = @sSelfTransfer, 
								wIsSkipSMS = 'Y', 
								wFixStoreType = CASE WHEN @sRtnType IN ('RTN_B_ALL','RTN_B_LOCATION') THEN 'Y' ELSE 'N' END 
								FROM #TransferHeader
								FOR XML RAW('TransferModel'), TYPE) ,
				
								(SELECT * FROM #TransferData td
								FOR XML RAW('TransferModelDtl'), TYPE), 

								(SELECT 
								DtlID = '1'
								,wStoreType = CASE WHEN @sRtnType IN ('RTN_B_ALL','RTN_B_LOCATION') THEN 'STORE_C' ELSE 'WIN' END 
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

								INSERT INTO @TransferCentreResult
								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
				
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
				AND @sRtnType NOT IN ('RTN_LOCATION', 'RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_IOU', 'RTN_B_LOCATION', 'RTN_T_LOCATION')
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
					,wRemark = N''
					--N'資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
					--+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
					--+ N'贏錢'
					--+ CASE WHEN @sCurrCode <> @sReturnCurrCode THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(@sReturnFxRate,6))) AS VARCHAR(50)) ELSE '' END
					,wSysRemark = @sRefNo + N' 資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬'
					+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' 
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
					,wRemark = N''
					--N'資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
					--+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
					--+ N'贏錢'
					--+ CASE WHEN @sCurrCode <> @sReturnCurrCode THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(@sReturnFxRate,6))) AS VARCHAR(50)) ELSE '' END
					,wSysRemark = @sRefNo + N' 資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬'
					+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' 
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
						,wRemark = N''
						--N'資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase) AS VARCHAR(50)) + N'萬'
						--+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase) AS VARCHAR(50)) + N'萬 ' 
						--+ N'贏錢'
						--+ CASE WHEN @sCurrCode <> @sReturnCurrCode THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(@sReturnFxRate,6))) AS VARCHAR(50)) ELSE '' END
						,wSysRemark = @sRefNo + N' 資金還原 羸錢 由 ' + mc.wCName + ' ' + @sCurrCode + ' ' + CAST(CONVERT(real,@sReturnAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬'
						+ N' 還原到 ' + mc2.wCName + ' ' + @sReturnCurrCode + ' ' + CAST(CONVERT(real, FLOOR(@sReturnAmt / @sReturnFxRate) /@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' 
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
					INSERT INTO #ResulteRCExchange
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
							td.wSysRemark AS wRemark,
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
							(SELECT * , wSelfTransfer = 'Y', wIsSkipSMS = 'Y' FROM #TransferHeader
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

							INSERT INTO @TransferCentreResult
							exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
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

					--回M 之要KEEP 起AGENT IOU
					SELECT iou.* 
					INTO #sAgentIOU
					FROM dbo.mAgentIOU iou
					INNER JOIN #sDataSet_RollingCentreCheckOut_Transfer ot
					ON iou.wRefNo = ot.wRefNo
					-------------------------------------------------------------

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
						,wAmount = rct.wAmount + rct.wPenalty
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = rct.wRefNo
						,wRemark = N''
						--@sRtnString +N'提卡回M ' + rct.wRefNo + ' ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬'
						,wSysRemark = @sRefNo + N' ' + @sRtnString + N'提卡回M ' + rct.wRefNo + ' ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase,128) AS VARCHAR(50)) + N'萬'
						 + CASE WHEN rct.wPenalty > 0 THEN N' 回M息 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wPenalty/@sTenkBase,128) AS VARCHAR(50)) + N'萬' ELSE '' END 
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
						,wType = 'IOU'
						,wCompNo = '0'
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = rct.wAmount
						,wPenalty = rct.wPenalty
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = rct.wRefNo
						,wRemark = N''
						--@sRtnString +N'提卡回M ' + rct.wRefNo + ' ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬' 
						,wSysRemark = @sRefNo + N' ' + @sRtnString +N'提卡回M ' + rct.wRefNo + ' ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase,128) AS VARCHAR(50)) + N'萬'
						+ CASE WHEN rct.wPenalty > 0 THEN N' 回M息 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wPenalty/@sTenkBase,128) AS VARCHAR(50)) + N'萬' ELSE '' END  
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'IOU' AND rct.wRunID = @sLoopStart

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResulteRCExchange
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
								wCashChip = wAmount + td.wPenalty,
								td.wSysRemark AS wRemark,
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
								SET @sDtlID = 1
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
								,wReturnType = CASE WHEN rcd.RowID IS NOT NULL THEN 'M' ELSE 'W' END
								,iou.wTranType 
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
								LEFT JOIN dbo.eRollingCentreDtl rcd
								ON rcd.wBatchGuid = @sBatchGuid
								AND rcd.wRefNo = iou.wRefNo
								AND rcd.wRefRid = iou.RowID
								AND rcd.wType IN ('EIOU')
								WHERE rct.wType = 'IOU' AND rct.wRunID = @sLoopStart
								FOR XML RAW('IOUTranDtl'), TYPE)  

								FOR XML PATH('DataSet'))

								INSERT INTO @TransferCentreResult 
								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT

								IF @pErrCode > 0 BEGIN
								
								SELECT @pErrMsg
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
						,wRemark = N''
						--N'離場提取現金 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬'
						,wSysRemark = @sRefNo + N' 離場提取現金 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase,128) AS VARCHAR(50)) + N'萬' 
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
						,wRemark = N''
						--N'離場提取現金 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase) AS VARCHAR(50)) + N'萬'
						,wSysRemark = @sRefNo + N' 離場提取現金 ' + rct.wCurrCode + ' ' + CAST(CONVERT(real,rct.wAmount/@sTenkBase,128) AS VARCHAR(50)) + N'萬' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'CASH' AND rct.wRunID = @sLoopStart

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResulteRCExchange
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
								td.wSysRemark AS wRemark,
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

								INSERT INTO @TransferCentreResult
								exec [spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
				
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
			IF @pTryRun = 'N' OR @sTest = 'Y'
			BEGIN
				--Log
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
				,wType = @sRtnType
				,wTranType = ''
				,wCurrCode = ''
				,wAmount = @sTableCheckOutAmt
				,wTotSetAmt = 0
				,wSourceType = ''
				,wStatus = 'L'
				,wRemark = ''
				,wCurrCode_Org = '' 
				,wFxRate = null
				,wCompNo_Org = null
				,wCageCodeIn_Org = null
				,wAgentCodeIn_Org = null
				,wAmount_Org = null
				,wSettleRid = NULL
				,wTotSetAmt_Org = 0
				,wRollingXML = CAST(@pRollingXML AS NVARCHAR(MAX))
				,wTransferXML = CAST(@pTransferXML AS NVARCHAR(MAX))
				,RecordStage = 'I'
				
				--Chip_B START ************************************************
				--RTN_ECHIP_B_L 本金還原地區
				--RTN_ECHIP_B 本金還原貨幣+地區	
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
				,wType = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN 'RTN_ECHIP_B_L' ELSE 'RTN_ECHIP_B' END 
				,wTranType = 'CS'
				,wCurrCode = srcd.wCurrCode
				,wAmount = srcd.wRtnAmt
				,wTotSetAmt = 0
				,wSourceType = srcd.wSourceType
				,wStatus = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN 'C' ELSE 'S' END 
				,wRemark = ''
				,wCurrCode_Org = CASE WHEN srcd.wRtnAmt_Org > 0 THEN srcd.wCurrCode_Org ELSE srcd.wCurrCode END 
				,wFxRate = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN 1 ELSE srcd.wFxRate END 
				,wCompNo_Org = srcd.wCompNo_Org
				,wCageCodeIn_Org = srcd.wCageCodeIn_Org
				,wAgentCodeIn_Org = srcd.wAgentCodeIn_Org
				,wAmount_Org = srcd.wRtnAmt_Org
				,wSettleRid = srcd.RowID
				,wTotSetAmt_Org = 0
				,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'I'
				FROM #sRollingCentreDtl srcd
				WHERE srcd.wRtnAmt > 0 OR srcd.wRtnAmt_Org > 0

				--Source
				--Update返來源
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
				,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'U'
				FROM #sRollingCentreDtl srcd
				INNER JOIN dbo.eRollingCentreDtl ercd
				ON ercd.RowID = srcd.RowID
				WHERE srcd.wRtnAmt > 0 OR srcd.wRtnAmt_Org > 0

				--RTN_EIOU_TMP
				--存卡回M 還原成現金類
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
				,wStatus = 'C' 
				,wRemark = ''
				,wCurrCode_Org = srcd.wCurrCode 
				,wFxRate = srcd.wFxRate 
				,wCompNo_Org = srcd.wCompNo_Org
				,wCageCodeIn_Org = srcd.wCageCodeIn_Org
				,wAgentCodeIn_Org = srcd.wAgentCodeIn_Org
				,wAmount_Org = srcd.wRtnAmt_Org
				,wSettleRid = srcd.RowID
				,wTotSetAmt_Org = 0
				,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'I'
				FROM #sRollingCentreDtl_IOU srcd
				WHERE srcd.wRtnAmt > 0 
				
				--WIN 錢
				--本金以外WIN錢存入
				--RTN_ECHIP_B_W 本地WIN 錢存入
				--RTN_ECHIP_B 還原地區及匯率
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
					,wType = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN 'RTN_ECHIP_B_W' ELSE 'RTN_ECHIP_B' END
					,wTranType = 'CS'
					,wCurrCode = @sCurrCode
					,wAmount = @sReturnAmt
					,wTotSetAmt = 0
					,wSourceType = 'WIN'
					,wStatus = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN 'C' ELSE 'S' END 
					,wRemark = ''
					,wCurrCode_Org = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN @sCurrCode ELSE @sReturnCurrCode END 
					,wFxRate = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN 1 ELSE @sReturnFxRate END
					,wCompNo_Org = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN @sCompNo ELSE @sReturnCompNo END
					,wCageCodeIn_Org = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN @sCageCodeIn ELSE @sReturnCageCodeIn END
					,wAgentCodeIn_Org = @sAgentCodeIn
					,wAmount_Org = CASE WHEN @sRtnType IN ('RTN_LOCATION','RTN_R_LOCATION', 'RTN_C_LOCATION', 'RTN_B_LOCATION', 'RTN_T_LOCATION') THEN 0 ELSE FLOOR(@sReturnAmt / @sReturnFxRate) END
					,wSettleRid = NULL
					,wTotSetAmt_Org = 0
					,wRollingXML = ''
					,wTransferXML = ''
					,RecordStage = 'I'
				END

				--Chip_B END *************************************************

				--Chip_I
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'CHIP_I'
				WHILE (@sLoopStart <= @sLoopCount )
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
					,wRollingXML = ''
					,wTransferXML = ''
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
					,wRollingXML = ''
					,wTransferXML = ''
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
				WHILE (@sLoopStart <= @sLoopCount )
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
					,wRollingXML = ''
					,wTransferXML = ''
					,RecordStage = 'U'
					FROM #sDataSet_RollingCentreCheckOut_Transfer rc
					INNER JOIN dbo.eRollingCentreDtl ercd
					ON ercd.wStatus = 'C'
					AND ercd.wType= 'EIOU' 
					AND ercd.wRefRid = rc.wRefRID
					AND ercd.wRefNo = rc.wRefNo
					WHERE rc.wType = 'IOU'
					AND rc.wRunID = @sLoopStart
					AND rc.wAmount > 0

					INSERT INTO #sRollingCentreDtl_Update
					SELECT 
					RowID = -1
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCurDateTime = @sCurDateTime
					,wBatchGuid = @sBatchGuid 
					,wGuid = @pGUID
					,wRefRid = 0
					,rc.wRefNo 
					,wType = 'RTN_EIOU'
					,wTranType = REPLACE(iou.wTranType,'O','R')
					,iou.wCurrCode
					,wAmount = rc.wAmount
					,wTotSetAmt = 0
					,iou.wTranType 
					,wStatus = 'S' 
					,wRemark = ''
					,wCurrCode_Org = iou.wCurrCode 
					,wFxRate = iou.wFxRate 
					,wCompNo_Org = iou.wCompNo
					,wCageCodeIn_Org = iou.wCageCodeIn
					,wAgentCodeIn_Org = iou.wAgentCodeIn
					,wAmount_Org = iou.wAmount
					,wSettleRid = ercd.RowID
					,wTotSetAmt_Org = 0
					,wRollingXML = ''
					,wTransferXML = ''
					,RecordStage = 'I'
					FROM #sDataSet_RollingCentreCheckOut_Transfer rc
					LEFT JOIN #sRollingCentreDtl_Update ercd
					ON ercd.wType= 'EIOU' 
					AND ercd.wRefRid = rc.wRefRID
					AND ercd.wRefNo = rc.wRefNo
					LEFT JOIN #sAgentIOU iou
					ON rc.wRefNo = iou.wRefNo
					WHERE rc.wType = 'IOU'
					AND rc.wRunID = @sLoopStart
					AND rc.wAmount > 0

					INSERT INTO #sRollingCentreDtl_Update
					SELECT 
					RowID = -1
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCurDateTime = @sCurDateTime
					,wBatchGuid = @sBatchGuid 
					,wGuid = @pGUID
					,wRefRid = 0
					,rc.wRefNo 
					,wType = 'RTN_EIOU_P'
					,wTranType = REPLACE(iou.wTranType,'O','R')
					,iou.wCurrCode
					,wAmount = rc.wPenalty
					,wTotSetAmt = 0
					,iou.wTranType 
					,wStatus = 'S' 
					,wRemark = ''
					,wCurrCode_Org = iou.wCurrCode 
					,wFxRate = iou.wFxRate 
					,wCompNo_Org = iou.wCompNo
					,wCageCodeIn_Org = iou.wCageCodeIn
					,wAgentCodeIn_Org = iou.wAgentCodeIn
					,wAmount_Org = 0
					,wSettleRid = ercd.RowID
					,wTotSetAmt_Org = 0
					,wRollingXML = ''
					,wTransferXML = ''
					,RecordStage = 'I'
					FROM #sDataSet_RollingCentreCheckOut_Transfer rc
					LEFT JOIN #sRollingCentreDtl_Update ercd
					ON ercd.wType= 'EIOU' 
					AND ercd.wRefRid = rc.wRefRID
					AND ercd.wRefNo = rc.wRefNo
					LEFT JOIN #sAgentIOU iou
					ON rc.wRefNo = iou.wRefNo
					WHERE rc.wType = 'IOU'
					AND rc.wRunID = @sLoopStart
					AND rc.wPenalty > 0

					SET @sLoopStart = @sLoopStart + 1 
				END

				

				--CASH
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'CASH'
				WHILE (@sLoopStart <= @sLoopCount )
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
					,wRollingXML = ''
					,wTransferXML = ''
					,RecordStage = 'I'
					FROM #sDataSet_RollingCentreCheckOut_Transfer rc
					WHERE rc.wType = 'CASH'
					AND rc.wRunID = @sLoopStart

					SET @sLoopStart = @sLoopStart + 1 
				END
							

				--如果ReExchange 要VOID 舊 RECORD
				IF @sReExchange = 'Y' AND  @sRtnType IN ('RTN_R_ALL','RTN_R_LOCATION') AND @sTest = 'N'
				BEGIN
					UPDATE dtl SET dtl.wStatus = 'V' FROM dbo.eRollingCentreDtl dtl WHERE dtl.wBatchGuid = @sBatchGuid AND dtl.wType = 'CHECKOUT' AND dtl.wRefNo = @sRollTranTranNo AND wStatus = 'O'
				END

				----如果暫離 需要UPDATE STATUS
				IF @sIsSuspend = 'Y' AND @sTest = 'N'
				BEGIN
					UPDATE dtl SET dtl.wStatus = 'C' FROM dbo.eRollingCentreDtl dtl WHERE dtl.wBatchGuid = @sBatchGuid AND dtl.wType = 'R_SUSPEND' AND dtl.wRefNo = @sRollTranTranNo AND wStatus = 'O'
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
				,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'I'
				WHERE @sRtnType IN ('RTN_ALL','RTN_LOCATION','RTN_R_ALL','RTN_R_LOCATION')

				--Pit_Rolling 場面離場轉碼數
				DECLARE @sRollTranDtlRID BIGINT, @sPitRolling NUMERIC(18,6), @sRollTranSection INT

				SELECT TOP 1 @sRollTranDtlRID = RowID FROM dbo.eRollTranDtl 
				WHERE wTranNo = @sRollTranTranNo ORDER BY wSeqNo DESC
                
				SELECT @sPitRolling = SUM(wRolling) FROM dbo.eRollTranDtl 
				WHERE wTranNo = @sRollTranTranNo 

				SELECT @sRollTranSection = MAX(wSection) FROM dbo.eRollTranDtlSection
				WHERE wTranNo = @sRollTranTranNo
				GROUP BY wTranNo
				-------------------------------------------------------------------------

                
				IF (ISNULL(@sPitRolling,0) <> 0) 
				BEGIN

				DECLARE @sRowID				BIGINT,
				@sSpParam			VARCHAR(2000);


				SET @sSpParam = '@pRolling='''+ CONVERT(VARCHAR(50), @sPitRolling) + '''' +
								',@pRollTranTranNo=''' +  @sRollTranTranNo + '''' +
								',@pRollTranSection=''' + CONVERT(VARCHAR(3), @sRollTranSection) + '''' +					
								',@pUpdBy=''' + CONVERT(VARCHAR(20), @sUpdBy) + '''' +
								',@pMainCompNo=''' + CONVERT(VARCHAR(5), ISNULL(@pMainCompNo,'')) + '''' +
								',@pTestMode=''' + CONVERT(VARCHAR(1), 0) + '''' +
								',@pNonceToken=''' + ISNULL(@pNonceToken, '') + '''' +
								', @pErrCode=@pErrCode OUTPUT' + 
								', @pErrMsg=@pErrMsg OUTPUT' 

				EXEC spa.GetRowId @pMainCompNo, 'eQueProcs', @sRowID OUTPUT

	

				INSERT INTO dbo.eQueProcs
				(
					RowID,
					wCompNo,
					wProcsType,
					wSpName,
					wSpParam,
					wStatus,
					wCrtDt,
					wCrtBy,
					wUpdDt,
					wUpdBy,
					wResponse,
					wPriority
				)
				VALUES
				(   @sRowID,             -- RowID - bigint
					@pMainCompNo,             -- wCompNo - int
					'UPDATEPITTRANROLLACTION',            -- wProcsType - varchar(50)
					'SUNERP.spa.UpdatePitTranRollAction',            -- wSpName - varchar(50)
					@sSpParam,           -- wSpParam - nvarchar(max)
					'O',            -- wStatus - varchar(1)
					SYSDATETIME(), -- wCrtDt - datetime2(7)
					@sUpdBy,             -- wCrtBy - bigint
					SYSDATETIME(), -- wUpdDt - datetime2(7)
					@sUpdBy,             -- wUpdBy - bigint
					N'',           -- wResponse - nvarchar(max)
					5              -- wPriority - int
					)
					

					INSERT INTO #sRollingCentreDtl_Update
            		SELECT 
					RowID = -1
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCurDateTime = @sCurDateTime
					,wBatchGuid = @sBatchGuid
					,wGuid = @pGUID
					,wRefRid = @sRollTranDtlRID
					,wRefNo = @sRollTranTranNo
					,wType = 'PIT_ROLLING'
					,wTranType = ''
					,wCurrCode = ''
					,wAmount = @sPitRolling
					,wTotSetAmt = 0
					,wSourceType = ''
					,wStatus = 'R'
					,wRemark = ''
					,wCurrCode_Org = ''
					,wFxRate = 1
					,wCompNo_Org = NULL
					,wCageCodeIn_Org = NULL
					,wAgentCodeIn_Org = NULL
					,wAmount_Org = NULL
					,wSettleRid = NULL
					,wTotSetAmt_Org = 0
					,wRollingXML = ''
					,wTransferXML = ''
					,RecordStage = 'I'
				END 
				-------------------------------------------------------------------------



				--TableCheckOut
				--離枱數,任何資金存回都需要記錄, 用作計算實際離枱數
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
				,wType = 'TABLECHECKOUT'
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
				,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'I'
				WHERE @sRtnType IN ('RTN_ALL','RTN_LOCATION','RTN_R_ALL','RTN_R_LOCATION','RTN_C_ALL','RTN_C_LOCATION','RTN_IOU')

				--Return NN Chip
				--退碼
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
				,wType = 'RTN_NNCHIP'
				,wTranType = ''
				,wCurrCode = @sCurrCode
				,wAmount = @sNNChip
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
				,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'I'
				WHERE @sRtnType IN ('RTN_ALL','RTN_LOCATION','RTN_R_ALL','RTN_R_LOCATION','RTN_C_ALL','RTN_C_LOCATION','RTN_IOU')
				and @sNNChip > 0
					
				--Return Poker Chip
				--退POKER碼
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
				,wType = 'RTN_POKERCHIP'
				,wTranType = ''
				,wCurrCode = @sCurrCode
				,wAmount = @sPokerChip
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
				,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'I'
				WHERE @sRtnType IN ('RTN_ALL','RTN_LOCATION','RTN_R_ALL','RTN_R_LOCATION','RTN_C_ALL','RTN_C_LOCATION','RTN_IOU')
				and @sPokerChip > 0		
							
				--Change wCurDateTime---------------
				UPDATE rd SET rd.wCurDateTime = DATEADD(MILLISECOND,RunID,wCurDateTime)
				FROM #sRollingCentreDtl_Update rd
				WHERE RecordStage = 'I'
				---------------							
																
				IF @sTest = 'Y'
				BEGIN
					SELECT * FROM #sRollingCentreDtl_Update
				END 
				ELSE
				BEGIN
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
						,wRollingXML
						,wTransferXML
						,RecordStage
						FROM #sRollingCentreDtl_Update
						FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet') 
					)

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
					@pRefNo		= '',-- varchar(30)
					@pPlayType	= '',-- varchar(15)
					@pFxRate = NULL,
					@pRemark = NULL,
					@pCustomerRid=0,
					@pDepositor='',
					@pIDNo='',
					@pIsOneToOneProgram='N',
					@pErrCode = @pErrCode OUTPUT,
					@pErrMsg = @pErrMsg OUTPUT

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END 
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
				FROM #ResulteRCExchange
			END 
					
		
		INSERT INTO @TransferCentreResult_Rolling
			( TranID ,
				DtlID ,
				wTranSeq ,
				wTranSubSeq ,
				wTransferTranType ,
				wTranType ,
				wTransferType ,
				wType ,
				wStoreType ,
				wRefNo ,
				RowID ,
				wTranAgentCodeIn ,
				wTranAgentCode ,
				wTranAgentCode_Display ,
				wRelateAgentCodeIn ,
				wRelateAgentCode ,
				wCompNo ,
				wCompCName ,
				wLocationGrp ,
				wCageCodeIn ,
				wCageCName ,
				wCounter ,
				wCurrCode ,
				wCurDateTime ,
				wRemark ,
				wSysRemark ,
				wIsInternalTran ,
				wAmount ,
				wAmountHKD ,
				wFxRate ,
				wFxRateToHKD ,
				wPenalty ,
				wPenaltyHKD ,
				wAction ,
				wCustomerRID ,
				wCustomer ,
				wPrtPage
			)
		SELECT TranID,
                DtlID,
                wTranSeq,
                wTranSubSeq,
                wTransferTranType,
                wTranType,
                wTransferType,
                wType,
                wStoreType,
                wRefNo,
                RowID,
                wTranAgentCodeIn,
                wTranAgentCode,
                wTranAgentCode_Display,
                wRelateAgentCodeIn,
                wRelateAgentCode,
                wCompNo,
                wCompCName,
                wLocationGrp,
                wCageCodeIn,
                wCageCName,
                wCounter,
                wCurrCode,
                wCurDateTime,
                wRemark,
                wSysRemark,
                wIsInternalTran,
                wAmount,
                wAmountHKD,
                wFxRate,
                wFxRateToHKD,
                wPenalty,
                wPenaltyHKD,
                wAction,
                wCustomerRID,
                wCustomer,
                wPrtPage FROM @TransferCentreResult

		IF (SELECT COUNT(*) FROM @TransferCentreResult_Rolling ) > 0
		BEGIN
			SET @sXMLStr = ''

			SET @sXMLStr = (SELECT
			(SELECT * FROM @TransferCentreResult_Rolling
			FOR XML RAW('Record'), TYPE) 
			FOR XML PATH('DataSet'))

			SET @pTransferResultXML = @sXMLStr
		END 

		IF @pRtnTable = 'Y'
		BEGIN
			SELECT * FROM #ResulteRCExchange
		END
        ELSE
        BEGIN
			SET @pRCExchangeResultXML = ''

			SET @pRCExchangeResultXML = (SELECT
			(SELECT * FROM #ResulteRCExchange
			FOR XML RAW('Record'), TYPE) 
			FOR XML PATH('DataSet'))
		END 
		

		IF	@sTestTranferCentre = 'Y'
		BEGIN
			SELECT * FROM @TransferCentreResult
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        	COMMIT
		END

		--Run After Commit
		IF (@pTryRun = 'N' AND @sRtnType IN ('RTN_ALL','RTN_LOCATION'))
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
	IF OBJECT_ID('tempdb..#ResulteRCExchange') IS NOT NULL
	DROP TABLE #ResulteRCExchange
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
	IF OBJECT_ID('tempdb..#sAgentIOU') IS NOT NULL
	DROP TABLE #sAgentIOU
	IF OBJECT_ID('tempdb..#tmpSMSQueProcs') IS NOT NULL
	DROP TABLE #tmpSMSQueProcs;

END



GO
