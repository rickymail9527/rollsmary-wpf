SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerMapping]
(
/*
		版面:	營運管理-> 營運管理DTL->上載並識別圖片->相似客人
		Remark:
		EXEC [spa].[SetCustomerMapping]N'<DataSet><Record RowID="0" wCustomerRID="10000000010635" wMappingCustRID="10000000010758" wUpdBy="10000000019732" wUpdDt="0001-01-01 00:00:00.000000" RecordState="I"/></DataSet>',
										10,0,NULL,'N',NULL,NULL
*/

      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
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

        DECLARE @sThisTableName VARCHAR(50) = 'eCustomerMapping' ,
            @sBeginTranCount	INT = 0 ,
            @sDocHandle			INT,
            @sRecCount			INT = 0,
	        @sRuningIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sRowNum			INT
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSet_SetCustomerMapping
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint, wCustomerRID bigint, wMappingCustRID bigint, wUpdBy bigint, wUpdDt DATETIME2,RecordState VARCHAR(1)
		)
	   
	    BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
 
		
			IF NOT EXISTS (SELECT  ISNULL(cm.RowID,0)
						FROM dbo.mCustomerMapping AS cm 
						INNER JOIN #sDataSet_SetCustomerMapping AS data ON  cm.wCustomerRID = data.wCustomerRID AND cm.wMappingCustRID = data.wCustomerRID)		
				BEGIN 
					SELECT @sRowNum = MAX(wRowNum) FROM #sDataSet_SetCustomerMapping
						INSERT INTO #sDataSet_SetCustomerMapping
								( 
								wRowNum, 
								RowID ,
								wCustomerRID ,
								wMappingCustRID ,
								wUpdBy ,
								wUpdDt ,
								RecordState
								)
					SELECT TOP 1 @sRowNum + 1, 0,wCustomerRID,wCustomerRID,wUpdBy,@sNow,'I' 
						FROM #sDataSet_SetCustomerMapping
					WHERE RecordState = 'I'
					GROUP BY wCustomerRID,wUpdBy
				END
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetCustomerMapping
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetCustomerMapping
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCustomerMapping

					WHILE @sRuningIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetCustomerMapping
									 WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetCustomerMapping
								SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
							END
						SET @sRuningIndex = @sRuningIndex + 1;
					END	

					DELETE cm FROM dbo.mCustomerMapping AS cm INNER JOIN #sDataSet_SetCustomerMapping AS data ON  cm.wCustomerRID = data.wCustomerRID AND cm.wMappingCustRID = data.wMappingCustRID

					INSERT INTO dbo.mCustomerMapping
							(   RowID,
								wCustomerRID,
								wMappingCustRID,
								wUpdBy,
								wUpdDt
							)
					SELECT 
								RowID,
								wCustomerRID,
								wMappingCustRID,
								wUpdBy,
								@sNow
					FROM #sDataSet_SetCustomerMapping
					WHERE   RecordState = 'I';

                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetCustomerMapping
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE md SET
						RowID = ds.RowID,
						wCustomerRID = ds.wCustomerRID,
						wMappingCustRID = ds.wMappingCustRID,
						wUpdBy = ds.wUpdBy,
						wUpdDt = @sNow
					FROM dbo.mCustomerMapping AS md
					INNER JOIN #sDataSet_SetCustomerMapping AS ds ON ds.RowID = md.RowID
                    WHERE ds.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetCustomerMapping
						WHERE RecordState = 'D' )
                BEGIN			
                   DELETE md FROM dbo.mCustomerMapping AS md INNER JOIN #sDataSet_SetCustomerMapping AS ds ON ds.RowID = md.RowID  WHERE ds.RecordState = 'D';
                END;          

           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetCustomerMapping;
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
                    IF @xstate != 0
                        ROLLBACK;

                    -- Write Log
					EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
						@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;             			
                              
        END CATCH;

        EXEC sp_xml_removedocument @sDocHandle;
        IF OBJECT_ID('tempdb..#sDataSet_SetCustomerMapping') IS NOT NULL
            DROP TABLE #sDataSet_SetCustomerMapping;
    END;




GO
