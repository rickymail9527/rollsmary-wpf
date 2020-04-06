SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCRMAgentSMSPreference]
    (
      /*
	  -- RollsMary--> Agent > wAgentDtlView
	  exec  [spa].[SetCRMAgentSMSPreference] '', 10, '', 0, ''
	 */
      @pXML XML ,
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pReturnResultSet CHAR(1) = 'N' ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT           
	)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sBeginTranCount INT = 0 ,
            --@sRecCount INT = 0 ,
            --@sRuningIndex INT = 1 ,
            --@sRowID BIGINT = 0 ,
            @sDocHandle INT ,
            @sLoopStart INT = 1 ,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now();
	    
		-- dbml    
		/*
        SELECT TOP 1
                wAgentCodeIn ,
                wSmsType AS wTemplateType ,
                CAST('' AS VARCHAR(1)) AS wStatus ,
                wUpdDt ,
                wUpdBy ,
                CAST ('N' AS VARCHAR(1)) AS RecordState
        FROM    CRM.dbo.mAgentSMSPreference;
        RETURN;
		*/

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    

		--  SetUsrSMSGroupSet
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RecordState ) ,
                *
        INTO    #sDataSet_SetCRMAgentSMSPreference
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (	wAgentCodeIn VARCHAR(14), wTemplateType VARCHAR(50), wStatus VARCHAR(1), wUpdDt DATETIME2, wUpdBy BIGINT, RecordState VARCHAR(1)	);
					    
        BEGIN TRY
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
				        
            SET @sLoopStart = 1;
            WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                     FROM   #sDataSet_SetCRMAgentSMSPreference
                                   ) )
                BEGIN

                    IF ( SELECT RecordState
                         FROM   #sDataSet_SetCRMAgentSMSPreference
                         WHERE  wRowNum = @sLoopStart
                       ) = 'I'
                        BEGIN					
				
                            INSERT  INTO [CRM].[dbo].[mAgentSMSPreference]
                                    ( wAgentCodeIn ,
                                      wSmsType ,
                                      wIsIgnore ,
                                      wUpdDt ,
                                      wUpdBy
                                    )
                                    SELECT  ds.wAgentCodeIn ,
                                            ds.wTemplateType ,
                                            CASE WHEN ds.wStatus = 'A' THEN 'N'
                                                 ELSE 'Y'
                                            END ,
                                            @sUpdDt ,
                                            ds.wUpdBy
                                    FROM    #sDataSet_SetCRMAgentSMSPreference ds
                                            INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ds.wAgentCodeIn
                                    WHERE   wRowNum = @sLoopStart;                                            

                        END;
                    ELSE
                        IF ( SELECT RecordState
                             FROM   #sDataSet_SetCRMAgentSMSPreference
                             WHERE  wRowNum = @sLoopStart
                           ) = 'U'
                            BEGIN

                                UPDATE  ct
                                SET     ct.wIsIgnore = CASE WHEN tmp.wStatus = 'A' THEN 'N'
                                                            ELSE 'Y'
                                                       END ,
                                        wUpdDt = @sUpdDt ,
                                        wUpdBy = tmp.wUpdBy
                                FROM    [CRM].[dbo].[mAgentSMSPreference] ct
                                        INNER JOIN #sDataSet_SetCRMAgentSMSPreference tmp ON tmp.wRowNum = @sLoopStart
                                                                                             AND ct.wSmsType = tmp.wTemplateType;

                            END;
                        ELSE
                            IF ( SELECT RecordState
                                 FROM   #sDataSet_SetCRMAgentSMSPreference
                                 WHERE  wRowNum = @sLoopStart
                               ) = 'D'
                                BEGIN
						
                                    DELETE  ct
                                    FROM    [CRM].[dbo].[mAgentSMSPreference] ct
                                            INNER JOIN #sDataSet_SetCRMAgentSMSPreference tmp ON tmp.wRowNum = @sLoopStart
                                                                                                 AND ct.wSmsType = tmp.wTemplateType;

                                END;

                    SET @sLoopStart = @sLoopStart + 1;
	
                END;
			
			
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
			
			-- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT TOP 1
                        *
                FROM    #sDataSet_SetCRMAgentSMSPreference;				        
            RETURN;

        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
	        
            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
				-- transaction created within this sp
                    ROLLBACK;
                END;
	        
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;

        IF OBJECT_ID('tempdb..#sDataSet_SetCRMAgentSMSPreference') IS NOT NULL
            DROP TABLE #sDataSet_SetCRMAgentSMSPreference;
    END;
GO
