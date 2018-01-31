
CREATE PROCEDURE [spq].[GetDeptRequestRoomLst]
    @pAgentCodeIn VARCHAR(10),
    @pEventRid BIGINT,
    @pRequestNo VARCHAR(30),
    @pRequestSatus VARCHAR(30),
    @pCheckInDate DATE,
    @pSort VARCHAR(200),
    @pLangCd VARCHAR(10) = 'zh-TW',
    @pPageSize INT = 100,
    @pPageNum INT = 1 
AS
BEGIN
    SET NOCOUNT ON;

    SET @pAgentCodeIn = NULLIF(@pAgentCodeIn, '');
    SET @pEventRid = NULLIF(@pEventRid, 0);
	SET @pRequestNo = NULLIF(@pRequestNo,'');
    SET @pRequestSatus = NULLIF(@pRequestSatus, '');
    SET @pCheckInDate = CAST(@pCheckInDate AS DATE);
    SET @pLangCd = ISNULL(@pLangCd, 'zh-TW');
	SET @pSort = ISNULL(NULLIF(@pSort, ''), '||');
    SET @pPageSize = ISNULL(@pPageSize, 100);
    SET @pPageNum = ISNULL(@pPageNum, 1);

    WITH tResult AS (
        SELECT 
            dr.RowID,
            dr.wRequestNo,
            dr.wRequestDepartment,
            dr.wAgentCodeIn,
            dr.wHotelRid,
            dr.wRoomRid,
            dr.wBigBedCount,
            dr.wTwinBedCount,
            dr.wSetRoomCount,
            dr.wDayOfStay,
            dr.wStartDate,
            dr.wEndDate,
            dr.wRemark,
            dr.wStaffFollowedRid,
            dr.wDeptFollowedCode,
            dr.wStatus,
            dr.wCrtDt,
            dr.wCrtBy,
            dr.wUpdDt,
            dr.wUpdBy,
            wHotelName = h.wName,
            wRoomName = hr.wName,
            a.wAgentCode_Display,
            wAgentCode_Name = a.wCName,
            wStaffFollowedName = fu.wCName,
            wUpdByName = uu.wCName,
            wAgentIdentity=(SELECT TOP(1) wAgentIdentity FROM RollsMary.dbo.fnGetAgentIdentity(dr.wAgentCodeIn)),
            wUpdByDept=CONVERT(VARCHAR(10),''),
            wReqStatus = dp.wRepStatus
        FROM dbo.eDeptReqRoom AS dr 
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid 
        LEFT JOIN dbo.mHotelRoom AS hr ON hr.RowID = dr.wRoomRid 
        LEFT JOIN RollsMary.dbo.mAgent AS a ON a.wAgentCodeIn  = dr.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mUsr AS fu ON fu.RowID = dr.wStaffFollowedRid 
        LEFT JOIN RollsMary.dbo.mUsr AS uu ON uu.RowID = dr.wUpdBy
        LEFT JOIN ( SELECT wDeptReqRoomRid,wRepStatus,wUpdBy 
                    FROM dbo.eDeptRespRoom rr
                    WHERE wUpdDt = (SELECT TOP(1) MAX(wUpdDt)
                                    FROM dbo.eDeptRespRoom 
                                    WHERE rr.wDeptReqRoomRid = rr.RowID
                                    GROUP BY wDeptReqRoomRid)) AS dp ON dp.wDeptReqRoomRid = dr.RowID
        WHERE (@pAgentCodeIn IS NULL OR @pAgentCodeIn = dr.wAgentCodeIn)
            AND (@pRequestNo IS NULL OR @pRequestNo = dr.wRequestNo)
            AND (@pRequestSatus IS NULL OR @pRequestSatus = dp.wRepStatus)
            AND (@pCheckInDate IS NULL OR @pCheckInDate BETWEEN dr.wStartDate AND dr.wEndDate)
            AND dr.wStatus = 'A'
	),
	tCount AS (
        SELECT
            wRecordCount = COUNT(1)
        FROM tResult
    )

    SELECT tResult.*, wRecordCount
    FROM tResult, tCount
    ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCrtDt END DESC ,
             CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRequestNo END DESC
    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
    FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE );
END;