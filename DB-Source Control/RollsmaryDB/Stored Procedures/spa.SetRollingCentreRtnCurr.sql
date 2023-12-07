SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetRollingCentreRtnCurr]
@pBatchGuid				varchar(30),
@pMainCompNo			INT,
@pMainCageCodeIn		VARCHAR(14),
@pMainCounter			VARCHAR(2),
@pTransferXML			XML,
@pNonceToken			VARCHAR(64), 
@pTryRun				CHAR(1),
@pUpdBy					BIGINT,
@pAuthBy				BIGINT,
@pGUID					VARCHAR(30) OUTPUT,
@pErrCode				INT = 0 OUTPUT,
@pErrMsg				NVARCHAR(200) OUTPUT
As

	/*
		版面:一條龍-貨幣還原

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

		checking
		-大過7日唔洗做

		/*************************************************/
		
	*/
--DECLARE
--	@pBatchGuid				VARCHAR(30) = '20190215124832517_2300_CRL', 
--	@pMainCompNo			INT = 23,
--	@pMainCageCodeIn		VARCHAR(14) = '2300000001', 
--	@pMainCounter			VARCHAR(2) = '1',
--	@pTransferXML			XML = convert(xml,N'<DataSet><Record wRunID="1" RowID="23000000010105"/><Record wRunID="2" RowID="23000000010104"/></DataSet>'),
--	@pNonceToken			VARCHAR(64), 
--	@pTryRun				CHAR(1) = 'Y',
--	@pUpdBy					BIGINT = 1000000000,
--	@pAuthBy				BIGINT = 0,
--	@pGUID					VARCHAR(30),
--    @pErrCode				INT = 0,
--    @pErrMsg				NVARCHAR(200)




