SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentProfileCustCredit] (
	/*
		******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
	*/
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
	@pReturnResultSet CHAR(1) = 'N',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'AgentProfileCustCredit', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetAgentProfileCustCredit TABLE(
        wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT,
		CrtTimestamp DATETIME2(7),
		LocationGrp	VARCHAR(15),
		AgentCodeIn VARCHAR(14),
		CustomerRID BIGINT,
		OutstandingAmount NUMERIC(18,4),
		CustCreditAmount NUMERIC(18,4),
		ExpiryDate DATETIME2(7),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetAgentProfileCustCredit
	(
	    RowID,
	    CrtTimestamp,
	    LocationGrp,
	    AgentCodeIn,
	    CustomerRID,
		OutstandingAmount,
		CustCreditAmount,
		ExpiryDate,
	    RecStatus,
	    UpdBy,
	    UpdDT
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
		LocationGrp = T.tmp.value('@LocationGrp', 'VARCHAR(15)'),
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		CustomerRID = T.tmp.value('@CustomerRID', 'BIGINT'),
		OutstandingAmount = T.tmp.value('@OutstandingAmount', 'NUMERIC(18,4)'),
		CustCreditAmount = T.tmp.value('@CustCreditAmount', 'NUMERIC(18,4)'),
		ExpiryDate = T.tmp.value('@ExpiryDate', 'DATETIME2(7)'),
		RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
		UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0 
		BEGIN
        	BEGIN TRAN
        END
        
        IF @pActionType = 'I' 
		BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetAgentProfileCustCredit SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetAgentProfileCustCredit
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetAgentProfileCustCredit SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
                SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.AgentProfileCustCredit
			(
			    RowID,
			    CrtTimestamp,
			    LocationGrp,
			    AgentCodeIn,
			    CustomerRID,
			    OutstandingAmount,
			    CustCreditAmount,
			    ExpiryDate,
			    RecStatus,
			    UpdBy,
			    UpdDT
			)
			SELECT
				RowID,
				@sUpdDt,
			    LocationGrp,
			    AgentCodeIn,
			    CustomerRID,
			    OutstandingAmount,
			    CustCreditAmount,
			    ExpiryDate,
			    RecStatus,
			    UpdBy,
			    @sUpdDt
			FROM
				@vDataSet_SetAgentProfileCustCredit
        END
        ELSE IF @pActionType = 'U' 
		BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE apcc
            SET
				CrtTimestamp = tmp.CrtTimestamp,
				LocationGrp = tmp.LocationGrp,
				AgentCodeIn = tmp.AgentCodeIn,
				CustomerRID = tmp.CustomerRID,
				OutstandingAmount = tmp.OutstandingAmount,
				CustCreditAmount = tmp.CustCreditAmount,
				ExpiryDate = tmp.ExpiryDate,
				RecStatus = tmp.RecStatus,
				UpdBy = tmp.UpdBy,
				UpdDT = @sUpdDt
			FROM 
				dbo.AgentProfileCustCredit apcc
			INNER JOIN 
				@vDataSet_SetAgentProfileCustCredit tmp
					ON apcc.RowID = tmp.RowID
        END
        ELSE IF @pActionType = 'D' BEGIN
		  UPDATE dbo.AgentProfileCustCredit SET RecStatus = 'T',UpdBy = tmp.UpdBy, UpdDT = @sUpdDt 
		  FROM dbo.AgentProfileCustCredit apcc INNER JOIN @vDataSet_SetAgentProfileCustCredit tmp ON apcc.RowID = tmp.RowID
        END

		-- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT RowID = RowID FROM @vDataSet_SetAgentProfileCustCredit
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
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
