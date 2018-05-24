CREATE PROCEDURE [spa].[SetHotel]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pReturnResultSet CHAR(1) = 'N' ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;

		-- SELECT * FROM [mHotel];

        DECLARE @sThisTableName VARCHAR(50) = 'mHotel' , -- For RowID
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
	     
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetHotel
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID BIGINT ,
				wCode  VARCHAR(20) ,
				wName  NVARCHAR(100) ,
				wEname  NVARCHAR(100) ,
				wJname  NVARCHAR(100) ,
				wThname  NVARCHAR(100) ,
				wKname  NVARCHAR(100) ,				
				wRegion VARCHAR(20) ,
				wDistrictCd VARCHAR(30) ,
				wCurrCode VARCHAR(6) ,
				wIsBase CHAR(1) ,
				wIsGroup CHAR(1) ,
				wParentHotelRid BIGINT ,
				wAddress NVARCHAR(1000) ,
				wRemark NVARCHAR(1000) ,
				wSmsRemark NVARCHAR(1000) ,
				wSeqNo INT,
				wDefaultBFPrice NUMERIC(18,4),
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
                    UPDATE  #sDataSet_SetHotel
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetHotel;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spq.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetHotel
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    IF NOT EXISTS ( SELECT  wCode
                                    FROM    mHotel
                                    WHERE   wCode = ( SELECT  wCode
                                                      FROM    #sDataSet_SetHotel
                                                    )
                                            AND wStatus = ( SELECT
                                                              wStatus
                                                            FROM
                                                              #sDataSet_SetHotel
                                                          ) )
                        BEGIN
                            INSERT  INTO dbo.[mHotel]
                                    ( [RowID] ,
                                      [wCode] ,
                                      [wName] ,
                                      [wEname] ,
                                      [wJname] ,
                                      [wThname] ,
                                      [wKname] ,
                                      [wRegion] ,
                                      [wDistrictCd] ,
                                      [wCurrCode] ,
                                      [wIsBase] ,
                                      [wAddress] ,
                                      [wRemark] ,
                                      [wSmsRemark] ,
                                      [wSeqNo] ,
                                      [wStatus] ,
                                      [wCrtBy] ,
                                      [wCrtDt] ,
                                      [wUpdBy] ,
                                      [wUpdDt]
							    
							        )
                                    SELECT  s.RowID ,
                                            s.wCode ,
                                            s.wName ,
                                            s.wEname ,
                                            s.wJname ,
                                            s.wThname ,
                                            s.wKname ,
                                            s.wRegion ,
                                            s.wDistrictCd ,
                                            s.wCurrCode ,
                                            s.wIsBase ,
                                            s.wAddress ,
                                            s.wRemark ,
                                            s.wSmsRemark ,
                                            s.wSeqNo ,
                                            s.wStatus ,
                                            s.wUpdBy ,
                                            dbo.fnUTC8Now() ,
                                            s.wUpdBy ,
                                            dbo.fnUTC8Now()
                                    FROM    #sDataSet_SetHotel s;
                        END;
                    ELSE
                        BEGIN
                            SET @pErrMsg = 'Hotel already exist with this code.Use different code to create the hotel.';
                        END;

                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        IF EXISTS (SELECT 1 FROM #sDataSet_SetHotel ds INNER JOIN CRM.dbo.eBookingRoom r ON r.wHotelRid=ds.RowID WHERE ds.wStatus='T')
                           BEGIN
                               SET @pErrMsg =N'该酒店已被使用,不能删除或终止';	
                           END;

                        ELSE
                           BEGIN
                              UPDATE  met
                              SET     -- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
                                      met.wCode = tmp.wCode ,
                                      met.wName = tmp.wName ,
                                      met.wEname = tmp.wEname ,
                                      met.wJname = tmp.wJname ,
                                      met.wThname = tmp.wThname ,
                                      met.wKname = tmp.wKname ,
                                      met.wRegion = tmp.wRegion ,
                                      met.wDistrictCd = tmp.wDistrictCd ,
                                      met.wCurrCode = tmp.wCurrCode ,
                                      met.wIsBase = tmp.wIsBase ,
                                      met.wAddress = tmp.wAddress ,
                                      met.wRemark = tmp.wRemark ,
                                      met.wSmsRemark = tmp.wSmsRemark ,
                                      met.wSeqNo = tmp.wSeqNo ,
                                      met.wStatus = tmp.wStatus ,
                                      met.wUpdBy = tmp.wUpdBy ,
                                      met.wUpdDt = dbo.fnUTC8Now()
                              FROM    dbo.mHotel AS met
                                      INNER JOIN #sDataSet_SetHotel tmp ON met.RowID = tmp.RowID
                              WHERE   met.RowID = tmp.RowID;
                        END;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                        IF EXISTS (SELECT 1 FROM #sDataSet_SetHotel ds INNER JOIN CRM.dbo.eBookingRoom r ON r.wHotelRid=ds.RowID )
                           BEGIN
                               SET @pErrMsg =N'该酒店已被使用,不能删除或终止';	
                           END;
                        ELSE
                           BEGIN
                               UPDATE  met
                               SET     met.wStatus = 'T' ,
                                       met.wUpdDt = dbo.fnUTC8Now() ,
                                       met.wUpdBy = tmp.wUpdBy
                               FROM    dbo.mHotel AS met
                                       INNER JOIN #sDataSet_SetHotel tmp ON met.RowID = tmp.RowID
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
                FROM    #sDataSet_SetHotel;
           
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

        IF OBJECT_ID('tempdb..#sDataSet_SetHotel') IS NOT NULL
            DROP TABLE #sDataSet_SetHotel;
		
    END;