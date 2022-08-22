
CREATE PROCEDURE [CRMspa].[SetCounter]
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
        --      wLineGrp NVARCHAR(10) ,
        --      wCompNo INT ,
        --      wName NVARCHAR(30) ,
        --      wRoomID INT ,
        --      wCountryCode CHAR(3) ,
        --      wHotelRID BIGINT ,
        --      wCurrCode VARCHAR(3) ,
        --      wRemark NVARCHAR(500) ,
        --      wSearchKey NVARCHAR(20) ,
        --      wUpdBy BIGINT ,
        --      wStatus CHAR(1)
        --    );
        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mCRMCounter' , -- For RowID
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
        INTO    #sDataSet_SetCounter
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT,wLineGrp NVARCHAR(10),wCompNo INT,wName NVARCHAR(30),wRoomID INT, wCountryCode CHAR(3),wHotelRID BIGINT,wCurrCode VARCHAR(3),wRemark NVARCHAR(500),wSearchKey NVARCHAR(20), wUpdBy BIGINT,wStatus CHAR(1)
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
                    UPDATE  #sDataSet_SetCounter
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetCounter;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetCounter
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.mCRMCounter
                            ( RowID ,
                              wLineGrp ,
                              wCompNo ,
                              wName ,
                              wRoomID ,
                              wCountryCode ,
                              wHotelRID ,
                              wCurrCode ,
                              wRemark ,
                              wSearchKey ,
                              wStatus ,
                              wUpdBy ,
                              wUpdDt
                            )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
                                    s.RowID ,
                                    s.wLineGrp ,
                                    s.wCompNo ,
                                    s.wName ,
                                    s.wRoomID ,
                                    s.wCountryCode ,
                                    s.wHotelRID,
									s.wCurrCode,
									s.wRemark,
									s.wSearchKey,
									s.wStatus,
									s.wUpdBy,
									SYSDATETIME()
                            FROM    #sDataSet_SetCounter s;


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  mcc
                        SET     mcc.wCompNo = tmp.wCompNo,
								mcc.wName = tmp.wName,
								mcc.wRoomID = tmp.wRoomID,
								mcc.wCountryCode = tmp.wCountryCode,
								mcc.wHotelRID = tmp.wHotelRID,
								mcc.wCurrCode = tmp.wCurrCode,
								mcc.wRemark = tmp.wRemark,
								mcc.wSearchKey = tmp.wSearchKey,
								mcc.wStatus = tmp.wStatus,
								mcc.wUpdBy = tmp.wUpdBy,
								mcc.wUpdDt = SYSDATETIME()
                        FROM    dbo.mCRMCounter mcc LEFT JOIN
								#sDataSet_SetCounter tmp ON	mcc.RowID = tmp.RowID
						WHERE 	mcc.RowID = tmp.RowID
                                
						
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.mCRMCounter
                            WHERE   RowID IN (
                                    SELECT  RowID
                                    FROM    #sDataSet_SetCounter );

							DELETE dbo.mCRMCounterDtl
							WHERE wCounterRID IN (
                                    SELECT  RowID
                                    FROM    #sDataSet_SetCounter );
                        END;


	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetCounter;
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