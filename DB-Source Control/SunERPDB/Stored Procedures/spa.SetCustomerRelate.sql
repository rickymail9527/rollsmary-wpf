SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerRelate]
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
        @sThisTableName			VARCHAR(50) = 'CustomerRelate', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now(),
		@sXML					XML

	DECLARE @vDataSet_SetCustomerRelate TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        CustomerRID			BIGINT, 
		AgentCodeIn			VARCHAR(14), 
		RecStatus			CHAR(1), 
		RecType				varchar(20),
		DelBy				BIGINT,
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetCustomerRelate
	(
	    CustomerRID,
	    AgentCodeIn,
	    RecStatus,
		RecType,
	    UpdBy,
	    UpdDT,
	    RecordState
	)	
	SELECT
		CustomerRID		= T.tmp.value('@CustomerRID',	'BIGINT'), 
		AgentCodeIn		= T.tmp.value('@AgentCodeIn',	'VARCHAR(14)'), 
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'), 
		RecType			= T.tmp.value('@RecType',	'VARCHAR(20)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@CustomerRID', 'BIGINT') IS NOT NULL
	
	

	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			IF (
			SELECT COUNT(1) FROM @vDataSet_SetCustomerRelate 
			WHERE 
			(AgentCodeIn = '' OR CustomerRID = 0)
			) > 0 
			BEGIN
				SET @pErrCode = 1
				SET @pErrMsg = N'相關戶口/ 客人參數錯誤, 請重申輸入';

				RAISERROR (@pErrMsg, 16, 1);
			END

				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCustomerRelate))
				BEGIN

					IF (SELECT RecordState FROM @vDataSet_SetCustomerRelate WHERE wRowNum = @sLoopStart) = 'I' BEGIN
						INSERT INTO dbo.CustomerRelate
						(
						    CustomerRID,
						    AgentCodeIn,
						    RecStatus,
							RecType,					
						    UpdBy,
						    UpdDT
						)
						SELECT
                            CustomerRID,
                            AgentCodeIn,
                            RecStatus,
							RecType,
                            UpdBy,
                            UpdDT
						FROM
							@vDataSet_SetCustomerRelate 
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM @vDataSet_SetCustomerRelate where wRowNum = @sLoopStart) = 'U' BEGIN						

						UPDATE 
							cr
						SET
							cr.RecStatus = tmp.RecStatus,				
							UpdBy = tmp.UpdBy, 
							UpdDt = @sUpdDt
						FROM dbo.CustomerRelate cr
						INNER JOIN @vDataSet_SetCustomerRelate tmp 
							ON tmp.wRowNum = @sLoopStart 
							AND cr.CustomerRID = tmp.CustomerRID
							AND tmp.AgentCodeIn = cr.AgentCodeIn

					END
					ELSE IF (SELECT RecordState FROM @vDataSet_SetCustomerRelate where wRowNum = @sLoopStart) = 'D' BEGIN
											
						UPDATE 
							cr
						SET
							cr.RecStatus = 'T',
							UpdBy = tmp.UpdBy, 
							UpdDt = @sUpdDt						
						FROM dbo.CustomerRelate cr
						INNER JOIN @vDataSet_SetCustomerRelate tmp 
							ON tmp.wRowNum = @sLoopStart 
							AND cr.CustomerRID = tmp.CustomerRID
							AND tmp.AgentCodeIn = cr.AgentCodeIn

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END

				--SetCustomerRelateLog
				SET @sXML = '';
				SELECT @sXML = (
				SELECT
                    vdsscr.CustomerRID,
                    vdsscr.AgentCodeIn,
                    vdsscr.RecStatus,
                    vdsscr.RecType, 
                    vdsscr.UpdBy
					FROM @vDataSet_SetCustomerRelate AS vdsscr
				FOR XML RAW('Record'), ROOT('DataSet')
				);

				EXEC spa.SetCustomerRelateLog @pXML = @sXML,                 -- xml
				                              @pMainCompNo = @pMainCompNo,             -- int
				                              @pTestMode = @pTestMode,               -- int
				                              @pNonceToken = @pNonceToken,            -- varchar(64)
				                              @pErrCode = @pErrCode OUTPUT, -- int
				                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
				    RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;
		
	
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
