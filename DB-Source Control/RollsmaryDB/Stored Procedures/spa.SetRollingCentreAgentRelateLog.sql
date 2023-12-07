SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetRollingCentreAgentRelateLog]
	@pXML				XML,
    @pMainCompNo		INT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken		VARCHAR(64), 
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'eRollingCentreAgentRelateLog', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	--SELECT @sRowID AS RowID
	--RETURN

	DECLARE @vDataSet_SetRollingCentreAgentRelateLog TABLE
	(
		wCurDateTime DATETIME2(7),
		wBatchGuid VARCHAR(30),
		wUpdBy BIGINT,
		wAuthBy BIGINT,
		wLogData NVARCHAR(MAX)
	);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetRollingCentreAgentRelateLog
	(
		wCurDateTime,
	    wBatchGuid,		
		wUpdBy,
		wAuthBy,
		wLogData
	)
	SELECT 
		   wCurDateTime = T.tmp.value('@wCurDateTime', 'DATETIME2(7)'),
		   wBatchGuid = T.tmp.value('@wBatchGuid', 'VARCHAR(30)'),
		   wUpdBy = T.tmp.value('@wUpdBy', 'BIGINT'),
		   wAuthBy = T.tmp.value('@wAuthBy', 'BIGINT'),
		   wLogData = T.tmp.value('@wLogData', 'NVARCHAR(MAX)')
	FROM @pXML.nodes('/DataSet/Record') T(tmp)

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

			
		INSERT INTO dbo.eRollingCentreAgentRelateLog
		(
		    wBatchGuid,
		    wCurDateTime,
		    wUpdBy,
		    wAuthBy,
		    wLogData
		)
		SELECT 
			wBatchGuid,
			wCurDateTime = GETDATE(),
			wUpdBy,
			wAuthBy,
			wLogData 
		FROM @vDataSet_SetRollingCentreAgentRelateLog 
  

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
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END
		ELSE
				THROW
    END CATCH



END







GO
