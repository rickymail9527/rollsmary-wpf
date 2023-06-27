SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerRelateLog]
	@pXML			XML,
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
        @sNow				DATETIME2(7) = dbo.fnUTC8Now(),
		@sBeginTranCount	INT = 0

	DECLARE @vDataSet_SetCustomerRelateLog TABLE(
		CustomerRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		RecStatus			CHAR(1),
		RecType			    VARCHAR(20),
		UpdBy				BIGINT
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetCustomerRelateLog
	(
	    CustomerRID,
	    AgentCodeIn,
	    RecStatus,
		RecType,
	    UpdBy
	)
	SELECT	
		CustomerRID		= T.tmp.value('@CustomerRID',	'BIGINT'), 
		AgentCodeIn		= T.tmp.value('@AgentCodeIn',	'VARCHAR(14)'), 
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'), 
		RecType			= T.tmp.value('@RecType',		'VARCHAR(20)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@CustomerRID', 'BIGINT') IS NOT NULL
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			INSERT INTO dbo.CustomerRelateLog
			(
			    CrtTimestamp,
			    CustomerRID,
			    AgentCodeIn,
			    RecStatus,
			    RecType,
			    UpdBy
			)
			SELECT 
			@sNow,
			vdsscrl.CustomerRID,
            vdsscrl.AgentCodeIn,
            vdsscrl.RecStatus,
			vdsscrl.RecType,
            vdsscrl.UpdBy 
			FROM @vDataSet_SetCustomerRelateLog AS vdsscrl

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		 DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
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
                   EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
        END CATCH;

		   

END


GO
