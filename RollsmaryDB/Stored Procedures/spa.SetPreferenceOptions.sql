SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetPreferenceOptions]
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

		--result set
		--DECLARE @sReturnRowID TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sReturnRowID; RETURN
		--end result 

        DECLARE @sThisTableName VARCHAR(50) = 'mPreferenceOptions' ,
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
        INTO    #sDataSet_SetPreferenceOptions
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
         RowID BIGINT, wPreferenceCd VARCHAR(50), wParentCd VARCHAR(50), wIsTextInput CHAR(1), wAcceptMultiple CHAR(1), wIsOthers CHAR(1), wIsNegative CHAR(1), wCName NVARCHAR(100), wEName VARCHAR(100), wSeqNo INT, wStatus CHAR(1), wCrtDt DATETIME2, wCrtBy BIGINT, wUpdDt DATETIME2, wUpdBy BIGINT, RecordState VARCHAR(1));        
        BEGIN TRY	
            IF EXISTS ( SELECT  1
                        FROM    dbo.mPreferenceOptions po
                                INNER JOIN #sDataSet_SetPreferenceOptions ds ON po.RowID = ds.RowID
                                                                                AND ds.RecordState = 'I' )
                BEGIN
                    ;
                    THROW 50001, 'Preference Code already exists', 1;
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetPreferenceOptions
                        WHERE   wPreferenceCd = wParentCd )
                BEGIN
                    ;
                    THROW 50001, 'Preference Code and Parent Code cannot be the same', 1;
                END;
			                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetPreferenceOptions
                        WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetPreferenceOptions
                    SET     RowID = 0
                    WHERE   RecordState = 'I';

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetPreferenceOptions;

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetPreferenceOptions
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRuningIndex )
                                BEGIN
                                    EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetPreferenceOptions
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRuningIndex;
                                END;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;	

                    INSERT  INTO [dbo].[mPreferenceOptions]
                            ( RowID ,
                              wPreferenceCd ,
                              wParentCd ,
                              wIsTextInput ,
                              wAcceptMultiple ,
                              wIsOthers ,
                              wIsNegative ,
                              wCName ,
                              wEName ,
                              wSeqNo ,
                              wStatus ,
                              wCrtDt ,
                              wCrtBy ,
                              wUpdDt ,
                              wUpdBy
                            )
                            SELECT  RowID ,
                                    wPreferenceCd ,
                                    wParentCd ,
                                    wIsTextInput ,
                                    wAcceptMultiple ,
                                    wIsOthers ,
                                    wIsNegative ,
                                    wCName ,
                                    wEName ,
                                    wSeqNo ,
                                    wStatus ,
                                    @sNow ,
                                    wCrtBy ,
                                    @sNow ,
                                    wUpdBy
                            FROM    #sDataSet_SetPreferenceOptions
                            WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetPreferenceOptions
                        WHERE   RecordState = 'U' )
                BEGIN
                    UPDATE  po_t
                    SET     wPreferenceCd = tmp.wPreferenceCd ,
                            wParentCd = tmp.wParentCd ,
                            wIsTextInput = tmp.wIsTextInput ,
                            wAcceptMultiple = tmp.wAcceptMultiple ,
                            wIsOthers = tmp.wIsOthers ,
                            wIsNegative = tmp.wIsNegative ,
                            wCName = tmp.wCName ,
                            wEName = tmp.wEName ,
                            wSeqNo = tmp.wSeqNo ,
                            wStatus = tmp.wStatus ,
                            wUpdDt = @sNow ,
                            wUpdBy = tmp.wUpdBy
                    FROM    [dbo].[mPreferenceOptions] po_t
                            INNER JOIN #sDataSet_SetPreferenceOptions tmp ON po_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetPreferenceOptions
                        WHERE   RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
                    UPDATE  po_t
                    SET     wStatus = 'T' ,
                            wUpdDt = @sNow
                    FROM    [dbo].[mPreferenceOptions] po_t
                            INNER JOIN #sDataSet_SetPreferenceOptions tmp ON po_t.RowID = tmp.RowID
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
                    FROM    #sDataSet_SetPreferenceOptions;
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
        IF OBJECT_ID('tempdb..#sDataSet_SetPreferenceOptions') IS NOT NULL
            DROP TABLE #sDataSet_SetPreferenceOptions;
    END;
GO
