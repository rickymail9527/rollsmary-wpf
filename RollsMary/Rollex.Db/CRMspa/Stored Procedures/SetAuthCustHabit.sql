

	/****130- eIOUPenalty ****/
CREATE PROCEDURE [CRMspa].[SetAuthCustHabit]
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
        --      RowID BIGINT ,
        --      wRole CHAR(1) ,
        --      wAuthCustRID BIGINT ,
        --      wHabitParentRID BIGINT ,
        --      wHabitChildRID BIGINT ,
        --      wFeel CHAR(1) ,
        --      wStatus CHAR(1) ,
        --      wRemark NVARCHAR(500) ,
        --      wCreateBy BIGINT ,
        --      wUpdBy BIGINT
        --    );
        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mCRMAuthCustHabit' , -- For RowID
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
        INTO    #sDataSet_SetAuthCustHabit
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT,wRole CHAR(1),wAuthCustRID BIGINT,wHabitParentRID BIGINT, wHabitChildRID BIGINT, wFeel CHAR(1), wStatus CHAR(1),wRemark NVARCHAR(500), wCreateBy BIGINT,wUpdBy BIGINT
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
                    UPDATE  #sDataSet_SetAuthCustHabit
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetAuthCustHabit;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetAuthCustHabit
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.mCRMAuthCustHabit
                            ( [RowID] ,
                              [wRole] ,
                              [wAuthCustRID] ,
                              [wHabitParentRID] ,
                              [wHabitChildRID] ,
                              [wFeel] ,
                              [wStatus] ,
                              [wRemark] ,
                              [wCreateBy] ,
                              [wUpdBy] ,
                              [wUpdDt]
				            )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
                                    s.RowID ,
                                    s.wRole ,
                                    s.wAuthCustRID ,
                                    s.wHabitParentRID ,
                                    s.wHabitChildRID ,
                                    s.wFeel ,
                                    s.wStatus ,
                                    s.wRemark ,
                                    s.wCreateBy ,
                                    s.wUpdBy ,
                                    SYSDATETIME()
                            FROM    #sDataSet_SetAuthCustHabit s;


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  mch
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
                                mch.wRole = tmp.wRole ,
                                mch.wAuthCustRID = tmp.wAuthCustRID ,
                                mch.wHabitParentRID = tmp.wHabitParentRID ,
                                mch.wHabitChildRID = tmp.wHabitChildRID ,
                                mch.wFeel = tmp.wFeel ,
                                mch.wRemark = tmp.wRemark ,
                                mch.wUpdDt = SYSDATETIME() ,
                                mch.wUpdBy = tmp.wUpdBy ,
                                mch.wStatus = tmp.wStatus
                        FROM    dbo.mCRMAuthCustHabit mch
                                INNER JOIN #sDataSet_SetAuthCustHabit tmp ON mch.RowId = tmp.RowID
                        WHERE   mch.RowId = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.mCRMAuthCustHabit
                            WHERE   RowID IN (
                                    SELECT  RowID
                                    FROM    #sDataSet_SetAuthCustHabit );
                        END;


	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetAuthCustHabit;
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