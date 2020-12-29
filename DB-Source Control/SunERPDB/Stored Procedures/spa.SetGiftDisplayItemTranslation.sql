SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetGiftDisplayItemTranslation]
    (
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pIsReturnRID CHAR(1) = 'N',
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

        DECLARE @sThisTableName VARCHAR(50) = 'GiftDisplayItemTranslation' ,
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
		INTO #sBaseDataSet_GiftDisplayItemTranslation
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_GiftDisplayItemTranslation ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_GiftDisplayItemTranslation ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetGiftDisplayItemTranslation
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, GiftDisplayItemRID BIGINT, LanguageCode VARCHAR(10), Content NVARCHAR(500), RecStatus CHAR(1), CrtTimestamp DATETIME2(7), UpdDT DATETIME2(7), UpdBy BIGINT, CrtBy BIGINT, RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetGiftDisplayItemTranslation
						WHERE RecordState = 'D' )
            BEGIN			
				--PRINT('D')
                --;THROW 70002, 'Deleted operation is not allowed', 1;
                UPDATE  gdit_t
                SET     RecStatus = 'T' ,
                        UpdDT = @sNow
                FROM    [dbo].[GiftDisplayItemTranslation] gdit_t
                        INNER JOIN #sDataSet_SetGiftDisplayItemTranslation tmp ON gdit_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END; 
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftDisplayItemTranslation
						WHERE RecordState = 'U' )
            BEGIN

                UPDATE gdit_t 
					SET 
						GiftDisplayItemRID = ISNULL(tmp.GiftDisplayItemRID, gdit_t.GiftDisplayItemRID), 
						LanguageCode = ISNULL(tmp.LanguageCode, gdit_t.LanguageCode), 
						Content = ISNULL(tmp.Content, gdit_t.Content), 
						RecStatus = ISNULL(tmp.RecStatus, gdit_t.RecStatus), 
						UpdDT = @sNow, 
						UpdBy = ISNULL(tmp.UpdBy, gdit_t.UpdBy)
					FROM [dbo].[GiftDisplayItemTranslation] gdit_t 
					INNER JOIN #sDataSet_SetGiftDisplayItemTranslation tmp 
					ON gdit_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftDisplayItemTranslation
						WHERE   RecordState = 'I' )
            BEGIN
                -- Set RowID by Sequence
                UPDATE #sDataSet_SetGiftDisplayItemTranslation
                SET RowID = 0 WHERE RecordState = 'I';

                SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetGiftDisplayItemTranslation

                WHILE @sCurrIndex <= @sRecCount BEGIN
                        IF EXISTS ( SELECT 1 FROM #sDataSet_SetGiftDisplayItemTranslation
                                    WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
                        BEGIN
                            EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
                            UPDATE #sDataSet_SetGiftDisplayItemTranslation
                            SET RowID = @sRowID WHERE RowNum = @sCurrIndex
                        END
                    SET @sCurrIndex = @sCurrIndex + 1;
                END	

                INSERT  INTO [dbo].[GiftDisplayItemTranslation]
                        ( RowID, GiftDisplayItemRID, LanguageCode, Content, RecStatus, CrtTimestamp, UpdDT, UpdBy, CrtBy)
                        SELECT RowID, GiftDisplayItemRID, LanguageCode, Content, RecStatus, @sNow, @sNow, UpdBy, CrtBy FROM #sDataSet_SetGiftDisplayItemTranslation
                        WHERE   RecordState = 'I';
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
			IF @pIsReturnRID = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetGiftDisplayItemTranslation;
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
                    SET @pErrCode = 999;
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
        
        IF OBJECT_ID('tempdb..#sDataSet_SetGiftDisplayItemTranslation') IS NOT NULL
            DROP TABLE #sDataSet_SetGiftDisplayItemTranslation;
    END;
GO