BEGIN
	SET NOCOUNT ON;

	--FOR EDMX
	--declare @ResulteRCRtnCurr as TABLE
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

	--select * from @ResulteRCRtnCurr
	--return

	CREATE TABLE #ResulteRCRtnCurr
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

	----------------------------------------------------------------------------------------
	
	DECLARE 
		@sTestTranferCentre			CHAR(1) = 'N',
		@sSelfTransfer				CHAR(1) = 'N',
		@sBeginTranCount			INT = 0,
		@sDocHandle					INT,
		@sBatchGuid					VARCHAR(30) = @pBatchGuid,
		@sCompNo					INT,
		@sCageCodeIn				VARCHAR(14),
		@sCounter					VARCHAR(1),
		@sAgentCodeIn				VARCHAR(14),
		@sRollTranTranNo			VARCHAR(14),
		@sCurrCode					VARCHAR(3),
		@sTableCheckOutAmt			NUMERIC(22, 4),
		@pUpdDt						DATETIME2,
		@sCurDateTime				DATETIME = dbo.fnUTC8Now(),
		@sDate						DATE = dbo.fnUTC8Now(),
		--@sDate_7					DATE = DATEADD(DAY,-7,dbo.fnUTC8Now()),
		@sDate_7					DATE = DATEADD(HOUR,-1,dbo.fnUTC8Now()),
		@sRateType					CHAR(1) = 'D',
		@sMthRate					NUMERIC(12,6),
		@sReturnALL					CHAR(1) = 'Y',								--本金連WIN錢還原
		@sReturnAmt					NUMERIC(22,4),								--還原金額
		@sReturnType				VARCHAR(20),								--還原類型 - RTN_ECHIP_B_L, RTN_ECHIP_B_W
		@sReturnCurrCode			VARCHAR(3),									--WIN錢還原貨幣
		@sReturnFxRate				NUMERIC(12,6),								--WIN錢還原匯率
		@sXMLStr					NVARCHAR(MAX),
		@sLoopStart					INT,
		@sLoopCount					INT,
		@sSubLoopStart				INT,
		@sSubLoopCount				INT
		

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';	

	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN dbo.fnGetGuid(@pMainCompNo,'RCC') ELSE @pGUID END

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pTransferXML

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
	

	;WITH cterc AS (
		SELECT
    		*    
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wRunID					INT,
			RowID					BIGINT
		)
	)

	SELECT rc.wRunID,
	dtl.*, dtl.wCurrCode AS wRtnCurrCode_Org, 0 AS wRtnAmt_Org
	INTO
    #sDataSet_RollingCentreRtnCurr
	FROM cterc rc
	INNER JOIN dbo.eRollingCentreDtl dtl
	ON rc.RowID = dtl.RowID

	CREATE TABLE #TransferHeader
	(
		[wMainCompNo] INT,
		[wMainCageCodeIn] VARCHAR(14),
		[wMainCounter] VARCHAR(2),
		[wCompNo] INT,
		[wCageCodeIn] VARCHAR(14),
		[wCounter] INT,
		[wUpdBy] BIGINT,
		[wAuthBy] BIGINT,
		[wDepositor] NVARCHAR(50),
		[wCustomerRid] INT,
		[wIDNo] VARCHAR(1),
		[wFuncCd] VARCHAR(27),
		[wAgentCodeIn] VARCHAR(14)
	);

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
		,CASE WHEN ercd.wCurDateTime < @sDate_7 THEN ISNULL(scl.wFxRate,1) ELSE ISNULL(ercd.wFxRate,1) END AS wFxRate
		,ISNULL(ercd.wCompNo_Org,ercd.wCompNo) AS wCompNo_Org
		,ISNULL(ercd.wCageCodeIn_Org,ercd.wCageCodeIn) AS wCageCodeIn_Org
		,ISNULL(ercd.wAgentCodeIn_Org,@sAgentCodeIn) AS wAgentCodeIn_Org
		INTO #sRollingCentreDtl
		FROM dbo.eRollingCentreDtl ercd 
		INNER JOIN #sCurrList scl
		ON scl.wCurr = ercd.wCurrCode_Org
		AND scl.wToCurr = ercd.wCurrCode
		WHERE 1 <> 1

	SELECT ROW_NUMBER() OVER(ORDER BY MIN(wRunID)) AS wRunID,
		rcd.wAgentCodeIn_Org,
		rcd.wCompNo,
		mc1.wCName_Fm,
		rcd.wCageCodeIn,
		rcd.wCompNo AS wTransferCompNo,
		rcd.wCageCodeIn AS wTransferCageCodeIn,
		mc1.wCName AS wCName_To,
		rcd.wSourceType,
		rcd.wCurrCode,
		rcd.wFxRate,
		rcd.wCurrCode_Org,
		SUM(0) AS wRtnAmt,
		SUM(0) AS wRtnAmt_Org
		INTO #sRollingCentreDtl_Grp
		FROM #sRollingCentreDtl rcd
		INNER JOIN #sTranferCompMap mc1
		ON mc1.wCompNo_Fm = rcd.wCompNo
		WHERE 1 <> 1
		GROUP BY rcd.wAgentCodeIn_Org,
					rcd.wCompNo,
					rcd.wCageCodeIn,
					rcd.wSourceType,
					rcd.wFxRate,
					rcd.wCurrCode,
					rcd.wCurrCode_Org,
					mc1.wCName_Fm,
					mc1.wCName
	
	INSERT into #sCurrList (wCurr,wCName,wEName,wFxRate,wFxRateDivide,wFxRate_Mth,wFxRateDivide_Mth,wToCurr,wCurrCodeAvailable)
	EXEC spq.GetCurrList '', '', '', '';	

	SELECT @sBatchGuid = rcurr.wBatchGuid,
		@sAgentCodeIn = wAgentCodeIn
	FROM #sDataSet_RollingCentreRtnCurr rcurr
	INNER JOIN dbo.eRollingCentre rc
	ON rcurr.wBatchGuid = rc.wBatchGuid

	--SELECT '#sDataSet_RollingCentreRtnCurr',* FROM #sDataSet_RollingCentreRtnCurr 

	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

			--CHECKING
			IF (SELECT COUNT(1) FROM #sDataSet_RollingCentreRtnCurr ds WHERE ds.wStatus = 'S') > 0
			BEGIN
				SET @pErrCode = 888
				SET @pErrMsg = N'交易已還原'
				RAISERROR ('', 16, 1);
			END

				
			BEGIN--還原

				DECLARE @sTranID INT = 1, @sDtlID INT = 1

				--需要還原既SOURCE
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
				    wAgentCodeIn_Org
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
				,CASE WHEN ercd.wCurDateTime < @sDate_7 THEN ISNULL(scl.wFxRate,1) ELSE ISNULL(ercd.wFxRate,1) END AS wFxRate
				,ISNULL(ercd.wCompNo_Org,ercd.wCompNo) AS wCompNo_Org
				,ISNULL(ercd.wCageCodeIn_Org,ercd.wCageCodeIn) AS wCageCodeIn_Org
				,ISNULL(ercd.wAgentCodeIn_Org,@sAgentCodeIn) AS wAgentCodeIn_Org
				FROM dbo.eRollingCentreDtl ercd 
				INNER JOIN #sCurrList scl
				ON scl.wCurr = ercd.wCurrCode_Org
				AND scl.wToCurr = ercd.wCurrCode
				WHERE ercd.wBatchGuid = @sBatchGuid
				AND ercd.wType IN ('ECHIP_B')
				AND ercd.wTranType = 'CR'

				--如果只有一個來源就可以連WIN錢都回
				--即係轉換 RTN_ECHIP_B_W
				SELECT @sReturnALL = CASE WHEN COUNT(DISTINCT wGuid) > 1 THEN 'N' ELSE 'Y' END
				, @sReturnCurrCode = wCurrCode_Org 
				, @sReturnFxRate = wFxRate
				FROM #sRollingCentreDtl 
				GROUP BY wCurrCode_Org,wFxRate


				--CHECKING 
				IF (SELECT COUNT(1) FROM #sDataSet_RollingCentreRtnCurr ds WHERE ds.wType = 'RTN_ECHIP_B_W' AND @sReturnALL = 'N') > 0
				BEGIN
					SET @pErrCode = 888
					SET @pErrMsg = N'資金來源多於一個，贏錢不能轉換'
					RAISERROR ('', 16, 1);
				END

				
				--計算還原-------------------------------------------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreRtnCurr 
				WHILE (@sLoopStart <= @sLoopCount)
				BEGIN
					--Loop Source 還原
					SELECT @sReturnAmt = rct.wAmount, @sReturnType = rct.wType FROM #sDataSet_RollingCentreRtnCurr rct WHERE wRunID = @sLoopStart
					
					--SELECT @sLoopStart,@sReturnType,@sReturnAmt
					
					IF @sReturnType = 'RTN_ECHIP_B_L'
					BEGIN
						UPDATE rct SET rct.wRtnCurrCode_Org = dtl.wCurrCode_Org
						, rct.wFxRate = dtl.wFxRate
						, rct.wRtnAmt_Org = CASE WHEN rct.wAmount = dtl.wAmount THEN dtl.wAmount_Org ELSE rct.wAmount * 1/dtl.wFxRate END
						FROM #sDataSet_RollingCentreRtnCurr rct 
						INNER JOIN dbo.eRollingCentreDtl dtl
						ON rct.wSettleRid = dtl.RowID
						WHERE rct.wRunID = @sLoopStart
					END

					IF @sReturnType = 'RTN_ECHIP_B_W'
					BEGIN
						UPDATE rct SET rct.wRtnCurrCode_Org = @sReturnCurrCode
						, rct.wFxRate = @sReturnFxRate
						, rct.wRtnAmt_Org = rct.wAmount * 1/@sReturnFxRate
						FROM #sDataSet_RollingCentreRtnCurr rct 
						WHERE rct.wRunID = @sLoopStart
					END
											

					SET @sLoopStart = @sLoopStart + 1 
									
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
				CASE WHEN rcd.wCompNo = rcd.wCompNo_Org THEN rcd.wCompNo_Org ELSE mc1.wCompNo END,
				CASE WHEN rcd.wCompNo = rcd.wCompNo_Org THEN mc1.wCName_Fm ELSE mc1.wCName END,
				CASE WHEN rcd.wCompNo = rcd.wCompNo_Org THEN rcd.wCageCodeIn_Org ELSE mc1.wCageCodeIn END ,
				rcd.wCompNo_Org AS wTransferCompNo,
				rcd.wCageCodeIn_Org AS wTransferCageCodeIn,
				mc1.wCName_Fm AS wCName_To,
				rcd.wSourceType,
				rcd.wCurrCode,
				rcd.wFxRate AS wFxRate,
				rcd.wRtnCurrCode_Org AS wCurrCode_Org,
				SUM(rcd.wAmount) AS wRtnAmt,
				SUM(wRtnAmt_Org) AS wRtnAmt_Org
				FROM #sDataSet_RollingCentreRtnCurr rcd
				INNER JOIN #sTranferCompMap mc1
				ON mc1.wCompNo_Fm = rcd.wCompNo_Org
				GROUP BY rcd.wAgentCodeIn_Org,
				rcd.wCompNo_Org,
				rcd.wCageCodeIn_Org,
				rcd.wSourceType,
				rcd.wFxRate,
				rcd.wCurrCode,
				rcd.wRtnCurrCode_Org,
				mc1.wCName_Fm,
				mc1.wCompNo,
				mc1.wCName,
				mc1.wCageCodeIn,
				rcd.wCompNo


				--SELECT * FROM #sTranferCompMap

				--SELECT * FROM #sRollingCentreDtl
				--SELECT * FROM #sRollingCentreDtl_Grp
				--SELECT * FROM #sDataSet_RollingCentreRtnCurr

				
				--存卡 還原本金------------------------------------------------------------------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sRollingCentreDtl_Grp 
				IF (@sLoopCount > 0)
				BEGIN
					WHILE (@sLoopStart <= @sLoopCount)
					BEGIN
						SET @sSelfTransfer = 'N'
						SELECT @sSelfTransfer = CASE WHEN COUNT(1) > 0 THEN 'Y' ELSE 'N' END FROM #sRollingCentreDtl_Grp WHERE wAgentCodeIn_Org = @sAgentCodeIn AND wRunID = @sLoopStart 

						TRUNCATE TABLE #TransferHeader
						TRUNCATE TABLE #TransferData
						SET @sTranID = 1
						SET @sDtlID = 1

						--Header
						INSERT INTO #TransferHeader
						(
							[wMainCompNo] ,
							[wMainCageCodeIn] ,
							[wMainCounter] ,
							[wCompNo] ,
							[wCageCodeIn] ,
							[wCounter] ,
							[wUpdBy] ,
							[wAuthBy] ,
							[wDepositor] ,
							[wCustomerRid] ,
							[wIDNo] ,
							[wFuncCd] ,
							[wAgentCodeIn] 
						)
						SELECT 
							wMainCompNo	= @pMainCompNo
							,wMainCageCodeIn = @pMainCageCodeIn
							,wMainCounter = @pMainCounter
							,wCompNo = rcd.wCompNo
							,wCageCodeIn = rcd.wCageCodeIn
							,wCounter = 1 	
							,wUpdBy	= @pUpdBy
							,wAuthBy = @pAuthBy
							,wDepositor	= (SELECT wCName FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn)
							,wCustomerRid = -1
							,wIDNo = ''
							,wFuncCd = 'spa.SetRollingCentreRtnCurr'	
							,wAgentCodeIn = @sAgentCodeIn
						FROM #sRollingCentreDtl_Grp rcd 
							INNER JOIN #sCurrList cl
							ON rcd.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'
							WHERE wRunID = @sLoopStart AND wRtnAmt > 0
							AND (rcd.wCompNo <> rcd.wTransferCompNo 
							OR rcd.wCurrCode <> rcd.wCurrCode_Org
							OR rcd.wAgentCodeIn_Org <> @sAgentCodeIn)
						

						--SELECT * FROM #TransferHeader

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
							,wCompNo = rcd.wCompNo
							,wCageCodeIn = rcd.wCageCodeIn
							,wCounter = 1
							,wAmount = rcd.wRtnAmt
							,wPenalty = 0
							,wCurrCode = rcd.wCurrCode  
							,wFxRate = 1 / rcd.wFxRate
							,wFxRateToHKD = cl.wFxRate
							,wRefNo = ''
							,wRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/10000) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, rcd.wRtnAmt_Org /10000.00) AS VARCHAR(50)) + N'萬 ' 
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'

								WHEN rcd.wSourceType = 'STORE_C_N' THEN N'新現金'
								WHEN rcd.wSourceType = 'STORE_CC_N' THEN N'新現金碼'
								WHEN rcd.wSourceType = 'STORE_CH_N' THEN N'新本票'
								WHEN rcd.wSourceType = 'WIN_N' THEN N'新贏錢'
								WHEN rcd.wSourceType = 'WIN_C_N' THEN N'新佣金'
								WHEN rcd.wSourceType = 'WIN_R_N' THEN N'新匯款'
							END
							+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END
							,wSysRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/10000.00) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, rcd.wRtnAmt_Org /10000.00) AS VARCHAR(50)) + N'萬 ' 
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'

								WHEN rcd.wSourceType = 'STORE_C_N' THEN N'新現金'
								WHEN rcd.wSourceType = 'STORE_CC_N' THEN N'新現金碼'
								WHEN rcd.wSourceType = 'STORE_CH_N' THEN N'新本票'
								WHEN rcd.wSourceType = 'WIN_N' THEN N'新贏錢'
								WHEN rcd.wSourceType = 'WIN_C_N' THEN N'新佣金'
								WHEN rcd.wSourceType = 'WIN_R_N' THEN N'新匯款'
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
							,wAmount = FLOOR(rcd.wRtnAmt / rcd.wFxRate)
							,wPenalty = 0
							,wCurrCode = rcd.wCurrCode_Org
							,wFxRate = 1
							,wFxRateToHKD = cl.wFxRate
							,wRefNo = ''
							,wRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/10000.00) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, rcd.wRtnAmt_Org / 10000.00) AS VARCHAR(50)) + N'萬 '
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'

								WHEN rcd.wSourceType = 'STORE_C_N' THEN N'新現金'
								WHEN rcd.wSourceType = 'STORE_CC_N' THEN N'新現金碼'
								WHEN rcd.wSourceType = 'STORE_CH_N' THEN N'新本票'
								WHEN rcd.wSourceType = 'WIN_N' THEN N'新贏錢'
								WHEN rcd.wSourceType = 'WIN_C_N' THEN N'新佣金'
								WHEN rcd.wSourceType = 'WIN_R_N' THEN N'新匯款'
							END
							+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END
							,wSysRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/10000) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, rcd.wRtnAmt_Org / 10000.00) AS VARCHAR(50)) + N'萬 '
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'

								WHEN rcd.wSourceType = 'STORE_C_N' THEN N'新現金'
								WHEN rcd.wSourceType = 'STORE_CC_N' THEN N'新現金碼'
								WHEN rcd.wSourceType = 'STORE_CH_N' THEN N'新本票'
								WHEN rcd.wSourceType = 'WIN_N' THEN N'新贏錢'
								WHEN rcd.wSourceType = 'WIN_C_N' THEN N'新佣金'
								WHEN rcd.wSourceType = 'WIN_R_N' THEN N'新匯款'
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
							,wAmount = FLOOR(rcd.wRtnAmt / rcd.wFxRate)
							,wPenalty = 0
							,wCurrCode = rcd.wCurrCode_Org
							,wFxRate = 1
							,wFxRateToHKD = cl.wFxRate
							,wRefNo = ''
							,wRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/10000.00) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, rcd.wRtnAmt_Org / 10000.00) AS VARCHAR(50)) + N'萬 '
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'

								WHEN rcd.wSourceType = 'STORE_C_N' THEN N'新現金'
								WHEN rcd.wSourceType = 'STORE_CC_N' THEN N'新現金碼'
								WHEN rcd.wSourceType = 'STORE_CH_N' THEN N'新本票'
								WHEN rcd.wSourceType = 'WIN_N' THEN N'新贏錢'
								WHEN rcd.wSourceType = 'WIN_C_N' THEN N'新佣金'
								WHEN rcd.wSourceType = 'WIN_R_N' THEN N'新匯款'
							END
							+ CASE WHEN rcd.wCurrCode <> rcd.wCurrCode_Org THEN ' @' + CAST(CONVERT(DOUBLE PRECISION,(ROUND(rcd.wFxRate,6))) AS VARCHAR(50)) ELSE '' END
							,wSysRemark = N'資金還原 由 ' + rcd.wCName_Fm + ' ' + rcd.wCurrCode + ' ' + CAST(CONVERT(real,rcd.wRtnAmt/10000.00) AS VARCHAR(50)) + N'萬'
							+ N' 還原到 ' + rcd.wCName_To + ' ' + rcd.wCurrCode_Org + ' ' + CAST(CONVERT(real, rcd.wRtnAmt_Org / 10000.00) AS VARCHAR(50)) + N'萬 '
							+ CASE 
								WHEN rcd.wSourceType = 'STORE_C' THEN N'現金'
								WHEN rcd.wSourceType = 'STORE_CC' THEN N'現金碼'
								WHEN rcd.wSourceType = 'STORE_CH' THEN N'本票'
								WHEN rcd.wSourceType = 'WIN' THEN N'贏錢'
								WHEN rcd.wSourceType = 'WIN_C' THEN N'佣金'
								WHEN rcd.wSourceType = 'WIN_R' THEN N'匯款'

								WHEN rcd.wSourceType = 'STORE_C_N' THEN N'新現金'
								WHEN rcd.wSourceType = 'STORE_CC_N' THEN N'新現金碼'
								WHEN rcd.wSourceType = 'STORE_CH_N' THEN N'新本票'
								WHEN rcd.wSourceType = 'WIN_N' THEN N'新贏錢'
								WHEN rcd.wSourceType = 'WIN_C_N' THEN N'新佣金'
								WHEN rcd.wSourceType = 'WIN_R_N' THEN N'新匯款'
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
						INSERT INTO #ResulteRCRtnCurr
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
								,wStoreType = rcd.wSourceType
								FROM #sRollingCentreDtl_Grp rcd
								WHERE wRunID = @sLoopStart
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

			END

			--SELECT * FROM #sRollingCentreDtl

			----Update RollingCentre
			IF @pTryRun = 'N'
			BEGIN
				--Chip_B		
				INSERT INTO #sRollingCentreDtl_Update
				SELECT 
				RowID = -1
				,wCompNo = srcd.wCompNo_Org
				,wCageCodeIn = srcd.wCageCodeIn_Org
				,wCurDateTime = @sCurDateTime
				,wBatchGuid = srcd.wBatchGuid
				,wGuid = @pGUID
				,wRefRid = 0
				,wRefNo = ''
				,wType = CASE WHEN srcd.wType = 'RTN_ECHIP_B_L' THEN 'EXCHANGE_CURR' ELSE 'EXCHANGE_CURR_W' END 
				,wTranType = 'CS'
				,wCurrCode = srcd.wCurrCode
				,wAmount = srcd.wAmount
				,wTotSetAmt = 0
				,wSourceType = srcd.wSourceType
				,wStatus = 'S'
				,wRemark = ''
				,wCurrCode_Org = CASE WHEN srcd.wRtnAmt_Org > 0 THEN srcd.wCurrCode_Org ELSE srcd.wCurrCode END 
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
				FROM #sDataSet_RollingCentreRtnCurr srcd
				WHERE srcd.wRtnAmt_Org > 0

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
				,wStatus = CASE WHEN ercd.wAmount_Org = ercd.wTotSetAmt_Org + srcd.wRtnAmt_Org THEN 'S' ELSE 'C' END 
				,ercd.wRemark
				,ercd.wCurrCode_Org 
				,ercd.wFxRate 
				,ercd.wCompNo_Org 
				,ercd.wCageCodeIn_Org 
				,ercd.wAgentCodeIn_Org 
				,ercd.wAmount_Org
				,ercd.wSettleRid
				,wTotSetAmt_Org = ISNULL(ercd.wTotSetAmt_Org,0) + srcd.wRtnAmt_Org
				,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'U'
				FROM #sDataSet_RollingCentreRtnCurr srcd
				INNER JOIN dbo.eRollingCentreDtl ercd
				ON ercd.RowID = srcd.wSettleRid
				WHERE srcd.wRtnAmt_Org > 0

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
				,wTotSetAmt = ercd.wAmount
				,ercd.wSourceType 
				,wStatus = 'S' 
				,ercd.wRemark
				,ercd.wCurrCode_Org 
				,ercd.wFxRate 
				,ercd.wCompNo_Org 
				,ercd.wCageCodeIn_Org 
				,ercd.wAgentCodeIn_Org 
				,ercd.wAmount_Org
				,ercd.wSettleRid
				,wTotSetAmt_Org = 0
				,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'U'
				FROM #sDataSet_RollingCentreRtnCurr ercd
				WHERE ercd.wType = 'RTN_ECHIP_B_W'
								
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
					,wRollingXML = ''
					,wTransferXML = ''
					,RecordStage
					FROM #sRollingCentreDtl_Update
					FOR XML RAW('Record'), TYPE)
					FOR XML PATH('DataSet') 
				)

				--SELECT * FROM  ctexml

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
				@pUpdBy=@pUpdBy,
				@pUpdDt=@pUpdDt,
				@pNonceToken = '', -- varchar(64)
				@pRefNo = '',
				@pPlayType = '',
				@pFxRate = NULL,
				@pRemark = NULL,
				@pCustomerRid=0,
				@pDepositor='',
				@pIDNo='',
				@pIsOneToOneProgram='N',
				@pIsHiddenPlay='N',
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
				FROM #ResulteRCRtnCurr
			END 
		
		SELECT * FROM #ResulteRCRtnCurr

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        	commit
		END
				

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
	IF OBJECT_ID('tempdb..#ResulteRCRtnCurr') IS NOT NULL
	DROP TABLE #ResulteRCRtnCurr
	IF OBJECT_ID('tempdb..#sDataSet_RollingCentreRtnCurr') IS NOT NULL
	DROP TABLE #sDataSet_RollingCentreRtnCurr
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
	DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sRollingCentreDtl') IS NOT NULL
	DROP TABLE #sRollingCentreDtl
	IF OBJECT_ID('tempdb..#sTranferCompMap') IS NOT NULL
	DROP TABLE #sTranferCompMap

END






SELECT     @pErrCode	,@pErrMsg				










GO
