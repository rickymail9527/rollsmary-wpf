SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetRollingSettleTran] (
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
        @sThisTableName			VARCHAR(50) = 'TelebetRollingSettleTran', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetTelebetRollingSettleTran TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		PitDate DATE,
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2),
		AgentCodeIn VARCHAR(14),
		CurrCode VARCHAR(3),
		RollingCommission NUMERIC(18,4),
		UUID VARCHAR(30),
		SysStatus CHAR(1),
		UpdBy BIGINT
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetTelebetRollingSettleTran
	(
		RowID,
		PitDate,
		PitYear,
		PitMonth,
	    AgentCodeIn,
	    CurrCode,
		RollingCommission,
		UUID,
	    SysStatus,
	    UpdBy
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		PitDate = T.tmp.value('@PitDate', 'DATE'),
		PitYear = T.tmp.value('@PitYear', 'VARCHAR(4)'),
		PitMonth = T.tmp.value('@PitMonth', 'VARCHAR(2)'),
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		RollingCommission = T.tmp.value('@RollingCommission', 'NUMERIC(18,4)'),
		UUID = T.tmp.value('@UUID', 'VARCHAR(30)'),
		SysStatus = T.tmp.value('@SysStatus', 'CHAR(1)'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0 
		BEGIN
        	BEGIN TRAN
        END
        
        IF @pActionType = 'I' 
		BEGIN
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.TelebetRollingSettleTran
			(
				PitDate,
				PitYear,
				PitMonth,
				AgentCodeIn,
				CurrCode,
				RollingCommission,
				UUID,
				SysStatus,
				UpdBy,
				UpdDT
			)
			SELECT
				PitDate,
				PitYear,
				PitMonth,
				AgentCodeIn,
				CurrCode,
				RollingCommission,
				UUID,
				SysStatus,
				UpdBy,
				@sUpdDt
			FROM
				@vDataSet_SetTelebetRollingSettleTran
        END
        ELSE IF @pActionType = 'U' 
		BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE tt
            SET
				PitDate	= tmp.PitDate,
				PitYear	= tmp.PitYear,
				PitMonth	= tmp.PitMonth,
				AgentCodeIn = tmp.AgentCodeIn,
				CurrCode = tmp.CurrCode,
				RollingCommission = tmp.RollingCommission,
				UUID = tmp.UUID,
				SysStatus = tmp.SysStatus,
				UpdBy = tmp.UpdBy,
				UpdDT = @sUpdDt
			FROM 
				dbo.TelebetRollingSettleTran tt
			INNER JOIN 
				@vDataSet_SetTelebetRollingSettleTran tmp
					ON tt.RowID = tmp.RowID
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
			SELECT RowID = RowID FROM @vDataSet_SetTelebetRollingSettleTran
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
