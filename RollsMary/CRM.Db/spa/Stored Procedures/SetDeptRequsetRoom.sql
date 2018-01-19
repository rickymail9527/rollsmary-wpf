CREATE PROCEDURE [spa].[SetDeptRequsetRoom]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pReturnResultSet CHAR(1) = 'N' ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT 
	)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sThisTableName VARCHAR(50) = 'eDeptReqRoom' ,-- For RowID
			@sRequestNo VARCHAR(30),
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT,
			@pProcessXML XML,
            @vNow DATETIME2;
		     
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '',
                @vNow = dbo.fnUTC8Now();
		        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	   
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetDeptReqRoomDetails
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			    RowID BIGINT ,
				wRequestNo VARCHAR(30),
				wRequestDepartment varchar(30),
				wAgentCodeIn varchar(14),
				wHotelRid bigint,
				wRoomRid bigint,
	
				wBigBedCount int,	
				wTwinBedCount int,  
				wSetRoomCount int,	

				wDayOfStay int,
				wStartDate date,
				wEndDate date,

				wRemark nvarchar(4000),
				wStaffFollowedRid bigint,
				wDeptFollowedCode VARCHAR(20),
				wStatus VARCHAR(20),

				wCrtDt datetime2(7),
				wCrtBy bigint,
				wUpdDt datetime2(7),
				wUpdBy bigint
		  	);

        DECLARE @errorMsg VARCHAR(MAX);	

        IF @pActionType IN ( 'I', 'U' )
            BEGIN
                SELECT  @errorMsg = CASE WHEN RTRIM(ISNULL(sec.wRequestNo, '')) = '' AND @pActionType = 'U'
                                         THEN 'Request No is Missing'
                                         WHEN RTRIM(ISNULL(sec.wRequestDepartment, '')) = ''
                                         THEN 'RequestDepartment is Missing'
                                    END
                FROM    #sDataSet_SetDeptReqRoomDetails sec;
            END;
        IF @errorMsg <> ''
            THROW 50001, @errorMsg, 1;	

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF @pActionType = 'I'
                BEGIN

                    IF EXISTS ( SELECT  1
                                FROM    dbo.eDeptReqRoom tpy
                                        INNER JOIN #sDataSet_SetDeptReqRoomDetails temptpy ON tpy.wRequestNo = temptpy.wRequestNo )
                        THROW 50001, 'Request No already exist.', 1;

                    IF NOT EXISTS(SELECT 1 FROM sys.objects WHERE OBJECT_ID = OBJECT_ID('seqeDeptReqRoom') AND type = 'SO') BEGIN
                        CREATE SEQUENCE seqeDeptReqRoom START WITH 10000 INCREMENT BY 1 MAXVALUE 99999999999999
                    END	

					-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetDeptReqRoomDetails
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetDeptReqRoomDetails;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spq.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;

							SET @sRequestNo = FORMAT(NEXT VALUE FOR dbo.seqeDeptReqRoom, '00000000')
							
                            UPDATE  #sDataSet_SetDeptReqRoomDetails
                            SET     RowID = @sRowID,
									wRequestNo = @sRequestNo
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
								
                    INSERT INTO  dbo.eDeptReqRoom
					(
						RowID ,
						wRequestNo,
						wRequestDepartment,
						wAgentCodeIn,
						wHotelRid,
						wRoomRid,
						wBigBedCount,	
						wTwinBedCount,  
						wSetRoomCount,	
						wDayOfStay,
						wStartDate,
						wEndDate,
						wRemark,
						wStaffFollowedRid,
						wDeptFollowedCode,
						wStatus,
						wRespFlag,
						wCrtDt,
						wCrtBy,
						wUpdDt,
						wUpdBy
					)
					SELECT  RowID ,
						wRequestNo,
						wRequestDepartment,
						wAgentCodeIn,
						wHotelRid,
						wRoomRid,
						wBigBedCount,	
						wTwinBedCount,  
						wSetRoomCount,	
						wDayOfStay,
						wStartDate,
						wEndDate,
						wRemark,
						wStaffFollowedRid,
						wDeptFollowedCode,
						'A',
						'Y',
						@vNow,
						wCrtBy,
						@vNow,
						wUpdBy
                     FROM  #sDataSet_SetDeptReqRoomDetails;

					 SELECT @pProcessXML = 
						(SELECT
							RowID = 0 ,
							--wRequestNo=pRec.wRequestNo,
							wDeptReqRoomRid = pRec.RowID,
							wHotelRid=pRec.wHotelRid,
							wRoomRid=pRec.wRoomRid,

							wBigBedCount=pRec.wBigBedCount,	
							wTwinBedCount=pRec.wTwinBedCount,  
							wSetRoomCount=pRec.wSetRoomCount,
								
							wDayOfStay=pRec.wDayOfStay,
							wStartDate=pRec.wStartDate,
							wEndDate=pRec.wEndDate,

							wStatus = 'A',
							wRepStatus='P',
							wRemark=pRec.wRemark,

							wCrtDt=@vNow,
							wCrtBy=pRec.wCrtBy,
							wUpdDt=@vNow,
							wUpdBy=pRec.wUpdBy
						FROM #sDataSet_SetDeptReqRoomDetails pRec
						FOR XML RAW('Record'), ROOT('DataSet'))
						--一開始市場部新增記錄填寫要求數量，save了以後，系統要自動生成可提供數量的記錄，這條記錄內的所有資料都自動default為市場部要求記錄內的資料
						EXEC [spa].[SetDeptResponseRoom] @pProcessXML,'I',@pMainCompNo,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
						--IF EXISTS ( SELECT  1
      --                              FROM    dbo.mEvent tpy
      --                                      INNER JOIN #sDataSet_SetDeptReqRoomDetails temptpy ON tpy.wRequestNo = temptpy.wRequestNo
      --                                                        AND tpy.RowID <> tpy.RowID )
      --                      THROW 50001, 'Request No already exist.', 1;
                       
					   UPDATE  m
                        SET     
                                m.wRequestNo=tmp.wRequestNo,
								m.wRequestDepartment=tmp.wRequestDepartment,
								m.wAgentCodeIn=tmp.wAgentCodeIn,
								m.wHotelRid=tmp.wHotelRid,
								m.wRoomRid=tmp.wRoomRid,
								m.wBigBedCount=tmp.wBigBedCount,	
								m.wTwinBedCount=tmp.wTwinBedCount,  
								m.wSetRoomCount=tmp.wSetRoomCount,	
								m.wDayOfStay=tmp.wDayOfStay,
								m.wStartDate=tmp.wStartDate,
								m.wEndDate=tmp.wEndDate,
								m.wRemark=tmp.wRemark,
								m.wStaffFollowedRid=tmp.wStaffFollowedRid,
								m.wDeptFollowedCode=tmp.wDeptFollowedCode,
								m.wStatus = tmp.wStatus,
								m.wUpdDt=@vNow,
								m.wUpdBy=tmp.wUpdBy
                        FROM    dbo.eDeptReqRoom AS m
                                INNER JOIN #sDataSet_SetDeptReqRoomDetails tmp ON m.RowID = tmp.RowID
                        WHERE   m.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            UPDATE  tpy
                            SET     tpy.wStatus = 'T' ,
                                    wUpdDt = @vNow
                            FROM    dbo.eDeptReqRoom AS tpy
                                    INNER JOIN #sDataSet_SetDeptReqRoomDetails tmp ON tpy.RowID = tmp.RowID
                            WHERE   tpy.RowID = tmp.RowID;
                        END;

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

		-- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
                FROM    #sDataSet_SetDeptReqRoomDetails;

            --RETURN;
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

        IF OBJECT_ID('tempdb..#sDataSet_SetDeptReqRoomDetails') IS NOT NULL
            DROP TABLE #sDataSet_SetDeptReqRoomDetails;

    END;