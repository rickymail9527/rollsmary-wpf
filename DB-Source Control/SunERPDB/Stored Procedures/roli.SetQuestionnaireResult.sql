SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[SetQuestionnaireResult]
	@pXML			XML,
	@pMainCompNo	INT,
	@pActionType	CHAR(1), -- I/U/D
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
    

	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'eQuestionnaireResult', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now();

	DECLARE @vDataSet_SetQuestionnaireResult TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT,
		wAgentCodeIn		VARCHAR(14) ,
		wCompNo				INT,
		wVersion			INT,
		wQuestion			VARCHAR(5),
		wValue				VARCHAR(100),
		wOtherValue			NVARCHAR(200),
		wHandledBy			BIGINT,
		wApprovedBy			BIGINT,
		wUpdBy				BIGINT,
		wUpdDt				DATETIME2(7)
    );

	DECLARE @vTemp_RowIDs TABLE (
		RowID				BIGINT
	);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO	 @vDataSet_SetQuestionnaireResult
	(
	    RowID,
	    wAgentCodeIn,
	    wCompNo,
	    wVersion,
	    wQuestion,
	    wValue,
	    wOtherValue,
	    wHandledBy,
	    wApprovedBy,
	    wUpdBy,
	    wUpdDt
	)
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'),
	    wAgentCodeIn	= T.tmp.value('@AgentCodeIn',	'VARCHAR(14)'),
	    wCompNo			= T.tmp.value('@CompNo',		'INT'),
	    wVersion		= T.tmp.value('@Version',		'INT'),
	    wQuestion		= T.tmp.value('@Question',		'VARCHAR(5)'),
	    wValue			= T.tmp.value('@Value',		'VARCHAR(100)'),
	    wOtherValue		= T.tmp.value('@OtherValue',	'NVARCHAR(200)'),
	    wHandledBy		= T.tmp.value('@HandledBy',	'BIGINT'),
	    wApprovedBy		= T.tmp.value('@ApprovedBy',	'BIGINT'),
	    wUpdBy			= T.tmp.value('@UpdBy',		'BIGINT'),
	    wUpdDt			= T.tmp.value('@UpdDt',		'DATETIME2(7)')
	FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

		IF @sBeginTranCount = 0 
		BEGIN
			BEGIN TRAN
		END

		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetQuestionnaireResult))
		BEGIN
			IF @pActionType = 'I'
			BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				INSERT INTO RollsMary.dbo.eQuestionnaireResult
				(
				    RowID,
				    wAgentCodeIn,
				    wCompNo,
				    wVersion,
				    wQuestion,
				    wValue,
				    wOtherValue,
				    wHandledBy,
				    wApprovedBy,
				    wUpdBy,
				    wUpdDt
				)
				SELECT
                    @sRowID,
					wAgentCodeIn,
				    wCompNo,
				    wVersion,
				    wQuestion,
				    wValue,
				    wOtherValue,
				    wHandledBy,
				    wApprovedBy,
				    wUpdBy,
				    @sUpdDt                     
				FROM
					@vDataSet_SetQuestionnaireResult
				WHERE 
					wRowNum = @sLoopStart

				-- insert sRowID to @vTemp_RowIDs
				INSERT INTO @vTemp_RowIDs
				(
				    RowID
				)
				VALUES
				(@sRowID)
			END
			Set @sLoopStart = @sLoopStart + 1
		END
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END

		SELECT RowID
		FROM @vTemp_RowIDs
	END	TRY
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
        SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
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
