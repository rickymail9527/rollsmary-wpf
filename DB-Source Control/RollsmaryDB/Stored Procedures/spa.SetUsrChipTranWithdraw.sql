SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/**** Withdraw UsrChipTran ****/
CREATE PROCEDURE [spa].[SetUsrChipTranWithdraw] (
	 @pXML XML,
	 @pUsrRid BIGINT,
	 @pMainCompNo INT,
	 @pMainCageCodeIn VARCHAR(14),
	 @pMainCounter VARCHAR(2),
	 @pUpdBy BIGINT,
	 @pAuthBy BIGINT,
	 @pTryRun CHAR(1) = 'Y',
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
			 --wGuid VARCHAR(30)
			);
		--SELECT
		--	*
		--FROM
		--	@Result;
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
			@dAgentCodeIn AS VARCHAR(14),
			@sChipTranNewXML XML,  --TranLog
			@sChipTranOrgXML XML,
			@sTTLCR DECIMAL,
			@sTTLCS DECIMAL,
			@sTTLAmt DECIMAL;

		DECLARE	@sReturnRowID TABLE ( RowID BIGINT );

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	    --  eUsrChipTran
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY wCurDateTime ),
			*
		INTO
			#sDataSet_SetUsrChipTranWithdraw
		FROM
			OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDate DATE, wCurDateTime DATETIME2, wShift CHAR(1), wOrgDate DATETIME2, wCounter VARCHAR(2), wTranType VARCHAR(2), 
            wUsrRid BIGINT, wAgentCodeIn VARCHAR(14), wDepositor NVARCHAR(50), wCashChip NUMERIC, wTotalAmount NUMERIC, wType CHAR(1), wSysRemark NVARCHAR(1500), wRemark NVARCHAR(1500), 
            wStatus CHAR(1), wTotSetAmt_Cash NUMERIC, wPeriodCodeIn VARCHAR(14), wGuid VARCHAR(30), wUpdBy BIGINT, wUpdDt DATETIME2, wGrpTotAmt_Cash NUMERIC, 
            wAuthBy BIGINT, wCurrCode VARCHAR(3), wFxRate NUMERIC, wLocGrpTotAmt_Cash NUMERIC, wLineGrp NVARCHAR(10)
	    );  
	    	
		SELECT
			@sTTLCS = ISNULL(SUM(euct.wCashChip), 0)
		FROM
			dbo.eUsrChipTran AS euct
			INNER JOIN #sDataSet_SetUsrChipTranWithdraw AS sdssuct ON sdssuct.wCurrCode = euct.wCurrCode
		WHERE
			euct.wTranType = 'CS'
			AND euct.wUsrRid = @pUsrRid
			AND euct.wStatus = 'O';
		SELECT
			@sTTLCR = ISNULL(SUM(euct.wCashChip), 0)
		FROM
			dbo.eUsrChipTran AS euct
			INNER JOIN #sDataSet_SetUsrChipTranWithdraw AS sdssuct ON sdssuct.wCurrCode = euct.wCurrCode
		WHERE
			euct.wTranType = 'CR'
			AND euct.wUsrRid = @pUsrRid
			AND euct.wStatus = 'O';
		SET @sTTLAmt = @sTTLCS - @sTTLCR;

		--PRINT @sTTLCS;
		--PRINT @sTTLCR;
		--PRINT @sTTLAmt;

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

		BEGIN TRY			
				
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			IF (
				 SELECT
					( @sTTLAmt - ISNULL(SUM(sdssuct.wCashChip), 0) )
				 FROM
					#sDataSet_SetUsrChipTranWithdraw AS sdssuct
				 WHERE
					sdssuct.wTranType = 'CR'
					AND sdssuct.wUsrRid = @pUsrRid
			   ) < 0
				BEGIN
					SET @pErrCode = '999';
					SET @pErrMsg = N'The withdraw amount is excessed the existing balance';
					RAISERROR (@pErrMsg, 16, 1);
				END;
	
			IF @pErrCode = 0
				BEGIN       
					SET @sGuid = dbo.fnGetGuid(@pMainCompNo, 'EMI');

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (
									 SELECT
										(
										  SELECT
											wMainCompNo = @pMainCompNo,
											wCompNo = sdssuct.wCompNo,
											wMainCageCodeIn = @pMainCageCodeIn,
											wCageCodeIn = sdssuct.wCageCodeIn,
											wMainCounter = @pMainCounter,
											wCounter = sdssuct.wCounter,
											wUpdBy = @pUpdBy,
											wAuthBy = @pAuthBy,
											wDepositor = mu.wCName,
											wCustomerRid = 0,
											wIDNo = '',
											wFuncCd = 'spa.SetUsrChipTranWithdraw',
											wAgentCodeIn = sdssuct.wAgentCodeIn,
											wCanVoid = 'Y'
										  FROM
											#sDataSet_SetUsrChipTranWithdraw AS sdssuct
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
											wCounter = sdssuct2.wCounter,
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
											#sDataSet_SetUsrChipTranWithdraw AS sdssuct2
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
											wCompNo = sdssuct2.wCompNo, -- @pMainCompNo,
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
											#sDataSet_SetUsrChipTranWithdraw AS sdssuct2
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
											DtlID = '2',
											wStoreType = 'WIN'
										FOR
										  XML RAW('ChipTranDtl'),
											  TYPE
										)
								   FOR
									 XML PATH('DataSet')
								   );

					--PRINT @sXMLStr;

					INSERT	INTO @Result
							EXEC [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
					   
					
					IF @pErrCode != 0
						BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END;

					IF @pTryRun = 'N'
						BEGIN

							--SELECT @pXML, @sGuid, @pMainCompNo;

							--DECLARE @pXMLStr NVARCHAR(MAX) = CAST(@pXML AS NVARCHAR(MAX)); PRINT @pXMLStr; 

							EXEC spa.SetUsrChipTran @pXML, 'I', @sGuid, @pMainCompNo, '', 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT;

							--SELECT @pErrCode AS errCode, @pErrMsg AS errMsg;
							
							--IF @pErrCode != 0
							--	BEGIN
							--		RAISERROR (@pErrMsg, 16, 1);
							--	END;
							
						END; 
				END;

			SELECT
				*
			FROM
				@Result;

			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;			
			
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
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
				-- transaction created within this sp
					ROLLBACK;
				END;
	        
	        -- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;

		IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
			DROP TABLE #sCurrList;
	
	END;




GO
