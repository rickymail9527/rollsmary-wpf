SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSupremeAdminPermission]
    (
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

        DECLARE @sThisTableName VARCHAR(50) = 'SupremeAdminPermission' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
	    ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SupremeAdminPermission
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SupremeAdminPermission ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SupremeAdminPermission ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetSupremeAdminPermission
        FROM    
			OPENJSON(@pJson)		
		WITH (
         UserRid BIGINT, FunctionCode VARCHAR(100), CrtTimestamp DATETIME2(7), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetSupremeAdminPermission
						WHERE   RecordState = 'I' )
                BEGIN
				
					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetSupremeAdminPermission


                    INSERT  INTO [dbo].[SupremeAdminPermission]
                            ( UserRid, FunctionCode, CrtTimestamp, RecStatus, UpdBy, UpdDT)
                            SELECT UserRid, FunctionCode, @sNow, RecStatus, UpdBy, @sNow FROM #sDataSet_SetSupremeAdminPermission
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetSupremeAdminPermission
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE sap_t SET UserRid = tmp.UserRid, FunctionCode = tmp.FunctionCode, UpdDT = @sNow, RecStatus = tmp.RecStatus, UpdBy = tmp.UpdBy
					FROM [dbo].[SupremeAdminPermission] sap_t 
					INNER JOIN #sDataSet_SetSupremeAdminPermission tmp ON sap_t.UserRid = tmp.UserRid AND sap_t.FunctionCode = tmp.FunctionCode					
                    WHERE tmp.RecordState = 'U';
                END;

       
           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT  UserRid
				FROM #sDataSet_SetSupremeAdminPermission;
			END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;

			IF @pErrMsg = '' BEGIN
				SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
			END

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log	
					 EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
                END;
            ELSE
                THROW;             			
                              
        END CATCH;
        
        IF OBJECT_ID('tempdb..#sDataSet_SetSupremeAdminPermission') IS NOT NULL
            DROP TABLE #sDataSet_SetSupremeAdminPermission;
    END;
GO
