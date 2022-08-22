SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[Sync_TelebetFundTran_To_TelebetCreditTran]
(
/*
    SCM_V3需要import RollsMary.dbo.eTelebetFundTran--> SUNERP.dbo.TelebetCreditTran
				     RollsMary.dbo.eTelebetCustBal--> SUNERP.dbo.TelebetCreditBal

    DECLARE @sIsCleanUp VARCHAR(1) = 'N', 
			@sTestMode	INT = 0,
			@sErrCode	INT = 0,
			@sErrMsg	NVARCHAR(200)

	EXEC [util].[Sync_TelebetFundTran_To_TelebetCreditTran] @sIsCleanUp, @sTestMode, @sErrCode OUTPUT, @sErrMsg OUTPUT
	SELECT @sErrCode AS errCode, @sErrMsg AS errMsg
*/
    @pIsCleanUp VARCHAR(1) = 'N', --如果需要清空 SUNERP.dbo.TelebetCreditTran 和 SUNERP.dbo.TelebetCreditBal的數據，傳Y
	@pTestMode	INT = 0,		  -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode	INT = 0 OUTPUT,
    @pErrMsg	NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
        @sThisTableName			VARCHAR(50) = 'TelebetCreditTran', -- For RowID
		@sBeginTranCount		INT = 0,
		@sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sMainCompNo			INT = 10,
		@sCount					INT = 0,
		@sStartRID				BIGINT


    CREATE TABLE #sTelebetCreditTran(
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
	    CreditType VARCHAR(20) NOT NULL,
		ActionType VARCHAR(20) NOT NULL,
		CrtTimestamp DATETIME2(7) NOT NULL,
		AgentCodeIn VARCHAR(14) NOT NULL,
		CustomerRID BIGINT NOT NULL,
		AdmissionID BIGINT NOT NULL,
		CurrCode VARCHAR(3) NOT NULL,
		Amount NUMERIC(18, 4) NOT NULL,
		AmountBal NUMERIC(18, 4) NOT NULL,
		CompanyCode VARCHAR(20) NOT NULL,
		TranRID BIGINT NOT NULL,
		Remark NVARCHAR(300) NOT NULL,
		UpdDT DATETIME2(7) NOT NULL
    );

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		
		INSERT INTO #sTelebetCreditTran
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
		SELECT  0,
			etft.wType,
			etft.wActionType,
			etft.wCurDateTime,
			ISNULL(mc.wAgentCodeIn,''),
			etft.wCustomerRid,
			ISNULL(etft.wSessionID,0),
			etft.wCurrCode,
			etft.wAmount,
			etft.wTotSetAmt,
			etft.wCompanyCode,
			ISNULL(etft.wTranNo,0),
			etft.wRemark,
			etft.wUpdDt
		FROM RollsMary.dbo.eTelebetFundTran etft
		LEFT JOIN RollsMary.dbo.mCustomer mc ON mc.RowID = etft.wCustomerRid

		SELECT @sRecCount = COUNT(*) FROM #sTelebetCreditTran

		EXEC spa.GetRowID_MutV2
			  @pCompNo = 10,   -- int
			  @pTableName = @sThisTableName, -- varchar(50)
			  @pRecNum = @sRecCount,	    -- bigint
			  @pReturnRID = @sRowID OUTPUT; -- bigint

		SET @sStartRID = @sRowID - (@sRecCount);

		UPDATE #sTelebetCreditTran SET RowID = @sStartRID + wRowNum;

		ALTER TABLE [dbo].[TelebetCreditTran] DISABLE TRIGGER ALL
		ALTER TABLE [dbo].[TelebetCreditBal] DISABLE TRIGGER ALL

		IF @pIsCleanUp = 'Y'
		BEGIN
			SELECT @sCount = COUNT(1) FROM [dbo].[TelebetCreditTran]

			PRINT(CONCAT('Clear up dbo.TelebetCreditTran Record:',@sCount))

			TRUNCATE TABLE [dbo].[TelebetCreditTran]


			SELECT @sCount = COUNT(1) FROM [dbo].[TelebetCreditBal]

			PRINT(CONCAT('Clear up dbo.TelebetCreditBal Record:',@sCount))

			TRUNCATE TABLE [dbo].[TelebetCreditBal]
		END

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
		SELECT stct.RowID,
		    stct.CreditType,
		    stct.ActionType,
		    stct.CrtTimestamp,
		    stct.AgentCodeIn,
		    stct.CustomerRID,
		    stct.AdmissionID,
			stct.CurrCode,
		    stct.Amount,
		    stct.AmountBal,
		    stct.CompanyCode,
		    stct.TranRID,
		    stct.Remark,
		    stct.UpdDT
		FROM #sTelebetCreditTran stct

		SELECT @sCount = COUNT(1) FROM #sTelebetCreditTran
		PRINT(CONCAT('insert into dbo.TelebetCreditTran Record:',@sCount)) 

		INSERT INTO dbo.TelebetCreditBal
		(
		    CreditType,
		    AgentCodeIn,
		    CustomerRID,
		    CurrCode,
		    Amount,
		    UpdDT
		)
		SELECT etcb.wType,
			   etcb.wAgentCodeIn,
			   etcb.wCustomerRid,
			   etcb.wCurrCode,
			   etcb.wAmount,
			   etcb.wUpdDt
		FROM RollsMary.dbo.eTelebetCustBal etcb

		SELECT @sCount = COUNT(1) FROM RollsMary.dbo.eTelebetCustBal
		PRINT(CONCAT('insert into dbo.TelebetCreditBal Record:',@sCount)) 

		ALTER TABLE [dbo].[TelebetCreditTran] ENABLE TRIGGER ALL
		ALTER TABLE [dbo].[TelebetCreditBal] ENABLE TRIGGER ALL

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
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
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

    IF Object_ID('tempdb..#sTelebetCreditTran') IS NOT NULL
	   DROP TABLE #sTelebetCreditTran;


END
GO
