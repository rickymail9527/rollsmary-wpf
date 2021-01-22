-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SetUsrCapital]
	-- Add the parameters for the stored procedure here
	@pXML XML,
	@pMainCompNo INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter VARCHAR(2),
	@pUsrRid BIGINT,
	@pRequestRid BIGINT,
	@pTranType VARCHAR(2),
	@pRemark NVARCHAR(MAX),
	@pSysRemark NVARCHAR(MAX),
	@pUpdBy BIGINT,
	@pAuthBy BIGINT,
	@pTryRun CHAR(1) = 'Y',
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
AS
	BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
		SET NOCOUNT ON;
        --SET FMTONLY OFF;

		SET @pRequestRid = ISNULL(@pRequestRid, 0);
		SET @pTranType = ISNULL(@pTranType, '');
		SET @pRemark = ISNULL(@pRemark, '');
		SET @pSysRemark = ISNULL(@pSysRemark, '');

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
			 wGuid VARCHAR(30),
			 wPrtPage INT
			);

   --         SELECT
			--	*
			--FROM
			--	@Result;
			--RETURN;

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

		CREATE TABLE #TmpCapitalLst (
			 TranID INT IDENTITY,
			 RowID BIGINT PRIMARY KEY,
			 wRefNo VARCHAR(15),
			 wCompNo INT,
			 wCageCodeIn VARCHAR(14),
			 wCounter VARCHAR(2),
			 wAmount NUMERIC(18, 4),
			 wRtnAmt NUMERIC(18, 4) DEFAULT 0,
			 wNewRowID BIGINT
			);

		DECLARE
			@sThisTableName VARCHAR(50) = 'mUsrCapitalMapping', -- For RowID
			@sBeginTranCount INT = 0,
			@sGuid VARCHAR(30),
			@sDocHandle INT,
			@sXMLStr NVARCHAR(MAX) = '',
			@sNow DATETIME2 = dbo.fnUTC8Now(),
			@sAgentCodeIn VARCHAR(14),
			@sCapitalCount DECIMAL(18, 4) = 0,
			@sRtnM DECIMAL(18, 4),
			@sCompNo INT,
			@sCageCodeIn VARCHAR(14),
			@sCounter VARCHAR(2),
			@sLoopIndex INT = 1,
			@sRefNo VARCHAR(200) = '';

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

		SELECT
			*
		INTO
			#sTransferModel
		FROM
			OPENXML (@sDocHandle, 'DataSet/TransferModel', 1)
	WITH (
		wMainCompNo				INT
		,wMainCageCodeIn		VARCHAR(14)
		,wMainCounter			VARCHAR(2)
		,wCompNo				INT
		,wCageCodeIn			VARCHAR(14)
		,wCounter				VARCHAR(2)
		,wUpdBy					BIGINT
		,wAuthBy				BIGINT
		,wDepositor				NVARCHAR(50)
		,wCustomerRid			BIGINT
		,wIDNo					VARCHAR(30)
		,wFuncCd				VARCHAR(100)
		,wAgentCodeIn			VARCHAR (14)
		,wSearchOverSea			CHAR(1)
		,wRemark				NVARCHAR(500)
		,wSMSRemark				NVARCHAR(1500)
		,wCheckGuid				CHAR(1)
		,wRateBase				VARCHAR(1)		-- D | M
		,wType					VARCHAR(10)		-- C_TO_W | W_TO_C
		,wCanVoid				CHAR(1)
		,wWithStore				CHAR(1)
		,wWinFirst				CHAR(1)
		,wSelfTransfer			CHAR(1)
		,wDiffCurrRtnMRate		CHAR(1)
		,wHardCodeFlow1			CHAR(1)
    );

		SELECT TOP 1
			@sCompNo = stm.wCompNo,
			@sCageCodeIn = stm.wCageCodeIn,
			@sCounter = stm.wCounter
		FROM
			#sTransferModel AS stm;

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';	          

		BEGIN TRY		   

			----------------------------------------------------------------------------------------------
				
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
	
			IF @pErrCode = 0
				BEGIN   
					SET @sGuid = dbo.fnGetGuid(@pMainCompNo, 'EMI');

					IF @pTranType = 'CR'
						BEGIN
							SELECT
								@sAgentCodeIn = mst.wValue
							FROM
								dbo.mSysTable AS mst
							WHERE
								mst.wItemCode = 'AGENTFORUSR';

							SELECT
								eudwr.RowID,
								eudwr.wCompNo,
								eudwr.wCageCodeIn,
								eudwr.wCounter,
								eudwr.wTranType,
								eudwr.wUsrRid,
								eudwr.wRefNo,
								eudwr.wOrgDate,
								eudwr.wAmount,
								eudwr.wCurrCode,
								eudwr.wFxRate,
								eudwr.wRemark,
								eudwr.wStatus,
								eudwr.wIsVoid,
								eudwr.wCurDateTime,
								eudwr.wUpdBy,
								eudwr.wUpdDt
							INTO
								#sUsrRequest
							FROM
								dbo.eUsrDepositWithdrawRequest AS eudwr
							WHERE
								eudwr.RowID = @pRequestRid;

							SELECT
								@sRtnM = sur.wAmount,
								@sCompNo = sur.wCompNo
							FROM
								#sUsrRequest AS sur;

							INSERT	INTO #TmpCapitalLst
									( RowID,
									  wRefNo,
									  wCompNo,
									  wCageCodeIn,
									  wCounter,
									  wAmount,
									  wRtnAmt,
									  wNewRowID )
							SELECT
								ect.RowID,
								ect.wRefNo,
								ect.wCompNo,
								ect.wCageCodeIn,
								ect.wCounter,
								ect.wAmount,
								0,
								0
							FROM
								dbo.eCapitalTran AS ect
								INNER JOIN dbo.mUsrCapitalMapping AS mucm ON mucm.wCapitalTranRefNo = ect.wRefNo
								INNER JOIN #sUsrRequest AS sur ON sur.wCurrCode = ect.wCurrCode
							WHERE
								mucm.wUsrRid = @pUsrRid
								AND ect.wStatus = 'O'
							ORDER BY
								ect.wCurDateTime;
                            
							UPDATE
								#TmpCapitalLst
							SET	
								@sCapitalCount = @sCapitalCount + wAmount,
								wRtnAmt = CASE WHEN @sRtnM > @sCapitalCount THEN wAmount
											   ELSE @sRtnM - ( @sCapitalCount - wAmount )
										  END;

                                          --SELECT * FROM #TmpCapitalLst AS tcl;

							IF @sRtnM > (
										  SELECT
											ISNULL(SUM(wAmount), 0)
										  FROM
											#TmpCapitalLst AS tcl
										)
								BEGIN
									RAISERROR ('提款金額超過現有結餘', 16, 1);
								END;

							WHILE ( @sLoopIndex <= (
													 SELECT
														COUNT(*)
													 FROM
														#TmpCapitalLst AS tcl
													 WHERE
														tcl.wRtnAmt > 0
												   ) )
								BEGIN
									SET @sXMLStr = '';
																																																																											
									SET @sXMLStr = (
													 SELECT
														(
														  SELECT
															wMainCompNo = @pMainCompNo,
															wCompNo = @sCompNo,
															wMainCageCodeIn = @pMainCageCodeIn,
															wCageCodeIn = @sCageCodeIn,
															wMainCounter = @pMainCounter,
															wCounter = @sCounter,
															wUpdBy = @pUpdBy,
															wAuthBy = @pAuthBy,
															wDepositor = mu.wCName,
															wCustomerRid = 0,
															wIDNo = mu.wIDNo,
															wFuncCd = 'spa.SetUsrCapital',
															wAgentCodeIn = @sAgentCodeIn,
															wCanVoid = 'Y'
														  FROM
															dbo.mUsr AS mu
															--INNER JOIN #sUsrRequest AS sur ON sur.wUsrRid = mu.RowID
														  WHERE
															mu.RowID = @pUsrRid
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
															--wTranSeq = '1',
															RowID = 0,
															wAgentCodeIn = @sAgentCodeIn,
															wTransferTranType = 'FROM',
															wTransferType = 'CAPITAL',
															wType = 'M',
															wCompNo = tcl.wCompNo, --@sCompNo,
															wCageCodeIn = tcl.wCageCodeIn,
															wCounter = tcl.wCounter,
															wAmount = tcl.wRtnAmt,
															wCurrCode = sur.wCurrCode, --sdssuct2.wFromCurrCode,
															wFxRate = curr.wFxRate, --sdssuct2.wFromFxRate	 -- sdssuct2.wTrasferredAmt / sdssuct2.wAmount,
															wFxRateToHKD = curr.wFxRate,
															wRefNo = tcl.wRefNo,
															wRemark = @pRemark,
															wSysRemark = @pSysRemark --CONCAT(N'員工存卡 ', N' 提取 ', ma.wAgentCode_Display, ' ', sdssuct2.wCurrCode, ' ',
																--FORMAT(FLOOR(sdssuct2.wCashChip) / 10000, '#,##0.######'), N'萬')
														  FROM
															#sUsrRequest AS sur
															INNER JOIN #sCurrList curr ON sur.wCurrCode = curr.wCurr
															INNER JOIN #TmpCapitalLst AS tcl ON tcl.TranID = @sLoopIndex
															
										 -- WHERE
											--sdssuct2.RowID = @pRowID
														FOR
														  XML RAW('TransferModelDtl'),
															  TYPE
														),
														(
														  SELECT
															DtlID = '1',
															wDayIssueInterest = 18,
															wRate = 1.0000,
															wIOURid = 0,
															wMType = '',
															wTtlAmt = tcl.wAmount,
															wCustExternalRollDtlRowID = 0
														  FROM
															#sUsrRequest AS sur
															INNER JOIN #TmpCapitalLst AS tcl ON tcl.TranID = @sLoopIndex
														FOR
														  XML RAW('CapitalTranDtl'),
															  TYPE
														),
														(
														  SELECT
															RunData = 'Y',
															TranID = '1',
															DtlID = '2',
															--wTranSeq = '2',
															RowID = 0,
															wAgentCodeIn = @sAgentCodeIn,
															wTransferTranType = 'TO',
															wTransferType = 'CASH',
															wType = 'M',
															wCompNo = @sCompNo,
															wCageCodeIn = @sCageCodeIn,
															wCounter = @sCounter,
															wAmount = tcl.wRtnAmt,
															wCurrCode = sur.wCurrCode,
															wFxRate = curr.wFxRate,
															wFxRateToHKD = curr.wFxRate,
															wRefNo = '',
															wRemark = @pRemark,
															wSysRemark = @pSysRemark --CONCAT(N'員工存卡 ', N' 提取 ', ma.wAgentCode_Display, ' ', sdssuct2.wCurrCode, ' ',
																--FORMAT(FLOOR(sdssuct2.wCashChip) / 10000, '#,##0.######'), N'萬')
														  FROM
															#sUsrRequest AS sur
															INNER JOIN #sCurrList curr ON sur.wCurrCode = curr.wCurr
															INNER JOIN #TmpCapitalLst AS tcl ON tcl.TranID = @sLoopIndex
										 -- WHERE
											--sdssuct2.RowID = @pRowID
														FOR
														  XML RAW('TransferModelDtl'),
															  TYPE
														)
            --                                    ,
												--(
												--  SELECT
												--	DtlID = '2',
												--	wStoreType = 'WIN'
												--FOR
												--  XML RAW('ChipTranDtl'),
												--	  TYPE
												--)
												   FOR
													 XML PATH('DataSet')
												   );

									--PRINT @sXMLStr;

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
											EXEC [spa].[SetTransferCentre] @sXMLStr, @pTryRun, '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

									IF @pErrCode != 0
										BEGIN
											RAISERROR (@pErrMsg, 16, 1);
										END;

									SET @sLoopIndex = @sLoopIndex + 1;
								END;							

							IF @pTryRun = 'N'
								BEGIN
									IF (
										 SELECT
											COUNT(*)
										 FROM
											@Result AS r
											INNER JOIN dbo.eCapitalTran AS ect ON ect.RowID = r.RowID
											LEFT JOIN dbo.mUsrCapitalMapping AS mucm ON ect.wRefNo = mucm.wCapitalTranRefNo AND mucm.wIsVoid = 'N'
										 WHERE
											mucm.wCapitalTranRefNo IS NULL
									   ) > 0
										BEGIN
								
											INSERT	INTO dbo.mUsrCapitalMapping
													( wCapitalTranRefNo,
													  wUsrRid,
													  wUpdBy,
													  wUpdDt )
											SELECT
												ect.wRefNo,
												@pUsrRid,
												@pUpdBy,
												@sNow
											FROM
												@Result AS r
												INNER JOIN dbo.eCapitalTran AS ect ON ect.RowID = r.RowID
												LEFT JOIN dbo.mUsrCapitalMapping AS mucm ON ect.wRefNo = mucm.wCapitalTranRefNo AND mucm.wIsVoid = 'N'
											WHERE
												mucm.wCapitalTranRefNo IS NULL;
										END;

									SELECT
										ect.wRefNo
									INTO
										#sRefNoLst
									FROM
										dbo.eCapitalTran AS ect
									WHERE
										ect.wGuid = @sGuid;
									UPDATE
										r
									SET	
										@sRefNo = CASE @sRefNo
													WHEN '' THEN r.wRefNo
													ELSE ( @sRefNo + ',' + r.wRefNo )
												  END
									FROM
										#sRefNoLst AS r;

                                    -- Update request to Close
									UPDATE
										eudwr
									SET	
										eudwr.wRefNo = @sRefNo,
										eudwr.wStatus = 'C',
										eudwr.wUpdDt = @sNow,
										eudwr.wUpdBy = eudwr.wUpdBy
									FROM
										dbo.eUsrDepositWithdrawRequest AS eudwr
										INNER JOIN dbo.eCapitalTran AS ect ON ect.wGuid = @sGuid
									WHERE
										eudwr.RowID = @pRequestRid
										AND eudwr.wStatus = 'O';
								END;
						END;
					ELSE
						BEGIN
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
									EXEC [spa].[SetTransferCentre] @pXML, @pTryRun, '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

							IF @pErrCode != 0
								BEGIN
									RAISERROR (@pErrMsg, 16, 1);
								END;

							IF @pTryRun = 'N'
								BEGIN
									IF (
										 SELECT
											COUNT(*)
										 FROM
											@Result AS r
											INNER JOIN dbo.eCapitalTran AS ect ON ect.RowID = r.RowID
											LEFT JOIN dbo.mUsrCapitalMapping AS mucm ON ect.wRefNo = mucm.wCapitalTranRefNo AND mucm.wIsVoid = 'N'
										 WHERE
											mucm.wCapitalTranRefNo IS NULL
									   ) > 0
										BEGIN
								
											INSERT	INTO dbo.mUsrCapitalMapping
													( wCapitalTranRefNo,
													  wUsrRid,
													  wUpdBy,
													  wUpdDt )
											SELECT
												ect.wRefNo,
												@pUsrRid,
												@pUpdBy,
												@sNow
											FROM
												@Result AS r
												INNER JOIN dbo.eCapitalTran AS ect ON ect.RowID = r.RowID
												LEFT JOIN dbo.mUsrCapitalMapping AS mucm ON ect.wRefNo = mucm.wCapitalTranRefNo AND mucm.wIsVoid = 'N'
											WHERE
												mucm.wCapitalTranRefNo IS NULL;
										END;

									SELECT
										ect.wRefNo
									INTO
										#sRefNoLst2
									FROM
										dbo.eCapitalTran AS ect
									WHERE
										ect.wGuid = @sGuid;
									UPDATE
										r
									SET	
										@sRefNo = CASE @sRefNo
													WHEN '' THEN r.wRefNo
													ELSE ( @sRefNo + ',' + r.wRefNo )
												  END
									FROM
										#sRefNoLst2 AS r;

                            -- Update request to Close
									UPDATE
										eudwr
									SET	
										eudwr.wRefNo = ect.wRefNo,
										eudwr.wStatus = 'C',
										eudwr.wUpdDt = @sNow,
										eudwr.wUpdBy = eudwr.wUpdBy
									FROM
										dbo.eUsrDepositWithdrawRequest AS eudwr
										INNER JOIN dbo.eCapitalTran AS ect ON ect.wGuid = @sGuid
									WHERE
										eudwr.RowID = @pRequestRid
										AND eudwr.wStatus = 'O';
								END;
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
		IF OBJECT_ID('tempdb..#TmpCapitalLst') IS NOT NULL
			DROP TABLE #TmpCapitalLst;
		IF OBJECT_ID('tempdb..#sUsrRequest') IS NOT NULL
			DROP TABLE #sUsrRequest;
		IF OBJECT_ID('tempdb..#sRefNoLst') IS NOT NULL
			DROP TABLE #sRefNoLst;
		IF OBJECT_ID('tempdb..#sRefNoLst2') IS NOT NULL
			DROP TABLE #sRefNoLst2;
		IF OBJECT_ID('tempdb..#sTransferModel') IS NOT NULL
			DROP TABLE #sTransferModel;
	END;