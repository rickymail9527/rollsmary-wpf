SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetRouteTicket]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;		

		--SELECT * FROM mRouteTicket
		
	    DECLARE @sThisTableName VARCHAR(50) = 'mRouteTicket' , -- For RowID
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
		 	    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                   *
	INTO    #sDataSet_SetmRouteTicket
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	           RowID bigint, 
	               wRouteRid bigint,
	               wTicketType varchar(10), 
	               wStatus char(1), 
	               wSeqNo int, 
	               wCrtDt datetime2(7),
	               wCrtBy bigint ,
	               wUpdDt datetime2(7),
	               wUpdBy bigint
			);

			BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
	       
            IF @pActionType = 'I'
                BEGIN
				-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetmRouteTicket
							SET RowID = 0;

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetmRouteTicket

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spq.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
			
                            UPDATE  #sDataSet_SetmRouteTicket
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;

                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    

						-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.[mRouteTicket]
                            (		
				   [RowID],
	                           [wRouteRid], 
	                           [wTicketType],
	                           [wStatus], 
	                           [wSeqNo], 	                    
	                           [wCrtBy],
							   [wCrtDt],  	                                
	                           [wUpdBy],
							   [wUpdDt] 
							)
                     SELECT	             
						s.RowID ,
						s. wRouteRid ,
						s.wTicketType , 
						s. wStatus ,	
						s. wSeqNo , 
						s.wUpdBy ,
						dbo.fnUTC8Now(),
						s.wUpdBy ,
						dbo.fnUTC8Now()			 
                   FROM   #sDataSet_SetmRouteTicket s;
                END;	
		 ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  met
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
								met.wRouteRid = tmp.wRouteRid,
								met.wTicketType = tmp.wTicketType ,
								met.wStatus = tmp.wStatus,
								met.wSeqNo = tmp.wSeqNo ,
                                met.wUpdBy = tmp. wUpdBy,
							    wUpdDt = dbo.fnUTC8Now()
                        FROM    dbo.mRouteTicket AS met
                                INNER JOIN #sDataSet_SetmRouteTicket tmp ON met.RowID = tmp.RowID
                        WHERE   met.RowID = tmp.RowID;
               END; 
			ELSE
					IF @pActionType = 'D'
                        BEGIN						
UPDATE dbo.mRouteTicket
								SET 
								wStatus='T',
								wUpdDt = dbo.fnUTC8Now()
								WHERE   RowID IN (SELECT RowID FROM #sDataSet_SetmRouteTicket );
            END;

		 IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

		-- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
                FROM    #sDataSet_SetmRouteTicket;
           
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
	
	IF OBJECT_ID('tempdb..#sDataSet_SetmRouteTicket') IS NOT NULL
			DROP TABLE #sDataSet_SetmRouteTicket
		
    END;
GO
