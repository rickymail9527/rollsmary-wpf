SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCashTransferRefundExchange]
    (
      @pRowID BIGINT ,
      @pMainCompNo INT ,
	  @pMainCageCodeIn VARCHAR(14),
	  @pCompNo INT,
	  @pCageCodeIn VARCHAR(14),
	  @pReturnResultSet CHAR(1) = 'N' ,
	  @pNonceToken	VARCHAR(64), 
	  @pUpdBy BIGINT,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
    )
AS 
    BEGIN
        SET NOCOUNT ON;
		SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		DECLARE @Result AS TABLE
		(
			TranID INT,
			DtlID INT,
			wTranSeq INT,
			wTranSubSeq INT,
			wTransferTranType VARCHAR(6),
			wTranType VARCHAR(6),
			wTransferType VARCHAR(20),
			wType VARCHAR(10),
			wStoreType VARCHAR(10),
			wRefNo VARCHAR(20),
			RowID BIGINT,
			wTranAgentCodeIn VARCHAR(14),
			wTranAgentCode NVARCHAR(20),
			wTranAgentCode_Display NVARCHAR(30),
			wRelateAgentCodeIn VARCHAR(14),
			wRelateAgentCode NVARCHAR(20),
			wCompNo INT,
			wCompCName NVARCHAR(20),
			wLocationGrp VARCHAR(15),
			wCageCodeIn VARCHAR(14),
			wCageCName NVARCHAR(30),
			wCounter VARCHAR(2),
			wCurrCode VARCHAR(3),
			wCurDateTime DATETIME2,
			wRemark NVARCHAR(1500),
			wSysRemark NVARCHAR(1500),
			wIsInternalTran CHAR(1),
			wAmount NUMERIC(18, 4),
			wAmountHKD NUMERIC(18, 4),
			wFxRate NUMERIC(12, 6),
			wFxRateToHKD NUMERIC(12, 6),
			wPenalty NUMERIC(18, 4),
			wPenaltyHKD NUMERIC(18, 4),
			wAction CHAR(1),
			wCustomerRID BIGINT,
			wCustomer NVARCHAR(50),
			wPrtPage INT,
			wGuid VARCHAR(30)
		);
		--SELECT * FROM  @Result	RETURN


        DECLARE @sThisTableName VARCHAR(50) = 'eCashTransferRefund' , -- For RowID 
            @sBeginTranCount INT = 0 ,
			@sGuid VARCHAR(30) = RollsMary.dbo.fnGetGuid(@pMainCompNo,'CTR'),
			@sRowID BIGINT = @pRowID,
			@sXMLStr NVARCHAR(MAX) = '',
			@sNow DATETIME2 = dbo.fnUTC8Now()

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
		CREATE TABLE #sCurrList
		(
			wCurr VARCHAR(3),
			wCName NVARCHAR(20),
			wEName NVARCHAR(20),
			wFxRate NUMERIC(12, 6) DEFAULT 0,
			wFxRateDivide NUMERIC(12, 6) DEFAULT 0,
			wToCurr VARCHAR(3)
		);

		INSERT INTO #sCurrList
		(
			wCurr,
			wCName,
			wEName,
			wFxRate,
			wFxRateDivide,
			wToCurr
		)
		EXEC RollsMary.dbo.spqGetCurrList '', 'HKD', '', '';


        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			SELECT ectr.RowID,
                   ectr.wRefNo,
                   ectr.wRefRID,
                   ectr.wInAgentCodeIn,
                   ectr.wOutAgentCodeIn,
                   ectr.wCurrCode,
                   ectr.wAmount,
                   ectr.wType,
                   ectr.wRemark,
                   ectr.wStatus,
                   ectr.wTransferGUID,
                   ectr.wCrtBy,
                   ectr.wCrtDt,
                   ectr.wUpdBy,
                   ectr.wUpdDt 
			INTO #sCashTransferRefund
			FROM dbo.eCashTransferRefund ectr WHERE ectr.RowID = @sRowID AND ectr.wStatus = 'A'

			--checking
			IF NOT EXISTS(SELECT 1 FROM #sCashTransferRefund)
			BEGIN

				SET @pErrCode = 1
				SET @pErrMsg = N'請檢查記錄狀態'
				RAISERROR (@pErrMsg, 16, 1);

			END

			IF NOT EXISTS
			(
				SELECT 1
				FROM SUNERP.dbo.LookUpItem lui
				WHERE lui.RecCode = @pUpdBy
					  AND lui.RecType = 'CASH_TRANSFER_REFUND'
					  AND lui.RecStatus = 'A'
			)
			BEGIN
				SET @pErrCode = 2
				SET @pErrMsg = N'此經手人沒有審批人權限'
				RAISERROR(@pErrMsg, 16, 1);
			END

            SET @sXMLStr = N'';

					SET @sXMLStr =
					(
						SELECT
							(
								SELECT wMainCompNo = @pMainCompNo,
									   wMainCageCodeIn = @pMainCageCodeIn,
									   wMainCounter = '1',
									   wCompNo = @pCompNo,
									   wCageCodeIn = @pCageCodeIn,
									   wCounter = '1',
									   wUpdBy = @pUpdBy,
									   wAuthBy = 0,
									   wDepositor = ma.wCName,
									   wCustomerRid = 0,
									   wIDNo = '',
									   wFuncCd = 'spa.SetRemittanceExchange',
									   wAgentCodeIn = ert.wInAgentCodeIn,
									   wSearchOverSea = 'Y',
									   wWithStore = 'Y'
								FROM #sCashTransferRefund ert
									INNER JOIN RollsMary.dbo.mAgent ma
										ON ert.wInAgentCodeIn = ma.wAgentCodeIn

								FOR XML RAW('TransferModel'), TYPE
							),
							(
								SELECT RunData = 'Y',
									   TranID = '1',
									   DtlID = '1',
									   wTranSeq = '1',
									   RowID = 0,
									   wAgentCodeIn = ert.wOutAgentCodeIn,
									   wTransferTranType = 'FROM',
									   wTransferType = 'CHIP',
									   wType = 'B',
									   wCompNo = 0,                 --ert.wCompNo,
									   wCageCodeIn = '',            -- ert.wCageCodeIn,
									   wCounter = '1',
									   wAmount = ert.wAmount,
									   wCurrCode = ert.wCurrCode, --ert.wFromCurrCode,
									   wFxRate = 1,                 --ert.wFromFxRate	 -- ert.wTrasferredAmt / ert.wAmount
									   wFxRateToHKD = curr.wFxRate,
									   wRefNo = '',
									   wRemark = '',
									   wSysRemark = CONCAT(
															  N'退存卡 ',
															  N' 由 ',
															  ma2.wAgentCode_Display,
															  ' ',
															  N' 存入 ',
															  ma.wAgentCode_Display,
															  ' ',
															  ert.wCurrCode,
															  ' ',
															  FORMAT(FLOOR(ert.wAmount) / 10000, '#,##0.######'),
															  N'萬'
														  )
								FROM #sCashTransferRefund ert
									INNER JOIN RollsMary.dbo.mAgent ma
										ON ert.wInAgentCodeIn = ma.wAgentCodeIn
									INNER JOIN RollsMary.dbo.mAgent ma2
										ON ert.wOutAgentCodeIn = ma2.wAgentCodeIn
									INNER JOIN #sCurrList curr
										ON ert.wCurrCode = curr.wCurr
								FOR XML RAW('TransferModelDtl'), TYPE
							),
							(
								SELECT DtlID = '1',
									   wStoreType = 'STORE_C'
								FOR XML RAW('ChipTranDtl'), TYPE
							),
							(
								SELECT RunData = 'Y',
									   TranID = '1',
									   DtlID = '2',
									   wTranSeq = '2',
									   RowID = 0,
									   wAgentCodeIn = ert.wInAgentCodeIn,
									   wTransferTranType = 'TO',
									   wTransferType = 'CHIP',
									   wType = 'B',
									   wCompNo = @pCompNo,
									   wCageCodeIn = @pCageCodeIn,
									   wCounter = '1',
									   wAmount = ert.wAmount,
									   wCurrCode = ert.wCurrCode,
									   wFxRate = 1,
									   wFxRateToHKD = curr.wFxRate,
									   wRefNo = '',
									   wRemark = '',
									   wSysRemark = CONCAT(
															  N'退存卡 ',
															  N' 由 ',
															  ma2.wAgentCode_Display,
															  ' ',
															  N' 存入 ',
															  ma.wAgentCode_Display,
															  ' ',
															  ert.wCurrCode,
															  ' ',
															  FORMAT(FLOOR(ert.wAmount) / 10000, '#,##0.######'),
															  N'萬'
										)
								FROM #sCashTransferRefund ert
									INNER JOIN RollsMary.dbo.mAgent ma
										ON ert.wInAgentCodeIn = ma.wAgentCodeIn
									INNER JOIN RollsMary.dbo.mAgent ma2
										ON ert.wOutAgentCodeIn = ma2.wAgentCodeIn
									INNER JOIN #sCurrList curr
										ON ert.wCurrCode = curr.wCurr
								FOR XML RAW('TransferModelDtl'), TYPE
							),
							(
								SELECT DtlID = '2',
									   wStoreType = 'STORE_C'
								FOR XML RAW('ChipTranDtl'), TYPE
							)
						FOR XML PATH('DataSet')
					);

					PRINT @sXMLStr;

					INSERT INTO @Result
					(
						TranID,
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
						wPrtPage				
					)
					EXEC RollsMary.spa.SetTransferCentre @sXMLStr,
											   'N',
											   '',
											   'Y',
											   @sGuid OUTPUT,
											   @pErrCode OUTPUT,
											   @pErrMsg OUTPUT;

					IF @pErrCode != 0
					BEGIN
						RAISERROR(@pErrMsg, 16, 1);
					END;   
					
					UPDATE @Result SET wGuid = @sGuid

					DECLARE @RefundXml XML = (
						SELECT(SELECT sctr.RowID,
                               sctr.wRefNo,
                               sctr.wRefRID,
                               sctr.wInAgentCodeIn,
                               sctr.wOutAgentCodeIn,
                               sctr.wCurrCode,
                               sctr.wAmount,
                               sctr.wType,
                               sctr.wRemark,
                               wStatus = 'C',
                               wTransferGUID = @sGuid,
                               sctr.wCrtBy,
                               sctr.wCrtDt,
                               wUpdBy = @pUpdBy,
                               wUpdDt = @sNow,
							   RecordState = 'U'
						FROM #sCashTransferRefund sctr 
						FOR XML RAW('Record'), TYPE) 
						FOR XML PATH('DataSet')
					)				
					
					--SELECT @RefundXml		   
					EXEC spa.SetCashTransferRefund @pXML = @RefundXml,                 -- xml
					                               @pMainCompNo = @pMainCompNo,             -- int
					                               @pReturnResultSet = 'N',       -- char(1)
					                               @pNonceToken = '',            -- varchar(64)
					                               @pErrCode = @pErrCode OUTPUT, -- int
					                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					
					IF @pErrCode != 0
					BEGIN
						RAISERROR(@pErrMsg, 16, 1);
					END;    


            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            -- Return RowID affected
            IF @pReturnResultSet = 'Y'
                BEGIN
                    SELECT  *
                    FROM    @Result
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
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
            
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
            
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate != 0
                        ROLLBACK;
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo,
                        @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT,
                        @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;

        END CATCH;
    
        IF OBJECT_ID('tempdb..#sCashTransferRefund') IS NOT NULL
            DROP TABLE #sCashTransferRefund;		
    END;








GO
