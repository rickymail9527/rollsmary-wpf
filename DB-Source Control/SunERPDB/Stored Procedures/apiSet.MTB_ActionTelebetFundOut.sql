SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[MTB_ActionTelebetFundOut] (
	@pAdmissionID BIGINT,
	@pRefRID BIGINT,
	@pCustCurTableBal NUMERIC(18, 4),
	@pFundOutAmt NUMERIC(18, 4),
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
/*
-- Sample Call
*/
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE
		@sBeginTranCount	INT = 0 ,
		@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
		@sDefaultMTBCompNo  INT,
		@sDefaultMTBZoneCD  VARCHAR(10);

	SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		-- 檢查進來的最終離枱數, 只否與game hist的數目致
		IF NOT EXISTS (SELECT 1 FROM dbo.TelebetGameHistBal WHERE AdmissionID = @pAdmissionID AND CustCurTableBal = @pCustCurTableBal) 
		BEGIN
			SET @pErrCode = 7009;
			SET @pErrMsg = N'ERR_TABLECHECKOUT_NOT_EQUAL';
			RETURN;
		END
		IF @pFundOutAmt > @pCustCurTableBal BEGIN
			SET @pErrCode = 7008;
			SET @pErrMsg = N'ERR_WITHDRAWALAMT_MORE_THAN_TABLECHECKOUTAMT';
			RETURN;
		END
		IF (SELECT COUNT(1) FROM dbo.TelebetTran ttd WHERE AdmissionID = @pAdmissionID AND ttd.TelbTranVer = 1) > 0
		BEGIN
			SET @pErrCode = 7016;
			SET @pErrMsg = N'ERR_WRONG_TYPE_FUND_OUT';
			RETURN;
		END
		ELSE BEGIN
			SELECT @sDefaultMTBCompNo = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_COMP';
			SELECT @sDefaultMTBZoneCD = mst.wValue FROM Rollsmary.dbo.mSysTable mst WHERE mst.wItemCode = 'MTB_DEFAULT_ZONECD';
			
            IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN;
			END;

			-- 計算並更新 WithdrawalCapital / WithdrawalWin
			DECLARE 
				@vCurrentCapital NUMERIC(18, 4) = 0,
				@vCurrentWinLoss NUMERIC(18, 4) = 0,
				@vCurrentwWin NUMERIC(18, 4) = 0,
				@vWithdrawalCapital NUMERIC(18, 4) = 0,
				@vWithdrawalWin NUMERIC(18, 4) = 0;

			-- 先搵左之前有幾多本金, 同埋拎左幾多 Win 錢
			SELECT
				@vCurrentCapital = SUM(CASE WHEN ttd.ActionType IN ('FUND_IN', 'TRANSFER_FUND_IN', 'FUND_IN_REQUEST') THEN ttd.Amount ELSE -1 * WithdrawalCapital END),
				@vCurrentwWin = SUM(CASE WHEN ttd.ActionType IN ('FUND_OUT_SUCCESS', 'TRANSFER_FUND_OUT') THEN ttd.WithdrawalWin ELSE 0 END)
			FROM
				dbo.TelebetTranDtl ttd
			WHERE
				ttd.AdmissionID = @pAdmissionID
			AND
				ttd.SysStatus = 'C'
			AND
				ttd.ActionType IN ('FUND_IN', 'TRANSFER_FUND_IN', 'FUND_IN_REQUEST','FUND_OUT_SUCCESS', 'TRANSFER_FUND_OUT')

			-- 全場上下數幾多
			SELECT
				@vCurrentWinLoss = SUM(gh.WinlossAmt)
			FROM
				dbo.TelebetGameHist gh
			WHERE
				gh.TranTypeCd = 'BH' AND gh.RecStatus = 'A' AND gh.AdmissionID = @pAdmissionID

			-- 剩餘可取出的 win 錢 = 
			SET @vCurrentwWin = @vCurrentWinLoss - @vCurrentwWin;

			SELECT 
				@vWithdrawalWin = ISNULL(CASE WHEN @vCurrentwWin >= @pFundOutAmt THEN @pFundOutAmt WHEN @vCurrentwWin > 0 THEN @vCurrentwWin ELSE 0 END, 0);
			IF @vWithdrawalWin > 0
				SELECT @vWithdrawalCapital = @pFundOutAmt - @vWithdrawalWin;
			ELSE BEGIN
				-- 
				SET @vWithdrawalWin = 0;
				SET @vWithdrawalCapital = @pFundOutAmt;
			END;
				

			-- 加入數據到 TelebetTran & TelebetTranDtl
			DECLARE 
				@vXMLSetTelebetTran NVARCHAR(MAX) = '',
				@vTelebetTranDtlRid BIGINT;

			SET @vXMLSetTelebetTran = CONCAT(N'<DataSet>
				<Record AdmissionID="', @pAdmissionID ,'" ZoneCD="', @sDefaultMTBZoneCD,'" WithdrawalCapital="', @vWithdrawalCapital,
				'" WithdrawalWin="', @vWithdrawalWin, '" RefRID="', @pRefRID ,'"/>
			</DataSet>');

			EXEC spa.SetProcessTelebetTran @pMainCompNo = @sDefaultMTBCompNo,                       -- int
	                               @pActionType = 'FUND_OUT_REQUEST',               -- varchar(20)
	                               @pXML = @vXMLSetTelebetTran,                     -- xml
	                               @pUpdBy = 1000000000,                            -- bigint
	                               @pTestMode = 0,                                  -- int
	                               @pNonceToken = '',                               -- varchar(64)
	                               @pErrCode = @pErrCode OUTPUT,                    -- int
	                               @pErrMsg = @pErrMsg OUTPUT,                      -- nvarchar(200)
	                               @pTelebetTranDtlRid = @vTelebetTranDtlRid OUTPUT -- bigint

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
			
			----
			-- 處理 點數提取
			EXEC apiSet.MTB_ActionTelebetFundOutProcess @pAdmissionID = @pAdmissionID,            -- bigint
			                                            @pRefRID = @pRefRID,                 -- bigint
			                                            @pTestMode = 0,               -- int
			                                            @pNonceToken = '',            -- varchar(64)
			                                            @pErrCode = @pErrCode OUTPUT, -- int
			                                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END;
		END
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
		
        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;

                -- Write Log
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW; 
	END CATCH
END




GO
