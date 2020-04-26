SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[Sync_TelebetAgentWalletTran_To_TelebetWalletTran]
(
/*
    SCM_V3需要import RollsMary.telb.eTelebetAgentWalletTran--> SUNERP.dbo.TelebetWalletTran
				     RollsMary.telb.eTelebetAgentWalletBal--> SUNERP.dbo.TelebetWalletBal

    DECLARE @sIsCleanUp VARCHAR(1) = 'N', 
			@sTestMode	INT = 0,
			@sErrCode	INT = 0,
			@sErrMsg	NVARCHAR(200)

	EXEC [util].[Sync_TelebetAgentWalletTran_To_TelebetWalletTran] @sIsCleanUp, @sTestMode, @sErrCode OUTPUT, @sErrMsg OUTPUT
	SELECT @sErrCode AS errCode, @sErrMsg AS errMsg
*/
    @pIsCleanUp VARCHAR(1) = 'N', --如果需要清空 SUNERP.dbo.TelebetWalletTran 和 SUNERP.dbo.TelebetWalletBal的數據，傳Y
	@pTestMode	INT = 0,		  -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode	INT = 0 OUTPUT,
    @pErrMsg	NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
        @sThisTableName			VARCHAR(50) = 'TelebetWalletTran', -- For RowID
		@sBeginTranCount		INT = 0,
		@sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sMainCompNo			INT = 10,
		@sCount					INT = 0,
		@sStartRID				BIGINT


    CREATE TABLE #sTelebetWalletTran(
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
	    RowID BIGINT NOT NULL,
		CompNo INT NOT NULL,
		CageCodeIn VARCHAR(14) NOT NULL,
		CageDate DATE NOT NULL,
		CageShift CHAR(1) NOT NULL,
		PitDate DATE NOT NULL,
		CrtTimestamp DATETIME2(7) NOT NULL,
		AgentCodeIn VARCHAR(14) NOT NULL,
		TranType VARCHAR(2) NOT NULL,
		ActionType VARCHAR(20) NOT NULL,
		StoreType VARCHAR(20) NOT NULL,
		CapitalType VARCHAR(10) NOT NULL,
		CurrCode VARCHAR(3) NOT NULL,
		Ratio NUMERIC(18, 4) NOT NULL,
		Amount NUMERIC(18, 4) NOT NULL,
		AmountC NUMERIC(18, 4) NOT NULL,
		AmountS NUMERIC(18, 4) NOT NULL,
		AmountI NUMERIC(18, 4) NOT NULL,
		AmountCI NUMERIC(18, 4) NOT NULL,
		AmountMI NUMERIC(18, 4) NOT NULL,
		SysStatus VARCHAR(1) NOT NULL,
		Remark NVARCHAR(1500) NOT NULL,
		UUID VARCHAR(30) NOT NULL,
		UUIDChipB VARCHAR(30) NOT NULL,
		UUIDMarker VARCHAR(30) NOT NULL,
		UpdBy BIGINT NOT NULL,
		AuthBy BIGINT NOT NULL,
		UpdDT DATETIME2(7) NOT NULL
    );

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		INSERT INTO #sTelebetWalletTran
		(
			RowID,
			CompNo,
			CageCodeIn,
			CageDate,
			CageShift,
			PitDate,
			CrtTimestamp,
			AgentCodeIn,
			TranType,
			ActionType,
			StoreType,
			CapitalType,
			CurrCode,
			Ratio,
			Amount,
			AmountC,
			AmountS,
			AmountI,
			AmountCI,
			AmountMI,
			SysStatus,
			Remark,
			UUID,
			UUIDChipB,
			UUIDMarker,
			UpdBy,
			AuthBy,
			UpdDT
		)
		SELECT  0,
			etawt.wCompNo,
			etawt.wCageCodeIn,
			etawt.wDate,
			etawt.wShift,
			etawt.wDate,
			etawt.wCurDateTime,
			etawt.wAgentCodeIn,
			etawt.wTranType,
			etawt.wActionType,
			etawt.wType,
			etawt.wCapitalType,
			etawt.wCurrCode,
			etawt.wRatio,
			etawt.wAmount,
			etawt.wAmount_C,
			etawt.wAmount_S,
			etawt.wAmount_I,
			etawt.wAmount_CI,
			etawt.wAmount_MI,
			etawt.wStatus,
			etawt.wRemark,
			etawt.wGuid,
			etawt.wChipGuid,
			etawt.wIOUGuid,
			etawt.wUpdBy,
			etawt.wAuthBy,
			etawt.wUpdDt
		FROM RollsMary.telb.eTelebetAgentWalletTran etawt

		SELECT @sRecCount = COUNT(*) FROM #sTelebetWalletTran

		EXEC spa.GetRowID_MutV2
			  @pCompNo = @sMainCompNo,   -- int
			  @pTableName = @sThisTableName, -- varchar(50)
			  @pRecNum = @sRecCount,	    -- bigint
			  @pReturnRID = @sRowID OUTPUT; -- bigint

		SET @sStartRID = @sRowID - (@sRecCount);

		UPDATE #sTelebetWalletTran SET RowID = @sStartRID + wRowNum;

		ALTER TABLE [dbo].[TelebetWalletTran] DISABLE TRIGGER ALL
		ALTER TABLE [dbo].[TelebetWalletBal] DISABLE TRIGGER ALL

		IF @pIsCleanUp = 'Y'
		BEGIN
			SELECT @sCount = COUNT(1) FROM [dbo].[TelebetWalletTran]

			PRINT(CONCAT('Clear up dbo.TelebetWalletTran Record:',@sCount))

			TRUNCATE TABLE [dbo].[TelebetWalletTran]


			SELECT @sCount = COUNT(1) FROM [dbo].[TelebetWalletBal]

			PRINT(CONCAT('Clear up dbo.TelebetWalletBal Record:',@sCount))

			TRUNCATE TABLE [dbo].[TelebetWalletBal]
		END

		INSERT INTO dbo.TelebetWalletTran
		(
		    RowID,
		    CompNo,
		    CageCodeIn,
		    CageDate,
		    CageShift,
			PitDate,
		    CrtTimestamp,
		    AgentCodeIn,
			TranType,
		    ActionType,
		    StoreType,
		    CapitalType,
		    CurrCode,
		    Ratio,
		    Amount,
		    AmountC,
		    AmountS,
		    AmountI,
		    AmountCI,
		    AmountMI,
		    SysStatus,
		    Remark,
		    UUID,
		    UUIDChipB,
		    UUIDMarker,
		    UpdBy,
		    AuthBy,
		    UpdDT
		)
		SELECT stwt.RowID,
		    stwt.CompNo,
		    stwt.CageCodeIn,
		    stwt.CageDate,
		    stwt.CageShift,
			stwt.PitDate,
		    stwt.CrtTimestamp,
		    stwt.AgentCodeIn,
			stwt.TranType,
		    stwt.ActionType,
		    stwt.StoreType,
		    stwt.CapitalType,
		    stwt.CurrCode,
		    stwt.Ratio,
		    stwt.Amount,
		    stwt.AmountC,
		    stwt.AmountS,
		    stwt.AmountI,
		    stwt.AmountCI,
		    stwt.AmountMI,
		    stwt.SysStatus,
		    stwt.Remark,
		    stwt.UUID,
		    stwt.UUIDChipB,
		    stwt.UUIDMarker,
		    stwt.UpdBy,
		    stwt.AuthBy,
		    stwt.UpdDT
		FROM #sTelebetWalletTran stwt

		SELECT @sCount = COUNT(1) FROM #sTelebetWalletTran
		PRINT(CONCAT('insert into dbo.TelebetWalletTran Record:',@sCount)) 

		INSERT INTO dbo.TelebetWalletBal
		(
		    AgentCodeIn,
		    CompNo,
		    CageCodeIn,
		    CurrCode,
		    Ratio,
		    ActionType,
		    StoreType,
		    Amount,
		    AmountC,
		    AmountS,
		    AmountI,
		    AmountCI,
		    AmountMI
		)
		SELECT etawb.wAgentCodeIn,
			   etawb.wCompNo,
			   etawb.wCageCodeIn,
			   etawb.wCurrCode,
			   etawb.wRatio,
			   etawb.wActionType,
			   etawb.wType,
			   etawb.wAmount,
			   etawb.wAmount_C,
			   etawb.wAmount_S,
			   etawb.wAmount_I,
			   etawb.wAmount_CI,
			   etawb.wAmount_MI
		FROM RollsMary.telb.eTelebetAgentWalletBal etawb

		SELECT @sCount = COUNT(1) FROM RollsMary.telb.eTelebetAgentWalletBal
		PRINT(CONCAT('insert into dbo.TelebetWalletBal Record:',@sCount)) 

		ALTER TABLE [dbo].[TelebetWalletTran] ENABLE TRIGGER ALL
		ALTER TABLE [dbo].[TelebetWalletBal] ENABLE TRIGGER ALL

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

    IF Object_ID('tempdb..#sTelebetWalletTran') IS NOT NULL
	   DROP TABLE #sTelebetWalletTran;


END
GO
