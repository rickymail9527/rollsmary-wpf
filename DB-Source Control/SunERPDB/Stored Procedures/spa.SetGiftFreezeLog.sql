SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetGiftFreezeLog]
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

        DECLARE @sThisTableName VARCHAR(50) = 'GiftFreezeLog' ,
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
		INTO #sBaseDataSet_GiftFreezeLog
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_GiftFreezeLog ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_GiftFreezeLog ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
				AgentCategory_RowNum = ROW_NUMBER() OVER (PARTITION BY AgentCodeIn, Category ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetGiftFreezeLog
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, AgentCodeIn VARCHAR(14), CrtTimeStamp DATETIME2(7), Category VARCHAR(20), FreezeType VARCHAR(30), FromFreezeType VARCHAR(30), CurrentFreezeType  VARCHAR(30), UpdBy BIGINT, RecordState VARCHAR(1));        
        BEGIN TRY
		
			SELECT tmp.AgentCodeIn, tmp.Category
			, HoldCnt = SUM(IIF(gfl.FreezeType = 'HOLD', 1, 0))
			, HoldCancelCnt = SUM(IIF(gfl.FreezeType = 'HOLD_CANCEL', 1, 0))
			INTO #tmp_Agent_Category_Hold_Cnt
			FROM #sDataSet_SetGiftFreezeLog tmp
			LEFT JOIN GiftFreezeLog gfl
			ON gfl.AgentCodeIn = tmp.AgentCodeIn
			AND gfl.Category = tmp.Category
			WHERE RecordState = 'I'
			GROUP BY tmp.AgentCodeIn, tmp.Category
			
			-- Update CurrentFreezeType
			UPDATE tmp
				SET CurrentFreezeType = IIF(
					mai.RowID IS NULL, --condition
					IIF(IIF(tmp.FreezeType = 'HOLD', tmp_cnt.HoldCnt + 1, tmp_cnt.HoldCnt) > IIF(tmp.FreezeType = 'HOLD_CANCEL', tmp_cnt.HoldCancelCnt + 1, tmp_cnt.HoldCancelCnt), 'HOLD', ''), --true, no latest FREEZE, DE_FREEZE label
					IIF(mai.wType LIKE 'DE_FREEZE_%', 'DE_FREEZE', 'FREEZE') -- false
				)
			FROM #sDataSet_SetGiftFreezeLog tmp
			INNER JOIN #tmp_Agent_Category_Hold_Cnt tmp_cnt
			ON tmp.AgentCodeIn = tmp_cnt.AgentCodeIn
			AND tmp.Category = tmp_cnt.Category
			LEFT JOIN RollsMary.dbo.mAgentIdentity mai
			ON mai.RowID = (
				SELECT TOP 1 mai.RowID
				FROM RollsMary.dbo.mAgentIdentity mai
				INNER JOIN RollsMary.dbo.mDepartment md
				ON md.RowID = mai.wDeptRid
				AND md.wCode = 'MEMBER'
				WHERE mai.wAgentCodeIn = tmp.AgentCodeIn
				AND mai.wType LIKE CONCAT('%', tmp.Category)
				AND mai.wValue = 'Y'
				ORDER BY mai.wUpdDt DESC, CASE WHEN wType LIKE 'DE_FREEZE_%' THEN 10 ELSE 20 END DESC -- FREEZE > DE_FREEZE
			)
			WHERE RecordState = 'I'


            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetGiftFreezeLog
						WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
				PRINT('D - DO Nothing')
				-- DO Nothing
				/*
                UPDATE  gfl_t
                SET     RecStatus = 'T' ,
                        UpdDT = @sNow
                FROM    [dbo].[GiftFreezeLog] gfl_t
                        INNER JOIN #sDataSet_SetGiftFreezeLog tmp ON gfl_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
				*/
            END; 
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftFreezeLog
						WHERE RecordState = 'U' )
            BEGIN
                UPDATE gfl_t SET 
					AgentCodeIn = ISNULL(tmp.AgentCodeIn, gfl_t.AgentCodeIn), 
					UpdDT = @sNow, 
					Category = ISNULL(tmp.Category, gfl_t.Category), 
					FreezeType = ISNULL(tmp.FreezeType, gfl_t.FreezeType), 
					FromFreezeType = ISNULL(tmp.FromFreezeType, gfl_t.FromFreezeType), 
					CurrentFreezeType = ISNULL(tmp.CurrentFreezeType, gfl_t.CurrentFreezeType), 
					UpdBy = ISNULL(tmp.UpdBy, gfl_t.UpdBy) 
				FROM 
					[dbo].[GiftFreezeLog] gfl_t 
				INNER JOIN 
					#sDataSet_SetGiftFreezeLog tmp ON gfl_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftFreezeLog
						WHERE   RecordState = 'I' )
            BEGIN
				-- Update From Freeze Type 
				UPDATE
					tmp
				SET
					FromFreezeType = (SELECT TOP (1) FreezeType FROM SUNERP.dbo.GiftFreezeLog WHERE AgentCodeIn = tmp.AgentCodeIn AND Category = tmp.Category ORDER BY CrtTimeStamp DESC, RowID DESC)
				FROM
					#sDataSet_SetGiftFreezeLog tmp
				WHERE RecordState = 'I'
				AND AgentCategory_RowNum = 1;

				UPDATE
					tmp
				SET
					FromFreezeType = tmp2.FreezeType
				FROM
					#sDataSet_SetGiftFreezeLog tmp
				INNER JOIN #sDataSet_SetGiftFreezeLog tmp2
				ON tmp2.RowNum = (
					SELECT TOP 1 tmp2.RowNum
					FROM  #sDataSet_SetGiftFreezeLog tmp2
					WHERE tmp.AgentCodeIn = tmp2.AgentCodeIn
					AND tmp.Category = tmp2.Category
					AND tmp.AgentCategory_RowNum - 1 = tmp2.AgentCategory_RowNum
				)
				WHERE tmp.RecordState = 'I'
				AND tmp.AgentCategory_RowNum > 1;

                -- Set RowID by Sequence
                UPDATE #sDataSet_SetGiftFreezeLog
                SET RowID = 0 WHERE RecordState = 'I';

                SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetGiftFreezeLog

                WHILE @sCurrIndex <= @sRecCount BEGIN
                        IF EXISTS ( SELECT 1 FROM #sDataSet_SetGiftFreezeLog
                                    WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
                        BEGIN
                            EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
                            UPDATE #sDataSet_SetGiftFreezeLog
                            SET RowID = @sRowID WHERE RowNum = @sCurrIndex
                        END
                    SET @sCurrIndex = @sCurrIndex + 1;
                END	

                INSERT  INTO [dbo].[GiftFreezeLog]
                        ( RowID, AgentCodeIn, CrtTimeStamp, Category, FreezeType, FromFreezeType, CurrentFreezeType, UpdBy)
                        SELECT RowID, AgentCodeIn, @sNow, Category, FreezeType, ISNULL(FromFreezeType, ''), ISNULL(CurrentFreezeType, ''), UpdBy FROM #sDataSet_SetGiftFreezeLog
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
				FROM #sDataSet_SetGiftFreezeLog;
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

        DROP TABLE IF EXISTS #sDataSet_SetGiftFreezeLog 
        DROP TABLE IF EXISTS #sBaseDataSet_GiftFreezeLog 
		DROP TABLE IF EXISTS #tmp_Agent_Category_Hold_Cnt
    END;
GO
