SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetRollingCentreRtnLastMthRolling]

	/*
		版面:一條龍- 退上月碼 

		-泥碼需要退碼
				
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

	SET	@pGUID = CASE WHEN ISNULL(@pGUID,'') = '' THEN dbo.fnGetGuid(@pMainCompNo,'RCR') ELSE @pGUID END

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
		@sChip						NUMERIC(18,4),
		@sUpdBy						BIGINT,		
		@sUpdDt						DATETIME2(7),
		@sAuthBy					BIGINT,
		@sXMLStr					NVARCHAR(MAX),
		@sXMLStr_RollingCentreDtl	NVARCHAR(MAX)
						

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';	

	SELECT @sUpdDt=SYSDATETIME();

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pRollingXML

    SELECT
    	*
    INTO
    	#sDataSet_RollingCentreRtnLastMthRolling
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
		wChip					NUMERIC(22, 4),				--泥碼
		wGuid                   varchar(30),				--Rolling Dtl Guid	
		wRemark					nvarChar(100)
	)

	SELECT @sBatchGuid = wBatchGuid,
		@sCompNo = wCompNo,
		@sCageCodeIn = wCageCodeIn,
		@sCounter = wCounter,
		@sAgentCodeIn = wAgentCodeIn,
		@sRollTranTranNo = wRollTranNo,
		@sCurrCode = wCurrCode,
		@sChip = wChip,
		@sUpdBy = wUpdBy,
		@sAuthBy = wAuthBy
	FROM #sDataSet_RollingCentreRtnLastMthRolling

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

				IF (@sChip  < 0)
				BEGIN
					SET @pErrCode = 889
					SET @pErrMsg = N'金額不正確'
					RAISERROR (@pErrMsg, 16, 1);
				END
				
			END 

			--退碼
			IF (@sChip > 0)
			BEGIN 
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
					          @sChip , -- wAmount - numeric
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
							  rcci.wChip , -- wRolling - NUMERIC(18,4)							  
							  CASE WHEN 
								  ertd.wSetType = 'KEY' THEN 'Y' 
								  ELSE 'N' 
							  END-- wKey - CHAR(1)
					FROM #sDataSet_RollingCentreRtnLastMthRolling rcci
					INNER JOIN dbo.mAgent ma (NOLOCK) ON rcci.wAgentCodeIn = ma.wAgentCodeIn
					INNER JOIN dbo.mCompany mc (NOLOCK) ON mc.wCompNo = ma.wCompNo
					INNER JOIN dbo.mCage mcg (NOLOCK) ON mcg.wCageCodeIn = rcci.wCageCodeIn
					INNER JOIN dbo.eRollTran ert (NOLOCK) ON ert.wTranNo = rcci.wRollTranNo
					LEFT JOIN dbo.eRollTranDtl ertd (NOLOCK) ON ertd.wGuid = rcci.wGuid
					        
				END
				ELSE
				BEGIN
					
					--需要CHECK 返上月月份
					;WITH cteLastRollTranDtl AS (
						SELECT TOP 1 ertd.RowID, ertd.wTranNo, FORMAT(DATEADD(MONTH,-1,msp.wEndDate),'yyyy') AS wYear, FORMAT(DATEADD(MONTH,-1,msp.wEndDate),'MM') AS wMonth, ertd.wIsMthInterestRoll, ertd.wFxRateChip, ertd.wIsLocalCapital
						FROM dbo.eRollTranDtl ertd (NOLOCK) 
						INNER JOIN dbo.eCompShift cs
						ON ertd.wCompNo = cs.wCompNo
						AND ertd.wCageCodeIn = cs.wCageCodeIn
						AND cs.wComplete = 0
						INNER JOIN dbo.mSettlePeriod msp
						ON cs.wCageCodeIn = msp.wCageCodeIn
						AND cs.wDate BETWEEN msp.wStartDate AND msp.wEndDate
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
					SELECT 1, sdi.wAgentCodeIn, sdi.wCompNo, sdi.wCageCodeIn, sdi.wCounter, ert.wDate, 4, NULL, ert.wChipCode, sdi.wCurrCode,
						ert.wStatus, ert.wCustType, ert.wPlayType, ert.wSettleCurrCode, sdi.wUpdBy, NULL, sdi.wGuid, clrtd.wIsMthInterestRoll, clrtd.wIsLocalCapital,
						erc.wIsSkipNation, ert.wPeriodCodeIn, clrtd.wYear,clrtd.wMonth,ert.wFxRate, clrtd.wFxRateChip, 'N',0 AS wRealCashAmt, 0 AS wCashAmt,
						0 AS wCapitalAmt, 0 AS wIOUAmt, 0 AS wCIOUAmt, 0 AS wMIOUAmt, 'NORM'
					FROM #sDataSet_RollingCentreRtnLastMthRolling sdi 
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
						sdi.wUpdBy, NULL, @pGUID, (sdi.wChip * -1) AS wRolling, 'I'
					FROM #sDataSet_RollingCentreRtnLastMthRolling sdi 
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
					--SELECT @sRollDtl

					--SELECT * FROM #tmpSetRollTranHdr
					--SELECT * FROM #tmpSetRollTranBody
					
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
					--=================================================

					IF (@pErrCode != 0)
					BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END

					--Log
					INSERT INTO #sRollingCentreDtl_Update
            		SELECT 
					RowID = -1
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCurDateTime = dbo.fnUTC8Now()
					,wBatchGuid = @sBatchGuid
					,wGuid = @pGUID
					,wRefRid = 0
					,wRefNo = ''
					,wType = 'RTNLASTMTHROLLING'
					,wTranType = ''
					,wCurrCode = ''
					,wAmount = @sChip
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
					,wRollingXML = ''
					,wTransferXML = ''
					,RecordStage = 'I'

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
					@pErrCode = @pErrCode OUTPUT,
					@pErrMsg = @pErrMsg OUTPUT

					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END 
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

	IF object_id('tempdb..#sCurrList') IS NOT NULL
	DROP TABLE #sCurrList	
	IF OBJECT_ID('tempdb..#sDataSet_RollingCentreRtnLastMthRolling') IS NOT NULL
	DROP TABLE #sDataSet_RollingCentreRtnLastMthRolling;
	IF OBJECT_ID('tempdb..#tmpSetRollTranHdr') IS NOT NULL
	DROP TABLE #tmpSetRollTranHdr
	IF OBJECT_ID('tempdb..#tmpSetRollTranBody') IS NOT NULL
	DROP TABLE #tmpSetRollTranBody

END
















GO
