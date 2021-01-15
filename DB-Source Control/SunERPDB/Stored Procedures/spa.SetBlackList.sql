SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetBlackList]
    (
	/*
	版面: 戶口-->黑名單管理  OP#33185 save黑名單信息.  
	2020-03-16 OP#35169,增加RefRID字段
	2020-04-24 OP#35169,增加BatchNo字段
	2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
	*/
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

        DECLARE @sThisTableName VARCHAR(50) = 'BlackList' ,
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
		INTO #sBaseDataSet_BlackList
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_BlackList ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_BlackList ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetBlackList
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), Nationality VARCHAR(3), BirthDate DATE, IDTypeName NVARCHAR(30), IDNo VARCHAR(100), BlackListType VARCHAR(10), BlackListCompNo INT, ProhibitEndDate DATE, Remark NVARCHAR(200), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7),RefRID BIGINT,BatchNo VARCHAR(14), RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
    --        IF 	EXISTS (SELECT 1 FROM #sDataSet_SetBlackList dsbl  
	--                    INNER JOIN SUNERP.dbo.BlackList bl ON bl.RowID = dsbl.RowID )	
    --                UPDATE #sDataSet_SetBlackList SET  RecordState = 'U' 
	--           ELSE
    --                UPDATE #sDataSet_SetBlackList SET  RecordState = 'I' 

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetBlackList
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetBlackList
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetBlackList

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetBlackList
									 WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetBlackList
								SET RowID = @sRowID WHERE RowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[BlackList]
                            ( RowID, CrtTimestamp, BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo, ProhibitEndDate, Remark, RecStatus, UpdBy, UpdDT,RefRID,BatchNo)
                            SELECT RowID, @sNow, BlackListName, BlackListTransliterate, Nationality, BirthDate, IDTypeName, IDNo, BlackListType, BlackListCompNo, ProhibitEndDate, Remark, RecStatus, UpdBy, @sNow,RefRID,BatchNo FROM #sDataSet_SetBlackList
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetBlackList
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE bl_t SET UpdDT = @sNow, BlackListName = tmp.BlackListName, BlackListTransliterate = tmp.BlackListTransliterate, Nationality = tmp.Nationality, BirthDate = tmp.BirthDate, IDTypeName = tmp.IDTypeName, IDNo = tmp.IDNo, BlackListType = tmp.BlackListType, BlackListCompNo = tmp.BlackListCompNo, ProhibitEndDate = tmp.ProhibitEndDate, Remark = tmp.Remark, RecStatus = tmp.RecStatus, UpdBy = tmp.UpdBy FROM [dbo].[BlackList] bl_t INNER JOIN #sDataSet_SetBlackList tmp ON bl_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetBlackList
						WHERE RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					UPDATE  bl_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[BlackList] bl_t
                            INNER JOIN #sDataSet_SetBlackList tmp ON bl_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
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
				SELECT  RowID
				FROM #sDataSet_SetBlackList;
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

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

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
        
        IF OBJECT_ID('tempdb..#sDataSet_SetBlackList') IS NOT NULL
            DROP TABLE #sDataSet_SetBlackList;
    END;
GO
