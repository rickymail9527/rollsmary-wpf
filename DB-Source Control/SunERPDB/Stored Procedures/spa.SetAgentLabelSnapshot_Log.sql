SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentLabelSnapshot_Log]
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE
    	@sBeginTranCount		INT = 0,
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetAgentLabelSnapshot_Log TABLE
		(
			wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY ,
			RowID BIGINT ,
			AgentCodeIn VARCHAR(14) ,
			LabelCode VARCHAR(30) ,
			CrtTimestamp DATETIME2(7) ,
			UpdDT DATETIME2(7) ,
			RecStatus VARCHAR(1)
		);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetAgentLabelSnapshot_Log 
	( 
	RowID ,
	AgentCodeIn ,
	LabelCode ,
	CrtTimestamp ,
	UpdDT ,
	RecStatus )
    SELECT RowID = T.tmp.value('@RowID', 'BIGINT') ,
            AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') ,
            LabelCode = T.tmp.value('@LabelCode', 'VARCHAR(30)') ,
            CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)') ,
            UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)') ,
            RecStatus = T.tmp.value('@RecStatus', 'VARCHAR(1)')
    FROM   @pXML.nodes('/DataSet/Record') T(tmp)
    WHERE  T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL;



	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
        
        IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetAgentLabelSnapshot_Log SET RowID = 0;
        

			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.AgentLabelSnapshot_Log 
			( 
			AgentCodeIn ,
			LabelCode ,
			CrtTimestamp ,
			UpdDT ,
			RecStatus 
			)
			SELECT 
                   AgentCodeIn ,
                   LabelCode ,
                   CrtTimestamp ,
                   UpdDT ,
                   RecStatus 
			FROM @vDataSet_SetAgentLabelSnapshot_Log
        END;
        ELSE IF @pActionType = 'U' BEGIN
        	SET @pErrCode = 1;
			RAISERROR ('Update operation is not allowed', 16, 1);
			
        END;
        ELSE IF @pActionType = 'D' BEGIN
        	SET @pErrCode = 1;
			RAISERROR ('Delete operation is not allowed', 16, 1);

        END;



       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
		
    END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END;
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END;
		ELSE
				THROW;
    END CATCH;

	   

END;
GO
