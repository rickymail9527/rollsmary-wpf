SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProgramCentreExChange]
    (
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS

--DECLARE @pBaseJson NVARCHAR(max) = N'{"TestMode":0,"NonceToken":"","LastUpdDT":"0001-01-01T00:00:00Z"}'	
--, @pJson NVARCHAR(max) = N'[{"ProgramCentreRID":10000000010095,"UpdBy":1000000000,"AuthBy":0,"IsTryRun":"Y","MainCompNo":10,"MainCageCodeIn":"1000000001","CompNo":10,"CageCodeIn":"1000000001"}]'
--,@pMainCompNo INT = 10  	  
--,@pReturnResultSet CHAR(1) = 'Y'
--,@pErrCode INT = 0  
--,@pErrMsg NVARCHAR(200) 



    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


        DECLARE 			
			@sThisTableName		VARCHAR(50) = 'ProgramCentreExChange' ,
            @sBeginTranCount	INT = 0 ,          
			@sXMLStr			NVARCHAR(MAX),
            @sRecCount			INT = 0,
	        @sCurrIndex			INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sTranID			INT = 1,
			@sDtlID				INT = 1,
			@sLoopStart			INT = 0,
			@sLoopCount			INT = 0,
			@sTryRun			VARCHAR(1) = 'Y',
			@sUpdBy				BIGINT,
			@sAuthBy			BIGINT,
			@sMainCompNo		INT, 
			@sMainCageCodeIn	VARCHAR(14),
			@sCompNo			INT,
			@sCageCodeIn		VARCHAR(14),
			@pGUID				VARCHAR(30) ,
			@sRefNo				VARCHAR(14),
			@sAgentCodeIn		VARCHAR(14),
			@sProgramCentreRID	BIGINT
 
 		--FOR EDMX
		declare @ResulteRCExchange as TABLE
		(
			RowID int primary key
			,wTranType varchar(2)
			,wAgentCodeIn varchar(14)
			,wCashChip numeric(18,9)
			,wRemark nvarchar(1000)
			,wAgentCode nvarchar(20)
			,wCName nvarchar(30)
			,wCurrCode VARCHAR(3)
			,wGUID	VARCHAR(30)
		);

		--select * from @ResulteRCExchange
		--return
         
		CREATE TABLE #ResultePCExchange
		(
			RowID int IDENTITY(1,1) PRIMARY key
			,TranType varchar(10)
			,AgentCodeIn varchar(14)
			,CashChip numeric(18,4)
			,Remark nvarchar(1000)
			,AgentCode nvarchar(20)
			,CName nvarchar(30)
			,CurrCode VARCHAR(3)
			,UUID VARCHAR(30)
		);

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

		DECLARE 
			@sTest						CHAR(1) = 'N',
			@sTestTranferCentre			CHAR(1) = 'N',
			@sTenkBase					NUMERIC(12,6) = 10000.00
     
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
	    ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid
		
		SELECT * 
		INTO #sBaseDataSet_ProgramCentreExChange
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_ProgramCentreExChange ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_ProgramCentreExChange ds
		END
		---------- END Base Param------------------------------------
    	
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY ProgramCentreRID ) ,
                *
        INTO    #sDataSet_SetProgramCentreExchange
        FROM    
			OPENJSON(@pJson)		
		WITH (
         ProgramCentreRID BIGINT, UpdBy BIGINT, AuthBy BIGINT, IsTryRun VARCHAR(1)
		 , MainCompNo INT, MainCageCodeIn VARCHAR(14), CompNo INT, CageCodeIn VARCHAR(14));        

		SELECT @sTryRun = IsTryRun, @sUpdBy = UpdBy, @sAuthBy = AuthBy 
		,@sMainCompNo = MainCompNo, @sMainCageCodeIn = MainCageCodeIn
		,@sCompNo = CompNo, @sCageCodeIn = CageCodeIn	
		,@sProgramCentreRID = ProgramCentreRID
		FROM #sDataSet_SetProgramCentreExchange

		SET @pGUID = RollsMary.dbo.fnGetGuid(@sMainCompNo,'PCE')
		-------------------------------------------------------------------------------------------------------------------	
		--;WITH cteDefaultCage AS (
		--	SELECT * FROM RollsMary.dbo.mSysTable WHERE wItemCode LIKE '%DEFAULT_TRANSFER_%'
		--)
		--SELECT mc.wLocationGrp AS wLocationGrp_Fm,
		--mc.wLocation,
		--0 AS wCompNo ,
		--CONVERT(NVARCHAR(30),'') AS wCName,
		--dc.wValue AS wCageCodeIn
		--INTO #sTranferCompMap
		--FROM RollsMary.dbo.mCompany mc 
		--INNER JOIN cteDefaultCage dc
		--ON dc.wItemCode = 'DEFAULT_TRANSFER_' + UPPER(mc.wLocationGrp)
		--GROUP BY mc.wLocationGrp,mc.wLocation, dc.wValue
	
		--UPDATE tcm SET
		--tcm.wCompNo = mc.wCompNo,
		--tcm.wCName = mc2.wCName
		--FROM #sTranferCompMap tcm
		--INNER JOIN RollsMary.dbo.mCage mc
		--ON mc.wCageCodeIn = tcm.wCageCodeIn
		--INNER JOIN RollsMary.dbo.mCompany mc2
		--ON mc.wCompNo = mc2.wCompNo 	

		-------------------------------------------------------------------------------------------------------------------

		--SELECT * FROM #sDataSet_SetProgramCentreExchange

		--Program Centre
		SELECT pc.RowID,
               pc.CompNo,
               pc.CageCodeIn,
               pc.CrtTimestamp,
               pc.AgentCodeIn,
               pc.ProgramGroupRID,
               pc.ProgramRID,
               pc.RefNo,
               pc.CustType,
               pc.CustomerRID,
               pc.CustName,
               pc.NickName,
               pc.IDType,
               pc.IDNo,
               pc.CustRemark,
               pc.RecStatus,
               pc.CurrCode,
               pc.CapitalAmt,
               pc.StartDate,
               pc.EndDate,
               pc.ExpFreeAmt,
               pc.Remark,
               pc.UpdBy,
               pc.UpdDT	
		INTO #sProgramCentre 
		FROM #sDataSet_SetProgramCentreExchange pe INNER JOIN dbo.ProgramCentre pc ON pe.ProgramCentreRID = pc.RowID

		SELECT @sRefNo = spc.RefNo, @sAgentCodeIn = spc.AgentCodeIn FROM #sProgramCentre spc

		--Program Centre Settle
		SELECT pcs.RowID,
               pcs.CrtTimestamp,
               pcs.ProgramCentreRID,
               pcs.RecStatus,
               pcs.UUID,
               pcs.CurrCode,
               pcs.LocationGrp,
               pcs.RollingAmt,
               pcs.CommAmt,
               pcs.CommAmtHKD,
               pcs.RewardsAmt,
               pcs.RewardsAmtHKD,
               pcs.ExpFreeAmt,
               pcs.ExpFreeAmtHKD,
               pcs.ExpAmt,
               pcs.ExpAmtHKD,
               pcs.FxRate,
               pcs.NetCommAmt,
               pcs.NetCommAmtHKD,
               pcs.NetRewardsAmt,
               pcs.NetRewardsAmtHKD,
               pcs.UpdBy,
               pcs.UpdDT 
		INTO #sProgramCentreSettle
		FROM #sDataSet_SetProgramCentreExchange pe 
		INNER JOIN dbo.ProgramCentreSettle pcs 
		ON pe.ProgramCentreRID = pcs.ProgramCentreRID
		AND pcs.RecStatus = 'A'


		--Program Centre Settle Dtl
		SELECT 
			   ROW_NUMBER() OVER (ORDER BY pcsd.RowID) AS wRunID,
			   pcsd.RowID,
               pcsd.CrtTimestamp,
               pcsd.ProgramCentreSettleRID,
               pcsd.ProgramDtlRID,
               pcsd.RecStatus,
               pcsd.UUID,
               pcsd.CurrCode,
               pcsd.CompNo,
               pcsd.CageCodeIn,
               pcsd.LocationGrp,
               pcsd.RollingAmt,
               pcsd.CommRate,
               pcsd.RewardsRate,
               pcsd.CommAmt,
               pcsd.CommAmtHKD,
               pcsd.RewardsAmt,
               pcsd.RewardsAmtHKD,
               pcsd.FxRate,
               pcsd.UpdBy,
               pcsd.UpdDT
		INTO #sProgramCentreSettleDtl
		FROM #sDataSet_SetProgramCentreExchange pe 
		INNER JOIN dbo.ProgramCentreSettle pcs 
		ON pe.ProgramCentreRID = pcs.ProgramCentreRID
		AND pcs.RecStatus = 'A'
		INNER JOIN dbo.ProgramCentreSettleDtl pcsd
		ON pcs.RowID = pcsd.ProgramCentreSettleRID

		BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		       
			--Checking
			IF NOT EXISTS (SELECT 1 FROM #sProgramCentre pc)
			BEGIN
				SET @pErrCode = 10024001
				SET @pErrMsg = N'沒有資料'

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END 
			END

			IF NOT EXISTS (SELECT 1 FROM #sProgramCentreSettle pcs)
			BEGIN
				SET @pErrCode = 10024002
				SET @pErrMsg = N'Program 未結算'

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END 
			END

			----------------------------------------------------------------------------------------------------------------------------------

			IF EXISTS (SELECT 1 FROM #sProgramCentre pc WHERE pc.RecStatus = 'C')
			BEGIN	
				-- 己完成交易
				INSERT INTO #ResultePCExchange
				(
				    TranType,
				    AgentCodeIn,
				    CashChip,
				    Remark,
				    AgentCode,
				    CName,
				    CurrCode,
				    UUID
				)
				SELECT
                    pcel.TranType,
                    pcel.AgentCodeIn,
                    pcel.Amount,
					pcel.Remark,
					pcel.AgentCode,
                    pcel.Cname,
					pcel.CurrCode,
                    pcel.GuidGen
				FROM dbo.ProgramCentreExchangeLog pcel
				INNER JOIN #sDataSet_SetProgramCentreExchange pe
				ON pcel.ProgramCentreRID = pe.ProgramCentreRID
				WHERE pcel.RecStatus = 'A'
				ORDER BY pcel.SeqNo
			END
			ELSE
			BEGIN
				
				--Header
				SELECT 
					wMainCompNo	= @sMainCompNo
					,wMainCageCodeIn = @sMainCageCodeIn
					,wMainCounter = '1'
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCounter = '1' 	
					,wUpdBy	= @sUpdBy
					,wAuthBy = @sAuthBy
					,wDepositor	= ''
					,wCustomerRid = 0		
					,wFuncCd = 'spa.SetProgramCentreExChange'	
					,wAgentCodeIn = @sAgentCodeIn
				INTO #TransferHeader
				
				--Cal
				--解凍--------------------------------------------------------------------------------------------------------------------------------------------------------------------
				SELECT wRunID = ROW_NUMBER() OVER (ORDER BY pcd.RowID),
					   pcd.RowID,
                       pcd.CrtTimestamp,
                       pcd.ProgramCentreRID,
                       pcd.UUID,
                       pcd.RefTable,
                       pcd.RefRID,
                       pcd.RefNo,
                       pcd.RecType,
                       pcd.TranType,
                       pcd.CurrCode,
                       pcd.Amount,
                       pcd.RecStatus,
                       pcd.UpdBy,
                       pcd.UpdDT
				INTO #sDataSet_HoldData
				FROM #sDataSet_SetProgramCentreExchange pe 
				INNER JOIN dbo.ProgramCentreDtl pcd 
				ON pe.ProgramCentreRID = pcd.ProgramCentreRID
				AND pcd.RefTable = 'eCapitalTran'
				AND pcd.RecType = 'HOLD'
				AND pcd.RecStatus = 'A'

				---------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sDataSet_HoldData 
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
						,wTransferType = 'CAPITAL'
						,RowID = rct.RefRID
						,wAgentCodeIn = @sAgentCodeIn
						,wType = 'H'
						,wCompNo = @sCompNo
						,wCageCodeIn = @sCageCodeIn
						,wCounter = '1'
						,wAmount = rct.Amount
						,wPenalty = 0
						,wCurrCode = rct.CurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = rct.RefNo
						,wRemark = N''
						,wSysRemark = @sRefNo + N' Program 解除凍結存款單 ' + rct.RefNo + ' ' + CAST(CONVERT(real,rct.Amount/@sTenkBase,128) AS VARCHAR(50)) + N'萬 '
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sDataSet_HoldData rct WHERE rct.wRunID = @sLoopStart

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResultePCExchange
								( TranType ,
								  AgentCodeIn ,
								  CashChip ,
								  Remark ,
								  AgentCode ,
								  CName ,
								  CurrCode ,
								  UUID
								)
						SELECT wTranType = CASE WHEN wTransferTranType = 'FROM' THEN 'HCR' ELSE 'HCS' END,
							   td.wAgentCodeIn ,
							   wCashChip = wAmount,
							   td.wSysRemark AS wRemark,
							   wAgentCode = ma.wAgentCode,
							   wCName = ma.wCName,
							   td.wCurrCode ,
							   wGUID = @pGUID
						FROM #TransferData td
						INNER JOIN RollsMary.dbo.mAgent ma
						ON td.wAgentCodeIn = ma.wAgentCodeIn
						WHERE wTransferType = 'CAPITAL'

						--Insert TransferCentre------------------------------------------------------------------------
						IF (@sTryRun = 'N' OR @sTestTranferCentre = 'Y')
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
								,wTtlAmt = rct.Amount
								FROM #sDataSet_HoldData rct
								WHERE rct.wRunID = @sLoopStart
								FOR XML RAW('CapitalTranDtl'), TYPE) 

								FOR XML PATH('DataSet'))

								INSERT INTO @TransferCentreResult
								exec [RollsMary].[spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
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
				
			
				--佣金--------------------------------------------------------------------------------------------------------------------------------------------------------------------
				--公司 > AGENT
				--SELECT * FROM #sTranferCompMap stcm
				--SELECT * FROM #sProgramCentreSettle
					
					
				DECLARE @sAgentCodeIn_Comm_mac VARCHAR(14), @sAgentCodeIn_Comm_other VARCHAR(14)
				
				SELECT @sAgentCodeIn_Comm_mac = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode_old = 'ZZ29923' AND wtype = 'agent'
				--SELECT @sAgentCodeIn_Comm_other = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = 'PCA2'
				
				--OP#43512 如即出佣金需要睇即出轉碼, 有$1新錢 (包括存卡新存款/開工帶黎新錢), 該條即出佣金當作新佣金
				DECLARE @sStoreType VARCHAR(10) = 'WIN_C'
						
				IF(
					SELECT COUNT(1) FROM RollsMary.dbo.mAgentIdentity mai
					WHERE mai.wType IN (
						'CF_NON_STANDARD','CF_INACTIVE'
					)
					AND mai.wValue = 'Y'
					AND mai.wAgentCodeIn = @sAgentCodeIn 
				) > 0
				BEGIN
					SET @sStoreType = 'WIN_C'
				END
				ELSE 
				BEGIN
					SET @sStoreType = 'WIN_C_N'
				END

				IF @sStoreType = 'WIN_C'
				BEGIN

					DECLARE @sCashCount INT = 0
					;WITH cteRollTran AS (
						SELECT * FROM RollsMary.dbo.eRollTran ert WHERE ert.wProgramCentreRID = @sProgramCentreRID
					),cteBatchGuid AS (
						SELECT DISTINCT ercd.wBatchGuid 
						FROM cteRollTran rt
						INNER JOIN RollsMary.dbo.eRollingCentreDtl ercd 
						ON rt.wTranNo = ercd.wRefNo
						AND ercd.wType = 'ROLLING' 
						AND ercd.wStatus <> 'L'
					)

					SELECT @sCashCount = COUNT(1) 
					FROM RollsMary.dbo.eRollingCentreDtl ercd 
					INNER JOIN cteBatchGuid erc
					ON erc.wBatchGuid = ercd.wBatchGuid
					WHERE ercd.wType IN ('CASH','ECHIP_B')
					AND ((wSourceType = 'CASH' AND ercd.wTranType = 'CS')
					OR (wSourceType IN ('STORE_C_N','STORE_CC_N','STORE_CH_N','WIN_R_N','WIN_C_N','WIN_N') AND ercd.wTranType = 'CR'))

					IF @sCashCount > 0 
					BEGIN
						SET @sStoreType = 'WIN_C_N'
					END
				END		
							
				---------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sProgramCentreSettleDtl 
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
						,wAgentCodeIn = @sAgentCodeIn_Comm_mac --CASE WHEN rct.LocationGrp = 'mac01' THEN @sAgentCodeIn_Comm_mac ELSE @sAgentCodeIn_Comm_other END 
						,wType = 'B'
						,wCompNo = rct.CompNo
						,wCageCodeIn = rct.CageCodeIn
						,wCounter = '1'
						,wAmount = rct.CommAmt
						,wPenalty = 0
						,wCurrCode = rct.CurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''--rct.RefNo
						,wRemark = N''
						,wSysRemark = @sRefNo + N' Program 出佣 ' + mc.wCName + ' ' + CAST(CONVERT(real,rct.CommAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬 由' + ma2.wAgentCode_Display + N' 至' + ma.wAgentCode_Display
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sProgramCentreSettleDtl rct 
						INNER JOIN RollsMary.dbo.mAgent ma
						ON ma.wAgentCodeIn = @sAgentCodeIn
						INNER JOIN RollsMary.dbo.mAgent ma2
						ON ma2.wAgentCodeIn = @sAgentCodeIn_Comm_mac --CASE WHEN rct.LocationGrp = 'mac01' THEN @sAgentCodeIn_Comm_mac ELSE @sAgentCodeIn_Comm_other END
						INNER JOIN RollsMary.dbo.mCage mc
						ON rct.CageCodeIn = mc.wCageCodeIn
						--INNER JOIN #sTranferCompMap cm
						--ON rct.LocationGrp = cm.wLocationGrp_Fm
						WHERE rct.wRunID = @sLoopStart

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
						,wCompNo = rct.CompNo
						,wCageCodeIn = rct.CageCodeIn
						,wCounter = '1'
						,wAmount = rct.CommAmt
						,wPenalty = 0
						,wCurrCode = rct.CurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''--rct.RefNo
						,wRemark = N''
						,wSysRemark = @sRefNo + N' Program 出佣 ' + mc.wCName + ' ' + CAST(CONVERT(real,rct.CommAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬 '
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sProgramCentreSettleDtl rct 
						INNER JOIN RollsMary.dbo.mCage mc
						ON rct.CageCodeIn = mc.wCageCodeIn
						--INNER JOIN #sTranferCompMap cm
						--ON rct.LocationGrp = cm.wLocationGrp_Fm						
						WHERE rct.wRunID = @sLoopStart

						--Insert Result------------------------------------------------------------------------
						INSERT INTO #ResultePCExchange
								( TranType ,
								  AgentCodeIn ,
								  CashChip ,
								  Remark ,
								  AgentCode ,
								  CName ,
								  CurrCode ,
								  UUID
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
						INNER JOIN RollsMary.dbo.mAgent ma
						ON td.wAgentCodeIn = ma.wAgentCodeIn
						WHERE wTransferType = 'CHIP'

						--Insert TransferCentre------------------------------------------------------------------------
						IF (@sTryRun = 'N' OR @sTestTranferCentre = 'Y')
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
								,wStoreType = 'WIN_C'
								,wTtlAmt = rct.CommAmt
								FROM #sProgramCentreSettleDtl rct 
								WHERE rct.wRunID = @sLoopStart
								FOR XML RAW('ChipTranDtl'), TYPE) ,

								(SELECT 
								DtlID = '2'
								,wStoreType = @sStoreType
								,wTtlAmt = rct.CommAmt
								FROM #sProgramCentreSettleDtl rct 
								WHERE rct.wRunID = @sLoopStart
								FOR XML RAW('ChipTranDtl'), TYPE) 

								FOR XML PATH('DataSet'))

								INSERT INTO @TransferCentreResult
								exec [RollsMary].[spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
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

			
				--消費--------------------------------------------------------------------------------------------------------------------------------------------------------------------
				--AGENT > 消1
				--負消費 
				DECLARE @sExpFreeAmt NUMERIC(18,4), @sExpAmt NUMERIC(18,4), @sCommAMt NUMERIC(18,4), @sRewardsAmt NUMERIC, @sMissingExp NUMERIC
                 
				SELECT TOP 1 @sExpFreeAmt = spcs.ExpFreeAmt, @sExpAmt = spcs.ExpAmt, @sCommAMt = SUM(spcs.CommAmt), @sRewardsAmt = SUM(spcs.RewardsAmt)
				FROM #sDataSet_SetProgramCentreExchange pe
				INNER JOIN #sProgramCentreSettle spcs
				ON pe.ProgramCentreRID = spcs.ProgramCentreRID 
				GROUP BY spcs.ProgramCentreRID, spcs.ExpFreeAmt, spcs.ExpAmt

				SET @sMissingExp = @sExpAmt - @sRewardsAmt - @sExpFreeAmt

				IF	@sMissingExp > 0 
				BEGIN

					DECLARE @sAgentCodeIn_ExpCard VARCHAR(14) 

					SELECT @sAgentCodeIn_ExpCard = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = N'消1'
		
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
					,wCounter = '1'
					,wAmount = @sMissingExp
					,wPenalty = 0
					,wCurrCode = spc.CurrCode  
					,wFxRate = 1
					,wFxRateToHKD = 1
					,wRefNo = ''--rct.RefNo
					,wRemark = N''
					,wSysRemark = @sRefNo + N' Program 找消費數 ' + CAST(CONVERT(real,@sMissingExp/@sTenkBase,128) AS VARCHAR(50)) + N'萬'
					,wLocationGrp = ''
					,wChipStoreType = ''
					FROM #sProgramCentre spc
	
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
					,wAgentCodeIn = @sAgentCodeIn_ExpCard
					,wType = 'B'
					,wCompNo = @sCompNo
					,wCageCodeIn = @sCageCodeIn
					,wCounter = '1'
					,wAmount = @sMissingExp
					,wPenalty = 0
					,wCurrCode = spc.CurrCode  
					,wFxRate = 1
					,wFxRateToHKD = 1
					,wRefNo = ''--rct.RefNo
					,wRemark = N''
					,wSysRemark = @sRefNo + N' Program 找消費數 ' + CAST(CONVERT(real,@sMissingExp/@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' + ma.wAgentCode_Display
					,wLocationGrp = ''
					,wChipStoreType = ''
					FROM #sProgramCentre spc
					INNER JOIN RollsMary.dbo.mAgent ma
					ON ma.wAgentCodeIn = spc.AgentCodeIn

					--Insert Result------------------------------------------------------------------------
					INSERT INTO #ResultePCExchange
							( TranType ,
								AgentCodeIn ,
								CashChip ,
								Remark ,
								AgentCode ,
								CName ,
								CurrCode ,
								UUID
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
					INNER JOIN RollsMary.dbo.mAgent ma
					ON td.wAgentCodeIn = ma.wAgentCodeIn
					WHERE wTransferType = 'CHIP'

					--Insert TransferCentre------------------------------------------------------------------------
					IF (@sTryRun = 'N' OR @sTestTranferCentre = 'Y')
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
							,wTtlAmt = @sMissingExp
							FROM #sProgramCentre rct
							FOR XML RAW('ChipTranDtl'), TYPE) ,

							(SELECT 
							DtlID = '2'
							,wStoreType = 'STORE_C'
							,wTtlAmt = @sMissingExp
							FROM #sProgramCentre rct
							FOR XML RAW('ChipTranDtl'), TYPE) 

							FOR XML PATH('DataSet'))

							INSERT INTO @TransferCentreResult
							exec [RollsMary].[spa].[SetTransferCentre] @sXMLStr, @sTestTranferCentre, '', 'Y', @pGUID output, @pErrCode output, @pErrMsg OUTPUT
 
							IF @pErrCode > 0 BEGIN
								IF @sTestTranferCentre = 'Y'
								BEGIN
									SELECT @sXMLStr
								END
								RAISERROR (@pErrMsg, 16, 1);
							END 
						END

						--負消費數
						DECLARE @sAgentCodeIn_Exp VARCHAR(14)

						SELECT @sAgentCodeIn_Exp = ma.wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode_Old = 'ZZ29923' AND ma.wType = 'AGENT'

						DECLARE @vXMLInsertExp NVARCHAR(max)
						SET @vXMLInsertExp = (
							SELECT RowID = 0 ,
									wCompNo = @sCompNo ,
									wCageCodeIn = @sCageCodeIn ,
									wTranNo = '' ,
									wDate = FORMAT(@sNow, 'yyyy-MM-dd') ,
									wCurDateTime = @sNow ,
									wShift = 1 ,
									wAgentCodeIn = @sAgentCodeIn_Exp ,
									wCardCodeIn = '' ,
									wCustName = '' ,
									wShopName = '' ,
									wExpTypeCode = 'DEPOSIT' ,
									wExpTargetCode = '' ,
									wExpCode = '' ,
									wExpSubCode1 = '' ,
									wCurCode = pc.CurrCode ,
									wRoomNo = '' ,
									wRoomCfmCode = '' ,
									wRoomBookDt = NULL ,
									wRoomCheckInDt = NULL ,
									wRoomDeptDt = NULL ,
									wNight = 0 ,
									wUnit = 1 ,
									wPrice = @sMissingExp * -1,
									wRoomExpAmt = 0 ,
									wAmount = @sMissingExp * -1,
									wExpLocation = '' ,
									wVoucherNo = '' ,
									wVoucherDt = FORMAT(@sNow, 'yyyy-MM-dd') ,
									wRemark = @sRefNo + N' Program 找消費數 ' + CAST(CONVERT(real,@sMissingExp/@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' + ma.wAgentCode_Display ,
									wPeriodCodeIn = (SELECT TOP 1 sp.wPeriodCodeIn FROM Rollsmary.dbo.mSettlePeriod sp WHERE wCompNo = @sCompNo AND CAST(FORMAT(@sNow, 'yyyy-MM-dd') + ' 12:00:00' AS DATETIME2) BETWEEN sp.wStartDateTime AND sp.wEndDateTime ORDER BY sp.wPeriodCodeIn) ,
									wExpType = 'I' ,
									wExpGroup = 'RCRM' ,
									wDeductType = 'DC' ,
									wPrtPage = 0 ,
									wPrtRow = 0 ,
									wTotSetAmt = 0 ,
									wUpdBy = @sUpdBy ,
									wUpdDt = @sNow ,
									wRefRid = 0,
									wReferId = pc.RowID ,
									wExpSite = '' ,
									wReferUpdBy = '' ,
									wEliteCodeIn = '' ,
									wSettleInstantTranNo = '' ,
									wIsAdj = 'N' ,
									wForeignTranRefNo = '' ,
									wFxRateHKD = 1 ,
									wFxRateRMB = 1 ,
									wExpDesc = N'' ,
									wExtUpdBy = (SELECT TOP 1 wCName FROM RollsMary.dbo.mUsr mu WHERE mu.RowID = @sUpdBy) ,
									wInvoiceDateTime_CRM = @sNow ,
									wAmountActual_CRM = @sMissingExp * -1 ,
									wCardNo_CRM = '' ,
									wAuthorizer_CRM = '' ,
									wExpCategory = 'OTHER' ,
									wGuid = @pGUID ,
									wRequestAgentCodeIn = @sAgentCodeIn_Exp ,
									wIsDeposit = 'Y' ,
									wIsDepositDone = 'N' ,
									wProductCategory = '' ,
									wProductDetail = '',
									wBookingRid = -1,
									wBookingActionRid = -1,
									wIsDepositExposed = 'N',
									wBookingStatus = ''
									FROM #sProgramCentre pc
									INNER JOIN RollsMary.dbo.mAgent ma
									ON pc.AgentCodeIn = ma.wAgentCodeIn
								FOR XML RAW('Record'), ROOT('DataSet')
						);
                                    
						IF @vXMLInsertExp != ''
						BEGIN
							-- 添加select返回值到臨時表，不需要此值
							DECLARE @tExpTran TABLE(RowId BIGINT);
							INSERT INTO @tExpTran(RowId)
							EXEC RollsMary.spa.SetExpTran @pXML = @vXMLInsertExp, -- xml
								@pActionType = 'I', -- char(1)
								@pMainCompNo = @pMainCompNo, -- int
								@pNonceToken = '', -- varchar(64)
								@pErrCode = @pErrCode OUTPUT, -- int
								@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)	

							IF @pErrCode > 0 BEGIN		
								RAISERROR (@pErrMsg, 16, 1);
							END 
							IF NOT EXISTS( SELECT 1 FROM RollsMary.dbo.eExpTran e INNER JOIN @tExpTran et ON e.RowID=et.RowId)
							BEGIN
								SET @pErrMsg = N'沒有對應的射數記錄，保存失敗';
								THROW 50001, @pErrMsg, 1;
							END;
						END;
					END


				END

				--Program Centre
				--Program Centre Dtl
				--Program Centre Exchange Log
				--SMS
				IF (@sTryRun = 'N' OR @sTestTranferCentre = 'Y')
				BEGIN
					UPDATE pc SET pc.RecStatus = 'C'
					FROM dbo.ProgramCentre pc
					WHERE pc.RowID = @sProgramCentreRID


					DECLARE @vJson      NVARCHAR(MAX)
					 
					SET @vJson = (
					SELECT  RowID            = 0,
							CrtTimestamp     = @sNow,
							ProgramCentreRID = @sProgramCentreRID,
							UUID             = @pGUID,
							RefRID           = 0,
							RefNo            = '',
							RefTable         = 'ProgramCentreExchangeLog' ,
							RecType          = 'EXCHANGE',
							TranType         = '',
							CurrCode         = '',
							Amount           = 0,
							RecStatus        = 'A',
							UpdBy            = @sUpdBy,
							UpdDT            = @sNow,
							RecordState      = 'I'
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
					);
			
					EXEC spa.SetProgramCentreDtl @pBaseJson = @pBaseJson,             -- nvarchar(max)
					                             @pJson = @vJson,                 -- nvarchar(max)
					                             @pMainCompNo = @pMainCompNo,             -- int
					                             @pIsReturnRID = 'N',           -- char(1)
					                             @pErrCode = @pErrCode OUTPUT, -- int
					                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					IF @pErrCode > 0 BEGIN		
						RAISERROR (@pErrMsg, 16, 1);
					END 	
						

					INSERT INTO dbo.ProgramCentreExchangeLog
					(				    
					    ProgramCentreRID,
					    CrtTimestamp,
					    SeqNo,
					    TranType,
					    AgentCodeIn,
					    CurrCode,
					    Amount,
					    Remark,
					    AgentCode,
					    Cname,
					    GuidGen,
					    GuidVoid,
					    RecStatus,
					    UpdBy,
					    UpdDT
					)
					SELECT 
						@sProgramCentreRID AS ProgramCentreRID,
						@sNow AS CrtTimestamp,
						rpe.RowID,
						rpe.TranType,
						rpe.AgentCodeIn,
						rpe.CurrCode,
						rpe.CashChip,
						rpe.Remark,
						rpe.AgentCode,
						rpe.CName,
						@pGUID AS GuidGen,
						'' AS wGuidVoid,
						'A' AS RecStatus,
						@sUpdBy AS UpdBy,
						@sNow AS UpdDT						 
					FROM #ResultePCExchange rpe

					--SMS----------------------------------------------------------------------------------------------------------
					EXEC spa.SetSMSQueProcsProgramCentreCheckInOut @pProgramCentreRID = @sProgramCentreRID,       -- bigint
																   @pErrCode = @pErrCode OUTPUT, -- int
																   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF @pErrCode > 0 BEGIN		
						RAISERROR (@pErrMsg, 16, 1);
					END
				END

			END
			

			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT * FROM #ResultePCExchange
			END

			IF	@sTestTranferCentre = 'Y'
			BEGIN
				SELECT * FROM @TransferCentreResult
			END

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

	

        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;

			IF @pErrMsg = '' BEGIN
				SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
			END

			SELECT * FROM #ResultePCExchange rre -- GO need
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log	
					EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
                END;
            ELSE
                THROW;             			
                              
        END CATCH;
        
		IF OBJECT_ID('tempdb..#sBaseDataSet_ProgramCentreExChange') IS NOT NULL
            DROP TABLE #sBaseDataSet_ProgramCentreExChange

        IF OBJECT_ID('tempdb..#sDataSet_SetProgramCentreExchange') IS NOT NULL
            DROP TABLE #sDataSet_SetProgramCentreExchange;
        
        IF OBJECT_ID('tempdb..#ResultePCExchange') IS NOT NULL
            DROP TABLE #ResultePCExchange;

		IF OBJECT_ID('tempdb..#TransferData') IS NOT NULL
            DROP TABLE #TransferData;
		
		IF OBJECT_ID('tempdb..#sProgramCentre') IS NOT NULL
            DROP TABLE #sProgramCentre;

		IF OBJECT_ID('tempdb..#sProgramCentreSettle') IS NOT NULL
            DROP TABLE #sProgramCentreSettle;

		IF OBJECT_ID('tempdb..#sProgramCentreSettleDtl') IS NOT NULL
			DROP TABLE #sProgramCentreSettleDtl

		IF OBJECT_ID('tempdb..#sTranferCompMap') IS NOT NULL
            DROP TABLE #sTranferCompMap

		IF OBJECT_ID('tempdb..#TransferHeader') IS NOT NULL
			DROP TABLE #TransferHeader
		
		IF OBJECT_ID('tempdb..#sDataSet_HoldData') IS NOT NULL
			DROP TABLE #sDataSet_HoldData
    END;

	--SELECT @pErrCode, @pErrMsg





GO
