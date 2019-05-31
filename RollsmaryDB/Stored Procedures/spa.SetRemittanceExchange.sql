SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****154- eRemittanceTran ****/
CREATE PROCEDURE [spa].[SetRemittanceExchange] (
	 /*

		版面：其他-> 匯款管理
		Restult Same as Transfer Centre
			
		DECLARE @pErrCode INT = 0  ,
		@pErrMsg NVARCHAR(200) 

		exec spa.SetRemittanceExchange 10,10,30,1000000124,0,'Y',@pErrCode output,@pErrMsg output
		select @pErrCode,@pErrMsg
	  */
	 @pMainCompNo INT,
	 @pCompNo INT,
	 @pMainCageCodeIn VARCHAR(14),
	 @pMainCounter VARCHAR(2),
	 @pCageCodeIn VARCHAR(14),
	 @pRowID BIGINT,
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
			 wPrtPage INT,
			 wGuid VARCHAR(30)
			);
		--SELECT * FROM  @Result	RETURN
        

		DECLARE
			@sThisTableName VARCHAR(50) = 'eRemittanceTran', -- For RowID
			@sBeginTranCount INT = 0,
			@sGuid VARCHAR(30),
			@sXMLStr NVARCHAR(MAX) = '',
			@sNow DATETIME2 = dbo.fnUTC8Now();

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';	          
	    
		CREATE TABLE #sCurrList (
			 wCurr VARCHAR(3),
			 wCName NVARCHAR(20),
			 wEName NVARCHAR(20),
			 wFxRate NUMERIC(12, 6) DEFAULT 0,
			 wFxRateDivide NUMERIC(12, 6) DEFAULT 0,
			 wToCurr VARCHAR(3)
			);

		CREATE TABLE #sDeptNotificationRtn (
			 RowID BIGINT,
			 wFunctionCd VARCHAR(50),
			 wCompNo INT,
			 wToCompNo VARCHAR(100),
			 wAgentCodeIn VARCHAR(14),
			 wRefNo VARCHAR(50),
			 wRefRid BIGINT,
			 wRefTable VARCHAR(50),
			 wFmDeptRid BIGINT,
			 wToDeptRid BIGINT,
			 wStatus CHAR(1),
			 wData NVARCHAR(MAX),
			 wCurDateTime DATETIME2,
			 wUpdDt DATETIME2,
			 wUpdBy BIGINT,
			 wCreateBy BIGINT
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

			--Checking
			IF (
				 SELECT
					wExchangeStatus
				 FROM
					dbo.eRemittanceTran
				 WHERE
					RowID = @pRowID
			   ) = 'Y'
				BEGIN
					SET @pErrCode = '550';
					SET @pErrMsg = N'交易已完成,請檢查數據!';
				--RAISERROR (@pErrMsg, 16, 1); 
				END;

			--Checking
		 -- IF (
			--  SELECT
			--	COUNT(*)
			--  FROM
			--	eRemittanceTran
			--  WHERE
			--	RowID = @pRowID
			--	AND wFromCurrCode = wToCurrCode
			--) = 1
			-- BEGIN
			--	SET @pErrCode = '551';
			--	SET @pErrMsg = N'相同貨幣不能匯款!';
			--	--RAISERROR (@pErrMsg, 16, 1); 
			-- END;

			----------------------------------------------------------------------------------------------
				
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
	
			IF @pErrCode = 0
				BEGIN       
					SET @sGuid = dbo.fnGetGuid(@pMainCompNo, 'ERT');

					SET @sXMLStr = '';
																																																																											
					SET @sXMLStr = (
									 SELECT
										(
										  SELECT
											wMainCompNo = @pMainCompNo,
											wMainCageCodeIn = @pMainCageCodeIn,
											wMainCounter = @pMainCounter,
											wCompNo = @pCompNo,
											wCageCodeIn = @pCageCodeIn,
											wCounter = '1',
											wUpdBy = @pUpdBy,
											wAuthBy = @pAuthBy,
											wDepositor = ma.wCName,
											wCustomerRid = 0,
											wIDNo = '',
											wFuncCd = 'spa.SetRemittanceExchange',
											wAgentCodeIn = ert.wAgentCodeIn
										  FROM
											dbo.eRemittanceTran ert
											INNER JOIN dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
										  WHERE
											ert.RowID = @pRowID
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
											wAgentCodeIn = CASE	WHEN ert.wTranType = 'CS' THEN ert.wStore
																ELSE ert.wAgentCodeIn
														   END,
											wTransferTranType = 'FROM',
											wTransferType = 'CHIP',
											wType = 'B',
											wCompNo = 0, --ert.wCompNo,
											wCageCodeIn = '', -- ert.wCageCodeIn,
											wCounter = '1',
											wAmount = FLOOR(ert.wTrasferredAmt),
											wCurrCode = ert.wToCurrCode, --ert.wFromCurrCode,
											wFxRate = 1 --ert.wFromFxRate	 -- ert.wTrasferredAmt / ert.wAmount
											,
											wFxRateToHKD = curr.wFxRate,
											wRefNo = ert.wRefNo,
											wRemark = ert.wRemark,
											wSysRemark = CONCAT(N'匯款交易 ', N' 提取 ', ma2.wAgentCode_Display, ' ', ert.wToCurrCode, ' ',
																FORMAT(FLOOR(ert.wTrasferredAmt) / 10000, '#,##0.######'), N' 存入 ', ma.wAgentCode_Display, ' ',
																ert.wToCurrCode, ' ', FORMAT(FLOOR(ert.wTrasferredAmt) / 10000, '#,##0.######'))
										  FROM
											dbo.eRemittanceTran ert
											INNER JOIN dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
											INNER JOIN dbo.mAgent ma2 ON ert.wStore = ma2.wAgentCodeIn
											INNER JOIN #sCurrList curr ON ert.wToCurrCode = curr.wCurr
										  WHERE
											ert.RowID = @pRowID
										FOR
										  XML RAW('TransferModelDtl'),
											  TYPE
										),
										(
										  SELECT
											DtlID = '1',
											wStoreType = 'STORE_C'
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
											wAgentCodeIn = CASE	WHEN ert.wTranType = 'CR' THEN ert.wStore
																ELSE ert.wAgentCodeIn
														   END,
											wTransferTranType = 'TO',
											wTransferType = 'CHIP',
											wType = 'B',
											wCompNo = @pCompNo,
											wCageCodeIn = @pCageCodeIn,
											wCounter = '1',
											wAmount = FLOOR(ert.wTrasferredAmt),
											wCurrCode = ert.wToCurrCode,
											wFxRate = 1,
											wFxRateToHKD = curr.wFxRate,
											wRefNo = ert.wRefNo,
											wRemark = ert.wRemark,
											wSysRemark = CONCAT(N'匯款交易 ', N' 提取 ', ma2.wAgentCode_Display, ' ', ert.wToCurrCode, ' ',
																FORMAT(FLOOR(ert.wTrasferredAmt) / 10000, '#,##0.######'), N' 存入 ', ma.wAgentCode_Display, ' ',
																ert.wToCurrCode, ' ', FORMAT(FLOOR(ert.wTrasferredAmt) / 10000, '#,##0.######'))
										  FROM
											dbo.eRemittanceTran ert
											INNER JOIN dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
											INNER JOIN dbo.mAgent ma2 ON ert.wStore = ma2.wAgentCodeIn
											INNER JOIN #sCurrList curr ON ert.wToCurrCode = curr.wCurr
										  WHERE
											ert.RowID = @pRowID
										FOR
										  XML RAW('TransferModelDtl'),
											  TYPE
										),
										(
										  SELECT
											DtlID = '2',
											wStoreType = 'STORE_C'
										FOR
										  XML RAW('ChipTranDtl'),
											  TYPE
										)
								   FOR
									 XML PATH('DataSet')
								   );

					PRINT @sXMLStr;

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
							EXEC spa.SetTransferCentre @sXMLStr, @pTryRun, '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
					   
					
					IF @pErrCode != 0
						BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END;

					IF @pTryRun = 'N'
						BEGIN

							DECLARE
								@sAgentCodeIn VARCHAR(14),
								@sRefNo VARCHAR(50),
								@pToCompNo VARCHAR(100);

							SET @pToCompNo = (
											   SELECT DISTINCT
												CAST(edn.wCompNo AS VARCHAR(100)) + ',' AS 'data()'
											   FROM
												dbo.eDeptNotification AS edn
											   WHERE
												edn.wRefRid = @pRowID
												AND edn.wFunctionCd = 'REMITTANCETRAN_EXLST'
											 FOR
											   XML PATH('')
											 );
							SET @pToCompNo = SUBSTRING(@pToCompNo, 1, LEN(@pToCompNo) - 1);
						
							UPDATE
								dbo.eRemittanceTran
							SET	
								wGuid = @sGuid,
								wExchangeStatus = 'Y',
								@sAgentCodeIn = wAgentCodeIn,
								@sRefNo = wRefNo
							WHERE
								RowID = @pRowID;

							UPDATE
								@Result
							SET	
								wGuid = @sGuid;

							DECLARE	@sDeptNotXML XML = (
														 SELECT
															RowID = 0,
															wFunctionCd = 'REMITTANCETRANLST',
															wCompNo = @pCompNo,
															wToCompNo = @pToCompNo,
															wAgentCodeIn = @sAgentCodeIn,
															wRefNo = @sRefNo,
															wRefRid = @pRowID,
															wRefTable = 'eRemittanceTran',
															wFmDeptRid = 0,
															wToDeptRid = 0,
															wStatus = 'O',
															wData = N'交易完成',
															wCurDateTime = @sNow,
															wUpdDt = @sNow,
															wUpdBy = @pUpdBy,
															wCreateBy = @pUpdBy
													   FOR
														 XML RAW('Record'),
															 ROOT('DataSet')
													   );
					   --PRINT CAST(@sDeptNotXML AS NVARCHAR(max));

							INSERT	INTO #sDeptNotificationRtn
									EXEC spa.SetDeptNotification @sDeptNotXML, -- xml
										'I', -- char(1)
										@pMainCompNo, -- int
										'', -- varchar(64)
										@pErrCode OUTPUT, -- int
										@pErrMsg OUTPUT; -- nvarchar(200)	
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
				@Result;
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
		IF OBJECT_ID('tempdb..#sDeptNotificationRtn') IS NOT NULL
			DROP TABLE #sDeptNotificationRtn;
	
	END;

GO
