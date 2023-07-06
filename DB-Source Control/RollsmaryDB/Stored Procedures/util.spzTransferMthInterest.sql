SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzTransferMthInterest]
(
	@pOldAgentCodeIn	VARCHAR(14) = '',
	@pNewAgentCodeIn	VARCHAR(14) = '',
	@pRefNo				VARCHAR(500) = '',
	@pIsUpdate			VARCHAR(1) = 'N',
	@pErrCode			INT OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON 
	BEGIN TRY
		

		CREATE TABLE #sTmpRefNo (
			wRefNo			VARCHAR(15),
			wCurrCode		VARCHAR(3),
			wAmount			NUMERIC(18,4)
		)

		CREATE TABLE #sCreditTranUpdateList (
			RowNum			INT IDENTITY(1,1),
			wAgentCodeIn	VARCHAR(14),
			wCurrCode		VARCHAR(3),
			wAmount			NUMERIC(18,4)
		)

		DECLARE
			@sBeginTranCount			INT = 0,
			@sRecCount					INT = 0,
			@sRuningIndex				INT = 1,
			@sCreditTranInsertXml		XML,
			@sRtnRowID					BIGINT,
			@sNow						DATETIME2(7)

		IF (@pOldAgentCodeIn = '' OR @pNewAgentCodeIn = '')
		BEGIN
			SET @pErrCode = 1
			SET @pErrMsg = 'missing agentCodeIn'
			RAISERROR (@pErrMsg, 11, 1)
		END

		-- Get月息單
		IF (ISNULL(@pRefNo, '') <> '')
		BEGIN
			;WITH cteRefNoList AS (
				SELECT 
					item AS wRefNo
				FROM dbo.fnSplit(@pRefNo, ',')
			)
			INSERT INTO #sTmpRefNo
			(
				wRefNo,
				wCurrCode,
				wAmount
			)
			SELECT 
				ect.wRefNo,
				ect.wCurrCode,
				ect.wAmount
			FROM dbo.eCapitalTran ect
			INNER JOIN cteRefNoList crl
				ON crl.wRefNo = ect.wRefNo
			WHERE 
				ect.wAgentCodeIn = @pOldAgentCodeIn
				AND ect.wType = 'M'
				AND ect.wStatus = 'O'
		END
		ELSE
		BEGIN
			INSERT INTO #sTmpRefNo
			(
				wRefNo,
				wCurrCode,
				wAmount
			)
			SELECT 
				ect.wRefNo,
				ect.wCurrCode,
				ect.wAmount
			FROM dbo.eCapitalTran ect
			WHERE 
				ect.wAgentCodeIn = @pOldAgentCodeIn
				AND ect.wType = 'M'
				AND ect.wStatus = 'O'
		END

		IF (SELECT COUNT(*) FROM #sTmpRefNo strn) = 0
		BEGIN
			SET @pErrCode = 2
			SET @pErrMsg = 'no records'
			RAISERROR (@pErrMsg, 11, 1)
		END

		-- Get需要搬月息單的總數
		-- 扣原Agent
		INSERT INTO #sCreditTranUpdateList
		(
			wAgentCodeIn,
			wCurrCode,
			wAmount
		)
		SELECT 
			@pOldAgentCodeIn AS wAgentCodeIn,
			strn.wCurrCode,
			SUM(strn.wAmount * -1) AS wAmount	
		FROM #sTmpRefNo strn
		GROUP BY strn.wCurrCode

		-- 加去新Agent
		INSERT INTO #sCreditTranUpdateList
		(
			wAgentCodeIn,
			wCurrCode,
			wAmount
		)
		SELECT 
			@pNewAgentCodeIn AS wAgentCodeIn,
			strn.wCurrCode,
			SUM(strn.wAmount) AS wAmount	
		FROM #sTmpRefNo strn
		GROUP BY strn.wCurrCode


		SELECT 
			@pOldAgentCodeIn AS FromAgentCodeIn,
			strn.wRefNo,
			strn.wCurrCode,
			strn.wAmount,
			@pNewAgentCodeIn AS ToAgentCodeIn
		FROM #sTmpRefNo strn
	

		SELECT 
			@sRecCount = COUNT(*), 
			@sRuningIndex = 1 
		FROM #sCreditTranUpdateList

		--SELECT * FROM #sCreditTranUpdateList sctul

		IF (@pIsUpdate = 'Y')
		BEGIN
			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
			END

			WHILE @sRuningIndex <= @sRecCount 
			BEGIN
				SET @sNow = dbo.fnUTC8Now()

				IF (SELECT COUNT(*) 
					FROM eCreditTran ct 
					INNER JOIN #sCreditTranUpdateList ds 
						ON ct.wAgentCodeIn = ds.wAgentCodeIn
						AND ct.wCurrCode = ds.wCurrCode
						AND ct.wStatus = 'O'
					WHERE RowNum = @sRuningIndex
					) > 0
				BEGIN
					-- update CreditTran
					SELECT @sCreditTranInsertXml = (
						SELECT 
							ect.RowID,
							ect.wCompNo,
							ect.wCageCodeIn,
							dbo.fnUTC8Now() AS wCurDateTime,
							ect.wAgentCodeIn,
							ect.wType,
							ect.wCreditDay,
							ect.wCreditAmt,
							ect.wCapitalAmt,
							ect.wMthInterestAmt + ds.wAmount AS wMthInterestAmt,
							ect.wPercent,
							ect.wGuarantorCodeIn,
							ect.wCreateDate,
							ect.wRemark,
							1000000000 AS wUpdBy,
							@sNow AS wUpdDt,
							ect.wCreditCapitalAmt,
							'O' AS wStatus,
							ect.wURemark,
							ect.wMasterCasinoCreditAmt,
							ect.wCashLoanAmt,
							ect.wCreditAmtYellow,
							ect.wCreditAmtForeign,
							ect.wCreditYellow_Type,
							ect.wCreditForeign_Type,
							0 AS wCreditAmtDiff,
							0 AS wCapitalAmtDiff,
							ds.wAmount AS wMthInterestAmtDiff,
							0 AS wCreditCapitalAmtDiff,
							0 AS wMasterCasinoCreditAmtDiff,
							0 AS wCashLoanAmtDiff,
							0 AS wCreditAmtYellowDiff,
							0 AS wCreditAmtForeignDiff,
							'' AS wURemarkDiff,
							0 AS wCreditYellow_TypeDiff,
							0 AS wCreditForeign_TypeDiff,
							ect.wIOUContractNo,
							ect.wAuthBy,
							ect.wLocationGrp,
							ect.wCurrCode,
							ect.wExpiryDateTime,
							ect.wForeignCapitalAmt,
							0 AS wForeignCapitalAmtDiff,
							ect.wFxRate,
							ect.wShareDate,
							ect.wCreditExpiryDate,
							ect.wExtGrpCreditAmt,
							0 AS wExtGrpCreditAmtDiff,
							ect.wCentralCreditUpdBy,
							ect.wCentralCreditUpdDt,
							ect.wCreditPresetAmt,
							ect.wPokerCreditAmt,
							0 AS wPokerCreditAmtDiff,
							ect.wPokerPropsCreditAmt,
							ect.wPokerPropsUnlimit,
							0 AS wPokerProsCreditAmtDiff 
						FROM dbo.eCreditTran ect
						LEFT JOIN #sCreditTranUpdateList ds 
							ON ect.wAgentCodeIn = ds.wAgentCodeIn
							AND ect.wCurrCode = ds.wCurrCode
							AND ect.wStatus = 'O'
						WHERE RowNum = @sRuningIndex 
						FOR XML RAW('Record'), ROOT('DataSet')
					)

					EXEC [spa].[SetCreditTran] @sCreditTranInsertXml,'I',95,'','N',@sRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;

					IF @pErrCode > 0 
					BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END
				ELSE
				BEGIN
					-- new CreditTran
					SELECT @sCreditTranInsertXml = (
						SELECT
							RowID = -1
							,wCompNo = 95
							,wCageCodeIn = '9500000001'
							,wCurDateTime = @sNow
							,wAgentCodeIn
							,wType = 'LONGTERM'
							,wCreditDay = 15
							,wCreditAmt	= 0
							,wCapitalAmt = ISNULL((SELECT SUM(CASE WHEN wTranType  = 'CS' THEN 1 ELSE -1 END * wAmount) FROM eCapitalTran WHERE wAgentCodeIn = ds.wAgentCodeIn AND wType = 'S' AND wCurrCode = ds.wCurrCode),0)
							,wMthInterestAmt = ISNULL((SELECT SUM(ISNULL(wAmount,0) - ISNULL(wTotSetAmtHKD,0)) FROM eCapitalTran WHERE wAgentCodeIn = ds.wAgentCodeIn AND wStatus = 'O' AND wType = 'M' AND wTranType = 'CS' AND wCurrCode = ds.wCurrCode),0) + ISNULL(ds.wAmount,0)
							,wPercent = 0
							,wGuarantorCodeIn = (SELECT TOP 1 ISNULL(wUpLvlAgentCodeIn,wAgentCodeIn) FROM mAgent where wAgentCodeIn = ds.wAgentCodeIn)
							,wCreateDate = dbo.fnUTC8Now()
							,wRemark =  ''
							,wUpdBy = 1000000000
							,wUpdDt = @sNow
							,wCreditCapitalAmt = 0
							,wStatus = 'O'
							,wURemark = ''
							,wMasterCasinoCreditAmt = 0
							,wCashLoanAmt = 0
							,wCreditAmtYellow = 0
							,wCreditAmtForeign = 0
							,wCreditYellow_Type = ''
							,wCreditForeign_Type = ''
							,wCreditAmtDiff = 0
							,wCapitalAmtDiff = 0
							,wMthInterestAmtDiff = ISNULL(ds.wAmount, 0)
							,wCreditCapitalAmtDiff= 0
							,wMasterCasinoCreditAmtDiff = 0
							,wCashLoanAmtDiff = 0
							,wCreditAmtYellowDiff = 0
							,wCreditAmtForeignDiff = 0
							,wURemarkDiff = ''
							,wCreditYellow_TypeDiff = ''
							,wCreditForeign_TypeDiff = ''
							,wLocationGrp = 'mac01'
							,wCurrCode = ds.wCurrCode
							,wForeignCapitalAmt = ISNULL((SELECT SUM(CASE WHEN wTranType  = 'CS' THEN 1 ELSE -1 END * wAmount) FROM eCapitalTran WHERE wAgentCodeIn = ds.wAgentCodeIn AND wType = 'C' AND wCurrCode = ds.wCurrCode),0) 
							,wForeignCapitalAmtDiff = 0					
							,wCreditPresetAmt = 0
							,wPokerCreditAmt = 0
							,wPokerCreditAmtDiff = 0
						FROM #sCreditTranUpdateList ds 
						WHERE RowNum = @sRuningIndex 
						FOR XML RAW('Record'), ROOT('DataSet')
					)

					EXEC [spa].[SetCreditTran] @sCreditTranInsertXml,'I',95,'','N',@sRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;	

					IF @pErrCode > 0 
					BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			UPDATE ect SET ect.wAgentCodeIn = @pNewAgentCodeIn
			FROM dbo.eCapitalTran ect
			INNER JOIN #sTmpRefNo crl
				ON crl.wRefNo = ect.wRefNo
			WHERE 
				ect.wAgentCodeIn = @pOldAgentCodeIn
				AND ect.wType = 'M'
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		END TRY
		BEGIN CATCH
			DECLARE 
				@xstate INT,
				@sErrorNum INT, 
				@sCatchErrorMessage NVARCHAR(4000)
			
			SELECT  
				@sErrorNum = ERROR_NUMBER(), 
				@sCatchErrorMessage = ERROR_MESSAGE(), 
				@xstate = XACT_STATE()
				
			IF ISNULL(@pErrCode, 0) = 0 BEGIN
				SET @pErrCode = 999;
			END
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

			IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
				ROLLBACK;
			END

			--SELECT @pErrCode AS ErrCode, @pErrMsg AS ErrMsg
		END CATCH

		IF object_id('tempdb..#sTmpRefNo') IS NOT NULL
			DROP TABLE #sTmpRefNo

		IF object_id('tempdb..#sCreditTranUpdateList') IS NOT NULL
			DROP TABLE #sCreditTranUpdateList
END
GO
