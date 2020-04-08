SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentProfileCallPeriod] (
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
        @sThisTableName			VARCHAR(50) = 'AgentProfileCallPeriod', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetAgentProfileCallPeriod TABLE(
        wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT,
		CrtTimestamp DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		AuthAgentCodeIn VARCHAR(14),
		UsrSMSTelRID BIGINT,
		WeekDayList VARCHAR(50),
		StartTime TIME(7),
		EndTime TIME(7),
		TelStatus CHAR(1),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetAgentProfileCallPeriod
	(
	    RowID,
	    CrtTimestamp,
	    AgentCodeIn,
	    AuthAgentCodeIn,
	    UsrSMSTelRID,
		WeekDayList,
		StartTime,
		EndTime,
		TelStatus,
	    RecStatus,
	    UpdBy,
	    UpdDT
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		AuthAgentCodeIn = T.tmp.value('@AuthAgentCodeIn', 'VARCHAR(14)'),
		UsrSMSTelRID = T.tmp.value('@UsrSMSTelRID', 'BIGINT'),
		WeekDayList = T.tmp.value('@WeekDayList', 'VARCHAR(50)'),
		StartTime = T.tmp.value('@StartTime', 'TIME(7)'),
		EndTime = T.tmp.value('@EndTime', 'TIME(7)'),
		TelStatus = T.tmp.value('@TelStatus', 'CHAR(1)'),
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
			UPDATE @vDataSet_SetAgentProfileCallPeriod SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetAgentProfileCallPeriod
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetAgentProfileCallPeriod SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
                SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.AgentProfileCallPeriod
			(
			    RowID,
			    CrtTimestamp,
			    AgentCodeIn,
			    AuthAgentCodeIn,
			    UsrSMSTelRID,
			    WeekDayList,
			    StartTime,
			    EndTime,
				TelStatus,
			    RecStatus,
			    UpdBy,
			    UpdDT
			)
			SELECT
				RowID,
				@sUpdDt,
			    AgentCodeIn,
			    AuthAgentCodeIn,
			    UsrSMSTelRID,
			    WeekDayList,
			    StartTime,
			    EndTime,
				TelStatus,
			    RecStatus,
			    UpdBy,
			    @sUpdDt
			FROM
				@vDataSet_SetAgentProfileCallPeriod
        END
        ELSE IF @pActionType = 'U' 
		BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE apcp
            SET
				CrtTimestamp = tmp.CrtTimestamp,
				AgentCodeIn = tmp.AgentCodeIn,
				AuthAgentCodeIn = tmp.AuthAgentCodeIn,
				UsrSMSTelRID = tmp.UsrSMSTelRID,
				WeekDayList = tmp.WeekDayList,
				StartTime = tmp.StartTime,
				EndTime = tmp.EndTime,
				TelStatus = tmp.TelStatus,
				RecStatus = tmp.RecStatus,
				UpdBy = tmp.UpdBy,
				UpdDT = @sUpdDt
			FROM 
				dbo.AgentProfileCallPeriod apcp
			INNER JOIN 
				@vDataSet_SetAgentProfileCallPeriod tmp
					ON apcp.RowID = tmp.RowID
        END
        ELSE IF @pActionType = 'D' BEGIN
            --SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);
			UPDATE dbo.AgentProfileCallPeriod SET RecStatus = 'T',UpdBy = tmp.UpdBy, UpdDT = @sUpdDt
			FROM dbo.AgentProfileCallPeriod apcp 
			INNER JOIN @vDataSet_SetAgentProfileCallPeriod tmp
					ON apcp.RowID = tmp.RowID  
        END

		-- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT RowID = RowID FROM @vDataSet_SetAgentProfileCallPeriod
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
