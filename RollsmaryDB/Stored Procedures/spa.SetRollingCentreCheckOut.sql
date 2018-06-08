SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetRollingCentreCheckOut]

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

		/*************************************************/

		次序
		1. 提單
		2. 存回
		3. 回M
		4. 還原
		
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
		RowID int primary key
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
		@sBeginTranCount			INT = 0,
		@sDocHandle					INT,
        @sDocHandle1				INT,
		@sBatchGuid					VARCHAR(30),
		@sCompNo					INT,
		@sCageCodeIn				VARCHAR(14),
		@sCounter					VARCHAR(1),
		@sAgentCodeIn				VARCHAR(14),
		@sRollTranTranNo			VARCHAR(14),
		@sTableCheckOutAmt			NUMERIC(22, 4),
		@sTripRid					BIGINT,
		@sUpdBy						BIGINT,		
		@sAuthBy					BIGINT,
		@sDate						DATE = dbo.fnUTC8Now(),
		@sDate_7					DATE = DATEADD(DAY,-7,dbo.fnUTC8Now()),
		@sRateType					CHAR(1) = 'D',
		@sMthRate					NUMERIC(12,6),
		@sReturnALL					CHAR(1) = 'Y',								--本金連WIN錢還原
		@sRtnGuid					VARCHAR(30) = '',							--本金連WIN錢還原GUID
		@sReturnAmt					NUMERIC(22,4),								--還原金額
		@sXMLStr					NVARCHAR(MAX),
		@sLoopStart					INT,
		@sLoopCount					INT,
		@sSubLoopStart				INT,
		@sSubLoopCount				INT

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';	

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pRollingXML
	EXEC sp_xml_preparedocument @sDocHandle1 OUTPUT, @pTransferXML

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
		wTableCheckOutAmt		NUMERIC(22, 4),				--離枱數
		wTips					NUMERIC(22, 4),				--水錢
		wWinLoss				NUMERIC(22, 4),				--上下數
		wChip					NUMERIC(22, 4),				--泥碼
		wCashChip				NUMERIC(22, 4)				--現金碼
	)

	SELECT
    	*
    INTO
    	#sDataSet_RollingCentreCheckOut_Transfer
	FROM OPENXML (@sDocHandle1, 'DataSet/Record', 1)
	WITH (
		wRunID					INT,
		wAgentCodeIn			VARCHAR(14),				
		wType					VARCHAR(20),				--CHIP_B 存卡, CHIP_I 存單, IOU 回M
		wAmount					NUMERIC(22,4),				--金額
		wCurrCode				VARCHAR(3),					--貨幣
		wRefNo					VARCHAR(15),				--回M單
		wRefRID					BIGINT 					
	)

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
	
	INSERT into #sCurrList (wCurr,wCName,wEName,wFxRate,wFxRateDivide,wFxRate_Mth,wFxRateDivide_Mth,wToCurr,wCurrCodeAvailable)
	EXEC spq.GetCurrList '', '', '', '';	

	;WITH cteTransfer AS (
		SELECT 
		ROW_NUMBER() OVER(partition by wType ORDER BY wType DESC) AS wNewRunID, *
		FROM #sDataSet_RollingCentreCheckOut_Transfer rct
	)
	UPDATE ct  SET wRunID = wNewRunID FROM cteTransfer ct
	
	SELECT @sBatchGuid = wBatchGuid, @sCompNo = wCompNo, @sCageCodeIn = wCageCodeIn, @sCounter = wCounter, @sAgentCodeIn = wAgentCodeIn, @sRollTranTranNo = wRollTranNo, @sUpdBy = wUpdBy, @sAuthBy = wAuthBy, @sTableCheckOutAmt = wTableCheckOutAmt FROM #sDataSet_RollingCentreCheckOut
	
	SELECT * FROM #sDataSet_RollingCentreCheckOut

	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

			BEGIN --Checking
				IF (SELECT COUNT(1) FROM dbo.eRollTran ert INNER JOIN #sDataSet_RollingCentreCheckOut ds ON ert.wTranNo = ds.wRollTranNo WHERE ert.wStatus = 'C') > 0
				BEGIN
					SET @pErrCode = 888
					SET @pErrMsg = N'客人已離場,請檢查記錄'
					RAISERROR ('', 16, 1);
				END

				IF (@sTableCheckOutAmt != (SELECT SUM(wAmount) FROM #sDataSet_RollingCentreCheckOut_Transfer))
				BEGIN
					SET @pErrCode = 888
					SET @pErrMsg = N'離枱數與交易數不符'
					RAISERROR ('', 16, 1);
				END
			END 
		
			BEGIN--存回 + 還原 + 回M

				DECLARE @sTranID INT = 1, @sDtlID INT = 1
								
				--需要還原既SOURCE
				SELECT ROW_NUMBER() OVER(PARTITION BY wType ORDER BY ercd.wCurDateTime) AS wRunID
				,RowID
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
				,wRtnAmt = 0
				INTO #sRollingCentreDtl
				FROM dbo.eRollingCentreDtl ercd 
				WHERE ercd.wBatchGuid = @sBatchGuid
				AND ercd.wType IN ('ECHIP_B')
				AND ercd.wTranType = 'CR'

				SELECT * FROM #sRollingCentreDtl

				--如果只有一個來源就可以連WIN錢都回
				SELECT @sReturnALL = CASE WHEN COUNT(DISTINCT wGuid) > 1 THEN 'N' ELSE 'Y' END , @sRtnGuid = wGuid FROM #sRollingCentreDtl GROUP BY wGuid
				
				--存卡
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'CHIP_B'
				IF (@sLoopCount > 0)
				BEGIN
					BEGIN--先存本地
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
					,wAmount = rct.wAmount
					,wPenalty = 0
					,wCurrCode = rct.wCurrCode  
					,wFxRate = 1
					,wFxRateToHKD = cl.wFxRate
					,wRefNo = ''
					,wRemark = N'離場存回' 
					,wSysRemark = N'' 
					,wLocationGrp = ''
					,wChipStoreType = ''

					FROM #sDataSet_RollingCentreCheckOut_Transfer rct 
					INNER JOIN #sCurrList cl
					ON rct.wCurrCode = cl.wCurr
					AND cl.wToCurr = 'HKD'
					WHERE rct.wType = 'CHIP_B' AND rct.wRunID = @sLoopStart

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
					,wAmount = rct.wAmount
					,wPenalty = 0
					,wCurrCode = rct.wCurrCode  
					,wFxRate = 1
					,wFxRateToHKD = cl.wFxRate
					,wRefNo = ''
					,wRemark = N'離場存回' 
					,wSysRemark = N'' 
					,wLocationGrp = ''
					,wChipStoreType = ''

					FROM #sDataSet_RollingCentreCheckOut_Transfer rct 
					INNER JOIN #sCurrList cl
					ON rct.wCurrCode = cl.wCurr
					AND cl.wToCurr = 'HKD'
					WHERE rct.wType = 'CHIP_B' AND rct.wRunID = @sLoopStart

					SET @sTranID = @sTranID + 1
					SET @sDtlID = @sDtlID + 2
				END

					--Loop Source 還原
					SELECT @sReturnAmt = rct.wAmount FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE wType = 'CHIP_B' AND wRunID = @sLoopCount

					SET @sSubLoopStart = 1
					SET @sSubLoopCount = 0
					SELECT @sSubLoopCount = COUNT(*) FROM #sRollingCentreDtl WHERE wType = 'ECHIP_B'
					WHILE (@sSubLoopStart <= @sSubLoopCount)
					BEGIN
						
						IF (SELECT COUNT(1) FROM #sRollingCentreDtl WHERE wRunID = @sSubLoopStart AND wAmount - wTotSetAmt - wRtnAmt > 0) > 0
						BEGIN
							UPDATE rcd SET 							
							rcd.wRtnAmt = CASE WHEN @sReturnAmt > wAmount - wTotSetAmt THEN  wAmount - wTotSetAmt ELSE @sReturnAmt END
							FROM #sRollingCentreDtl rcd WHERE wRunID = @sSubLoopStart AND wAmount - wTotSetAmt - wRtnAmt > 0

							SELECT @sReturnAmt = @sReturnAmt - wRtnAmt
							FROM #sRollingCentreDtl WHERE wRunID = @sSubLoopStart AND wRtnAmt > 0
							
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
							,wFxRate = 1
							,wFxRateToHKD = cl.wFxRate
							,wRefNo = ''
							,wRemark = N'資金還原' 
							,wSysRemark = N'' 
							,wLocationGrp = ''
							,wChipStoreType = ''

							FROM #sRollingCentreDtl rcd 
							INNER JOIN #sCurrList cl
							ON rcd.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'
							WHERE wRunID = @sSubLoopStart AND wRtnAmt > 0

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
							,wCompNo = ISNULL(rcd.wCompNo_Org,rcd.wCompNo)
							,wCageCodeIn = ISNULL(rcd.wCageCodeIn_Org,rcd.wCageCodeIn)
							,wCounter = '1'
							,wAmount = rcd.wRtnAmt
							,wPenalty = 0
							,wCurrCode = ISNULL(rcd.wCurrCode_Org,rcd.wCurrCode) 
							,wFxRate = 1
							,wFxRateToHKD = cl.wFxRate
							,wRefNo = ''
							,wRemark = N'資金還原' 
							,wSysRemark = N'' 
							,wLocationGrp = ''
							,wChipStoreType = ''

							FROM #sRollingCentreDtl rcd 
							INNER JOIN #sCurrList cl
							ON rcd.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'
							WHERE wRunID = @sSubLoopStart AND wRtnAmt > 0

							SET @sTranID = @sTranID + 1
							SET @sDtlID = @sDtlID + 2

						END						
						
						SET @sSubLoopStart = @sSubLoopStart + 1 						
					END

					--如果有餘數
					--1 ReturnAll = 'Y' 需要全部以WIN 及當時RATE 轉回
					--2 RateType = 'M' 全部轉走 以月匯
					--3 其餘用日RATE 轉走
					IF @sReturnAmt > 0 AND (@sReturnALL = 'Y' OR @sRateType = 'M')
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
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''
						,wRemark = N'' 
						,wSysRemark = N'' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'CHIP_B' AND rct.wRunID = @sLoopStart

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
						,wCompNo = '0'
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = rct.wAmount
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''
						,wRemark = N'' 
						,wSysRemark = N'' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'CHIP_B' AND rct.wRunID = @sLoopStart

						SET @sTranID = @sTranID + 1
						SET @sDtlID = @sDtlID + 2
					END					
					
				END

				--存單
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'CHIP_I'
				IF (@sLoopCount > 0)
				BEGIN
					WHILE (@sLoopStart <= @sLoopCount)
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
						,wCompNo = '0'
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = rct.wAmount
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''
						,wRemark = N'' 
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
						,wTransferType = 'CAPITAL'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn
						,wType = 'B'
						,wCompNo = '0'
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = rct.wAmount
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''
						,wRemark = N'' 
						,wSysRemark = N'' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'CHIP_I' AND rct.wRunID = @sLoopStart

						--(SELECT 
						--DtlID = @sDtlID + 1
						--,wStoreType = 'STORE_C'
						--FOR XML RAW('ChipTranDtl'), TYPE), 

						--(SELECT 
						--DtlID = @sDtlID + 1
						--,wReturnType = 'C'
						--,wTranType 
						--,wAgentCodeInRoll
						--,wCreditDay 
						--,wPenaltyRate 
						--,wBadDebt	
						--,wBPlayRefNo	
						--,wConditionType 
						--,wOrgDate	
						--,wCheckOutDateTime	
						--FROM eIOUTran iou
						--INNER JOIN #sDataSet_RollingCentreCheckOut_Transfer rct 
						--ON iou.RowID = rct.wRefRID
						--WHERE rct.wRunID = @sLoopStart
						--FOR XML RAW('IOUTranDtl'), TYPE)  

						--FOR XML PATH('DataSet'))

						SET @sTranID = @sTranID + 1
						SET @sDtlID = @sDtlID + 2
						SET @sLoopStart = @sLoopStart + 1 
					END
				END

				--回M
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_RollingCentreCheckOut_Transfer WHERE wType = 'IOU'
				IF (@sLoopCount > 0)
				BEGIN
					WHILE (@sLoopStart <= @sLoopCount)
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
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''
						,wRemark = N'' 
						,wSysRemark = N'' 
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
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn
						,wType = 'B'
						,wCompNo = '0'
						,wCageCodeIn = ''
						,wCounter = ''
						,wAmount = rct.wAmount
						,wPenalty = 0
						,wCurrCode = rct.wCurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''
						,wRemark = N'' 
						,wSysRemark = N'' 
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_RollingCentreCheckOut_Transfer rct WHERE rct.wType = 'IOU' AND rct.wRunID = @sLoopStart

						--(SELECT 
						--DtlID = @sDtlID + 1
						--,wStoreType = 'STORE_C'
						--FOR XML RAW('ChipTranDtl'), TYPE), 

						--(SELECT 
						--DtlID = @sDtlID + 1
						--,wReturnType = 'C'
						--,wTranType 
						--,wAgentCodeInRoll
						--,wCreditDay 
						--,wPenaltyRate 
						--,wBadDebt	
						--,wBPlayRefNo	
						--,wConditionType 
						--,wOrgDate	
						--,wCheckOutDateTime	
						--FROM eIOUTran iou
						--INNER JOIN #sDataSet_RollingCentreCheckOut_Transfer rct 
						--ON iou.RowID = rct.wRefRID
						--WHERE rct.wRunID = @sLoopStart
						--FOR XML RAW('IOUTranDtl'), TYPE)  

						--FOR XML PATH('DataSet'))

						SET @sTranID = @sTranID + 1
						SET @sDtlID = @sDtlID + 2
						SET @sLoopStart = @sLoopStart + 1 
					END
				END

				SELECT * FROM #TransferData
			END
			

			--如果唔洗存回+還原, 直接離場
			IF @pTryRun = 'N' 
			BEGIN
				--BEGIN -- 退碼 + 離場
				--	SELECT ''
				--END

				--BEGIN -- USING SetRollTran 
		
				--	DECLARE 
				--		@sRollTranXML			XML,
				--		@sRollTranRID			BIGINT,
				--		@sRollTranErrorCode		INT,
				--		@sRollTranErrorMsg		NVARCHAR(100)
		
				--	SELECT @sRollTranXML = (
    --					SELECT 
				--			ert.RowID,
				--			ert.wCompNo,
				--			ert.wCageCodeIn,
				--			ert.wTranNo,
				--			ert.wDate,
				--			ert.wShift,
				--			ert.wInDateTime,
				--			wOutDateTime = ds.wOutDateTime,
				--			ert.wCounter,
				--			ert.wRollCount,
				--			ert.wChipCode,
				--			ert.wAgentCodeIn,
				--			ert.wCurrCode,
				--			ert.wCardCode,
				--			ert.wRolling,
				--			ert.wRollingKey,
				--			ert.wCustWinLoss,
				--			wStatus = 'C',
				--			ert.wStatus_Place,
				--			ert.wStatus_SMS,
				--			ert.wPeriodCodeIn,
				--			ert.wUpdBy,
				--			ert.wUpdDt,
				--			ert.wAgentStaffName,
				--			ert.wSettleInstantTranNo,
				--			ert.wIsOperateTran,
				--			ert.wIsGrpFirst,
				--			ert.wIsCageFirst,
				--			ert.wFxRate,
				--			ert.wIsPotentialAgent,
				--			ert.wPotentialFollowUpBy,
				--			ert.wPotentialFollowUpDt,
				--			ert.wTableType,
				--			ert.wRefNoOperate,
				--			ert.wRefNoForeign,
				--			ert.wRefNoBPlay,
				--			ert.wShowType,
				--			ert.wTelbSessionID,
				--			ert.wCustType,
				--			ert.wPlayType,
				--			wTableCheckOutAmt = ds.wTableCheckOutAmt,
				--			wTips = ds.wTips,
				--			wWinLoss = ds.wWinLoss,
				--			wGuid = CASE WHEN @pIsTransfer = 'Y' THEN @pGUID ELSE '' END,
				--			ert.wIsSkipNation,
				--			ert.wSettleCurrCode
				--		FROM 
    --    					dbo.eRollTran ert INNER JOIN #sDataSet_RollingCentreCheckOut ds ON ert.wTranNo = ds.wRollTranNo FOR XML RAW('Record'), ROOT('DataSet'))
	
				--	EXEC [spa].[SetRollTran]
				--		@pXML = @sRollTranXML,
				--		@pActionType = 'U',
				--		@pMainCompNo = @pMainCompNo,
				--		@pNonceToken = '', 
				--		@pRtnTable = 'N',
				--		@pRtnRowID = @sRollTranRID OUTPUT,
				--		@pErrCode = @sRollTranErrorCode OUTPUT,	
				--		@pErrMsg = @sRollTranErrorMsg OUTPUT
				--	---------------------------------------------------------------------------------------------------

				--		IF @sRollTranErrorCode > 0 BEGIN
				--			RAISERROR (@sRollTranErrorMsg, 16, 1);
				--		END	
				--END
		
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

		SELECT * FROM #ResulteRCCheckOut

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

END



GO
