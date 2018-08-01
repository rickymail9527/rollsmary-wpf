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

        -- dbml
        -- SELECT * FROM dbo.eDeptReqRoom;

        DECLARE @sThisTableName VARCHAR(50) = 'eDeptReqRoom' ,-- For RowID
                @sRequestNo VARCHAR(30),
                @sBeginTranCount INT = 0 ,
                @sRecCount INT = 0 ,
                @sRuningIndex INT = 1 ,
                @sRowID BIGINT = 0 ,
                @sDocHandle INT,
                @pProcessXML XML,
                @sNow DATETIME2(7);
		     
        SET @sBeginTranCount = @@trancount;
        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sNow = dbo.fnUTC8Now();
		        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	   
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetDeptReqRoomDetails
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
        WITH (
            RowID BIGINT ,
            wRequestNo VARCHAR(30),
            wRequestDepartment VARCHAR(30),
            wAgentCodeIn VARCHAR(14),
            wHotelRid BIGINT,
            wRoomRid BIGINT,
            wBigBedCount INT,	
            wTwinBedCount INT,  
            wSetRoomCount INT,
            wDayOfStay INT,
            wStartDate DATE,
            wEndDate DATE,
            wRemark NVARCHAR(4000),
            wStaffFollowedRid BIGINT,
            wDeptFollowedCode VARCHAR(20),
            wStatus VARCHAR(20),
            wCrtDt DATETIME2(7),
            wCrtBy BIGINT,
            wUpdDt DATETIME2(7),
            wUpdBy BIGINT,
            wEventRid BIGINT
        );

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
                
            ---------------------------------------------------------------Checking-----------------------------------------------------------
            DECLARE @sErrorMsg NVARCHAR(MAX);	

            IF NULLIF(@sErrorMsg, '') IS NULL AND @pActionType NOT IN ('I', 'U', 'D')
                SET @sErrorMsg = N'非法操作！';

            IF NULLIF(@sErrorMsg, '') IS NULL AND @pActionType IN ( 'I', 'U' )
            BEGIN
                SELECT  @sErrorMsg = CASE WHEN @pActionType = 'U' AND NULLIF(wRequestNo, '') IS NULL THEN N'需求編號不能為空。'
                                          WHEN NULLIF(wRequestDepartment, '') IS NULL THEN N'預訂部門不能為空。'
                                          WHEN wStartDate IS NULL OR wStartDate = '0001-01-01' THEN N'入住日期不能為空。'
                                          WHEN wEndDate IS NULL OR wEndDate = '0001-01-01' THEN N'退房日期不能為空。'
                                          WHEN wEndDate < wStartDate THEN N'入住日期不能大於退房日期。'
                                          END
                FROM #sDataSet_SetDeptReqRoomDetails;
            END;
            
            IF NULLIF(@sErrorMsg, '') IS NOT NULL
                THROW 50001, @sErrorMsg, 1;	
            -------------------------------------------------------------End Checking-----------------------------------------------------------

            IF @pActionType = 'I'
            BEGIN

                IF NOT EXISTS(SELECT 1 FROM sys.objects WHERE OBJECT_ID = OBJECT_ID('seqeDeptReqRoom') AND type = 'SO')
                    CREATE SEQUENCE seqeDeptReqRoom START WITH 10000 INCREMENT BY 1 MAXVALUE 99999999999999	

                -- Set RowID by Sequence
                SELECT  @sRecCount = COUNT(1) FROM #sDataSet_SetDeptReqRoomDetails;

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                    SET @sRequestNo = FORMAT(NEXT VALUE FOR dbo.seqeDeptReqRoom, '00000000')
							
                    UPDATE  #sDataSet_SetDeptReqRoomDetails
                    SET RowID = @sRowID, wRequestNo = @sRequestNo
                    WHERE wRowNum = @sRuningIndex;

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
                    wUpdBy,
                    wEventRid
                )
                SELECT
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
                    'A',
                    'Y',
                    @sNow,
                    wCrtBy,
                    @sNow,
                    wUpdBy,
                    wEventRid
                FROM  #sDataSet_SetDeptReqRoomDetails;

                SET @sRuningIndex = 1;
                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    --------------------------計算金額---------------------------------
                    DECLARE @sHotelRoomRid BIGINT,
                            @sStartDate DATE,
                            @sEndDate DATE,
                            @sTotalAmount NUMERIC(18, 4) = 0;

                    SELECT
                        @sHotelRoomRid = wRoomRid,
                        @sStartDate = wStartDate,
                        @sEndDate = wEndDate
                    FROM #sDataSet_SetDeptReqRoomDetails
                    WHERE wRowNum = @sRuningIndex

                    SET @sHotelRoomRid = ISNULL(IIF(@sHotelRoomRid <= 0, NULL, @sHotelRoomRid), 0);
                    SET @sStartDate = ISNULL(@sStartDate, CAST(dbo.fnUTC8Now() AS DATE));
                    SET @sEndDate = ISNULL(@sEndDate, @sStartDate);

                    WITH tHotelRoomDaily AS (
                        SELECT
                            RowID = MAX(RowId)
                        FROM dbo.eAllotmentHotelDaily
                        WHERE @sHotelRoomRid = wRoomRid
                            AND @sStartDate <= wDate
                            AND wDate < @sEndDate
                            AND wStatus = 'A'
                        GROUP BY wDate, wRoomRid
                    ),
                    tResult AS (
                        SELECT
                            ahd.wRoomRid, 
                            ahd.wDate,
                            ahd.wRoomPrice,
                            ahd.wBreakfastPrice,
                            ahd.wRoomCost,
                            ahd.wCurrCode
                        FROM tHotelRoomDaily AS hrd
                        INNER JOIN dbo.eAllotmentHotelDaily AS ahd ON ahd.RowId = hrd.RowID
                    )

                   SELECT @sTotalAmount = SUM(wRoomPrice + wBreakfastPrice) FROM tResult;
                   -------------------------------------------------------------------------------

                    SELECT @pProcessXML =  (
                        SELECT
                            RowID = 0 ,
                            wDeptReqRoomRid = RowID,
                            wHotelRid = wHotelRid,
                            wRoomRid = wRoomRid,
                            wBigBedCount = wBigBedCount,	
                            wTwinBedCount = wTwinBedCount,  
                            wSetRoomCount = wSetRoomCount,
                            wDayOfStay = wDayOfStay,
                            wStartDate = wStartDate,
                            wEndDate = wEndDate,
                            wStatus = 'A',
                            wRepStatus='P',
                            wIsApproved = 'N',
                            wTotalAmount = ISNULL(@sTotalAmount, 0) * (wBigBedCount + wTwinBedCount + wSetRoomCount),
                            wRemark = wRemark,
                            wCrtDt = @sNow,
                            wCrtBy = wCrtBy,
                            wUpdDt = @sNow,
                            wUpdBy = wUpdBy
                        FROM #sDataSet_SetDeptReqRoomDetails
                        WHERE wRowNum = @sRuningIndex
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

                    -- 一開始市場部新增記錄填寫要求數量，save了以後，系統要自動生成可提供數量的記錄，這條記錄內的所有資料都自動default為市場部要求記錄內的資料
					EXEC [spa].[SetDeptResponseRoom] @pProcessXML,'I',@pMainCompNo,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;
            END;
            ELSE IF @pActionType = 'U'
            BEGIN
                UPDATE  m
                SET m.wRequestNo=tmp.wRequestNo,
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
                    m.wUpdDt=@sNow,
                    m.wUpdBy=tmp.wUpdBy
                FROM dbo.eDeptReqRoom AS m
                INNER JOIN #sDataSet_SetDeptReqRoomDetails tmp ON m.RowID = tmp.RowID
                WHERE m.RowID = tmp.RowID;
            END;
            ELSE IF @pActionType = 'D'
            BEGIN
                UPDATE  m
                SET     m.wStatus = 'T' ,
                        m.wUpdDt = @sNow
                FROM    dbo.eDeptReqRoom AS m
                INNER JOIN #sDataSet_SetDeptReqRoomDetails tmp ON tmp.RowID = m.RowID
            END;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;
            END;

            -- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT RowID FROM #sDataSet_SetDeptReqRoomDetails;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @xstate INT ,
                    @sProcedureName VARCHAR(100) ,
                    @sRtnCodeLog INT ,
                    @sErrMessageLog NVARCHAR(4000);
	        
            SET  @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE() ;
            SET @xstate = XACT_STATE() ;
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                SET @pErrCode = 999;
            
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                -- transaction created within this sp
                ROLLBACK;
            END;
	        
            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;

        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;

        IF OBJECT_ID('tempdb..#sDataSet_SetDeptReqRoomDetails') IS NOT NULL
            DROP TABLE #sDataSet_SetDeptReqRoomDetails;

    END;