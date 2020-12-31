


	/****130- eIOUPenalty ****/
CREATE PROCEDURE [CRMspa].[SetAuthCustRelationship]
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
        SET NOCOUNT ON;

		--dbml
        --DECLARE @RtnResult AS TABLE
        --    (
        --      RowID BIGINT NOT NULL ,
        --      wAgentCodeIn1 VARCHAR(14) NOT NULL ,
        --      wAuthCustRID1 BIGINT NOT NULL ,
        --      wAgentCodeIn2 VARCHAR(14) NOT NULL ,
        --      wAuthCustRID2 BIGINT NOT NULL ,
        --      wRelationshipRID BIGINT NOT NULL ,
        --      wRemark NVARCHAR(500) NOT NULL ,
        --      wStatus CHAR(1) NOT NULL ,
        --      wUpdBy BIGINT NOT NULL ,
        --      wUpdDt DATETIME2 NOT NULL
        --    );
        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mCRMAuthCustRelationship' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT;
			
	        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetMarketingAuthCustRelationship
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT, wAgentCodeIn1 VARCHAR(14), wAuthCustRID1 BIGINT, wAgentCodeIn2 VARCHAR(14), wAuthCustRID2 BIGINT, wRelationshipRID BIGINT, wRemark NVARCHAR(500), wStatus CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2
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
	        
            IF @pActionType = 'I'
                BEGIN
				-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetMarketingAuthCustRelationship
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetMarketingAuthCustRelationship;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetMarketingAuthCustRelationship
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.mCRMAuthCustRelationship
                            ( RowID ,
                              wAgentCodeIn1 ,
                              wAuthCustRID1 ,
                              wAgentCodeIn2 ,
                              wAuthCustRID2 ,
                              wRelationshipRID ,
                              wRemark ,
                              wStatus ,
                              wUpdBy ,
                              wUpdDt
					        )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
                                    s.RowID, s.wAgentCodeIn1, s.wAuthCustRID1, s.wAgentCodeIn2, s.wAuthCustRID2, s.wRelationshipRID, s.wRemark, s.wStatus, s.wUpdBy, s.wUpdDt
                            FROM    #sDataSet_SetMarketingAuthCustRelationship s;


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  ct
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
                                RowID = tmp.RowID ,
                                wAgentCodeIn1 = tmp.wAgentCodeIn1 ,
                                wAuthCustRID1 = tmp.wAuthCustRID1 ,
                                wAgentCodeIn2 = tmp.wAgentCodeIn2 ,
                                wAuthCustRID2 = tmp.wAuthCustRID2 ,
                                wRelationshipRID = tmp.wRelationshipRID ,
                                wRemark = tmp.wRemark ,
                                wStatus = tmp.wStatus ,
                                wUpdBy = tmp.wUpdBy ,
                                wUpdDt = tmp.wUpdDt
                        FROM    dbo.mCRMAuthCustRelationship ct
                                INNER JOIN #sDataSet_SetMarketingAuthCustRelationship tmp ON ct.RowID = tmp.RowID
                        WHERE   ct.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.mCRMAuthCustRelationship
                            WHERE   RowID IN (
                                    SELECT  RowID
                                    FROM    #sDataSet_SetMarketingAuthCustRelationship );


                        END;


	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetMarketingAuthCustRelationship;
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