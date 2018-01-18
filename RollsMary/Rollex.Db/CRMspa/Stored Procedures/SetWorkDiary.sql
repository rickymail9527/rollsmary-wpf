

	/****130- eIOUPenalty ****/
CREATE PROCEDURE [CRMspa].[SetWorkDiary]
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
    --    DECLARE @RtnResult AS TABLE
    --        (
    --          RowId BIGINT NOT NULL ,
    --          wDepartmentRID BIGINT NOT NULL ,
    --          wCompNo INT NOT NULL ,
    --          wParentRID BIGINT NOT NULL ,
    --          wChildRID BIGINT NOT NULL ,
    --          wAgentCodeIn VARCHAR(14) NOT NULL ,
    --          wRefNo VARCHAR(10) NOT NULL ,
    --          wDate DATETIME2(7) NOT NULL ,
    --          wBusinessContent NVARCHAR(100) NOT NULL ,
    --          wBusinessContentDescription NVARCHAR(400) NOT NULL ,
    --          wDescription NVARCHAR(400) NOT NULL ,
    --          wResident CHAR(1) NOT NULL,
				--wUpdBy	BIGINT	NOT NULL,
				--wUpdDt	DATETIME2(7)  NOT NULL,
				--wStatus	CHAR(1)	NOT NULL
    --        );
    --    SELECT  *
    --    FROM    @RtnResult;
    --    RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mCRMWorkDiary' , -- For RowID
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
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowId ) ,
                *
        INTO    #sDataSet_SetMarketingWorkDiary
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT, wDepartmentRID BIGINT, wCompNo INT, wParentRID BIGINT, wChildRID BIGINT, wAgentCodeIn VARCHAR(14), wRefNo VARCHAR(10), wDate DATETIME2, wBusinessContent NVARCHAR(100), wBusinessContentDescription NVARCHAR(400), wDescription NVARCHAR(400), wResident CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2, wStatus CHAR(1)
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
                    UPDATE  #sDataSet_SetMarketingWorkDiary
                    SET     RowId = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetMarketingWorkDiary;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetMarketingWorkDiary
                            SET     RowId = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.[mCRMWorkDiary]
                            ( RowID ,
                              wDepartmentRID ,
                              wCompNo ,
                              wParentRID ,
                              wChildRID ,
                              wAgentCodeIn ,
                              wRefNo ,
                              wDate ,
                              wBusinessContent ,
                              wBusinessContentDescription ,
                              wDescription ,
                              wResident ,
                              wUpdBy ,
                              wUpdDt ,
                              wStatus
					        )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
                                    s.RowId ,
                                    s.wDepartmentRID ,
                                    s.wCompNo ,
                                    s.wParentRID ,
                                    s.wChildRID ,
                                    s.wAgentCodeIn ,
                                    s.wRefNo ,
                                    s.wDate ,
                                    s.wBusinessContent ,
                                    s.wBusinessContentDescription ,
                                    s.wDescription ,
                                    s.wResident ,
                                    s.wUpdBy ,
                                    s.wUpdDt ,
                                    s.wStatus
                            FROM    #sDataSet_SetMarketingWorkDiary s;


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  ct
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
                                RowID = tmp.RowId ,
                                wDepartmentRID = tmp.wDepartmentRID ,
                                wCompNo = tmp.wCompNo ,
                                wParentRID = tmp.wParentRID ,
                                wChildRID = tmp.wChildRID ,
                                wAgentCodeIn = tmp.wAgentCodeIn ,
                                wRefNo = tmp.wRefNo ,
                                wDate = tmp.wDate ,
                                wBusinessContent = tmp.wBusinessContent ,
                                wBusinessContentDescription = tmp.wBusinessContentDescription ,
                                wDescription = tmp.wDescription ,
                                wResident = tmp.wResident ,
                                wUpdBy = tmp.wUpdBy ,
                                wUpdDt = tmp.wUpdDt ,
                                wStatus = tmp.wStatus
                        FROM    dbo.mCRMWorkDiary ct
                                INNER JOIN #sDataSet_SetMarketingWorkDiary tmp ON ct.RowID = tmp.RowId
						WHERE	ct.RowID = tmp.RowId;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.mCRMWorkDiary
                            WHERE   RowID IN (
                                    SELECT  RowId
                                    FROM    #sDataSet_SetMarketingWorkDiary );


                        END;


	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetTeam;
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