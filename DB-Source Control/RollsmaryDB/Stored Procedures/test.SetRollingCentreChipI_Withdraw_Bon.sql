SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [test].[SetRollingCentreChipI_Withdraw_Bon]

	/*
		版面:一條龍- 提單 

		-提取後需要轉碼
				
	*/

	@pMainCompNo			INT,
	@pMainCageCodeIn		VARCHAR(14),
	@pMainCounter			VARCHAR(2),
	@pRollingXML			XML,
	@pRollingDtlXML			XML,
	@pNonceToken			VARCHAR(64), 
	@pTryRun				CHAR(1),
	@pGUID					VARCHAR(30) OUTPUT,
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

As
BEGIN
	SET NOCOUNT ON;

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
		@sDocHandle1				INT,
		@sBatchGuid					VARCHAR(30),
		@sCompNo					INT,
		@sCageCodeIn				VARCHAR(14),
		@sCounter					VARCHAR(1),
		@sAgentCodeIn				VARCHAR(14),
		@sRollTranTranNo			VARCHAR(14),
		@sCurrCode					VARCHAR(3),
		@sChip						NUMERIC(18,4),
		@sRefNo						VARCHAR(20),
		@sUpdBy						BIGINT,		
		@sAuthBy					BIGINT,
		@sRC_GUID					VARCHAR(30),
		@sXMLStr					NVARCHAR(MAX),
		@sXMLStr_RollingCentreDtl	NVARCHAR(MAX),
		@sTTLRolling				NUMERIC(18,4),
		@sOutStandardAmt			NUMERIC(18,4)

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';	

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pRollingXML
	EXEC sp_xml_preparedocument @sDocHandle1 OUTPUT, @pRollingDtlXML

    SELECT
    	*
    INTO
    	#sDataSet_RollingCentreChipI
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wBatchGuid				VARCHAR(30),
		wGuid					VARCHAR(30),
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wCounter				VARCHAR(2),
		wRollTranNo				VARCHAR(14),
		wAgentCodeIn			VARCHAR(14),
		wUpdBy					BIGINT,
		wAuthBy					BIGINT,
		wCurrCode				VARCHAR(3),
		wChip					NUMERIC(22, 4),				--提單金額
		wRefNo					VARCHAR(20)	,
		wRemark					NVARCHAR(500)
	)

	SELECT @sBatchGuid = wBatchGuid,
		@sRC_GUID = wGuid,
		@sCompNo = wCompNo,
		@sCageCodeIn = wCageCodeIn,
		@sCounter = wCounter,
		@sAgentCodeIn = wAgentCodeIn,
		@sRollTranTranNo = wRollTranNo,
		@sCurrCode = wCurrCode,
		@sChip = wChip,
		@sUpdBy = wUpdBy,
		@sAuthBy = wAuthBy,
		@sRefNo = wRefNo
	FROM #sDataSet_RollingCentreChipI

	--select * from #sDataSet_RollingCentreChipI
	SELECT
		@sBatchGuid as wBatchGuid,
    	*
    INTO
    	#sDataSet_RollingCentreChipI_DTL
	FROM OPENXML (@sDocHandle1, 'DataSet/Record', 1)
	WITH (
		wRollTranNo				VARCHAR(14),				-- -1 新ROLLING
		wRolling				NUMERIC(22, 4),
		wCardCode				nvarchar(5),
		wRemark					NVARCHAR(100)
	)
	--select * from #sDataSet_RollingCentreChipI_DTL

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
	--select * from #sCurrList
	INSERT into #sCurrList (wCurr,wCName,wEName,wFxRate,wFxRateDivide,wFxRate_Mth,wFxRateDivide_Mth,wToCurr,wCurrCodeAvailable)
	EXEC spq.GetCurrList '', '', '', '';	
	--select * from #sCurrList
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
	
	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END

			--@sOutStandardAmt
			SELECT @sOutStandardAmt = ercd.wAmount - @sChip FROM dbo.eRollingCentreDtl ercd WHERE ercd.wGuid = @sRC_GUID AND ercd.wType = 'ECHIP_I'
			SELECT @sTTLRolling = SUM(wRolling) FROM #sDataSet_RollingCentreChipI_DTL

			--select wGuid,wAmount,* FROM dbo.eRollingCentreDtl ercd WHERE ercd.wGuid = @sRC_GUID AND ercd.wType = 'ECHIP_I'

			BEGIN --Checking
				--IF (SELECT COUNT(1) FROM dbo.eRollTran ert INNER JOIN #sDataSet_RollingCentreChipI ds ON ert.wTranNo = ds.wRollTranNo WHERE ert.wStatus = 'C') > 0
				--BEGIN
				--	SET @pErrCode = 888
				--	SET @pErrMsg = N'客人已離場,請檢查記錄'
				--	RAISERROR (@pErrMsg, 16, 1);
				--END

				IF (@sChip < 0 OR @sOutStandardAmt < 0 OR @sChip != @sTTLRolling)
				BEGIN
					SET @pErrCode = 889
					SET @pErrMsg = N'金額不正確'
					RAISERROR (@pErrMsg, 16, 1);
				END

			END 
			
			--提單
			IF (@sChip > 0)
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
				,wDepositor	= ''
				,wCustomerRid = null
				,wIDNo = ''
				,wFuncCd = 'spa.SetRollingCentreChipI'	
				,wAgentCodeIn = ci.wAgentCodeIn	
				,wRollingBatchGuid = ci.wBatchGuid				
				,wRemark = ci.wRemark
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
				,wTransferType = 'CHIP'
				,wType = 'I'
				,wCompNo = ci.wCompNo
				,wCageCodeIn = ci.wCageCodeIn
				,wCounter = ci.wCounter
				,wAmount = ci.wChip
				,wCurrCode = ci.wCurrCode
				,wFxRate = 1
				,wFxRateToHKD = scl.wFxRate
				,wRefNo = ci.wRefNo

				,wRemark = cid.wRemark
				,wSysRemark = ''

				FROM #sDataSet_RollingCentreChipI ci
				INNER JOIN #sDataSet_RollingCentreChipI_DTL cid
				ON cid.wBatchGuid = ci.wBatchGuid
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
				,wTransferType = 'CASH'
				,wType = ''
				,wCompNo = ci.wCompNo
				,wCageCodeIn = ci.wCageCodeIn
				,wCounter = ci.wCounter
				,wAmount = ci.wChip
				,wCurrCode = ci.wCurrCode
				,wFxRate = 1
				,wFxRateToHKD = scl.wFxRate
				,wRefNo = ''

				,wRemark = cid.wRemark
				,wSysRemark = ''

				FROM #sDataSet_RollingCentreChipI ci 
				INNER JOIN #sDataSet_RollingCentreChipI_DTL cid
				ON cid.wBatchGuid = ci.wBatchGuid
				INNER JOIN #sCurrList scl
				ON ci.wCurrCode = scl.wCurr 
				AND scl.wToCurr = 'HKD'
				FOR XML RAW('TransferModelDtl'), TYPE),

				(SELECT 
				DtlID = '1'
				,wStoreType = 'STORE_C'
				,wTtlAmt = (SELECT TOP 1 ct.wCashChip FROM eChipTran ct WHERE ct.wRefNo = @sRefNo AND ct.wTranType = 'CS') 
				FROM #sDataSet_RollingCentreChipI ci 
				FOR XML RAW('ChipTranDtl'), TYPE) 

				FOR XML PATH('DataSet'))

				--SELECT @sXMLStr

				INSERT INTO @Result (TranID 
				,DtlID
				,wTranSeq
				,wTranSubSeq
				,wTransferTranType
				,wTranType
				,wTransferType
				,wType
				,wStoreType
				,wRefNo
				,RowID
				,wTranAgentCodeIn
				,wTranAgentCode	
				,wTranAgentCode_Display
				,wRelateAgentCodeIn
				,wRelateAgentCode
				,wCompNo
				,wCompCName
				,wLocationGrp
				,wCageCodeIn
				,wCageCName
				,wCounter
				,wCurrCode
				,wCurDateTime
  				,wRemark
				,wSysRemark
				,wIsInternalTran
				,wAmount
				,wAmountHKD
				,wFxRate
				,wFxRateToHKD
				,wPenalty
				,wPenaltyHKD
				,wAction
				,wCustomerRID
				,wCustomer
				,wPrtPage)
				exec [spa].[SetTransferCentre] @sXMLStr,@pTryRun,'', 'Y',@pGUID output,@pErrCode output,@pErrMsg OUTPUT
 
				--select @pErrCode,@pErrMsg;

				IF (@pTryRun = 'N' AND @sOutStandardAmt > 0)
				BEGIN
						select * from @Result return;
					;WITH ctexml (xmlstr) AS (
						SELECT  (SELECT * FROM (
						SELECT 
						RowID = -1
						,wCompNo = rs.wCompNo
						,wCageCodeIn = rs.wCageCodeIn
						,wCurDateTime = dbo.fnUTC8Now()
						,wBatchGuid = @sBatchGuid
						,wGuid = @pGUID
						,wRefRid = rs.RowID
						,wRefNo = rs.wRefNo
						,wType = 'ECHIP_I'
						,wTranType = rs.wTranType
						,wCurrCode = rs.wCurrCode
						,wAmount = rs.wAmount
						,wTotSetAmt = 0
						,wSourceType = ''
						,wStatus = 'O'
						,wRemark = rs.wRemark
						,wCurrCode_Org = null
						,wFxRate = null
						,wCompNo_Org = null
						,wCageCodeIn_Org = null
						,RecordStage = 'I'
						FROM @Result rs
						WHERE rs.wTransferType = 'CHIP'
						AND rs.wTransferTranType = 'TO'

						UNION ALL

						SELECT 
						RowID = -1
						,wCompNo = ci.wCompNo
						,wCageCodeIn = ci.wCageCodeIn
						,wCurDateTime = dbo.fnUTC8Now()
						,wBatchGuid = ci.wBatchGuid
						,wGuid = @pGUID
						,wRefRid = ''
						,wRefNo = ci.wRollTranNo
						,wType = 'R_CHIPI'
						,wTranType = ''
						,wCurrCode = ci.wCurrCode
						,wAmount = @sOutStandardAmt
						,wTotSetAmt = 0
						,wSourceType = ''
						,wStatus = 'O'
						,wRemark = ci.wRemark
						,wCurrCode_Org = null
						,wFxRate = null
						,wCompNo_Org = null
						,wCageCodeIn_Org = null
						,RecordStage = 'I'
						FROM #sDataSet_RollingCentreChipI ci) ci

						FOR XML RAW('Record'), TYPE)
						FOR XML PATH('DataSet') 
					)
					
					SELECT @sXMLStr_RollingCentreDtl = ctexml.xmlstr FROM ctexml
					--SELECT @sXMLStr_RollingCentreDtl;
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
					@pNonceToken = '', -- varchar(64)
					@pErrCode = @pErrCode output,
					@pErrMsg = @pErrMsg OUTPUT

				END

				IF @pErrCode > 0 BEGIN      
					RAISERROR (@pErrMsg, 16, 1);
				END
			END

			--轉碼
			IF (@sChip > 0)
			BEGIN 
				IF (@pTryRun = 'Y')
				BEGIN 

					;WITH cteRollingCentreChipI_DTL AS (
						SELECT @sAgentCodeIn AS wAgentCodeIn,@sCompNo AS wCompNo, @sCageCodeIn AS wCageCodeIn, sdsid.wRollTranNo, sdsid.wRolling, sdsid.wRemark, ISNULL(ert.wCardCode,sdsid.wCardCode) AS wCardCode, 
						CASE WHEN 
							ertd.wSetType = 'KEY' THEN 'Y' 
							ELSE 'N' 
						END AS wKey
						FROM #sDataSet_RollingCentreChipI_DTL sdsid
						LEFT JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = sdsid.wRollTranNo
						LEFT JOIN dbo.eRollTranDtl ertd (NOLOCK) ON ertd.wGuid = @sRC_GUID
					)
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
					          wPrtPage ,
							  wCName ,
							  wCardCode ,
							  wRolling, 
							  wKey
					        )
					SELECT 0 , -- TranID - int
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
					          --N'轉碼 卡號 : ' +  crccid.wCardCode, -- wRemark - nvarchar(1500)
							  crccid.wRemark, -- wRemark - nvarchar(1500)
					          N'' , -- wSysRemark - nvarchar(1500)
					          'N' , -- wIsInternalTran - char(1)
					          crccid.wRolling , -- wAmount - numeric
					          NULL , -- wAmountHKD - numeric
					          NULL , -- wFxRate - numeric
					          NULL , -- wFxRateToHKD - numeric
					          NULL , -- wPenalty - numeric
					          NULL , -- wPenaltyHKD - numeric
					          '' , -- wAction - char(1)
					          0 , -- wCustomerRID - bigint
					          N'' , -- wCustomer - nvarchar(50)
					          0 , -- wPrtPage - int
							  ma.wCName , -- wCName - NVARCHAR(30)
							  crccid.wCardCode , -- wCardCode - VARCHAR(20)
							  crccid.wRolling ,-- wRolling - NUMERIC(18,4)
							  crccid.wKey -- wKey - CHAR(1)
					    FROM cteRollingCentreChipI_DTL crccid
						INNER JOIN dbo.mAgent ma (NOLOCK) ON crccid.wAgentCodeIn = ma.wAgentCodeIn
						INNER JOIN dbo.mCompany mc (NOLOCK) ON mc.wCompNo = crccid.wCompNo
						INNER JOIN dbo.mCage mcg (NOLOCK) ON mcg.wCageCodeIn = crccid.wCageCodeIn		
						
						
				END
				ELSE
				BEGIN
					;WITH cteLastRollTranDtl AS (
						SELECT TOP 1 sdci.wBatchGuid, ertd.RowID, ertd.wTranNo, ertd.wYear, ertd.wMonth, ertd.wIsMthInterestRoll, ertd.wFxRateChip, ertd.wIsLocalCapital,
							ert.wChipCode, ert.wCurrCode,ert.wCustType, ert.wPlayType, ert.wSettleCurrCode,ert.wPeriodCodeIn,ert.wFxRate
						FROM #sDataSet_RollingCentreChipI sdci
						INNER JOIN dbo.eRollingCentre erc (NOLOCK) ON sdci.wBatchGuid = erc.wBatchGuid
						INNER JOIN dbo.eRollingCentreDtl ercd (NOLOCK) ON ercd.wBatchGuid = erc.wBatchGuid AND ercd.wType = 'ROLLING'
						INNER JOIN dbo.eRollTranDtl ertd (NOLOCK) ON ercd.wRefRid = ertd.RowID
						INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = ertd.wTranNo
						ORDER BY ertd.wRollDateTime DESC
					)
					INSERT INTO #tmpSetRollTranHdr
					(
					    wTmpRowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCounter, wDate, wShift, wRollDateTime, wChipCode, wCurrCode,
					    wStatus, wCustType, wPlayType, wSettleCurrCode, wUpdBy, wUpdDt, wGuid, wIsMthInterestRoll, wIsLocalCapital,
					    wIsSkipNation, wPeriodCodeIn, wYear, wMonth, wFxRate, wFxRateChip, wIsRealCash,wRealCashAmt,wCashAmt, 
						wCapitalAmt, wIOUAmt, wCIOUAmt, wMIOUAmt,wSetType
					)
					SELECT 1, sdi.wAgentCodeIn, sdi.wCompNo, sdi.wCageCodeIn, sdi.wCounter, null, 1, NULL, clrtd.wChipCode, clrtd.wCurrCode,
						'O', clrtd.wCustType, clrtd.wPlayType, clrtd.wSettleCurrCode, sdi.wUpdBy, NULL, @pGUID, clrtd.wIsMthInterestRoll, clrtd.wIsLocalCapital,
						erc.wIsSkipNation, clrtd.wPeriodCodeIn, clrtd.wYear,clrtd.wMonth,clrtd.wFxRate, clrtd.wFxRateChip, 'N',0 AS wRealCashAmt, 0 AS wCashAmt,
						0 AS wCapitalAmt, 0 AS wIOUAmt, 0 AS wCIOUAmt, 0 AS wMIOUAmt, 'NORM'
					FROM #sDataSet_RollingCentreChipI sdi 
					INNER JOIN dbo.eRollingCentre erc (NOLOCK) ON erc.wBatchGuid = sdi.wBatchGuid
					INNER JOIN cteLastRollTranDtl clrtd (NOLOCK) ON clrtd.wBatchGuid = sdi.wBatchGuid
					
					;WITH cteLastRollTranDtl AS (
						SELECT TOP 1 sdci.wBatchGuid, ert.wShowType
						FROM #sDataSet_RollingCentreChipI sdci
						INNER JOIN dbo.eRollingCentre erc (NOLOCK) ON sdci.wBatchGuid = erc.wBatchGuid
						INNER JOIN dbo.eRollingCentreDtl ercd (NOLOCK) ON ercd.wBatchGuid = erc.wBatchGuid AND ercd.wType = 'ROLLING'
						INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = ercd.wRefNo
					)
					INSERT INTO #tmpSetRollTranBody
					(
					    wTmpHdrRowID,wAgentCodeIn,wTranRowID,wTranNo,wCardCode,wCashAmt,wCapitalAmt,wIOUAmt,wCIOUAmt,wMIOUAmt,
						wSettleInstantTranNo,wRefNoOperate,wRefNoForeign,wRefNoBPlay,wIOURefNo,wShowType,wTelbSessionID,wRemark,
						wUpdBy,wUpdDt,wGuid,wRolling,--wChipType,
						wRecordStage
					)
					SELECT 1, sdi.wAgentCodeIn, ISNULL(ert.RowID,0), ISNULL(ert.wTranNo,''),sdid.wCardCode, 0 as wCashAmt,0 as wCapitalAmt,0 as wIOUAmt,0 as wCIOUAmt,0 as wMIOUAmt,
						'' AS wSettleInstantTranNo, '' AS wRefNoOperate, '' AS wRefNoForeign, '' AS wRefNoBPlay, '' AS wIOURefNo, clrtd.wShowType, '' AS wTelbSessionID, sdid.wRemark,
						sdi.wUpdBy, NULL, @sRC_GUID, (sdid.wRolling) AS wRolling, 'I'
					FROM #sDataSet_RollingCentreChipI_DTL sdid 
					INNER JOIN #sDataSet_RollingCentreChipI sdi ON sdid.wBatchGuid = sdi.wBatchGuid
					INNER JOIN cteLastRollTranDtl clrtd ON clrtd.wBatchGuid = sdi.wBatchGuid
					LEFT JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = sdid.wRollTranNo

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
						@pErrCode				= @pErrCode OUTPUT,
						@pErrMsg				= @pErrMsg OUTPUT

				END
			END
			
			--UPDATE BACK eRollingCentreDtl
			IF (@pTryRun = 'N')
			BEGIN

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
					,wStatus = 'C'
					,wRemark
					,wCurrCode_Org 
					,wFxRate 
					,wCompNo_Org 
					,wCageCodeIn_Org 
					,RecordStage = 'U'
					FROM dbo.eRollingCentreDtl ercd
					WHERE ercd.wGuid = @sRC_GUID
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
				@pNonceToken = '', -- varchar(64)
				@pErrCode = @pErrCode output,
				@pErrMsg = @pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE Rolling Centre ERROR', 16, 1);
				END	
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
	EXEC sp_xml_removedocument @sDocHandle1

	IF object_id('tempdb..#sCurrList') IS NOT NULL
	DROP TABLE #sCurrList	
	IF OBJECT_ID('tempdb..#sDataSet_RollingCentreChipI') IS NOT NULL
	DROP TABLE #sDataSet_RollingCentreChipI;


END




GO
