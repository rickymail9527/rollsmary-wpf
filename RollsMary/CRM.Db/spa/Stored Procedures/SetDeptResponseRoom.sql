
CREATE PROCEDURE [spa].[SetDeptResponseRoom]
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
        -- SELECT * FROM dbo.eDeptRespRoom

        DECLARE @sThisTableName VARCHAR(50) = 'eDeptRespRoom' ,-- For RowID
                @sBeginTranCount INT = 0 ,
                @sRecCount INT = 0 ,
                @sRuningIndex INT = 1 ,
                @sRowID BIGINT = 0 ,
                @sDocHandle INT,
                @sNow DATETIME2;

        DECLARE @sErrorMsg NVARCHAR(MAX);
                  
        SET @sBeginTranCount = @@trancount;
        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sNow = dbo.fnUTC8Now();
		
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	   
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetDeptRespRoomDetails
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
        WITH (
                RowID BIGINT,
                wDeptReqRoomRid BIGINT,
                wHotelRid BIGINT,
                wRoomRid BIGINT,
                wBigBedCount INT,
                wTwinBedCount INT,
                wSetRoomCount INT,
                wDayOfStay INT,
                wStartDate DATE ,
                wEndDate DATE,
                wStatus VARCHAR(20),
                wRepStatus VARCHAR(20),
                wRemark NVARCHAR(4000),
                wCrtDt DATETIME2(7),
                wCrtBy BIGINT,
                wUpdDt DATETIME2(7),
                wUpdBy BIGINT,
                wIsApproved CHAR(1),
                wTotalAmount NUMERIC(18, 4)
        );

        IF NULLIF(@sErrorMsg, '') IS NULL AND @pActionType NOT IN ('I', 'U', 'D')
            SET @sErrorMsg = N'非法操作！';	

        IF NULLIF(@sErrorMsg, '') IS NULL AND @pActionType IN ( 'I', 'U' )
        BEGIN
            IF EXISTS (SELECT 1 FROM #sDataSet_SetDeptRespRoomDetails WHERE NULLIF(wRepStatus, '') IS NULL)
                SET @sErrorMsg = N'回覆狀態不能為空。';
        END;

        IF NULLIF(@sErrorMsg, '') IS NULL AND @pActionType IN ( 'U', 'D' )
        BEGIN
            IF EXISTS (SELECT 1 FROM #sDataSet_SetDeptRespRoomDetails AS resp LEFT JOIN dbo.eDeptReqRoom AS req ON req.RowID = resp.wDeptReqRoomRid WHERE req.RowID IS NULL)
                SET @sErrorMsg = N'未找到相關的部門酒店訂房請求記錄。';
        END;

        IF NULLIF(@sErrorMsg, '') IS NOT NULL
            THROW 50001, @sErrorMsg, 1;	

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            IF @pActionType = 'I'
            BEGIN
                SELECT  @sRecCount = COUNT(*) FROM #sDataSet_SetDeptRespRoomDetails;

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
                    UPDATE  #sDataSet_SetDeptRespRoomDetails
                    SET     RowID = @sRowID
                    WHERE   wRowNum = @sRuningIndex;
                    
                    SET @sRuningIndex = @sRuningIndex + 1;
                END;    		        
								
                INSERT INTO  dbo.eDeptRespRoom
                (
                    RowID,
                    wDeptReqRoomRid,
                    wHotelRid,
                    wRoomRid,
                    wBigBedCount,
                    wTwinBedCount,
                    wSetRoomCount,
                    wDayOfStay,
                    wStartDate ,
                    wEndDate,
                    wStatus,
                    wRepStatus,
                    wRemark,
                    wCrtDt,
                    wCrtBy,
                    wUpdDt,
                    wUpdBy,
                    wIsApproved,
                    wTotalAmount
                )
                SELECT  
                    RowID,
                    wDeptReqRoomRid,
                    wHotelRid,
                    wRoomRid,
                    wBigBedCount,
                    wTwinBedCount,
                    wSetRoomCount,
                    wDayOfStay,
                    wStartDate ,
                    wEndDate,
                    'A',
                    wRepStatus,
                    wRemark,
                    @sNow,
                    wCrtBy,
                    @sNow,
                    wUpdBy,
                    wIsApproved,
                    wTotalAmount
                FROM  #sDataSet_SetDeptRespRoomDetails;
            END;
            ELSE IF @pActionType = 'U'
            BEGIN
                UPDATE  m
                SET
                    m.wHotelRid=tmp.wHotelRid,
                    m.wRoomRid=tmp.wRoomRid,
                    m.wBigBedCount=tmp.wBigBedCount,	
                    m.wTwinBedCount=tmp.wTwinBedCount,  
                    m.wSetRoomCount=tmp.wSetRoomCount,	
                    m.wDayOfStay=tmp.wDayOfStay,
                    m.wStartDate=tmp.wStartDate,
                    m.wEndDate=tmp.wEndDate,
                    m.wStatus=tmp.wStatus,
                    m.wRepStatus=tmp.wRepStatus,
                    m.wRemark=tmp.wRemark,
                    m.wUpdDt=@sNow,
                    m.wUpdBy=tmp.wUpdBy,
                    m.wIsApproved = tmp.wIsApproved,
                    m.wTotalAmount = tmp.wTotalAmount
                FROM    dbo.eDeptRespRoom AS m
                INNER JOIN #sDataSet_SetDeptRespRoomDetails tmp ON m.RowID = tmp.RowID
                WHERE   m.RowID = tmp.RowID;

                --例如市場部起了一條record，要求星際酒店1間雙床房，save 了以後，系統自動生成服務部可提供數量記錄，要求數量這時要拿服務部的數據，所以是計算星際酒店
                --之後服務部如果只能提供mgm酒店，職員就要在可提供房數記錄內更改酒店為mgm，這時mgm的要求數量會變為1，而星際酒店則減1，等服務部完成記錄後，mgm完成數量會為1
                IF (SELECT COUNT(1) FROM dbo.eDeptRespRoom AS m
                    INNER JOIN #sDataSet_SetDeptRespRoomDetails tmp ON m.RowID = tmp.RowID
                    WHERE m.RowID = tmp.RowID AND m.wRepStatus = 'COMPLETED' )	> 0
                BEGIN
                    DECLARE @dHotelRid BIGINT,
                            @dRoomRid BIGINT,
                            @dRequestNo VARCHAR(30);

                    SELECT TOP(1)
                        @dHotelRid=m.wHotelRid,
                        @dRoomRid=m.wRoomRid,
                        @dRequestNo=m.wRequestNo
                    FROM dbo.eDeptRespRoom AS m
                    INNER JOIN #sDataSet_SetDeptRespRoomDetails tmp ON m.RowID = tmp.RowID
                    WHERE m.RowID = tmp.RowID AND m.wRepStatus = 'COMPLETED'

                    IF EXISTS(SELECT 1 FROM dbo.eDeptReqRoom WHERE wRequestNo=@dRequestNo) 
                        AND NOT EXISTS(SELECT 1 FROM dbo.eDeptReqRoom WHERE wRequestNo=@dRequestNo AND wHotelRid=@dHotelRid AND wRoomRid=@dRoomRid)
                    BEGIN
                        UPDATE dbo.eDeptReqRoom SET wRespFlag = 'N' WHERE wRequestNo=@dRequestNo
                    END
                    ELSE IF EXISTS(SELECT 1 FROM dbo.eDeptReqRoom WHERE wRequestNo=@dRequestNo AND wHotelRid=@dHotelRid AND wRoomRid=@dRoomRid)
                    BEGIN
                        UPDATE dbo.eDeptReqRoom SET wRespFlag = 'Y' WHERE wRequestNo=@dRequestNo
                    END
                END

            END;
            ELSE IF @pActionType = 'D'
            BEGIN
                UPDATE  m
                SET     m.wStatus = 'T' ,
                        wUpdDt = @sNow
                FROM    dbo.eDeptRespRoom AS m
                INNER JOIN #sDataSet_SetDeptRespRoomDetails tmp ON m.RowID = tmp.RowID
                WHERE m.RowID = tmp.RowID;
            END;

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

		    -- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT RowID FROM #sDataSet_SetDeptRespRoomDetails;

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

        IF OBJECT_ID('tempdb..#sDataSet_SetDeptRespRoomDetails') IS NOT NULL
            DROP TABLE #sDataSet_SetDeptRespRoomDetails;
    END;