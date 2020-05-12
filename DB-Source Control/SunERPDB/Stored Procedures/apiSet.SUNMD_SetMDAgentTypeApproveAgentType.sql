SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUNMD_SetMDAgentTypeApproveAgentType]
	@pRequestRID		BIGINT,
	@pAgentType         VARCHAR(15),
	@pAgentCodeIn		VARCHAR(14),
	@pUpdBy				BIGINT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken        VARCHAR(64),
	@pErrCode			INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		RowID BIGINT
	)
	SELECT * FROM @sResult sr RETURN
	--*/

	DECLARE	
	    @sBaseJson				NVARCHAR(MAX),	
		@sRequestJson		    NVARCHAR(MAX),	
		@sBeginTranCount		INT = 0

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
    
	SET @sBeginTranCount = @@trancount;

    CREATE TABLE #sRtn
	(
		RowID BIGINT
	)


	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		INSERT INTO @BaseJsonDataTable
		(
		    TestMode,
		    NonceToken
		)
		VALUES
		(   @pTestMode, -- TestMode - int
		    @pNonceToken -- NonceToken - varchar(64)
		    )

		SET @sBaseJson = ''
		  SELECT @sBaseJson =
		( SELECT  bjdt.TestMode,    
			      bjdt.NonceToken
				  FROM @BaseJsonDataTable AS bjdt
				  FOR JSON PATH, INCLUDE_NULL_VALUES);

		SET @sRequestJson = ''
		  SELECT @sRequestJson =
		( SELECT  mata.RowID,    
			      mata.AgentCodeIn,
			      mata.RefNo,
			      @pAgentType AS AgentType,
			      mata.RecStatus,
			      mata.Remark,
			      mata.CrtTimestamp,
			      mata.UpdDT,
			      @pUpdBy AS UpdBy,
				  mata.CrtBy,
				  mata.ApprovedBy,
				  'U' AS RecordState
				  FROM dbo.MDAgentTypeApprove AS mata 
				  WHERE mata.RowID = @pRequestRID
				  FOR JSON PATH, INCLUDE_NULL_VALUES);
        
		INSERT INTO #sRtn
		EXEC spa.SetMDAgentTypeApprove @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                               @pJson = @sRequestJson,                 -- nvarchar(max)
		                               @pMainCompNo = 0,             -- int
		                               @pIsReturnRID = 'Y',           -- char(1)
		                               @pErrCode = @pErrCode OUTPUT, -- int
		                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	 
		SELECT TOP(1)RowID FROM #sRtn
		
		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END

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
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sTmpShiftList') IS NOT NULL 
		DROP TABLE #sTmpShiftList

END

GO
