SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetTranDtl] (
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
	@pReturnResultSet CHAR(1) = 'N',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT,
	@pReturnRID BIGINT OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'TelebetTranDtl', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetTelebetTranDtl TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT,
		AdmissionID BIGINT,
		TelbTranVer INT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		PitDate DATE,
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2),
		CrtTimestamp DATETIME2(7),
		ActionType VARCHAR(20),
		Amount NUMERIC(18,4),
		AmountC NUMERIC(18,4),
		AmountS NUMERIC(18,4),
		AmountI NUMERIC(18,4),
		AmountCI NUMERIC(18,4),
		AmountMI NUMERIC(18,4),
		TotAmount NUMERIC(18,4),
		TotAmountC NUMERIC(18,4),
		TotAmountS NUMERIC(18,4),
		TotAmountI NUMERIC(18,4),
		TotAmountCI NUMERIC(18,4),
		TotAmountMI NUMERIC(18,4),
		WithdrawalCapital NUMERIC(18,4),
		WithdrawalWin NUMERIC(18,4),
		SysStatus CHAR(1),
		ResponseStatus CHAR(1),
		UUID VARCHAR(30),
		RefRID BIGINT,
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		ReservedBy BIGINT
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetTelebetTranDtl
	(
	    RowID,
	    AdmissionID,
		TelbTranVer,
	    CompNo,
	    CageCodeIn,
		PitDate,
		PitYear,
		PitMonth,
	    CrtTimestamp,
	    ActionType,
	    Amount,
	    AmountC,
	    AmountS,
	    AmountI,
	    AmountCI,
	    AmountMI,
	    TotAmount,
	    TotAmountC,
	    TotAmountS,
	    TotAmountI,
	    TotAmountCI,
	    TotAmountMI,
	    WithdrawalCapital,
	    WithdrawalWin,
	    SysStatus,
	    ResponseStatus,
	    UUID,
	    RefRID,
	    UpdBy,
	    UpdDT,
		ReservedBy
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		AdmissionID = T.tmp.value('@AdmissionID', 'BIGINT'),
		TelbTranVer = T.tmp.value('@TelbTranVer', 'INT'),
		CompNo = T.tmp.value('@CompNo', 'INT'),
		CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
		PitDate = T.tmp.value('@PitDate', 'DATE'),
		PitYear = T.tmp.value('@PitYear', 'VARCHAR(4)'),
		PitMonth = T.tmp.value('@PitMonth', 'VARCHAR(2)'),
		CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
		ActionType = T.tmp.value('@ActionType', 'VARCHAR(20)'),
		Amount = T.tmp.value('@Amount', 'NUMERIC(18,4)'),
		AmountC = T.tmp.value('@AmountC', 'NUMERIC(18,4)'),
		AmountS = T.tmp.value('@AmountS', 'NUMERIC(18,4)'),
		AmountI = T.tmp.value('@AmountI', 'NUMERIC(18,4)'),
		AmountCI = T.tmp.value('@AmountCI', 'NUMERIC(18,4)'),
		AmountMI = T.tmp.value('@AmountMI', 'NUMERIC(18,4)'),
		TotAmount = T.tmp.value('@TotAmount', 'NUMERIC(18,4)'),
		TotAmountC = T.tmp.value('@TotAmountC', 'NUMERIC(18,4)'),
		TotAmountS = T.tmp.value('@TotAmountS', 'NUMERIC(18,4)'),
		TotAmountI = T.tmp.value('@TotAmountI', 'NUMERIC(18,4)'),
		TotAmountCI = T.tmp.value('@TotAmountCI', 'NUMERIC(18,4)'),
		TotAmountMI = T.tmp.value('@TotAmountMI', 'NUMERIC(18,4)'),
		WithdrawalCapital = T.tmp.value('@WithdrawalCapital', 'NUMERIC(18,4)'),
		WithdrawalWin = T.tmp.value('@WithdrawalWin', 'NUMERIC(18,4)'),
		SysStatus = T.tmp.value('@SysStatus', 'CHAR(1)'),
		ResponseStatus = T.tmp.value('@ResponseStatus', 'CHAR(1)'),
		UUID = T.tmp.value('@UUID', 'VARCHAR(30)'),
		RefRID = T.tmp.value('@RefRID', 'BIGINT'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
		UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		ReservedBy = T.tmp.value('@ReservedBy', 'BIGINT')

    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
        
        IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetTelebetTranDtl SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetTelebetTranDtl
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC RollsMary.spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetTelebetTranDtl SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
                SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.TelebetTranDtl
			(
			    RowID,
			    AdmissionID,
				TelbTranVer,
			    CompNo,
			    CageCodeIn,
				PitDate,
				PitYear,
				PitMonth,
			    CrtTimestamp,
			    ActionType,
			    Amount,
			    AmountC,
			    AmountS,
			    AmountI,
			    AmountCI,
			    AmountMI,
			    TotAmount,
			    TotAmountC,
			    TotAmountS,
			    TotAmountI,
			    TotAmountCI,
			    TotAmountMI,
			    WithdrawalCapital,
			    WithdrawalWin,
			    SysStatus,
			    ResponseStatus,
			    UUID,
			    RefRID,
			    UpdBy,
			    UpdDT,
				ReservedBy
			)
			SELECT
				RowID,
			    AdmissionID,
				TelbTranVer,
			    CompNo,
			    CageCodeIn,
				PitDate,
				PitYear,
				PitMonth,
			    dbo.fnUTC8Now(),
			    ActionType,
			    Amount,
			    AmountC,
			    AmountS,
			    AmountI,
			    AmountCI,
			    AmountMI,
			    TotAmount,
			    TotAmountC,
			    TotAmountS,
			    TotAmountI,
			    TotAmountCI,
			    TotAmountMI,
			    WithdrawalCapital,
			    WithdrawalWin,
			    SysStatus,
			    ResponseStatus,
			    UUID,
			    RefRID,
			    UpdBy,
			    @sUpdDt,
				ReservedBy
			FROM
				@vDataSet_SetTelebetTranDtl
        END
        ELSE IF @pActionType = 'U' BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ttd
            SET
				AdmissionID = tmp.AdmissionID,
				TelbTranVer = tmp.TelbTranVer,
				CompNo = tmp.CompNo,
				CageCodeIn = tmp.CageCodeIn,
				PitDate	= tmp.PitDate,
				PitYear	= tmp.PitYear,
				PitMonth	= tmp.PitMonth,
				CrtTimestamp = tmp.CrtTimestamp,
				ActionType = tmp.ActionType,
				Amount = tmp.Amount,
				AmountC = tmp.AmountC,
				AmountS = tmp.AmountS,
				AmountI = tmp.AmountI,
				AmountCI = tmp.AmountCI,
				AmountMI = tmp.AmountMI,
				TotAmount = tmp.TotAmount,
				TotAmountC = tmp.TotAmountC,
				TotAmountS = tmp.TotAmountS,
				TotAmountI = tmp.TotAmountI,
				TotAmountCI = tmp.TotAmountCI,
				TotAmountMI = tmp.TotAmountMI,
				WithdrawalCapital = tmp.WithdrawalCapital,
				WithdrawalWin = tmp.WithdrawalWin,
				SysStatus = tmp.SysStatus,
				ResponseStatus = tmp.ResponseStatus,
				UUID = tmp.UUID,
				RefRID = tmp.RefRID,
				UpdBy = tmp.UpdBy,
				UpdDT = @sUpdDt,
				ReservedBy = tmp.ReservedBy
            FROM
            	dbo.TelebetTranDtl ttd
            INNER JOIN
            	@vDataSet_SetTelebetTranDtl tmp ON ttd.RowID = tmp.RowID
        END
        ELSE IF @pActionType = 'D' BEGIN
        	--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
        END

		-- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT
        		RowID = RowID
			FROM
        		@vDataSet_SetTelebetTranDtl
		END

		SELECT @pReturnRID = RowID FROM @vDataSet_SetTelebetTranDtl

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
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

		   

END


GO
