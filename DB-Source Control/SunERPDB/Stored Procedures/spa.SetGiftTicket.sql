SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetGiftTicket]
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

        DECLARE @sThisTableName VARCHAR(50) = 'GiftTicket' ,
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
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			@sSeqName			VARCHAR(100) = '[dbo].[seqGiftTicketCode]',
			@sSeqExists			INT,
			@sDynamicSql		NVARCHAR(1000),
			@sNextValue			BIGINT;

		SELECT @sSeqExists = COUNT(*)
		FROM sys.objects
		WHERE OBJECT_ID = OBJECT_ID(@sSeqName) AND type = 'SO'

		IF @sSeqExists = 0 BEGIN
    		-- CREATE
			SET @sDynamicSql = CONCAT('CREATE SEQUENCE ', @sSeqName, ' START WITH 1 INCREMENT BY 1 MINVALUE 1 MAXVALUE 99999999 NO CACHE');
			EXEC sp_executesql @sDynamicSql;
		END

		SELECT * 
		INTO #sBaseDataSet_GiftTicket
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_GiftTicket ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_GiftTicket ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *,
				Code = CAST('' AS VARCHAR(10))
        INTO    #sDataSet_SetGiftTicket
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CategoryCode VARCHAR(20), IssueType NVARCHAR(50), Thumbnail VARBINARY(MAX), Preview VARBINARY(MAX), RecStatus CHAR(1), CrtTimestamp DATETIME2(7), CrtBy BIGINT, UpdDT DATETIME2(7), UpdBy BIGINT, RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetGiftTicket
						WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
                UPDATE  gt_t
                SET     RecStatus = 'T' ,
                        UpdDT = @sNow,
						UpdBy = ISNULL(tmp.UpdBy, gt_t.UpdBy) 
                FROM    [dbo].[GiftTicket] gt_t
                        INNER JOIN #sDataSet_SetGiftTicket tmp ON gt_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END; 
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftTicket
						WHERE RecordState = 'U' )
            BEGIN
                UPDATE gt_t 
					SET 
						CategoryCode = ISNULL(tmp.CategoryCode, gt_t.CategoryCode), 
						IssueType = ISNULL(tmp.IssueType, gt_t.IssueType), 
						RecStatus = ISNULL(tmp.RecStatus, gt_t.RecStatus), 
						UpdDT = @sNow, 
						UpdBy = ISNULL(tmp.UpdBy, gt_t.UpdBy) 
					FROM [dbo].[GiftTicket] gt_t 
					INNER JOIN #sDataSet_SetGiftTicket tmp ON gt_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftTicket
						WHERE   RecordState = 'I' )
            BEGIN
                -- Set RowID by Sequence
                UPDATE #sDataSet_SetGiftTicket
                SET RowID = 0 WHERE RecordState = 'I';

                SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetGiftTicket

                WHILE @sCurrIndex <= @sRecCount BEGIN
                        IF EXISTS ( SELECT 1 FROM #sDataSet_SetGiftTicket
                                    WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
                        BEGIN
                            EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

							-- GiftTicket.Code
							SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
   							EXEC sp_executesql @sDynamicSql, N'@sNextValue bigint output', @sNextValue OUTPUT;

                            UPDATE #sDataSet_SetGiftTicket
                            SET 
								  RowID = @sRowID 
								, Code = CONCAT(REPLICATE('0', 8 - LEN(@sNextValue)), @sNextValue)
							WHERE RowNum = @sCurrIndex

							
                        END

                    SET @sCurrIndex = @sCurrIndex + 1;
                END	

				

                INSERT  INTO [dbo].[GiftTicket]
                        ( RowID, Code, CategoryCode, IssueType, RecStatus, CrtTimestamp, CrtBy, UpdDT, UpdBy)
                        SELECT RowID, Code, CategoryCode, IssueType, RecStatus, @sNow, UpdBy, @sNow, UpdBy FROM #sDataSet_SetGiftTicket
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
				FROM #sDataSet_SetGiftTicket;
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
        
        IF OBJECT_ID('tempdb..#sDataSet_SetGiftTicket') IS NOT NULL
            DROP TABLE #sDataSet_SetGiftTicket;
    END;
GO
