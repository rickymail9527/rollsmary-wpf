SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProgramCentreExChangeReferrer]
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
--, @pJson NVARCHAR(max) = N'[{"UpdBy":1000000000,"AuthBy":0,"IsTryRun":"Y","MainCompNo":10,"MainCageCodeIn":"1000000001","CompNo":10,"CageCodeIn":"1000000001"}]'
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
			@pGUID				VARCHAR(30) 
 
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
			@sTenkBase					NUMERIC(12,6) = 10000.00,
			@sActionCount				INT,
			@sSettleCount				INT,
			@sRefNoStr					VARCHAR(500),
			@sReferrerStr				NVARCHAR(500)
     
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
	    ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid
		
		SELECT * 
		INTO #sBaseDataSet_ProgramCentreExChangeReferrer
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_ProgramCentreExChangeReferrer ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_ProgramCentreExChangeReferrer ds
		END
		---------- END Base Param------------------------------------
    	
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY ProgramCentreRID ) ,
                *
        INTO    #sDataSet_SetProgramCentreExchangeReferrer
        FROM    
			OPENJSON(@pJson)		
		WITH (
         ProgramCentreRID BIGINT, UpdBy BIGINT, AuthBy BIGINT, IsTryRun VARCHAR(1)
		 , MainCompNo INT, MainCageCodeIn VARCHAR(14), CompNo INT, CageCodeIn VARCHAR(14));        

		SELECT @sTryRun = IsTryRun, @sUpdBy = UpdBy, @sAuthBy = AuthBy 
		,@sMainCompNo = MainCompNo, @sMainCageCodeIn = MainCageCodeIn
		,@sCompNo = CompNo, @sCageCodeIn = CageCodeIn			
		FROM #sDataSet_SetProgramCentreExchangeReferrer

		SET @pGUID = RollsMary.dbo.fnGetGuid(@sMainCompNo,'PER')
		
		-------------------------------------------------------------------------------------------------------------------

		--SELECT * FROM #sDataSet_SetProgramCentreExchangeReferrer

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
               pc.BirthDate,
               pc.RecStatus,
               pc.CurrCode,
               pc.CapitalAmt,
               pc.StartDate,
               pc.EndDate,
               pc.ExpFreeAmt,
               pc.Remark,
               pc.ReferrerRID,
               pc.ReferrerRecStatus,
               pc.UpdBy,
               pc.UpdDT
		INTO #sProgramCentre 
		FROM #sDataSet_SetProgramCentreExchangeReferrer pe INNER JOIN dbo.ProgramCentre pc ON pe.ProgramCentreRID = pc.RowID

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
		FROM #sDataSet_SetProgramCentreExchangeReferrer pe 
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
               pcsd.UpdDT,
               pcsd.ReferrerCommRate,
               pcsd.ReferrerCommAmt,
               pcsd.ReferrerCommAmtHKD,
			   pcs.ProgramCentreRID
		INTO #sProgramCentreSettleDtl
		FROM #sDataSet_SetProgramCentreExchangeReferrer pe 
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

			SELECT @sActionCount = COUNT(spc.RowID) FROM #sProgramCentre spc
			GROUP BY spc.RowID

			SELECT @sSettleCount = COUNT(spcs.ProgramCentreRID) FROM #sProgramCentreSettle spcs
			GROUP BY spcs.ProgramCentreRID

			IF @sSettleCount <> @sActionCount
			BEGIN
				SET @pErrCode = 10024002
				SET @pErrMsg = N'Program 未結算'

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END 
			END

			IF (@sTryRun = 'N' AND @sUpdBy = @sAuthBy)
			BEGIN
				SET @pErrCode = 10024003
				SET @pErrMsg = N'授權人與經手人相同'

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END 
			END

			-- 砌Remark
			SELECT				
				@sReferrerStr = N' - 推薦人 : ' + r.ReferrerName + ' (' + r.IDNo + ')' 
			FROM dbo.Referrer r
			INNER JOIN #sProgramCentre spc
				ON spc.ReferrerRID = r.RowID


			SELECT 
				@sRefNoStr = STRING_AGG(spc.RefNo, ', ')
			FROM #sProgramCentre spc
			GROUP BY spc.ReferrerRID
			
			----------------------------------------------------------------------------------------------------------------------------------

			IF EXISTS (SELECT 1 FROM #sProgramCentre pc WHERE pc.ReferrerRecStatus = 'C')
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
				SELECT DISTINCT
                    pcel.TranType,
                    pcel.AgentCodeIn,
                    pcel.Amount,
					pcel.Remark,
					pcel.AgentCode,
                    pcel.Cname,
					pcel.CurrCode,
                    pcel.GuidGen
				FROM dbo.ProgramCentreExchangeLog pcel
				INNER JOIN ProgramCentreExchangeLogDtl dtl
				ON pcel.RowID = dtl.ProgramCentreExchangeRID
				INNER JOIN #sDataSet_SetProgramCentreExchangeReferrer pe
				ON dtl.ProgramCentreRID = pe.ProgramCentreRID
				WHERE pcel.RecStatus = 'A'

			END
			ELSE
			BEGIN
				
				--佣金--------------------------------------------------------------------------------------------------------------------------------------------------------------------
				--公司 > AGENT
				--SELECT * FROM #sProgramCentreSettle
					
				DECLARE @sAgentCodeIn_Comm_mac VARCHAR(14), @sAgentCodeIn_Comm_other VARCHAR(14)

				SELECT @sAgentCodeIn_Comm_mac = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = 'ZZ29923'
				SELECT @sAgentCodeIn_Comm_other = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = 'PCA2'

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
					,wFuncCd = 'spa.SetProgramCentreExChangeReferrer'	
					,wAgentCodeIn = @sAgentCodeIn_Comm_mac
				INTO #TransferHeader
						

				---------------------------------------------------------------------------------
				--Group Commission

				;WITH ctecomm AS (
					SELECT ROW_NUMBER() OVER (ORDER BY CurrCode) AS wRunID,
                           CurrCode,               
                           SUM(ReferrerCommAmt) AS CommAmt
					FROM #sProgramCentreSettleDtl
					GROUP BY CurrCode
				)

				SELECT cc.wRunID,
                       cc.CurrCode,
                       cc.CommAmt 
				INTO #sProgramCentreSettleDtlSum
				FROM ctecomm cc
							
				---------------------------------------------------------------------------------
				SET @sLoopStart = 1
				SET @sLoopCount = 0
				SELECT @sLoopCount = COUNT(*) FROM #sProgramCentreSettleDtlSum 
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
						,wCompNo = @sCompNo
						,wCageCodeIn = @sCageCodeIn
						,wCounter = '1'
						,wAmount = rct.CommAmt
						,wPenalty = 0
						,wCurrCode = rct.CurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''--rct.RefNo
						,wRemark = N''
						,wSysRemark = @sRefNoStr + N' Program 出佣 ' + mc.wCName + ' ' + CAST(CONVERT(real,rct.CommAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' + rct.CurrCode + @sReferrerStr
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sProgramCentreSettleDtlSum rct 
						INNER JOIN RollsMary.dbo.mAgent ma2
						ON ma2.wAgentCodeIn = @sAgentCodeIn_Comm_mac --CASE WHEN rct.LocationGrp = 'mac01' THEN @sAgentCodeIn_Comm_mac ELSE @sAgentCodeIn_Comm_other END
						INNER JOIN RollsMary.dbo.mCage mc
						ON @sCageCodeIn = mc.wCageCodeIn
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
						,wTransferType = 'CASH'
						,RowID = 0
						,wAgentCodeIn = @sAgentCodeIn_Comm_mac
						,wType = 'B'
						,wCompNo = @sCompNo
						,wCageCodeIn = @sCageCodeIn
						,wCounter = '1'
						,wAmount = rct.CommAmt
						,wPenalty = 0
						,wCurrCode = rct.CurrCode  
						,wFxRate = 1
						,wFxRateToHKD = 1
						,wRefNo = ''--rct.RefNo
						,wRemark = N''
						,wSysRemark = @sRefNoStr + N' Program 出佣 ' + mc.wCName + ' ' + CAST(CONVERT(real,rct.CommAmt/@sTenkBase,128) AS VARCHAR(50)) + N'萬 ' + rct.CurrCode + @sReferrerStr
						,wLocationGrp = ''
						,wChipStoreType = ''

						FROM #sProgramCentreSettleDtlSum rct 
						INNER JOIN RollsMary.dbo.mCage mc
						ON @sCageCodeIn = mc.wCageCodeIn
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
								FROM #sProgramCentreSettleDtlSum rct 
								WHERE rct.wRunID = @sLoopStart
								FOR XML RAW('ChipTranDtl'), TYPE) ,

								(SELECT 
								DtlID = '2'
								FROM #sProgramCentreSettleDtlSum rct 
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

			
				--Program Centre
				--Program Centre Dtl
				--Program Centre Exchange Log
				IF (@sTryRun = 'N' OR @sTestTranferCentre = 'Y')
				BEGIN
					UPDATE pc SET pc.ReferrerRecStatus = 'C'
					FROM dbo.ProgramCentre pc
					INNER JOIN #sDataSet_SetProgramCentreExchangeReferrer pe
					ON pc.RowID = pe.ProgramCentreRID

					----------------------------------------------------------------------

					DECLARE @vJson      NVARCHAR(MAX) = ''
					 
					SET @vJson = (
					SELECT  RowID            = 0,
							CrtTimestamp     = @sNow,
							ProgramCentreRID = ProgramCentreRID,
							UUID             = @pGUID,
							RefRID           = 0,
							RefNo            = '',
							RefTable         = 'ProgramCentreExchangeLog' ,
							RecType          = 'EXCHANGE_R',
							TranType         = '',
							CurrCode         = '',
							Amount           = 0,
							RecStatus        = 'A',
							UpdBy            = @sUpdBy,
							UpdDT            = @sNow,
							RecordState      = 'I'
							FROM #sDataSet_SetProgramCentreExchangeReferrer
					FOR JSON PATH--, WITHOUT_ARRAY_WRAPPER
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

					----------------------------------------------------------------------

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
						0 AS ProgramCentreRID,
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

					INSERT INTO dbo.ProgramCentreExchangeLogDtl
					(
					    ProgramCentreExchangeRID,
					    ProgramCentreRID
					)		
					SELECT 
						pce.RowID AS ProgramCentreExchangeRID,
						pcs.ProgramCentreRID					
					FROM ProgramCentreExchangeLog pce
					INNER JOIN #sProgramCentreSettleDtl pcs
					ON pce.CurrCode = pcs.CurrCode
					WHERE pce.GuidGen = @pGUID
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
        
		IF OBJECT_ID('tempdb..#sBaseDataSet_ProgramCentreExChangeReferrer') IS NOT NULL
            DROP TABLE #sBaseDataSet_ProgramCentreExChangeReferrer

        IF OBJECT_ID('tempdb..#sDataSet_SetProgramCentreExchangeReferrer') IS NOT NULL
            DROP TABLE #sDataSet_SetProgramCentreExchangeReferrer;
        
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

		IF OBJECT_ID('tempdb..#sProgramCentreSettleDtlSum') IS NOT NULL
			DROP TABLE #sProgramCentreSettleDtlSum

		IF OBJECT_ID('tempdb..#TransferHeader') IS NOT NULL
			DROP TABLE #TransferHeader
		
    END;

	--SELECT @pErrCode, @pErrMsg





GO
