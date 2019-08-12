SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [spa].[SetAccountingCondition]
    (
      @pXML XML ,
      @pMainCompNo INT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pNonceToken VARCHAR(64) ,
      @pReturnResultSet CHAR(1) = 'N' ,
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

        DECLARE @sThisTableName VARCHAR(50) = 'mAccountingCondition' ,
            @sBeginTranCount INT = 0 ,
            @sDocHandle INT ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sNow DATETIME2 = dbo.fnUTC8Now();			

		
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
                *
        INTO    #sDataSet_SetAccountingCondition
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH ( RowID  BIGINT,  wSeqNo  INT,  wQueryType VARCHAR(100),  wQueryCase VARCHAR(10),  wQueryValue  NVARCHAR(30),  wQueryDataType  VARCHAR(30), wResultParamName  VARCHAR(30), wResultValue   NVARCHAR(30), wResultDataType  VARCHAR(30),  wEffectYearMth  VARCHAR(6), wExpiryYearMth  VARCHAR(6),      wDesc  NVARCHAR(200), wStatus CHAR(1), wCrtBy BIGINT, wCrtDt DATETIME2, wUpdBy BIGINT, wUpdDt DATETIME2, RecordState VARCHAR(1));

		-- Special Handle
		------------------------------------------------------------------------------
        UPDATE  #sDataSet_SetAccountingCondition
        SET     wQueryDataType = 'NUMERIC(18,4)' ,
                wResultParamName = 'wBonusOriginalPercent' ,
                wResultDataType = 'NUMERIC(18,6)'
        WHERE   wQueryType = 'BONUS_ORIGINAL_PERCENT';

        UPDATE  #sDataSet_SetAccountingCondition
        SET     wQueryDataType = 'VARCHAR(14)' ,
                wResultParamName = 'wBonusOriginalPercent' ,
                wResultDataType = 'NUMERIC(18,6)'
        WHERE   wQueryType = 'BONUS_ORIGINAL_PERCENT_AGENT';
		---------------------------------------------------------------------

        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAccountingCondition
                        WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetAccountingCondition
                    SET     RowID = 0
                    WHERE   RecordState = 'I';

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetAccountingCondition;

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetAccountingCondition
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRuningIndex )
                                BEGIN
                                    EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetAccountingCondition
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRuningIndex;
                                END;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;	

                    INSERT  INTO [dbo].[mAccountingCondition]
                            ( RowID ,
                              wSeqNo ,
                              wQueryType ,
                              wQueryCase ,
                              wQueryValue ,
                              wQueryDataType ,
                              wResultParamName ,
                              wResultValue ,
                              wResultDataType ,
                              wEffectYearMth ,
                              wExpiryYearMth ,
                              wDesc ,
                              wStatus ,
                              wCrtBy ,
                              wCrtDt ,
                              wUpdby ,
                              wUpdDt
                            )
                            SELECT  RowID ,
                                    wSeqNo ,
                                    wQueryType ,
                                    wQueryCase ,
                                    wQueryValue ,
                                    wQueryDataType ,
                                    wResultParamName ,
                                    wResultValue ,
                                    wResultDataType ,
                                    wEffectYearMth ,
                                    wExpiryYearMth ,
                                    wDesc ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                            FROM    #sDataSet_SetAccountingCondition
                            WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAccountingCondition
                        WHERE   RecordState = 'U' )
                BEGIN
                    UPDATE  am_t
                    SET     wSeqNo = tmp.wSeqNo ,
                            wQueryType = tmp.wQueryType ,
                            wQueryCase = tmp.wQueryCase ,
                            wQueryValue = tmp.wQueryValue ,
                            wQueryDataType = tmp.wQueryDataType ,
                            wResultParamName = tmp.wResultParamName ,
                            wResultValue = tmp.wResultValue ,
                            wResultDataType = tmp.wResultDataType ,
                            wEffectYearMth = tmp.wEffectYearMth ,
                            wExpiryYearMth = tmp.wExpiryYearMth ,
                            wDesc = tmp.wDesc ,
                            wStatus = tmp.wStatus ,
                            wUpdby = tmp.wUpdBy ,
                            wUpdDt = @sNow
                    FROM    [dbo].[mAccountingCondition] am_t
                            INNER JOIN #sDataSet_SetAccountingCondition tmp ON am_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAccountingCondition
                        WHERE   RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
                    UPDATE  am_t
                    SET     wStatus = 'T' ,
                            wUpdby = tmp.wUpdBy ,
                            wUpdDt = @sNow
                    FROM    [dbo].[mAccountingCondition] am_t
                            INNER JOIN #sDataSet_SetAccountingCondition tmp ON am_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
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
                    FROM    #sDataSet_SetAccountingCondition;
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
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;             			
                              
        END CATCH;

        EXEC sp_xml_removedocument @sDocHandle;
        IF OBJECT_ID('tempdb..#sDataSet_SetAccountingCondition') IS NOT NULL
            DROP TABLE #sDataSet_SetAccountingCondition;
    END;
GO
