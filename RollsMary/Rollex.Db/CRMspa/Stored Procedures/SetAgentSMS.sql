

	/****130- eIOUPenalty ****/
CREATE PROCEDURE [CRMspa].[SetAgentSMS]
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
        --      wAgentCodeIn VARCHAR(14) ,
        --      wStatus CHAR(1) ,
        --      wHasSMS CHAR(1) ,
        --      wHotel CHAR(1) ,
        --      wRoomExp CHAR(1) ,
        --      wRoomKey CHAR(1) ,
        --      wVehicle CHAR(1) ,
        --      wShip CHAR(1) ,
        --      wPlane CHAR(1) ,
        --      wHelicopter CHAR(1) ,
        --      wTicket CHAR(1) ,
        --      wRestaurant CHAR(1) ,
        --      wCheckIn CHAR(1) ,
        --      wOtherExp CHAR(1) ,
        --      wWarmReminder CHAR(1)
        --    );
        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mCRMAgentSMSSet' , -- For RowID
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
        INTO    #sDataSet_SetAgentSMS
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    		RowID BIGINT ,
				wAgentCodeIn VARCHAR(14) ,
				wStatus CHAR(1) ,
				wHasSMS CHAR(1),
				wHotel CHAR(1) ,
				wRoomExp CHAR(1) ,
				wRoomKey CHAR(1) ,
				wVehicle CHAR(1) ,
				wShip CHAR(1) ,
				wPlane CHAR(1) ,
				wHelicopter CHAR(1) ,
				wTicket CHAR(1) ,
				wRestaurant CHAR(1) ,
				wCheckIn CHAR(1) ,
				wOtherExp CHAR(1) ,
				wWarmReminder CHAR(1)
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
                    UPDATE  #sDataSet_SetAgentSMS
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetAgentSMS;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetAgentSMS
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    
                    INSERT  INTO dbo.mCRMAgentSMSSet
                            ( RowID ,
                              wAgentCodeIn ,
                              wStatus ,
                              wHasSMS ,
                              wHotel ,
                              wRoomExp ,
                              wRoomKey ,
                              wVehicle ,
                              wShip ,
                              wPlane ,
                              wHelicopter ,
                              wTicket ,
                              wRestaurant ,
                              wCheckIn ,
                              wOtherExp ,
                              wWarmReminder
					        )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
                                    s.RowID ,
                                    s.wAgentCodeIn ,
                                    s.wStatus ,
                                    s.wHasSMS ,
                                    s.wHotel ,
                                    s.wRoomExp ,
                                    s.wRoomKey ,
                                    s.wVehicle ,
                                    s.wShip ,
                                    s.wPlane ,
                                    s.wHelicopter ,
                                    s.wTicket ,
                                    s.wRestaurant ,
                                    s.wCheckIn ,
                                    s.wOtherExp ,
                                    s.wWarmReminder
                            FROM    #sDataSet_SetAgentSMS s;


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  mcass
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('mCRMAgentSMSSet','','N','N','Y','tmp') to get below string
                                wAgentCodeIn = tmp.wAgentCodeIn ,
                                wStatus = tmp.wStatus ,
                                wHasSMS = tmp.wHasSMS ,
                                wHotel = tmp.wHotel ,
                                wRoomExp = tmp.wRoomExp ,
                                wRoomKey = tmp.wRoomKey ,
                                wVehicle = tmp.wVehicle ,
                                wShip = tmp.wShip ,
                                wPlane = tmp.wPlane ,
                                wHelicopter = tmp.wHelicopter ,
                                wTicket = tmp.wTicket ,
                                wRestaurant = tmp.wRestaurant ,
                                wCheckIn = tmp.wCheckIn ,
                                wOtherExp = tmp.wOtherExp ,
                                wWarmReminder = tmp.wWarmReminder
                        FROM    dbo.mCRMAgentSMSSet mcass
                                INNER JOIN #sDataSet_SetAgentSMS tmp ON mcass.RowID = tmp.RowID
                        WHERE   mcass.RowID = tmp.RowID;
                    END;
                


	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetAgentSMS;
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