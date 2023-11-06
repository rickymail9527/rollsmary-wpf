SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetGiftSummaryTran]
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

        DECLARE @sThisTableName VARCHAR(50) = 'GiftSummaryTran' ,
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
		INTO #sBaseDataSet_GiftSummaryTran
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_GiftSummaryTran ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_GiftSummaryTran ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetGiftSummaryTran
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, 
         GiftSummaryRID BIGINT,
         Qty INT, 
         ActionType NVARCHAR(50), 
         AcquiredSource VARCHAR(20), 
         RecStatus CHAR(1), 
         CrtTimestamp DATETIME2(7), 
         CrtBy BIGINT, 
         UpdDT DATETIME2(7), 
         UpdBy BIGINT, 
         IsUnlimited BIT, 
         Remark NVARCHAR(200),
         RecordState VARCHAR(1));        
        BEGIN TRY	    

            IF EXISTS (SELECT TOP 1 * FROM #sDataSet_SetGiftSummaryTran WHERE RecordState = 'I' AND (AcquiredSource IS NULL OR AcquiredSource = ''))
            BEGIN
                SET @pErrCode = 2001
                SET @pErrMsg = N'Only SYSTEM/MANUAL of AcquiredSource are acceptable'
                RAISERROR (@pErrMsg, 11, 1);
            END

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            INSERT INTO #sDataSet_SetGiftSummaryTran
            (RowID, RecordState)
            SELECT 
                RowID = his.RowID,
                RecordState = 'D' 
            FROM #sDataSet_SetGiftSummaryTran tmp
            INNER JOIN dbo.GiftSummaryTran his ON his.GiftSummaryRID = tmp.GiftSummaryRID
            WHERE his.IsUnlimited <> tmp.IsUnlimited
            AND his.RecStatus = 'A'
            AND tmp.RecordState = 'I'

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetGiftSummaryTran
						WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
                UPDATE  gst_t
                SET     RecStatus = 'T' ,
                        UpdDT = @sNow
                FROM    [dbo].[GiftSummaryTran] gst_t
                        INNER JOIN #sDataSet_SetGiftSummaryTran tmp ON gst_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END; 
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftSummaryTran
						WHERE RecordState = 'U' )
            BEGIN
                UPDATE gst_t SET 
                    GiftSummaryRID = ISNULL(tmp.GiftSummaryRID, gst_t.GiftSummaryRID), 
                    Qty = ISNULL(tmp.Qty, gst_t.Qty), 
                    ActionType = ISNULL(tmp.ActionType, gst_t.ActionType), 
                    AcquiredSource = ISNULL(tmp.AcquiredSource, gst_t.AcquiredSource), 
                    RecStatus = ISNULL(tmp.RecStatus, gst_t.RecStatus), 
                    UpdDT = @sNow, 
                    UpdBy = ISNULL(tmp.UpdBy, gst_t.UpdBy), 
                    IsUnlimited = ISNULL(tmp.IsUnlimited, gst_t.IsUnlimited),
                    Remark = ISNULL(tmp.Remark, gst_t.Remark)
                    FROM [dbo].[GiftSummaryTran] gst_t INNER JOIN #sDataSet_SetGiftSummaryTran tmp ON gst_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftSummaryTran
						WHERE   RecordState = 'I' )
            BEGIN
                -- Set RowID by Sequence
                UPDATE #sDataSet_SetGiftSummaryTran
                SET RowID = 0 WHERE RecordState = 'I';

                SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetGiftSummaryTran

                WHILE @sCurrIndex <= @sRecCount BEGIN
                        IF EXISTS ( SELECT 1 FROM #sDataSet_SetGiftSummaryTran
                                    WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
                        BEGIN
                            EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
                            UPDATE #sDataSet_SetGiftSummaryTran
                            SET RowID = @sRowID WHERE RowNum = @sCurrIndex
                        END
                    SET @sCurrIndex = @sCurrIndex + 1;
                END	

                INSERT  INTO [dbo].[GiftSummaryTran]
                        ( RowID, GiftSummaryRID, Qty, ActionType, AcquiredSource, RecStatus, CrtTimestamp, CrtBy, UpdDT, UpdBy, IsUnlimited, Remark)
                        SELECT RowID, GiftSummaryRID, Qty, ActionType, AcquiredSource, RecStatus, @sNow, CrtBy, @sNow, UpdBy, IsUnlimited, Remark FROM #sDataSet_SetGiftSummaryTran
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
				FROM #sDataSet_SetGiftSummaryTran;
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

            -- DROP TABLE IF EXISTS #sDataSet_SetGiftSummaryTran 
            -- DROP TABLE IF EXISTS #sBaseDataSet_GiftSummaryTran 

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

        DROP TABLE IF EXISTS #sDataSet_SetGiftSummaryTran 
        DROP TABLE IF EXISTS #sBaseDataSet_GiftSummaryTran 
    END;
GO
