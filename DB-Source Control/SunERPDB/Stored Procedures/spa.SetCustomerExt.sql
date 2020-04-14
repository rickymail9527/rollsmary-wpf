SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerExt]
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
        @sThisTableName			VARCHAR(50) = 'CustomerExt', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetCustomerExt TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CustomerRID			BIGINT, 		
		ExtType				VARCHAR(30), 
		ExtValue			NVARCHAR(200), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetCustomerExt
	(
	    RowID,
	    CustomerRID,
	    ExtType,
	    ExtValue,
	    UpdBy,
	    UpdDT,
		RecordState
	)	
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		CustomerRID		= T.tmp.value('@CustomerRID',	'BIGINT'), 		
		ExtType			= T.tmp.value('@ExtType',		'VARCHAR(30)'), 
		ExtValue		= T.tmp.value('@ExtValue',		'NVARCHAR(200)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'CHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

		
	UPDATE vdssce
	SET vdssce.RecordState = CASE WHEN ce.ExtType IS NULL THEN 'I' ELSE vdssce.RecordState END
	FROM @vDataSet_SetCustomerExt vdssce
	LEFT JOIN dbo.CustomerExt ce
		ON ce.CustomerRID = vdssce.CustomerRID
		AND ce.ExtType = vdssce.ExtType

    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCustomerExt))
				BEGIN

					IF (SELECT RecordState FROM @vDataSet_SetCustomerExt WHERE wRowNum = @sLoopStart) = 'I' BEGIN

						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

						INSERT INTO dbo.CustomerExt
						(
						    RowID,
						    CustomerRID,
						    CrtTimestamp,
						    ExtType,
						    ExtValue,
						    UpdBy,
						    UpdDT
						)						
						SELECT							
                            @sRowID,
                            CustomerRID,
							dbo.fnUTC8Now(),
                            ExtType,
                            ExtValue,
                            UpdBy,
                            @sUpdDt                            
						FROM
							@vDataSet_SetCustomerExt 
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM @vDataSet_SetCustomerExt where wRowNum = @sLoopStart) = 'U' BEGIN						

						UPDATE 
							ce
						SET
							ce.ExtValue = tmp.ExtValue,
							UpdBy = tmp.UpdBy, 
							UpdDt = @sUpdDt
						FROM dbo.CustomerExt ce
						INNER JOIN @vDataSet_SetCustomerExt tmp 
							ON tmp.wRowNum = @sLoopStart 
							AND tmp.CustomerRID = ce.CustomerRID
							AND tmp.ExtType = ce.ExtType

					END
					ELSE IF (SELECT RecordState FROM @vDataSet_SetCustomerExt where wRowNum = @sLoopStart) = 'D' BEGIN

						--SET @pErrCode = 1;
						--RAISERROR ('Deleted operation is not allowed', 16, 1);
						DELETE ce
						FROM dbo.CustomerExt ce
						INNER JOIN @vDataSet_SetCustomerExt tmp 
						ON tmp.RowID = ce.RowID
						
					END

					Set @sLoopStart = @sLoopStart + 1
	
				END
	
           IF @sBeginTranCount = 0 AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;
		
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
