SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetRollingCentreChipI]

	/*
		版面:一條龍- 暫存 

		-泥碼需要退碼
		-可以選擇暫離 wSuspend = 'Y' eRollingCentreDtl 會多一行 R_SUSPEND + status = 'O'
				
	*/

	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pRollingXML			XML,
	@pNonceToken			VARCHAR(64), 
	@pTryRun				CHAR(1),
	@pGUID					VARCHAR(30) OUTPUT,
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

As
BEGIN
	SET NOCOUNT ON;

	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN dbo.fnGetGuid(@pMainCompNo,'RCI') ELSE @pGUID END

	DECLARE @Result AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(20)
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
	--SELECT * FROM  @Result	RETURN

	DECLARE 
		@sBeginTranCount			INT = 0,
		@sDocHandle					INT,
		@sBatchGuid					VARCHAR(30),
		@sCompNo					INT,
		@sCageCodeIn				VARCHAR(14),
		@sCounter					VARCHAR(1),
		@sAgentCodeIn				VARCHAR(14),
		@sRollTranTranNo			VARCHAR(14),
		@sCurrCode					VARCHAR(3),
		@sRtnNNChip					NUMERIC(18,4),
		@sChip						NUMERIC(18,4),
		@sCashChip					NUMERIC(18,4),
		@sSuspend					CHAR(1) = 'N',
		@sUpdBy						BIGINT,		
		@sUpdDt						DATETIME2(7),
		@sAuthBy					BIGINT,
		@sXMLStr					NVARCHAR(MAX),
		@sXMLStr_RollingCentreDtl	NVARCHAR(MAX),
		@sXMLStr_ChipMapping		NVARCHAR(MAX)
						

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';	

	SELECT @sUpdDt=SYSDATETIME();

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pRollingXML

    SELECT
    	*
    INTO
    	#sDataSet_RollingCentreChipI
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
		wCurrCode				VARCHAR(3),
		wChip					NUMERIC(22, 4),				--泥碼	需要跟mChip 退大 ROUNDING
		wCashChip				NUMERIC(22, 4),				--現金碼
		wSuspend				CHAR(1),					--暫離		eRollingCentreDtl 會多一行 R_SUSPEND + status = 'O'
		wGuid                   varchar(30),					--Rolling Dtl Guid	
		wDepositor				NVARCHAR(50),
		wCustomerRid			BIGINT,
		wIDNo					VARCHAR(30),
		wRemark					nvarChar(100),
		wStoreType				VARCHAR(10) 
	)

	SELECT @sBatchGuid = wBatchGuid,
		@sCompNo = wCompNo,
		@sCageCodeIn = wCageCodeIn,
		@sCounter = wCounter,
		@sAgentCodeIn = wAgentCodeIn,
		@sRollTranTranNo = wRollTranNo,
		@sCurrCode = wCurrCode,
		@sChip = wChip,
		@sRtnNNChip = wChip,
		@sCashChip = wCashChip,
		@sSuspend = wSuspend,
		@sUpdBy = wUpdBy,
		@sAuthBy = wAuthBy
	FROM #sDataSet_RollingCentreChipI

	CREATE table #sCurrList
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
	
	INSERT into #sCurrList (wCurr,wCName,wEName,wFxRate,wFxRateDivide,wFxRate_Mth,wFxRateDivide_Mth,wToCurr,wCurrCodeAvailable)
	EXEC spq.GetCurrList '', '', '', '';	
	
	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
			BEGIN --Checking
				IF (SELECT COUNT(1) FROM dbo.eRollTran ert INNER JOIN #sDataSet_RollingCentreChipI ds ON ert.wTranNo = ds.wRollTranNo WHERE ert.wStatus = 'C') > 0
				BEGIN
					SET @pErrCode = 888
					SET @pErrMsg = N'客人已離場,請檢查記錄'
					RAISERROR (@pErrMsg, 16, 1);
				END

				IF (@sChip + @sCashChip < 0)
				BEGIN
					SET @pErrCode = 889
					SET @pErrMsg = N'金額不正確'
					RAISERROR (@pErrMsg, 16, 1);
				END

				IF (@sChip + @sCashChip = 0 and @sSuspend = 'N')
				BEGIN
					SET @pErrCode = 890
					SET @pErrMsg = N'要求不正確'
					RAISERROR (@pErrMsg, 16, 1);
				END
			END 

			--退碼
			IF (@sRtnNNChip > 0)
			BEGIN 

				DECLARE @sRounding NUMERIC(18,4) = 1
				DECLARE @sRoundingDiff NUMERIC(18,4) = 0

				SELECT TOP 1 @sRounding = mc.wRollingRounding FROM dbo.mChip mc
				INNER JOIN dbo.eRollTran rt ON 
				mc.wCompNo = rt.wCompNo
				--AND mc.wCageCodeIn = rt.wCageCodeIn
				AND mc.wChipCode = rt.wChipCode
				WHERE rt.wTranNo = @sRollTranTranNo

				SET @sRoundingDiff = @sRtnNNChip % ISNULL(@sRounding,1)
				SET @sRtnNNChip = @sRtnNNChip - @sRoundingDiff + CASE WHEN @sRoundingDiff >  0 THEN @sRounding ELSE 0 END 
				
				IF (@pTryRun = 'Y')
				BEGIN 
					INSERT INTO @Result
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
					          --N'退碼 卡號 : ' +  ert.wCardCode, -- wRemark - nvarchar(1500)
							  rcci.wRemark,  -- wRemark - nvarchar(1500)
					          N'' , -- wSysRemark - nvarchar(1500)
					          'N' , -- wIsInternalTran - char(1)
					          @sRtnNNChip , -- wAmount - numeric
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
							  @sRtnNNChip , -- wRolling - NUMERIC(18,4)							  
							  CASE WHEN 
								  ertd.wSetType = 'KEY' THEN 'Y' 
								  ELSE 'N' 
							  END-- wKey - CHAR(1)
					FROM #sDataSet_RollingCentreChipI rcci
					INNER JOIN dbo.mAgent ma (NOLOCK) ON rcci.wAgentCodeIn = ma.wAgentCodeIn
					INNER JOIN dbo.mCompany mc (NOLOCK) ON mc.wCompNo = rcci.wCompNo
					INNER JOIN dbo.mCage mcg (NOLOCK) ON mcg.wCageCodeIn = rcci.wCageCodeIn
					INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = rcci.wRollTranNo
					LEFT JOIN dbo.eRollTranDtl ertd (NOLOCK) ON ertd.wGuid = rcci.wGuid
					        
				END
				ELSE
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
						ert.wStatus, ert.wCustType, ert.wPlayType, ert.wSettleCurrCode, sdi.wUpdBy, NULL, sdi.wGuid, clrtd.wIsMthInterestRoll, clrtd.wIsLocalCapital,
						erc.wIsSkipNation, ert.wPeriodCodeIn, clrtd.wYear,clrtd.wMonth,ert.wFxRate, clrtd.wFxRateChip, 'N',0 AS wRealCashAmt, 0 AS wCashAmt,
						0 AS wCapitalAmt, 0 AS wIOUAmt, 0 AS wCIOUAmt, 0 AS wMIOUAmt, 'NORM'
					FROM #sDataSet_RollingCentreChipI sdi 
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
						'' AS wSettleInstantTranNo, '' AS wRefNoOperate, '' AS wRefNoForeign, '' AS wRefNoBPlay, '' AS wIOURefNo, ert.wShowType, '' AS wTelbSessionID, sdi.wRemark,
						sdi.wUpdBy, NULL, @pGUID, (@sRtnNNChip * -1) AS wRolling, 'I'
					FROM #sDataSet_RollingCentreChipI sdi 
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
						@pOpListXML             = NULL,
						@pErrCode				= @pErrCode OUTPUT,
						@pErrMsg				= @pErrMsg OUTPUT

 					IF @pErrCode > 0 BEGIN      
						RAISERROR (@pErrMsg, 16, 1);
					END
					--=================================================
				END
			END

			--存單
			IF (@sChip + @sCashChip > 0)
			BEGIN
				SET @sXMLStr = '';
																																																																											
				SET @sXMLStr = (SELECT																																																																											 
				(SELECT 
				wMainCompNo	= @pMainCompNo
				,wMainCageCodeIn = @pMainCageCodeIn
				,wMainCounter = @pMainCounter
				,wCompNo = ci.wCompNo
				,wCageCodeIn = ci.wCageCodeIn
				,wCounter = ci.wCounter 	
				,wUpdBy	= ci.wUpdBy	
				,wAuthBy = ci.wAuthBy
				,wDepositor	= ci.wDepositor
				,wCustomerRid = ci.wCustomerRid
				,wIDNo = ci.wIDNo
				,wFuncCd = 'spa.SetRollingCentreChipI'	
				,wAgentCodeIn = ci.wAgentCodeIn	
				,wRollingBatchGuid = ci.wBatchGuid				
				FROM #sDataSet_RollingCentreChipI ci
				FOR XML RAW('TransferModel'), TYPE) ,
				
				(SELECT 
				RunData = 'Y'					
				,TranID = '1'
				,DtlID = '1'
				,wTranSeq = '1'
				,RowID = 0
				,wAgentCodeIn = ci.wAgentCodeIn
				,wTransferTranType = 'FROM'
				,wTransferType = 'CASH'
				,wType = ''
				,wCompNo = ci.wCompNo
				,wCageCodeIn = ci.wCageCodeIn
				,wCounter = ci.wCounter
				,wAmount = ci.wCashChip + ci.wChip
				,wCurrCode = ci.wCurrCode
				,wFxRate = 1
				,wFxRateToHKD = scl.wFxRate
				,wRefNo = ''

				,wRemark = ci.wRemark
				,wSysRemark = ''

				FROM #sDataSet_RollingCentreChipI ci
				INNER JOIN #sCurrList scl
				ON ci.wCurrCode = scl.wCurr 
				AND scl.wToCurr = 'HKD'
				FOR XML RAW('TransferModelDtl'), TYPE), 
				
				(SELECT 
				RunData = 'Y'					
				,TranID = '1'
				,DtlID = '2'
				,wTranSeq = '2'
				,RowID = 0
				,wAgentCodeIn = ci.wAgentCodeIn
				,wTransferTranType = 'TO'
				,wTransferType = 'CHIP'
				,wType = 'I'
				,wCompNo = ci.wCompNo
				,wCageCodeIn = ci.wCageCodeIn
				,wCounter = ci.wCounter
				,wAmount = ci.wCashChip + ci.wChip
				,wCurrCode = ci.wCurrCode
				,wFxRate = 1
				,wFxRateToHKD = scl.wFxRate
				,wRefNo = ''

				,wRemark = ci.wRemark
				,wSysRemark = ''

				FROM #sDataSet_RollingCentreChipI ci 
				INNER JOIN #sCurrList scl
				ON ci.wCurrCode = scl.wCurr 
				AND scl.wToCurr = 'HKD'
				FOR XML RAW('TransferModelDtl'), TYPE),

				(SELECT 
				DtlID = '2'
				,wStoreType = ci.wStoreType
				,wTtlAmt = ci.wCashChip + ci.wChip
				FROM #sDataSet_RollingCentreChipI ci
				FOR XML RAW('ChipTranDtl'), TYPE)

				FOR XML PATH('DataSet'))

				--SELECT @sXMLStr

				INSERT INTO @Result (TranID ,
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
					          wPrtPage)
				exec [spa].[SetTransferCentre] @sXMLStr,@pTryRun,'', 'Y',@pGUID output,@pErrCode output,@pErrMsg OUTPUT
 
 				IF @pErrCode > 0 BEGIN      
					RAISERROR (@pErrMsg, 16, 1);
				END

				IF @pTryRun = 'N'
				BEGIN
					--存單MAPPING
					--SetChipTranMapping				
					;WITH ctexml (xmlstr) AS (
						SELECT  (
						SELECT 0 AS RowID,
							   rs.RowID AS wChipTranRid,
							   'ROLLING_I' AS wType,
							   @sRollTranTranNo AS wRefRid,
							   @sRollTranTranNo AS wRefNo,
							   'I' AS RecordState
						FROM @Result rs
						WHERE rs.wIsInternalTran = 'N'
							  AND rs.wPrtPage = 1
						FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet') 
					)

					SELECT @sXMLStr_ChipMapping = ctexml.xmlstr FROM ctexml
					EXEC spa.SetChipTranMapping @pXML = @sXMLStr_ChipMapping,           
					                            @pMainCompNo = @pMainCompNo,            
					                            @pNonceToken = '',            
					                            @pRtnTable = 'N',             
					                            @pErrCode = @pErrCode OUTPUT, 
					                            @pErrMsg = @pErrMsg OUTPUT    

					IF @pErrCode > 0 BEGIN      
						RAISERROR (@pErrMsg, 16, 1);
					END
					----------------------------------------------------------------------------------------------
					
				END

				
			END
			
			--暫離
			IF (@pTryRun = 'N')
			BEGIN

				--Log
				INSERT INTO #sRollingCentreDtl_Update
				SELECT 
				RowID = -1
				,wCompNo = ci.wCompNo
				,wCageCodeIn = ci.wCageCodeIn
				,wCurDateTime = dbo.fnUTC8Now()
				,wBatchGuid = ci.wBatchGuid
				,wGuid = @pGUID
				,wRefRid = ''
				,wRefNo = ci.wRollTranNo
				,wType = 'CHIP_I_D' 
				,wTranType = ''
				,wCurrCode = ci.wCurrCode
				,wAmount = ci.wChip + ci.wCashChip
				,wTotSetAmt = 0
				,wSourceType = ''
				,wStatus = 'L'
				,wRemark = ci.wRemark
				,wCurrCode_Org = null
				,wFxRate = null
				,wCompNo_Org = null
				,wCageCodeIn_Org = NULL
				,wAgentCodeIn_Org = null
				,wAmount_Org = null
				,wSettleRid = NULL
				,wTotSetAmt_Org = 0
                ,wRollingXML = CAST(@pRollingXML AS NVARCHAR(MAX))
				,wTransferXML = ''
				,RecordStage = 'I'
				FROM #sDataSet_RollingCentreChipI ci
				            

				--存單/暫離
				INSERT INTO #sRollingCentreDtl_Update
				SELECT 
				RowID = -1
				,wCompNo = ci.wCompNo
				,wCageCodeIn = ci.wCageCodeIn
				,wCurDateTime = dbo.fnUTC8Now()
				,wBatchGuid = ci.wBatchGuid
				,wGuid = @pGUID
				,wRefRid = ''
				,wRefNo = ci.wRollTranNo
				,wType = CASE WHEN @sSuspend = 'Y' THEN 'R_SUSPEND' ELSE 'R_CHIPI' END 
				,wTranType = ''
				,wCurrCode = ci.wCurrCode
				,wAmount = ci.wChip + ci.wCashChip
				,wTotSetAmt = 0
				,wSourceType = ''
				,wStatus = 'O'
				,wRemark = ci.wRemark
				,wCurrCode_Org = null
				,wFxRate = null
				,wCompNo_Org = null
				,wCageCodeIn_Org = NULL
				,wAgentCodeIn_Org = null
				,wAmount_Org = null
				,wSettleRid = NULL
				,wTotSetAmt_Org = 0
                ,wRollingXML = ''
				,wTransferXML = ''
				,RecordStage = 'I'
				FROM #sDataSet_RollingCentreChipI ci
								
				;WITH ctexml (xmlstr) AS (
					select  (
					SELECT * FROM #sRollingCentreDtl_Update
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
				@pRefNo		= '', -- varchar(30)
				@pPlayType = '', -- varchar(15)
				@pFxRate = NULL,
				@pRemark = NULL,
				@pCustomerRid=0,
				@pDepositor='',
				@pIDNo='',
				@pIsOneToOneProgram='N',
				@pErrCode = @pErrCode output,
				@pErrMsg = @pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE Rolling Centre ERROR', 16, 1);
				END	

				IF (@sSuspend = 'Y') BEGIN
					DECLARE @sRollTranDtlRID BIGINT, @sPitRolling NUMERIC(18,6), @sRollTranSection	INT
			              
					SELECT @sPitRolling = SUM(wRolling) FROM dbo.eRollTranDtl 
					WHERE wTranNo = @sRollTranTranNo 

					SELECT @sRollTranSection = MAX(wSection) FROM dbo.eRollTranDtlSection
					WHERE wTranNo = @sRollTranTranNo
					GROUP BY wTranNo

					DECLARE @sXML_Roll XML
                
					IF (@sPitRolling <> 0) 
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
		
						
					END 
				END

				--離場
				--IF @sSuspend = 'Y'
				--BEGIN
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
				--			wOutDateTime = @sUpdDt,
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
				--			wTableCheckOutAmt,
				--			wTips,
				--			wWinLoss,
				--			wGuid = @pGUID,
				--			ert.wIsSkipNation,
				--			ert.wSettleCurrCode
				--		FROM #sDataSet_RollingCentreChipI ds  
				--		INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = ds.wRollTranNo 
				--		FOR XML RAW('Record'), ROOT('DataSet'))
	
				--		EXEC [spa].[SetRollTran]
				--			@pXML = @sRollTranXML,
				--			@pActionType = 'U',
				--			@pMainCompNo = @pMainCompNo,
				--			@pNonceToken = '', 
				--			@pRtnTable = 'N',
				--			@pRtnRowID = @sRollTranRID OUTPUT,
				--			@pErrCode = @sRollTranErrorCode OUTPUT,	
				--			@pErrMsg = @sRollTranErrorMsg OUTPUT

				--			IF @sRollTranErrorCode > 0 BEGIN
				--				RAISERROR (@sRollTranErrorMsg, 16, 1);
				--			END 


				--END

		
			END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        	COMMIT
		END	

		SELECT * FROM @Result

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

	IF object_id('tempdb..#sCurrList') IS NOT NULL
	DROP TABLE #sCurrList	
	IF OBJECT_ID('tempdb..#sDataSet_RollingCentreChipI') IS NOT NULL
	DROP TABLE #sDataSet_RollingCentreChipI;
	IF OBJECT_ID('tempdb..#tmpSetRollTranHdr') IS NOT NULL
	DROP TABLE #tmpSetRollTranHdr
	IF OBJECT_ID('tempdb..#tmpSetRollTranBody') IS NOT NULL
	DROP TABLE #tmpSetRollTranBody
	IF OBJECT_ID('tempdb..#sRollingCentreDtl_Update') IS NOT NULL
	DROP TABLE #sRollingCentreDtl_Update


END


























GO
