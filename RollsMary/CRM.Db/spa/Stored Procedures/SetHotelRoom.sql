CREATE PROCEDURE [spa].[SetHotelRoom]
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
		
		-- SELECT * FROM [mHotelRoom];

	    DECLARE @sThisTableName VARCHAR(50) = 'mHotelRoom' , -- For RowID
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
	    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,*
		INTO  #sDataSet_SetHotelRoom
        FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID BIGINT ,
				wHotelRid BIGINT,
				wCode  VARCHAR(30) ,
				wName  NVARCHAR(200) ,
				wEname  NVARCHAR(100) ,	
				wJname  NVARCHAR(100) ,	
				wThname  NVARCHAR(100) ,	
				wKname  NVARCHAR(100) ,		
				wRemarks NVARCHAR(500) ,				
				wSeqNo INT,				
				wStatus CHAR(1),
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
	        
            IF @pActionType = 'I'
                BEGIN
				-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetHotelRoom
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetHotelRoom;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spq.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetHotelRoom
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.[mHotelRoom]
                            (
								[RowID],
								[wHotelRid],
								[wCode],
								[wName],
								[wEname],
								[wJname],
								[wThname],
								[wKname],			
								[wRemarks],							
								[wSeqNo],							
								[wStatus],
							    [wCrtBy],
								[wCrtDt],
							    [wUpdBy],
								[wUpdDt]
							    
							)
                            SELECT
	            	                s.RowID ,
									s.wHotelRid,
									s.wCode,
									s.wName,
									s.wEname,
									s.wJname,
									s.wThname,
									s.wKname,		
									s.wRemarks ,								
									s.wSeqNo ,								
									s.wStatus ,
									s.wUpdBy ,
									dbo.fnUTC8Now(),
									s.wUpdBy ,
									dbo.fnUTC8Now()
                            FROM    #sDataSet_SetHotelRoom s;


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        IF EXISTS (SELECT 1 FROM #sDataSet_SetHotelRoom ds INNER JOIN CRM.dbo.eBookingRoom r ON r.wHotelRoomRid=ds.RowID WHERE ds.wStatus='T')
                           BEGIN
                               SET @pErrMsg =N'该房間類型已被使用,不能删除或终止';	
                           END;
                      ELSE
                           BEGIN
                               UPDATE  met
                               SET     -- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
						       		met.wHotelRid = tmp.wHotelRid ,
						       		met.wCode = tmp.wCode ,
						       		met.wName = tmp.wName ,	
						       		met.wEname = tmp.wEname ,
						       		met.wJname = tmp.wJname ,
						       		met.wThname = tmp.wThname ,
						       		met.wKname = tmp.wKname ,					
						       		met.wRemarks = tmp.wRemarks ,								
						       		met.wSeqNo = tmp.wSeqNo ,								
						       		met.wStatus = tmp.wStatus ,
                                       met.wUpdBy = tmp.wUpdBy ,
                                       met.wUpdDt = dbo.fnUTC8Now()
                               FROM    dbo.mHotelRoom AS met
                                       INNER JOIN #sDataSet_SetHotelRoom tmp ON met.RowID = tmp.RowID
                               WHERE   met.RowID = tmp.RowID;
                          END;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                        IF EXISTS (SELECT 1 FROM #sDataSet_SetHotelRoom ds INNER JOIN CRM.dbo.eBookingRoom r ON r.wHotelRoomRid=ds.RowID )
                           BEGIN
                               SET @pErrMsg =N'该房間類型已被使用,不能删除或终止';	
                           END;
                      ELSE
                           BEGIN
                              UPDATE  met
                              SET    
						       		met.wStatus = 'T',
						       		met.wUpdBy = tmp.wUpdBy ,
                                      met.wUpdDt = dbo.fnUTC8Now()                           
                              FROM    dbo.mHotelRoom AS met
                                      INNER JOIN #sDataSet_SetHotelRoom tmp ON met.RowID = tmp.RowID
                              WHERE   met.RowID = tmp.RowID;
						   END;		
                        END;

	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            -- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
                FROM #sDataSet_SetHotelRoom;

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

		IF OBJECT_ID('tempdb..#sDataSet_SetHotelRoom') IS NOT NULL DROP TABLE #sDataSet_SetHotelRoom;
		
END;