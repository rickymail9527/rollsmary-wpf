

CREATE PROCEDURE [CRMspa].[SetAgentMembershipInfo]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
	)
AS
    BEGIN
        
	/*
	Related Module:
	2016-07-15 R#18448, OP#749, CRM.Marketing.AgentMembershipInfo 戶口會籍部相關資料管理 mAgentMembershipInfo
	2016-08-09 R#21054, OP#3226, CRM.Marketing.AgentMembershipInfo 戶口會籍部相關資料管理 mAgentExt
	*/
		
        SET NOCOUNT ON;

		--dbml
        --DECLARE @RtnResult AS TABLE
        --    (
        --      wAgentCodeIn VARCHAR(14) ,
        --      wDownloadSunCityApp CHAR(1) ,
        --      wSubscribeSunCity CHAR(1) ,
        --      wIntroSunChat CHAR(1) ,
        --      wDoNotDistrubList CHAR(1) ,
        --      wCardValidFrom DATETIME2(7) ,
        --      wFirstChoiceMessage VARCHAR(36) ,
        --      wMembershipClubRemark NVARCHAR(300) ,
        --      wUpdBy BIGINT ,
        --      wUpdDt DATETIME2(7)
        --    );
        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mAgentExt' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT;
			
	        
	        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  
        SELECT  *
        INTO    #sDataSet_SetAgentMembershipInfo
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
              wAgentCodeIn VARCHAR(14) ,
              wDownloadSunCityApp CHAR(1) ,
              wSubscribeSunCity CHAR(1) ,
              wIntroSunChat CHAR(1) ,
              wDoNotDistrubList CHAR(1) ,
              wCardValidFrom DATETIME2(7) ,
              wFirstChoiceMessage VARCHAR(36) ,
              wMembershipClubRemark NVARCHAR(300) ,
              wUpdBy BIGINT ,
              wUpdDt DATETIME2(7)
	    );

		

    
	     --better don't put everything within try, for example
	     --getting mSysTable value
	     --getting currency, period, mCompany ...
	    
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
	        
            
            IF @pActionType = 'U'
                BEGIN
                    UPDATE  mae
                    SET     -- Can use dbo.fnGetAllFieldNameInTable('mCRMAgentMembershipInfo','','N','N','Y','tmp') to get below string
                            wDownloadSunCityApp = tmp.wDownloadSunCityApp ,
                            wSubscribeSunCity = tmp.wSubscribeSunCity ,
                            wIntroSunChat = tmp.wIntroSunChat ,
                            wDoNotDistrubList = tmp.wDoNotDistrubList ,
                            wCardValidFrom = tmp.wCardValidFrom ,
                            wFirstChoiceMessage = tmp.wFirstChoiceMessage ,
                            wMembershipClubRemark = tmp.wMembershipClubRemark ,
                            wUpdBy = tmp.wUpdBy ,
                            wUpdDt = dbo.fnUTC8Now()
                    FROM    dbo.mAgentExt AS mae
                            INNER JOIN #sDataSet_SetAgentMembershipInfo tmp ON mae.wAgentCodeIn = tmp.wAgentCodeIn
                    WHERE   mae.wAgentCodeIn = tmp.wAgentCodeIn;
                END;
                


	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetAgentMembershipInfo;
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
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
				-- transaction created within this sp
                    ROLLBACK;
                END;
	        
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;

		
		
    END;