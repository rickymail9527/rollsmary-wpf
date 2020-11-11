SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetGiftTicketAcctTypeRule]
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

        DECLARE @sThisTableName VARCHAR(50) = 'GiftTicketAcctTypeRule' ,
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
		INTO #sBaseDataSet_GiftTicketAcctTypeRule
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_GiftTicketAcctTypeRule ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_GiftTicketAcctTypeRule ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetGiftTicketAcctTypeRule
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, 
         GiftTicketRID BIGINT, 
         AccountType VARCHAR(20), 
         IssueType VARCHAR(20), 
         IssueRule VARCHAR(20), 
         ReserveRule VARCHAR(20), 
         Qty INT, 
         IsUnlimited BIT,
         RecStatus CHAR(1), 
         CrtTimestamp DATETIME2(7), 
         CrtBy BIGINT, 
         UpdDT DATETIME2(7), 
         UpdBy BIGINT, 
         RecordState VARCHAR(1));        
        BEGIN TRY	                

            UPDATE #sDataSet_SetGiftTicketAcctTypeRule
            SET Qty = 0
            WHERE IsUnlimited = 1
            AND RecordState IN ('I', 'U')

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetGiftTicketAcctTypeRule
						WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
                UPDATE  gtatr_t
                SET     RecStatus = 'T' ,
                        UpdDT = @sNow,
						UpdBy = ISNULL(tmp.UpdBy, gtatr_t.UpdBy) 
                FROM    [dbo].[GiftTicketAcctTypeRule] gtatr_t
                        INNER JOIN #sDataSet_SetGiftTicketAcctTypeRule tmp ON gtatr_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END; 
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftTicketAcctTypeRule
						WHERE RecordState = 'U' )
            BEGIN
                UPDATE gtatr_t 
					SET 
						GiftTicketRID = ISNULL(tmp.GiftTicketRID, gtatr_t.GiftTicketRID), 
						AccountType = ISNULL(tmp.AccountType, gtatr_t.AccountType), 
						IssueType = ISNULL(tmp.IssueType, gtatr_t.IssueType), 
						IssueRule = ISNULL(tmp.IssueRule, gtatr_t.IssueRule), 
						ReserveRule = ISNULL(tmp.ReserveRule, gtatr_t.ReserveRule), 
						Qty = ISNULL(tmp.Qty, gtatr_t.Qty), 
						IsUnlimited = ISNULL(tmp.IsUnlimited, gtatr_t.IsUnlimited), 
						RecStatus = ISNULL(tmp.RecStatus, gtatr_t.RecStatus), 
						UpdDT = @sNow, 
						UpdBy = ISNULL(tmp.UpdBy, gtatr_t.UpdBy) 
					FROM [dbo].[GiftTicketAcctTypeRule] gtatr_t 
					INNER JOIN #sDataSet_SetGiftTicketAcctTypeRule tmp ON gtatr_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftTicketAcctTypeRule
						WHERE   RecordState = 'I' )
            BEGIN
                -- Set RowID by Sequence
                UPDATE #sDataSet_SetGiftTicketAcctTypeRule
                SET RowID = 0 WHERE RecordState = 'I';

                SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetGiftTicketAcctTypeRule

                WHILE @sCurrIndex <= @sRecCount BEGIN
                        IF EXISTS ( SELECT 1 FROM #sDataSet_SetGiftTicketAcctTypeRule
                                    WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
                        BEGIN
                            EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
                            UPDATE #sDataSet_SetGiftTicketAcctTypeRule
                            SET RowID = @sRowID WHERE RowNum = @sCurrIndex
                        END
                    SET @sCurrIndex = @sCurrIndex + 1;
                END	

                INSERT  INTO [dbo].[GiftTicketAcctTypeRule]
                        ( RowID, GiftTicketRID, AccountType, IssueType, IssueRule, ReserveRule, Qty, IsUnlimited, RecStatus, CrtTimestamp, CrtBy, UpdDT, UpdBy)
                        SELECT RowID, GiftTicketRID, AccountType, IssueType, IssueRule, ReserveRule, Qty, IsUnlimited, RecStatus, @sNow, UpdBy, @sNow, UpdBy FROM #sDataSet_SetGiftTicketAcctTypeRule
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
				FROM #sDataSet_SetGiftTicketAcctTypeRule;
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
        
        IF OBJECT_ID('tempdb..#sDataSet_SetGiftTicketAcctTypeRule') IS NOT NULL
            DROP TABLE #sDataSet_SetGiftTicketAcctTypeRule;
    END;
GO
