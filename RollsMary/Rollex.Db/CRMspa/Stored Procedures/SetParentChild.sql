

CREATE PROCEDURE [CRMspa].[SetParentChild]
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
        /**
			Date: 2016-07-15
			版面: 喜好類別管理、工作日誌類型管理、不達標原因管理、節目類型管理、集團意見類型管理
		*/
		
        SET NOCOUNT ON;

		--dbml
        --DECLARE @RtnResult AS TABLE
        --    (
        --      wChildRID BIGINT ,
        --      wParentRID BIGINT ,
        --      wNewChildRID BIGINT ,
        --      wNewParentRID BIGINT ,
        --      wType VARCHAR(40) ,
        --      wCName NVARCHAR(30) ,
        --      wEName NVARCHAR(40) ,
        --      wUpdBy BIGINT ,
        --      wStatus CHAR(1) ,
        --      wUpdDt DATETIME2(7) ,
        --      wSearchKey VARCHAR(40) ,
        --      wOption VARCHAR(30)
        --    );
        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mCRMParentChild' , -- For RowID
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
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wChildRID ) ,
                *
        INTO    #sDataSet_SetParentChild
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	  wChildRID BIGINT ,
              wParentRID BIGINT ,
			  wNewChildRID BIGINT,
			  wNewParentRID BIGINT,
              wType VARCHAR(40) ,
              wCName NVARCHAR(30) ,
              wEName NVARCHAR(40) ,
              wUpdBy BIGINT ,
              wStatus CHAR(1) ,
              wUpdDt DATETIME2(7),
			  wSearchKey VARCHAR(40),
			  wOption VARCHAR(30)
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
                    UPDATE  #sDataSet_SetParentChild
                    SET     wNewChildRID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetParentChild;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetParentChild
                            SET     wNewChildRID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to mCRMParentChild
                    INSERT  INTO dbo.mCRMParentChild
                            ( RowID ,
                              wParentRID ,
                              wType ,
                              wCName ,
                              wEName ,
                              wStatus ,
                              wUpdBy ,
                              wUpdDt ,
                              wSearchKey ,
                              wOption
                            )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCRMParentChild','','N','N','N','') to get below string
                                    s.wNewChildRID ,
                                    s.wNewParentRID ,
                                    s.wType ,
                                    s.wCName ,
                                    '' ,
                                    s.wStatus ,
                                    s.wUpdBy ,
                                    SYSDATETIME() ,
                                    s.wSearchKey ,
                                    s.wOption
                            FROM    #sDataSet_SetParentChild s;
                        


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  mcpc
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('mCRMParentChild','','N','N','Y','tmp') to get below string
                                wCName = tmp.wCName ,
                                wUpdBy = tmp.wUpdBy ,
                                wUpdDt = SYSDATETIME() ,
                                wSearchKey = tmp.wSearchKey ,
                                wOption = tmp.wOption ,
                                wStatus = tmp.wStatus
                        FROM    dbo.mCRMParentChild mcpc
                                INNER JOIN #sDataSet_SetParentChild tmp ON mcpc.RowID = tmp.wChildRID
                        WHERE   mcpc.RowID = tmp.wChildRID
                                AND mcpc.wParentRID = tmp.wParentRID
                                AND mcpc.wType = tmp.wType;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.mCRMParentChild
                            WHERE   ( RowID IN (
                                      SELECT    wChildRID
                                      FROM      #sDataSet_SetParentChild )
                                      OR wParentRID IN (
                                      SELECT    wChildRID
                                      FROM      #sDataSet_SetParentChild )
                                    )
                                    AND wType IN ( 'HABIT',						--喜好類別管理
                                                   'DAILYTASK', 				--工作日誌類型管理
                                                   'INCOMPLIANCEREASON',		--不達標原因管理
                                                   'PROGRAMMETYPE',				--節目類型管理
                                                   'GROUPOPINIONTYPE' --集團意見類型管理
												   )
                                    AND wStatus = 'A';
											
                        END;



                            




	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetParentChild;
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