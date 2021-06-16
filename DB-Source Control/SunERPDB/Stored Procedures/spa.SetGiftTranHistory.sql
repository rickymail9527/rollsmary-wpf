SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetGiftTranHistory]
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

        DECLARE @sThisTableName VARCHAR(50) = 'GiftTranHistory' ,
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
		INTO #sBaseDataSet_GiftTranHistory
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_GiftTranHistory ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_GiftTranHistory ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetGiftTranHistory
        FROM     
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, 
         RefRID BIGINT, 
         GiftStatus VARCHAR(20), 
         OldGiftStatus VARCHAR(20), 
         Remark NVARCHAR(MAX), 
         LogDT DATETIME2(7), 
         RecStatus CHAR(1), 
         CrtTimestamp DATETIME2(7), 
         CrtBy BIGINT, 
         UpdDT DATETIME2(7), 
         UpdBy BIGINT, 
         RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetGiftTranHistory
						WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
                UPDATE  gth_t
                SET     RecStatus = 'T' ,
                        UpdDT = @sNow
                FROM    [dbo].[GiftTranHistory] gth_t
                        INNER JOIN #sDataSet_SetGiftTranHistory tmp ON gth_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END; 
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftTranHistory
						WHERE RecordState = 'U' )
            BEGIN
                UPDATE gth_t SET 
                    RefRID = ISNULL(tmp.RefRID, gth_t.RefRID), 
                    GiftStatus = ISNULL(tmp.GiftStatus, gth_t.GiftStatus), 
                    Remark = ISNULL(tmp.Remark, gth_t.Remark), 
                    LogDT = ISNULL(tmp.LogDT, gth_t.LogDT), 
                    RecStatus = ISNULL(tmp.RecStatus, gth_t.RecStatus), 
                    UpdDT = @sNow, 
                    UpdBy = ISNULL(tmp.UpdBy, gth_t.UpdBy) FROM [dbo].[GiftTranHistory] gth_t INNER JOIN #sDataSet_SetGiftTranHistory tmp ON gth_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftTranHistory
						WHERE   RecordState = 'I' )
            BEGIN
                -- Set RowID by Sequence
                UPDATE #sDataSet_SetGiftTranHistory
                SET RowID = 0 WHERE RecordState = 'I';

                SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetGiftTranHistory

                WHILE @sCurrIndex <= @sRecCount BEGIN
                        IF EXISTS ( SELECT 1 FROM #sDataSet_SetGiftTranHistory
                                    WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
                        BEGIN
                            EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
                            UPDATE #sDataSet_SetGiftTranHistory
                            SET RowID = @sRowID WHERE RowNum = @sCurrIndex
                        END
                    SET @sCurrIndex = @sCurrIndex + 1;
                END	

                INSERT  INTO [dbo].[GiftTranHistory]
                        ( RowID, RefRID, GiftStatus, OldGiftStatus, Remark, LogDT, RecStatus, CrtTimestamp, CrtBy, UpdDT, UpdBy)
                        SELECT RowID, RefRID, GiftStatus, OldGiftStatus, Remark, LogDT, RecStatus, @sNow, CrtBy, @sNow, UpdBy FROM #sDataSet_SetGiftTranHistory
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
				FROM #sDataSet_SetGiftTranHistory;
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

        DROP TABLE IF EXISTS #sDataSet_SetGiftTranHistory 
        DROP TABLE IF EXISTS #sBaseDataSet_GiftTranHistory 
    END;
GO
