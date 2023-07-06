SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/**** Withdraw UsrChipTran ****/
CREATE PROCEDURE [apiSet].[EMI_SetUsrChipTranWithdraw] (
	 @pXML XML,
	 @pTxToken VARCHAR(200),
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
	BEGIN
		SET NOCOUNT ON;
		--SET FMTONLY OFF;

		DECLARE	@Result AS TABLE (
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
			 wPrtPage INT
			);
        
		DECLARE	@sSetUsrChipTranResult AS TABLE (
			 RowID BIGINT,
			 wCompNo INT,
			 wCageCodeIn VARCHAR(14),
			 wDate DATE,
			 wCurDateTime DATETIME2,
			 wShift CHAR(1),
			 wOrgDate DATETIME2,
			 wCounter VARCHAR(2),
			 wTranType VARCHAR(2),
			 wUsrRid BIGINT,
			 wAgentCodeIn VARCHAR(14),
			 wDepositor NVARCHAR(50),
			 wCashChip NUMERIC,
			 wTotalAmount NUMERIC,
			 wType CHAR(1),
			 wSysRemark NVARCHAR(1500),
			 wRemark NVARCHAR(1500),
			 wStatus CHAR(1),
			 wTotSetAmt_Cash NUMERIC,
			 wPeriodCodeIn VARCHAR(14),
			 wGuid VARCHAR(30),
			 wUpdBy BIGINT,
			 wUpdDt DATETIME2,
			 wGrpTotAmt_Cash NUMERIC,
			 wAuthBy BIGINT,
			 wCurrCode VARCHAR(3),
			 wFxRate NUMERIC,
			 wLocGrpTotAmt_Cash NUMERIC,
			 wLineGrp NVARCHAR(10),
			 wActualAmount NUMERIC(18, 4)
			);

   --     SELECT
			--	*
			--FROM
			--	@sSetUsrChipTranResult;
			--RETURN;

		DECLARE
			@sGuid VARCHAR(30),
			@sXMLStr NVARCHAR(MAX) = '',
			@sNow DATETIME2 = dbo.fnUTC8Now(),
			@sThisTableName VARCHAR(50) = 'eUsrChipTran', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@sDocHandle INT,
			@dXmlRowId BIGINT,
			@dAgentLineGrp AS NVARCHAR(10),
			@sAgentCodeIn AS VARCHAR(14),
			@sChipTranNewXML XML,  --TranLog
			@sChipTranOrgXML XML,
			@sTTLCR DECIMAL,
			@sTTLCS DECIMAL,
			@sTTLAmt DECIMAL,
			@sUsrRid BIGINT = 0,
			@sMainCompNo INT = 95,
			@sCageCodeIn VARCHAR(14) = '9500000001',
			@sCounter VARCHAR(2) = '1',
			@sUpdBy INT;

		DECLARE	@sReturnRowID TABLE ( RowID BIGINT );

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';

		SELECT
			@sAgentCodeIn = mst.wValue
		FROM
			dbo.mSysTable AS mst
		WHERE
			mst.wItemCode = 'AGENTFORUSR';

		SELECT
			@sUpdBy = mst.wValue
		FROM
			dbo.mSysTable AS mst
		WHERE
			mst.wItemCode = 'SYSTEM_USER_RID';

		EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	    --  eUsrChipTran
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY pCardNo ),
			*
		INTO
			#DataSet_PerformExpense
		FROM
			OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			pCardNo VARCHAR(50), pAmount NUMERIC(18,4), pCurrCode VARCHAR(3), pTxToken VARCHAR(200), pCompany NVARCHAR(200), pShop NVARCHAR(200)
	    );

        --SELECT * FROM #DataSet_PerformExpense AS dspe;

		INSERT	INTO @sSetUsrChipTranResult
				( RowID,
				  wCompNo,
				  wCageCodeIn,
				  wDate,
				  wCurDateTime,
				  wShift,
				  wOrgDate,
				  wCounter,
				  wTranType,
				  wUsrRid,
				  wAgentCodeIn,
				  wDepositor,
				  wCashChip,
				  wTotalAmount,
				  wType,
				  wSysRemark,
				  wRemark,
				  wStatus,
				  wTotSetAmt_Cash,
				  wPeriodCodeIn,
				  wGuid,
				  wUpdBy,
				  wUpdDt,
				  wGrpTotAmt_Cash,
				  wAuthBy,
				  wCurrCode,
				  wFxRate,
				  wLocGrpTotAmt_Cash,
				  wLineGrp,
				  wActualAmount )
		SELECT
			0, -- RowID - bigint
			@sMainCompNo, -- wCompNo - int
			@sCageCodeIn, -- wCageCodeIn - varchar(14)
			CAST(@sNow AS DATE), -- wDate - date
			@sNow, -- wCurDateTime - datetime2
			'', -- wShift - char(1)
			@sNow, -- wOrgDate - datetime2
			@sCounter, -- wCounter - varchar(2)
			'CR', -- wTranType - varchar(2)
			0, -- wUsrRid - bigint
			@sAgentCodeIn, -- wAgentCodeIn - varchar(14)
			N'', -- wDepositor - nvarchar(50)
			dspe.pAmount, -- wCashChip - numeric
			dspe.pAmount, -- wTotalAmount - numeric
			'B', -- wType - char(1)
			N'用戶於' + dspe.pCompany + ' ' + dspe.pShop + N' 消費 ' + dspe.pCurrCode + ' ' + CAST(dspe.pAmount AS VARCHAR(20)), -- wSysRemark - nvarchar(1500)
			N'用戶於' + dspe.pCompany + ' ' + dspe.pShop + N' 消費 ' + dspe.pCurrCode + ' ' + CAST(dspe.pAmount AS VARCHAR(20)), -- wRemark - nvarchar(1500)
			'O', -- wStatus - char(1)
			0, -- wTotSetAmt_Cash - numeric
			'', -- wPeriodCodeIn - varchar(14)
			'', -- wGuid - varchar(30)
			@sUpdBy, -- wUpdBy - bigint
			@sNow, -- wUpdDt - datetime2
			0, -- wGrpTotAmt_Cash - numeric
			@sUpdBy, -- wAuthBy - bigint
			dspe.pCurrCode, -- wCurrCode - varchar(3)
			0, -- wFxRate - numeric
			0, -- wLocGrpTotAmt_Cash - numeric
			N'',  -- wLineGrp - nvarchar(10)
			dspe.pAmount
		FROM
			#DataSet_PerformExpense AS dspe;


		SELECT
			@sUsrRid = muc.wUsrRid
		FROM
			dbo.mUsrCard AS muc
			INNER JOIN #DataSet_PerformExpense AS dspe ON dspe.pCardNo = muc.wBTMCardNo
		WHERE
			muc.wStatus = 'A';

		BEGIN TRY			
				
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			IF ISNULL(@sUsrRid, 0) = 0
				BEGIN
					SET @pErrCode = '5';
					SET @pErrMsg = N'Invalid Card';
					RAISERROR (@pErrMsg, 16, 1);
				END;

			UPDATE
				sdssuct
			SET	
				sdssuct.wUsrRid = @sUsrRid
			FROM
				@sSetUsrChipTranResult AS sdssuct;
	    	
			SELECT
				@sTTLCS = ISNULL(SUM(euct.wCashChip), 0)
			FROM
				dbo.eUsrChipTran AS euct
				INNER JOIN @sSetUsrChipTranResult AS sdssuct ON sdssuct.wCurrCode = euct.wCurrCode
			WHERE
				euct.wTranType = 'CS'
				AND euct.wUsrRid = sdssuct.wUsrRid
				AND euct.wStatus = 'O';
			SELECT
				@sTTLCR = ISNULL(SUM(euct.wCashChip), 0)
			FROM
				dbo.eUsrChipTran AS euct
				INNER JOIN @sSetUsrChipTranResult AS sdssuct ON sdssuct.wCurrCode = euct.wCurrCode
			WHERE
				euct.wTranType = 'CR'
				AND euct.wUsrRid = sdssuct.wUsrRid
				AND euct.wStatus = 'O';
			SET @sTTLAmt = @sTTLCS - @sTTLCR;

			PRINT @sTTLCS;
			PRINT @sTTLCR;
			PRINT @sTTLAmt;	

			CREATE TABLE #sCurrList (
				 wCurr VARCHAR(3),
				 wCName NVARCHAR(20),
				 wEName NVARCHAR(20),
				 wFxRate NUMERIC(12, 6) DEFAULT 0,
				 wFxRateDivide NUMERIC(12, 6) DEFAULT 0,
				 wToCurr VARCHAR(3)
				);

			INSERT	INTO #sCurrList
					( wCurr,
					  wCName,
					  wEName,
					  wFxRate,
					  wFxRateDivide,
					  wToCurr )
					EXEC dbo.spqGetCurrList '', 'HKD', '', '';		

			IF (
				 SELECT
					( @sTTLAmt - ISNULL(SUM(sdssuct.wCashChip), 0) )
				 FROM
					@sSetUsrChipTranResult AS sdssuct
				 WHERE
					sdssuct.wTranType = 'CR'
					AND sdssuct.wUsrRid = @sUsrRid
			   ) < 0
				BEGIN
					SET @pErrCode = '999';
					SET @pErrMsg = N'The withdraw amount is excessed the existing balance';
					RAISERROR (@pErrMsg, 16, 1);
				END;

				        --SELECT * FROM @sSetUsrChipTranResult AS ssuctr;    
	
			IF @pErrCode = 0
				BEGIN       
					SET @sGuid = dbo.fnGetGuid(@sMainCompNo, 'EMI');

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (
									 SELECT
										(
										  SELECT
											wMainCompNo = @sMainCompNo,
											wCompNo = sdssuct.wCompNo,
											wMainCageCodeIn = sdssuct.wCageCodeIn,
											wCageCodeIn = sdssuct.wCageCodeIn,
											wMainCounter = sdssuct.wCounter,
											wCounter = sdssuct.wCounter,
											wUpdBy = @sUpdBy,
											wAuthBy = @sUpdBy,
											wDepositor = mu.wCName,
											wCustomerRid = 0,
											wIDNo = '',
											wFuncCd = 'spa.SetUsrChipTranWithdraw',
											wAgentCodeIn = sdssuct.wAgentCodeIn,
											wCanVoid = 'Y'
										  FROM
											@sSetUsrChipTranResult AS sdssuct
											INNER JOIN dbo.mUsr AS mu ON mu.RowID = sdssuct.wUsrRid
										 -- WHERE
											--sdssuct2.RowID = @pRowID
										FOR
										  XML RAW('TransferModel'),
											  TYPE
										),
										(
										  SELECT
											RunData = 'Y',
											TranID = '1',
											DtlID = '1',
											wTranSeq = '1',
											RowID = 0,
											wAgentCodeIn = sdssuct2.wAgentCodeIn,
											wTransferTranType = 'FROM',
											wTransferType = 'CHIP',
											wType = 'B',
											wCompNo = 0,
											wCageCodeIn = '',
											wCounter = '',
											wAmount = CEILING(sdssuct2.wCashChip),
											wCurrCode = sdssuct2.wCurrCode, --sdssuct2.wFromCurrCode,
											wFxRate = 1 --sdssuct2.wFromFxRate	 -- sdssuct2.wTrasferredAmt / sdssuct2.wAmount
											,
											wFxRateToHKD = curr.wFxRate,
											wRefNo = '',
											wRemark = sdssuct2.wRemark,
											wSysRemark = sdssuct2.wSysRemark --CONCAT(N'員工存卡 ', N' 提取 ', ma.wAgentCode_Display, ' ', sdssuct2.wCurrCode, ' ',
																--FORMAT(FLOOR(sdssuct2.wCashChip) / 10000, '#,##0.######'), N'萬')
										  FROM
											@sSetUsrChipTranResult AS sdssuct2
											INNER JOIN dbo.mAgent ma ON sdssuct2.wAgentCodeIn = ma.wAgentCodeIn
											INNER JOIN dbo.mUsr AS mu2 ON mu2.RowID = sdssuct2.wUsrRid
											INNER JOIN #sCurrList curr ON sdssuct2.wCurrCode = curr.wCurr
										 -- WHERE
											--sdssuct2.RowID = @pRowID
										FOR
										  XML RAW('TransferModelDtl'),
											  TYPE
										),
										(
										  SELECT
											DtlID = '1',
											wStoreType = 'WIN'
										FOR
										  XML RAW('ChipTranDtl'),
											  TYPE
										),
										(
										  SELECT
											RunData = 'Y',
											TranID = '1',
											DtlID = '2',
											wTranSeq = '2',
											RowID = 0,
											wAgentCodeIn = sdssuct2.wAgentCodeIn,
											wTransferTranType = 'TO',
											wTransferType = 'CASH',
											wType = 'CASH',
											wCompNo = sdssuct2.wCompNo, -- @sMainCompNo,
											wCageCodeIn = sdssuct2.wCageCodeIn,
											wCounter = sdssuct2.wCounter,
											wAmount = CEILING(sdssuct2.wCashChip),
											wCurrCode = sdssuct2.wCurrCode,
											wFxRate = 1,
											wFxRateToHKD = curr.wFxRate,
											wRefNo = '',
											wRemark = sdssuct2.wRemark,
											wSysRemark = sdssuct2.wSysRemark --CONCAT(N'員工存卡 ', N' 提取 ', ma.wAgentCode_Display, ' ', sdssuct2.wCurrCode, ' ',
																--FORMAT(FLOOR(sdssuct2.wCashChip) / 10000, '#,##0.######'), N'萬')
										  FROM
											@sSetUsrChipTranResult AS sdssuct2
											INNER JOIN dbo.mAgent ma ON sdssuct2.wAgentCodeIn = ma.wAgentCodeIn
											INNER JOIN dbo.mUsr AS mu2 ON mu2.RowID = sdssuct2.wUsrRid
											INNER JOIN #sCurrList curr ON sdssuct2.wCurrCode = curr.wCurr
										 -- WHEREP
											--sdssuct2.RowID = @pRowID
										FOR
										  XML RAW('TransferModelDtl'),
											  TYPE
										),
										(
										  SELECT
											DtlID = '2',
											wStoreType = 'WIN_N'
										FOR
										  XML RAW('ChipTranDtl'),
											  TYPE
										)
								   FOR
									 XML PATH('DataSet')
								   );

					--SELECT @sXMLStr;

					INSERT	INTO @Result
							( TranID,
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
							  wPrtPage )					
							EXEC spa.SetTransferCentre @sXMLStr, 'N', '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

                    --SELECT * FROM @Result AS r;
					   
					
					IF @pErrCode != 0
						BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END;

					SET @sXMLStr = (
									 SELECT
										*
									 FROM
										@sSetUsrChipTranResult AS ssuctr
								   FOR
									 XML RAW('Record'),
										 ROOT('DataSet')
								   );

					EXEC spa.SetUsrChipTran @sXMLStr, 'I', @sGuid, @sMainCompNo, '', 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT; 

					IF @pErrCode != 0
						BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END;

					SET @sXMLStr = (
									 SELECT
										RowID = 0,
										wCurDateTime = @sNow,
										wApiName = 'EMI/V1/PerformExpense',
										wCheckKey = CASE WHEN ISNULL(@pTxToken, '') = '' THEN CAST(euct.RowID AS VARCHAR(200))
														 ELSE @pTxToken
													END,
										wGuid = @sGuid
									 FROM
										dbo.eUsrChipTran AS euct
									 WHERE
										euct.wGuid = @sGuid
								   FOR
									 XML RAW('Record'),
										 ROOT('DataSet')
								   );

					INSERT	INTO @sReturnRowID
							EXEC spa.SetApiReceiveTran @sXMLStr, 'I', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
					IF ( @pErrCode != 0 )
						BEGIN
							RAISERROR (@pErrMsg, 16, 1);     
						END;
						    
				END;
			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;

			SELECT
				*
			FROM
				dbo.eUsrChipTran AS euct
			WHERE
				euct.wGuid = @sGuid;
			RETURN;
			
		END TRY
		BEGIN CATCH
			DECLARE
				@sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000);
	        
			SELECT
				@sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID);
			
			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;

			IF ( @sCatchErrorMessage = @pErrMsg )
				BEGIN
					SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
				END;
			ELSE
				BEGIN
					SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);   
				END;
			
			
			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
				-- transaction created within this sp
					ROLLBACK;
				END;
	        
	        -- Write Log
			EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;

		IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
			DROP TABLE #sCurrList;
	
	END;





GO
