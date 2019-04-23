

	/****130- eIOUPenalty ****/
CREATE PROCEDURE [CRMspa].[SetPassportIssuedCountry]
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
     --   DECLARE @RtnResult AS TABLE
     --       (
     --         RowID BIGINT ,
     --         wCountryCode CHAR(3) ,
     --         wSort INT ,
     --         wPersonInCharge BIGINT ,
			  --wProvince NVARCHAR(200),
     --         wUpdBy BIGINT ,
     --         wUpdDt DATETIME2(7) ,
     --         wStatus CHAR(1) ,
     --         wLineGrp CHAR(1)
     --       );
     --   SELECT  *
     --   FROM    @RtnResult;
     --   RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mCRMPassportIssuedCountry' , -- For RowID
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
        INTO    #sDataSet_SetPassportIssuedCountry
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT ,
              wCountryCode CHAR(3) ,
              wSort INT ,
              wPersonInCharge BIGINT ,
              wUpdBy BIGINT ,
			  wUpdDt DATETIME2(7),
              wStatus CHAR(1) ,
			  wProvince NVARCHAR(200),
              wLineGrp CHAR(1)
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
                    UPDATE  #sDataSet_SetPassportIssuedCountry
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetPassportIssuedCountry;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetPassportIssuedCountry
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.mCRMPassportIssuedCountry
                            ( [RowID] ,
                              [wCountryCode] ,
                              [wSort] ,
                              [wPersonInCharge] ,
                              [wUpdDt] ,
                              [wUpdBy] ,
                              [wStatus] ,
							  [wProvince],
                              [wLineGrp]
					        )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
                                    s.[RowID] ,
                                    s.[wCountryCode] ,
                                    s.[wSort] ,
                                    s.[wPersonInCharge] ,
                                    SYSDATETIME() ,
                                    s.[wUpdBy] ,
                                    s.[wStatus] ,
									s.[wProvince],
                                    s.[wLineGrp]
                            FROM    #sDataSet_SetPassportIssuedCountry s;


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  ct
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
                                [wCountryCode] = tmp.[wCountryCode] ,
                                wUpdDt = SYSDATETIME() ,
                                wUpdBy = tmp.wUpdBy ,
                                wStatus = tmp.wStatus ,
                                wSort = tmp.wSort ,
								wProvince = tmp.wProvince,
                                wPersonInCharge = tmp.wPersonInCharge
                        FROM    dbo.mCRMPassportIssuedCountry ct
                                INNER JOIN #sDataSet_SetPassportIssuedCountry tmp ON ct.RowID = tmp.RowID
						WHERE	ct.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.mCRMPassportIssuedCountry
                            WHERE   RowID = ( SELECT    RowID
                                              FROM      #sDataSet_SetPassportIssuedCountry
                                            );
                        END;


	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetPassportIssuedCountry;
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