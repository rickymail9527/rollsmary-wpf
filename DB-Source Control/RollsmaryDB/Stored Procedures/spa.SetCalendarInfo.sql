SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCalendarInfo]
    (
	/*
		版面：查數易CRM - >日曆->增加行程/修改行程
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

        DECLARE @sThisTableName VARCHAR(50) = 'eCalendarInfo' ,
            @sBeginTranCount	INT = 0 ,
			@sFlowGuid          UNIQUEIDENTIFIER = NEWID(),
            @sDocHandle			INT,
            @sRecCount			INT = 0,
	        @sRuningIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
                *
        INTO    #sDataSet_SetCalendarInfo
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
         RowID BIGINT, wReferRid BIGINT, wAgentCodeIn VARCHAR(30), wTitle NVARCHAR(30), wType VARCHAR(20), wLocation VARCHAR(50), wDate DATE, wStartTime DATETIME2, wEndTime DATETIME2, wRemark NVARCHAR(200), wUpdby BIGINT, wUpdDt DATETIME2, RecordState VARCHAR(1),wFlowGuid UNIQUEIDENTIFIER);        
        BEGIN TRY
					             
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			--SELECT TOP 1 @sFlowGuid = wFlowGuid FROM #sDataSet_SetCalendarInfo;
			--EXEC [util].[WriteFlowLog] @sFlowGuid,@pXML,'SetCalendarInfo_pXML'  
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetCalendarInfo
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetCalendarInfo
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCalendarInfo

					WHILE @sRuningIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetCalendarInfo
									 WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetCalendarInfo
								SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
							END
						SET @sRuningIndex = @sRuningIndex + 1;
					END	

                    INSERT  INTO [dbo].[eCalendarInfo]
                            ( RowID, wReferRid, wAgentCodeIn, wTitle, wType, wLocation, wDate, wStartTime, wEndTime, wRemark, wUpdby, wUpdDt)
                            SELECT RowID, wReferRid, wAgentCodeIn, wTitle, wType, wLocation, wDate, wStartTime, wEndTime, wRemark, wUpdby, wUpdDt FROM #sDataSet_SetCalendarInfo
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetCalendarInfo
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE ci_t SET wReferRid = tmp.wReferRid, wAgentCodeIn = tmp.wAgentCodeIn, wTitle = tmp.wTitle, wType = tmp.wType, wLocation = tmp.wLocation, wDate = tmp.wDate, wStartTime = tmp.wStartTime, wEndTime = tmp.wEndTime, wRemark = tmp.wRemark, wUpdby = tmp.wUpdby, wUpdDt = @sNow 
									FROM [dbo].[eCalendarInfo] ci_t INNER JOIN 
										#sDataSet_SetCalendarInfo tmp ON ci_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetCalendarInfo
						WHERE RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					DELETE  ci_t FROM [dbo].[eCalendarInfo] ci_t
                            INNER JOIN #sDataSet_SetCalendarInfo tmp ON ci_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
					--UPDATE  ci_t
     --               SET     wStatus = 'T' ,
     --                       wUpdDt = @sNow
     --               FROM    [dbo].[eCalendarInfo] ci_t
     --                       INNER JOIN #sDataSet_SetCalendarInfo tmp ON ci_t.RowID = tmp.RowID
     --               WHERE   tmp.RecordState = 'D';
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
				FROM #sDataSet_SetCalendarInfo;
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
			BEGIN
                RAISERROR(@pErrMsg,16, 1);   
			END         			
                              
        END CATCH;

        EXEC sp_xml_removedocument @sDocHandle;
        IF OBJECT_ID('tempdb..#sDataSet_SetCalendarInfo') IS NOT NULL
            DROP TABLE #sDataSet_SetCalendarInfo;
    END;
GO
