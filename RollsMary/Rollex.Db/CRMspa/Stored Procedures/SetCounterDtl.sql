
CREATE PROCEDURE [CRMspa].[SetCounterDtl]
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
		版面: 工作場所管理
	*/

        SET NOCOUNT ON;

		--dbml
        --DECLARE @RtnResult AS TABLE
        --    (
        --      RowID BIGINT ,
        --      wCounterRID BIGINT ,
        --      wDepartmentRID BIGINT ,
        --      wContactMethod INT ,
        --      wContact NVARCHAR(200) ,
        --      wSMSType VARCHAR(20) ,
        --      wCName NVARCHAR(30) ,
        --      wEName NVARCHAR(30) ,
        --      wJapanName NVARCHAR(30) ,
        --      wKoreaName NVARCHAR(30) ,
        --      wThaiName NVARCHAR(30) ,
        --      wStatus CHAR(1) ,
        --      wUpdBy BIGINT
        --    );
        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mCRMCounterDtl' , -- For RowID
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
        INTO    #sDataSet_SetCounterDtl
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT,wCounterRID BIGINT, wDepartmentRID BIGINT,wContactMethod INT,wContact NVARCHAR(200),wSMSType VARCHAR(20),
			wCName NVARCHAR(30),wEName NVARCHAR(30),wJapanName NVARCHAR(30),wKoreaName NVARCHAR(30),wThaiName NVARCHAR(30),wStatus CHAR(1),wUpdBy BIGINT
            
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
                    UPDATE  #sDataSet_SetCounterDtl
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetCounterDtl;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetCounterDtl
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.mCRMCounterDtl
                            ( RowID ,
                              wCounterRID ,
                              wDepartmentRID ,
                              wContactMethod ,
                              wContact ,
                              wSMSType ,
                              wCName ,
                              wEName ,
                              wJapanName ,
                              wKoreaName ,
                              wThaiName ,
                              wStatus ,
                              wUpdBy ,
                              wUpdDt
                            )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
                                    s.RowID ,
                                    s.wCounterRID ,
                                    s.wDepartmentRID ,
                                    s.wContactMethod ,
                                    s.wContact ,
                                    s.wSMSType ,
                                    s.wCName ,
                                    s.wEName ,
                                    s.wJapanName ,
                                    s.wKoreaName ,
                                    s.wThaiName ,
                                    s.wStatus ,
                                    s.wUpdBy ,
                                    SYSDATETIME()
                            FROM    #sDataSet_SetCounterDtl s;


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  mcc
                        SET     mcc.wDepartmentRID = ISNULL(tmp.wDepartmentRID, 0) ,
                                mcc.wUpdBy = ISNULL(tmp.wUpdBy, 0) ,
                                mcc.wUpdDt = SYSDATETIME() ,
                                mcc.wStatus = ISNULL(tmp.wStatus,'S') ,
                                mcc.wContactMethod = ISNULL(tmp.wContactMethod,0) ,
                                mcc.wContact = ISNULL(tmp.wContact,'') ,
                                mcc.wSMSType = ISNULL(tmp.wSMSType,'') ,
                                mcc.wCName = ISNULL(tmp.wCName,'') ,
                                mcc.wEName = ISNULL(tmp.wEName,'') ,
                                mcc.wJapanName = ISNULL(tmp.wJapanName,'') ,
                                mcc.wKoreaName = ISNULL(tmp.wKoreaName,'') ,
                                mcc.wThaiName = ISNULL(tmp.wThaiName,'')
                        FROM    dbo.mCRMCounterDtl mcc
                                LEFT JOIN #sDataSet_SetCounterDtl tmp ON mcc.RowID = tmp.RowID
						WHERE	mcc.RowID = tmp.RowID;
                                
						
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.mCRMCounterDtl
                            WHERE   RowID IN (
                                    SELECT  RowID
                                    FROM    #sDataSet_SetCounterDtl );
                        END;


	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetCounterDtl;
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