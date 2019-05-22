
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

    DECLARE @sNow DATE = CAST(dbo.fnUTC8Now() AS DATE);

    SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
    SET @pSort = ISNULL(NULLIF(@pSort, ''), '||');
    SET @pPageSize = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 15);
    SET @pPageNum = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);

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
        wHotelRid BIGINT,
        wHotelRoomRid BIGINT,
        wFollowDeptCd VARCHAR(30)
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
        NULLIF(pHotelRid, 0),
        NULLIF(pHotelRoomRid, 0),
        NULLIF(pFollowDeptCd, '')
    FROM OPENXML(@sDocHandle, 'Filter', 1)
    WITH(
        pDeptCd VARCHAR(30),
        pAgentCodeIn VARCHAR(14),
        pEventRid BIGINT,
        pRequestNo VARCHAR(30),
        pRequestStatus VARCHAR(30),
        pCheckInDate DATE,
        pRegionCd VARCHAR(30),
        pHotelRid BIGINT,
        pHotelRoomRid BIGINT,
        pFollowDeptCd VARCHAR(30)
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

    WITH tRequestRoom AS ( -- 需求數量
        SELECT
            wDeptReqRoomRid,
            wRequestRoomAmt = SUM(wBigBedCount + wTwinBedCount + wSetRoomCount)
        FROM dbo.eDeptRespRoom
        WHERE wStatus = 'A'
        GROUP BY wDeptReqRoomRid
    ),
    tCompleteRoom AS ( -- 完成數量
        SELECT
            wDeptReqRoomRid,
            wCompleteRoomAmt = SUM(wBigBedCount + wTwinBedCount + wSetRoomCount)
        FROM dbo.eDeptRespRoom
        WHERE wStatus = 'A' AND wRepStatus = 'C'
        GROUP BY wDeptReqRoomRid
    ),
    tApprovedRoom AS ( -- 已後批核數量
        SELECT
            wDeptReqRoomRid,
            wApprovedRoomAmt = SUM(wBigBedCount + wTwinBedCount + wSetRoomCount)
        FROM dbo.eDeptRespRoom
        WHERE wStatus = 'A' AND wIsApproved = 'Y'
        GROUP BY wDeptReqRoomRid
    ),
    tReqStatus AS ( -- 完成狀態（計算得出）
        SELECT
            dr.wDeptReqRoomRid,
            wRepStatus = ( SELECT TOP(1) wStatus FROM @tStatusMap WHERE wMapValue = MIN(map.wMapValue))
        FROM dbo.eDeptRespRoom AS dr
        LEFT JOIN @tStatusMap AS map ON dr.wRepStatus = map.wStatus
        WHERE dr.wDeptReqRoomRid > 0 AND dr.wStatus = 'A'
        GROUP BY dr.wDeptReqRoomRid
    ),
    tCheckIn AS ( -- 入住日期過濾
        SELECT
            rep.wDeptReqRoomRid
        FROM dbo.eDeptRespRoom AS rep
        INNER JOIN dbo.eDeptReqRoom AS req ON req.RowID = rep.wDeptReqRoomRid
        LEFT JOIN @tFilter AS f ON 1 = 1
        --LEFT JOIN dbo.mEvent AS e ON e.RowID = f.wEventRid
        WHERE ((f.wEventRid <= 0 AND (f.wCheckInDate IS NULL OR (rep.wStartDate <= f.wCheckInDate  AND f.wCheckInDate < rep.wEndDate)))
                OR (f.wEventRid > 0 AND f.wEventRid = req.wEventRid -- 如果Filter特別事件，就返回所有與此事件相關的訂單，不關注入住日期和退房日期
                    --AND (  (rep.wStartDate BETWEEN e.wStartDate AND e.wEndDate)
                    --    OR (rep.wEndDate BETWEEN e.wStartDate AND e.wEndDate)
                    --    OR (e.wStartDate BETWEEN dr.wStartDate AND dr.wEndDate)
                    --    OR (e.wEndDate BETWEEN dr.wStartDate AND dr.wEndDate))
                )
            )
        GROUP BY rep.wDeptReqRoomRid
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
            dr.wEventRid,
            wHotelName = h.wName,
            wRoomName = hr.wName,
            a.wAgentCode_Display,
            wAgentCode_Name = a.wCName,
            wStaffFollowedName = fu.wCName,
            wStaffFollowedTel = fu.wPrivateTel, -- 電話號
            wStaffFollowedTelExt = fu.wTelExt, -- 分機號
            wStaffFollowedTelCountryCd = fu.wPrivateTelCountryCode, -- 區號
            wUpdByName = uu.wCName,
            wAgentIdentity=(SELECT TOP(1) wAgentIdentity FROM RollsMary.dbo.fnGetAgentIdentity(dr.wAgentCodeIn)),
            wUpdByDept=CONVERT(VARCHAR(10),''),
            wReqStatus = ISNULL(dp.wRepStatus, 'P'),
            wRequestRoomAmt = ISNULL(rr.wRequestRoomAmt, 0), -- 需求數量
            wCompleteRoomAmt = ISNULL(cr.wCompleteRoomAmt, 0), -- 完成數量
            wApprovedRoomAmt = ISNULL(ar.wApprovedRoomAmt, 0), -- 已批核數量
            wIsBookingExpired = CASE WHEN me.RowID IS NULL THEN 'N' -- 預訂是否過期，過期后不可以做任何修改
                                     WHEN me.wBookingStartDate IS NULL AND me.wBookingEndDate IS NULL AND @sNow BETWEEN me.wStartDate AND me.wEndDate THEN 'N'
                                     WHEN me.wBookingStartDate IS NOT NULL AND me.wBookingEndDate IS NULL AND @sNow >= me.wBookingStartDate AND @sNow <= me.wEndDate THEN 'N'
                                     WHEN me.wBookingStartDate IS NULL AND me.wBookingEndDate IS NOT NULL AND @sNow <= me.wBookingEndDate THEN 'N'
                                     WHEN @sNow BETWEEN me.wBookingStartDate AND me.wBookingEndDate THEN 'N'
                                     ELSE 'Y'
                                END
        FROM dbo.eDeptReqRoom AS dr 
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid 
        LEFT JOIN dbo.mHotelRoom AS hr ON hr.RowID = dr.wRoomRid 
        LEFT JOIN dbo.mEvent AS me ON me.RowID = dr.RowID
        LEFT JOIN RollsMary.dbo.mAgent AS a ON a.wAgentCodeIn  = dr.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mUsr AS fu ON fu.RowID = dr.wStaffFollowedRid 
        LEFT JOIN RollsMary.dbo.mUsr AS uu ON uu.RowID = dr.wUpdBy
        LEFT JOIN tReqStatus AS dp ON dp.wDeptReqRoomRid = dr.RowID
        LEFT JOIN tRequestRoom AS rr ON rr.wDeptReqRoomRid = dr.RowID
        LEFT JOIN tCompleteRoom AS cr ON cr.wDeptReqRoomRid = dr.RowID
        LEFT JOIN tApprovedRoom AS ar ON ar.wDeptReqRoomRid = dr.RowID
        LEFT JOIN @tFilter AS f ON 1 = 1
        LEFT JOIN tCheckIn AS ci ON ci.wDeptReqRoomRid = dr.RowID
        WHERE (f.wAgentCodeIn IS NULL OR wAgentCode = f.wAgentCodeIn Or wAgentCode_Old = f.wAgentCodeIn Or wAgentCode_Src = f.wAgentCodeIn Or wAgentCode_Display = f.wAgentCodeIn)
            AND (f.wDeptCd = dr.wRequestDepartment)
            AND (f.wRequestNo IS NULL OR f.wRequestNo = dr.wRequestNo)
            AND (f.wRequestStatus IS NULL OR f.wRequestStatus = dp.wRepStatus)
            AND (f.wRegionCd IS NULL OR f.wRegionCd = h.wRegion)
            AND (f.wHotelRid IS NULL OR f.wHotelRid = h.RowID)
            AND (f.wHotelRoomRid IS NULL OR f.wHotelRoomRid = hr.RowID)
            AND (f.wFollowDeptCd IS NULL OR f.wFollowDeptCd = dr.wDeptFollowedCode)
            AND ci.wDeptReqRoomRid IS NOT NULL
            AND dr.wStatus = 'A'
	),
	tCount AS (
        SELECT wRecordCount = COUNT(1) FROM tResult
    )

    SELECT tResult.*, wRecordCount
    FROM tResult, tCount
    ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCrtDt END DESC ,
             CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRequestNo END DESC
    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
    FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE );
END;