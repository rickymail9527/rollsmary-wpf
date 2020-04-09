SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SCM_TelebetCredit_PointInOut] (
	/*
		exec dbo.spaTelebetPointInOut 5, 'FUND_IN', '1000048634', 'AA0910-0016', 'PHP', 150000, 0, ''
		exec dbo.spaTelebetPointInOut 7, 'FUND_OUT', '1000048634', 'AA0910-0016', 'CNY', -50000, 0, ''
		--
		exec [spa].[TelebetPointInOut] 1000010004, 'FUND_IN', '1000048634', 'AA0910-0328-004', 'CNY', 50000, 33000000010048, 0, ''
	*/
	@pTranNo BIGINT,
	@pActionType VARCHAR(30), --FUND_IN, FUND_OUT
	@pAgentCodeIn VARCHAR(14),
	@pCustomerRID BIGINT,
	@pCurrCode VARCHAR(3),
	@pAmount NUMERIC(18, 4),
	@pUpLvlCustomerRID BIGINT,
	@pErrCode int OUTPUT,
	@pErrMsg NVARCHAR(500) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	--/*
	BEGIN TRY

		DECLARE @sCustomerRid BIGINT
		DECLARE @sUpLvlTelbCustomerID VARCHAR(30)
		DECLARE @sUpLvlActionType VARCHAR(20)
		DECLARE @sCustPointBal NUMERIC(18, 4)
		DECLARE @sUpLvlCustPointBal NUMERIC(18, 4)
		DECLARE @sCheckSuccess CHAR(1)
		DECLARE @vLogInfo VARCHAR(300)
		DECLARE @sRowID BIGINT
		DECLARE @sTelbCustomerID VARCHAR(30)
		DECLARE @sBeginTranCount INT = 0

		---------------------------------------------------------------------------------------------------------
		SET @vLogInfo = CONCAT (
				'&pTranNo=', @pTranNo,
				'&pActionType=', @pActionType,
				'&pAgentCodeIn=', @pAgentCodeIn,
				'&pCustomerRID=', @pCustomerRID,
				'&pCurrCode=', @pCurrCode,
				'&pAmount=', @pAmount,
				'&pUpLvlCustomerRid=', @pUpLvlCustomerRid
				);
		SET @sCheckSuccess = 'Y'

		---------------------------------------------------------------------------------------------------------
		--Check tranNo is not exist. 
		DECLARE @sTranNoCnt INT

		SELECT @sTranNoCnt = COUNT(*)
		FROM dbo.TelebetCreditTran etft
		WHERE etft.CreditType = 'POINT'
			AND etft.TranRID = @pTranNo

		IF (@sTranNoCnt > 0)
		BEGIN
			SET @sCheckSuccess = 'N'
			SET @pErrCode = 7013
			SET @pErrMsg = 'Transaction has been done successfully already.'

			PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
			PRINT 'Message: ' + @pErrMsg

			RETURN;
		END

		---------------------------------------------------------------------------------------------------------
		--Check customer status.
		DECLARE @sCustomerCnt INT

		SELECT @sCustomerCnt = count(*) 
		FROM RollsMary.dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @pAgentCodeIn
			AND mc.RowID = @pCustomerRID
			AND mc.wStatus = 'A'

		IF (@sCustomerCnt = 0)
		BEGIN
			--Customer not exist
			SET @sCheckSuccess = 'N'
			SET @pErrCode = 5004
			SET @pErrMsg = 'ERR_ACCOUNT_NOT_FOUND'

			PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
			PRINT 'Message: ' + @pErrMsg
		
			RETURN;
		END

		IF (@sCustomerCnt > 1)
		BEGIN
			--Multi customer existing
			SET @sCheckSuccess = 'N'
			SET @pErrCode = 5009
			SET @pErrMsg = 'Multi customer existing.'

			PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
			PRINT 'Message: ' + @pErrMsg
		
			RETURN;
		END

		IF (@sCustomerCnt = 1)
		BEGIN
			SELECT @sCustomerRid = mc.RowID,
				@sTelbCustomerID = mc.wTelbCustomerID
			FROM RollsMary.dbo.mCustomer mc
			WHERE mc.wAgentCodeIn = @pAgentCodeIn
				AND mc.RowID = @pCustomerRID
				AND mc.wStatus = 'A'
		END

		---------------------------------------------------------------------------------------------------------
		--Check up level customer status.
		DECLARE @sUpLvlCustomerCnt INT
		IF (ISNULL(@pUpLvlCustomerRid, 0) <> 0)
		BEGIN
			SELECT @sUpLvlCustomerCnt = count(*) 
			FROM RollsMary.dbo.mCustomer mc
			WHERE mc.RowID = @pUpLvlCustomerRid
				AND mc.wStatus = 'A'

			IF (@sUpLvlCustomerCnt = 0)
			BEGIN
				--Customer not exist
				SET @sCheckSuccess = 'N'
				SET @pErrCode = 5004
				SET @pErrMsg = 'ERR_ACCOUNT_NOT_FOUND'

				PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
				PRINT 'Message: ' + @pErrMsg
			
				RETURN;
			END

			IF (@sUpLvlCustomerCnt > 1)
			BEGIN
				--Multi customer existing
				SET @sCheckSuccess = 'N'
				SET @pErrCode = 5009
				SET @pErrMsg = 'Multi customer existing.'

				PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
				PRINT 'Message: ' + @pErrMsg
			
				RETURN;
			END

			IF (@pUpLvlCustomerRid <> 0)
			BEGIN 
				SELECT @sUpLvlTelbCustomerID = mc.wTelbCustomerID
				FROM RollsMary.dbo.mCustomer mc
				WHERE mc.RowID = @pUpLvlCustomerRid
					AND mc.wStatus = 'A'
			END 
		END

		---------------------------------------------------------------------------------------------------------
		SELECT @sCustPointBal = etcb.Amount
		FROM dbo.TelebetCreditBal etcb
		WHERE etcb.CreditType = 'POINT'
			AND etcb.CurrCode = @pCurrCode
			AND etcb.CustomerRID = @sCustomerRid

		IF (ISNULL(@pUpLvlCustomerRid, 0) <> 0)
		BEGIN
			--Check UpLvl Customer Currency and Credit
			SELECT @sUpLvlCustPointBal = etcb.Amount
			FROM dbo.TelebetCreditBal etcb
			WHERE etcb.CustomerRID = @pUpLvlCustomerRid
				AND etcb.CurrCode = @pCurrCode
				AND etcb.CreditType = 'POINT'

			IF (@pActionType = 'FUND_IN' AND (isnull(@sUpLvlCustPointBal, 0) - @pAmount) < 0)
			BEGIN 
				SET @sCheckSuccess = 'N'
				SET @pErrCode = 4004
				SET @pErrMsg = 'Credit not enough'

				PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
				PRINT 'Message: ' + @pErrMsg
			
				RETURN;
			END
			ELSE IF (@pActionType = 'FUND_OUT' AND (isnull(@sCustPointBal, 0) + @pAmount) < 0)
			BEGIN 
				SET @sCheckSuccess = 'N'
				SET @pErrCode = 4004
				SET @pErrMsg = 'Credit not enough'

				PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
				PRINT 'Message: ' + @pErrMsg
			
				RETURN;
			END
		END
		ELSE
		BEGIN
			--Check credit
			IF ( @pActionType = 'FUND_OUT' AND (isnull(@sCustPointBal, 0) + @pAmount) < 0 )
			BEGIN
				SET @sCheckSuccess = 'N'
				SET @pErrCode = 4004
				SET @pErrMsg = 'Credit not enough'

				PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
				PRINT 'Message: ' + @pErrMsg
			
				RETURN;
			END
		END
    
		---------------------------------------------------------------------------------------------------------
		SET @sBeginTranCount = @@trancount;

		--Insert / update
		IF (@sCustomerCnt = 1 AND @sCheckSuccess = 'Y')
		BEGIN
			DECLARE @sCustBalCnt INT
			DECLARE @sUpLvlCustBalCnt INT
			DECLARE @sCurDateTime datetime2(7)
			SET @sCurDateTime = GETDATE()

			IF (ISNULL(@pUpLvlCustomerRid, 0) <> 0)
			BEGIN
				SET @sUpLvlActionType = CASE WHEN (@pActionType = 'FUND_IN') THEN 'POINT_ASSIGN_OUT' 
											 WHEN (@pActionType = 'FUND_OUT') THEN 'POINT_ASSIGN_IN' 
											 ELSE '' END

				SELECT @sUpLvlCustBalCnt = count(*) 
				FROM dbo.TelebetCreditBal etcb
				WHERE etcb.CreditType = 'POINT'
					AND etcb.CustomerRID = @pUpLvlCustomerRid
					AND etcb.CurrCode = @pCurrCode

				SELECT @sCustBalCnt = count(*) 
				FROM dbo.TelebetCreditBal etcb
				WHERE etcb.CreditType = 'POINT'
					AND etcb.CustomerRID = @sCustomerRid
					AND etcb.CurrCode = @pCurrCode

				IF @sBeginTranCount = 0 BEGIN
        			BEGIN TRAN
				END

				EXEC spa.GetRowId 10, 'TelebetCreditTran', @sRowID OUTPUT
				-- Up level customer
				INSERT INTO dbo.TelebetCreditTran
				(
					RowID,
					CreditType,
					ActionType,
					CrtTimestamp,
					AgentCodeIn,
					CustomerRID,
					AdmissionID,
					CurrCode,
					Amount,
					AmountBal,
					CompanyCode,
					TranRID,
					Remark,
					UpdDT
				)
				VALUES
				(   @sRowID,       -- RowID - bigint
					'POINT',            -- CreditType - varchar(20)
					@sUpLvlActionType,            -- ActionType - varchar(20)
					@sCurDateTime, -- CrtTimestamp - datetime2(7)
					@pAgentCodeIn,            -- AgentCodeIn - varchar(14)
					@pUpLvlCustomerRid,             -- CustomerRID - bigint
					0,             -- AdmissionID - bigint
					@pCurrCode,            -- CurrCode - varchar(3)
					(@pAmount * -1),          -- Amount - numeric(18, 4)
					isnull(@sUpLvlCustPointBal, 0) + (@pAmount * -1),          -- AmountBal - numeric(18, 4)
					'',            -- CompanyCode - varchar(20)
					@pTranNo,             -- TranRID - bigint
					N'Point assign to ' + @sTelbCustomerID,           -- Remark - nvarchar(300)
					@sCurDateTime  -- UpdDT - datetime2(7)
					)

				IF (@sUpLvlCustBalCnt = 0)
				BEGIN
					INSERT INTO dbo.TelebetCreditBal
					(
						CreditType,
						AgentCodeIn,
						CustomerRID,
						CurrCode,
						Amount,
						UpdDT
					)
					VALUES
					(
						'POINT', -- wType - varchar
						@pAgentCodeIn, -- wAgentCodeIn - varchar
						@pUpLvlCustomerRid, -- wCustomerRid - bigint
						@pCurrCode, -- wCurrCode - varchar
						@pAmount, -- wAmount - numeric
						@sCurDateTime -- wUpdDt - datetime2
					)
				END 
				ELSE IF (@sUpLvlCustBalCnt = 1)
				BEGIN
					UPDATE etcb
					SET etcb.Amount = etcb.Amount + (@pAmount * -1),
						etcb.UpdDT = @sCurDateTime
					--SELECT *
					FROM dbo.TelebetCreditBal etcb
					WHERE etcb.CreditType = 'POINT'
						AND etcb.CustomerRID = @pUpLvlCustomerRid
						AND etcb.CurrCode = @pCurrCode
				END
				-- Up level customer

				-- Customer
				EXEC spa.GetRowId 10, 'TelebetCreditTran', @sRowID OUTPUT
				INSERT INTO dbo.TelebetCreditTran
				(
					RowID,
					CreditType,
					ActionType,
					CrtTimestamp,
					AgentCodeIn,
					CustomerRID,
					AdmissionID,
					CurrCode,
					Amount,
					AmountBal,
					CompanyCode,
					TranRID,
					Remark,
					UpdDT
				)
				VALUES
				(
					@sRowID,
					'POINT', -- wType - varchar
					@pActionType, -- wActionType - varchar
					@sCurDateTime, -- wCurDateTime - datetime2
					@pAgentCodeIn,
					@sCustomerRid, -- wCustomerRid - bigint
					0,
					@pCurrCode, -- wCurrCode - varchar
					@pAmount, -- wAmount - numeric
					isnull(@sCustPointBal, 0) + @pAmount, -- wTotSetAmt - numeric
					'', -- wCompanyCode - varchar
					@pTranNo, -- wTranNo - bigint
					N'Point assign from ' + @sUpLvlTelbCustomerID, -- wRemark - nvarchar
					@sCurDateTime -- wUpdDt - datetime2
				)

				IF (@sCustBalCnt = 0)
				BEGIN
					INSERT INTO dbo.TelebetCreditBal
					(
						CreditType,
						AgentCodeIn,
						CustomerRID,
						CurrCode,
						Amount,
						UpdDT
					)
					VALUES
					(
						'POINT', -- wType - varchar
						@pAgentCodeIn, -- wAgentCodeIn - varchar
						@sCustomerRid, -- wCustomerRid - bigint
						@pCurrCode, -- wCurrCode - varchar
						@pAmount, -- wAmount - numeric
						@sCurDateTime -- wUpdDt - datetime2
					)
				END 
				ELSE IF (@sCustBalCnt = 1)
				BEGIN
					UPDATE etcb
					SET etcb.Amount = etcb.Amount + @pAmount,
						etcb.UpdDT = @sCurDateTime
					--SELECT *
					FROM dbo.TelebetCreditBal etcb
					WHERE etcb.CreditType = 'POINT'
						AND etcb.CustomerRID = @sCustomerRid
						AND etcb.CurrCode = @pCurrCode
				END
				-- Customer

				IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
					COMMIT;
				END
			END
			ELSE
			BEGIN
				SELECT @sCustBalCnt = count(*) 
				FROM dbo.TelebetCreditBal etcb
				WHERE etcb.CreditType = 'POINT'
					AND etcb.CustomerRID = @sCustomerRid
					AND etcb.CurrCode = @pCurrCode

				IF @sBeginTranCount = 0 BEGIN
        			BEGIN TRAN
				END
			
				EXEC spa.GetRowId 10, 'TelebetCreditTran', @sRowID OUTPUT
				INSERT INTO dbo.TelebetCreditTran
				(
					RowID,
					CreditType,
					ActionType,
					CrtTimestamp,
					AgentCodeIn,
					CustomerRID,
					AdmissionID,
					CurrCode,
					Amount,
					AmountBal,
					CompanyCode,
					TranRID,
					Remark,
					UpdDT
				)
				VALUES
				(
					@sRowID,
					'POINT', -- wType - varchar
					@pActionType, -- wActionType - varchar
					@sCurDateTime, -- wCurDateTime - datetime2
					@pAgentCodeIn,
					@sCustomerRid, -- wCustomerRid - bigint
					0,
					@pCurrCode, -- wCurrCode - varchar
					@pAmount, -- wAmount - numeric
					isnull(@sCustPointBal, 0) + @pAmount, -- wTotSetAmt - numeric
					'', -- wCompanyCode - varchar
					@pTranNo, -- wTranNo - bigint
					N'', -- wRemark - nvarchar
					@sCurDateTime -- wUpdDt - datetime2
				)

				IF (@sCustBalCnt = 0)
				BEGIN
					INSERT INTO dbo.TelebetCreditBal
					(
						CreditType,
						AgentCodeIn,
						CustomerRID,
						CurrCode,
						Amount,
						UpdDT
					)
					VALUES
					(
						'POINT', -- wType - varchar
						@pAgentCodeIn, -- wAgentCodeIn - varchar
						@sCustomerRid, -- wCustomerRid - bigint
						@pCurrCode, -- wCurrCode - varchar
						@pAmount, -- wAmount - numeric
						@sCurDateTime -- wUpdDt - datetime2
					)
				END 
				ELSE IF (@sCustBalCnt = 1)
				BEGIN
					UPDATE etcb
					SET etcb.Amount = etcb.Amount + @pAmount,
						etcb.UpdDT = @sCurDateTime
					--SELECT *
					FROM dbo.TelebetCreditBal etcb
					WHERE etcb.CreditType = 'POINT'
						AND etcb.CustomerRID = @sCustomerRid
						AND etcb.CurrCode = @pCurrCode
				END

				IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
					COMMIT;
				END
			END
        
			---------------------------------------------------------------------------------------------------------
			SET @pErrCode = 0
			SET @pErrMsg = 'Success'

			PRINT 'RtnCode: ' + CAST(@pErrCode AS VARCHAR(20))
			PRINT 'Message: ' + @pErrMsg
		
			RETURN;
		END
		---------------------------------------------------------------------------------------------------------
	END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	--*/
END
GO
