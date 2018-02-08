
CREATE PROCEDURE [spq].[GetDeptRequestRoomLst]
(
    @pFilterXML XML,
    @pSort VARCHAR(200),
    @pLangCd VARCHAR(10) = 'zh-TW',
    @pPageSize INT = 100,
    @pPageNum INT = 1 
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @pLangCd = ISNULL(@pLangCd, 'zh-TW');
    SET @pSort = ISNULL(NULLIF(@pSort, ''), '||');
    SET @pPageSize = ISNULL(@pPageSize, 100);
    SET @pPageNum = ISNULL(@pPageNum, 1);

    -- Insert Top 1 filter row into temp table
    DECLARE @sDocHandle INT;
    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pFilterXML;
    DECLARE @tFilter AS TABLE(
        wDeptCd VARCHAR(30),
        wAgentCodeIn VARCHAR(14),
        wEventRid BIGINT,
        wRequestNo VARCHAR(30),
        wRequestStatus VARCHAR(30),
        wCheckInDate DATE,
        wRegionCd VARCHAR(30),
        wHotelRid BIGINT
    );
    INSERT INTO @tFilter
    SELECT TOP(1)
        NULLIF(pDeptCd, ''),
        NULLIF(pAgentCodeIn, ''),
        ISNULL(pEventRid, 0),
        NULLIF(pRequestNo,''),
        NULLIF(pRequestStatus, ''),
        pCheckInDate,
        NULLIF(pRegionCd, ''),
        NULLIF(pHotelRid, 0)
    FROM OPENXML(@sDocHandle, 'Filter', 1)
    WITH(
        pDeptCd VARCHAR(30),
        pAgentCodeIn VARCHAR(14),
        pEventRid BIGINT,
        pRequestNo VARCHAR(30),
        pRequestStatus VARCHAR(30),
        pCheckInDate DATE,
        pRegionCd VARCHAR(30),
        pHotelRid BIGINT
    );
    EXEC sp_xml_removedocument @sDocHandle; 
    
    DECLARE @tStatusMap AS TABLE(
        wStatus VARCHAR(20),
        wMapValue INT
    );
    INSERT INTO @tStatusMap(
        wStatus,
        wMapValue
    )
    VALUES('P', 1), ('C', 2), ('RJ', 3), ('CL', 4);

    WITH tRequestRoom AS (
        SELECT
            wDeptReqRoomRid,
            wRequestRoomAmt = SUM(wBigBedCount + wTwinBedCount + wSetRoomCount)
        FROM dbo.eDeptRespRoom
        WHERE wStatus = 'A'
        GROUP BY wDeptReqRoomRid
    ),
    tCompleteRoom AS (
        SELECT
            wDeptReqRoomRid,
            wCompleteRoomAmt = SUM(wBigBedCount + wTwinBedCount + wSetRoomCount)
        FROM dbo.eDeptRespRoom
        WHERE wStatus = 'A' AND wRepStatus = 'C'
        GROUP BY wDeptReqRoomRid
    ),
    tReqStatus AS (
        SELECT
            dr.wDeptReqRoomRid,
            wRepStatus = ( SELECT TOP(1) wStatus FROM @tStatusMap WHERE wMapValue = MIN(map.wMapValue))
        FROM dbo.eDeptRespRoom AS dr
        LEFT JOIN @tStatusMap AS map ON dr.wRepStatus = map.wStatus
        WHERE dr.wDeptReqRoomRid > 0 AND dr.wStatus = 'A'
        GROUP BY dr.wDeptReqRoomRid
    ),
    tCheckIn AS (
        SELECT
            dr.wDeptReqRoomRid
        FROM dbo.eDeptRespRoom AS dr
        LEFT JOIN @tFilter AS f ON 1 = 1
        LEFT JOIN dbo.mEvent AS e ON e.RowID = f.wEventRid
        WHERE ((f.wEventRid <= 0 AND (f.wCheckInDate IS NULL OR (dr.wStartDate <= f.wCheckInDate  AND f.wCheckInDate < dr.wEndDate)))
                OR (f.wEventRid > 0
                    AND e.RowID IS NOT NULL
                    AND (  (dr.wStartDate BETWEEN e.wStartDate AND e.wEndDate)
                        OR (dr.wEndDate BETWEEN e.wStartDate AND e.wEndDate)
                        OR (e.wStartDate BETWEEN dr.wStartDate AND dr.wEndDate)
                        OR (e.wEndDate BETWEEN dr.wStartDate AND dr.wEndDate))
                )
            )
        GROUP BY dr.wDeptReqRoomRid
    ),
    tResult AS (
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
            wReqStatus = ISNULL(dp.wRepStatus, 'P'),
            wRequestRoomAmt = ISNULL(rr.wRequestRoomAmt, 0),
            wCompleteRoomAmt = ISNULL(cr.wCompleteRoomAmt, 0)
        FROM dbo.eDeptReqRoom AS dr 
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid 
        LEFT JOIN dbo.mHotelRoom AS hr ON hr.RowID = dr.wRoomRid 
        LEFT JOIN RollsMary.dbo.mAgent AS a ON a.wAgentCodeIn  = dr.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mUsr AS fu ON fu.RowID = dr.wStaffFollowedRid 
        LEFT JOIN RollsMary.dbo.mUsr AS uu ON uu.RowID = dr.wUpdBy
        LEFT JOIN tReqStatus AS dp ON dp.wDeptReqRoomRid = dr.RowID
        LEFT JOIN tRequestRoom AS rr ON rr.wDeptReqRoomRid = dr.RowID
        LEFT JOIN tCompleteRoom AS cr ON cr.wDeptReqRoomRid = dr.RowID
        LEFT JOIN @tFilter AS f ON 1 = 1
        LEFT JOIN tCheckIn AS ci ON ci.wDeptReqRoomRid = dr.RowID
        WHERE (f.wAgentCodeIn IS NULL OR wAgentCode = f.wAgentCodeIn Or wAgentCode_Old = f.wAgentCodeIn Or wAgentCode_Src = f.wAgentCodeIn Or wAgentCode_Display = f.wAgentCodeIn)
            AND (f.wDeptCd = dr.wRequestDepartment)
            AND (f.wRequestNo IS NULL OR f.wRequestNo = dr.wRequestNo)
            AND (f.wRequestStatus IS NULL OR f.wRequestStatus = dp.wRepStatus)
            AND (f.wRegionCd IS NULL OR f.wRegionCd = h.wRegion)
            AND (f.wHotelRid IS NULL OR f.wHotelRid = h.RowID)
            AND ci.wDeptReqRoomRid IS NOT NULL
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