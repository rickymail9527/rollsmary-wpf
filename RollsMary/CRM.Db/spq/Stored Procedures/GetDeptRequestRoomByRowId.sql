
CREATE PROCEDURE [spq].[GetDeptRequestRoomByRowId]
(
    @pRowId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @pRowId = ISNULL(@pRowId, 0);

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
        GROUP BY wDeptReqRoomRid
    ),
    tCompleteRoom AS (
        SELECT
            wDeptReqRoomRid,
            wCompleteRoomAmt = SUM(wBigBedCount + wTwinBedCount + wSetRoomCount)
        FROM dbo.eDeptRespRoom
        WHERE wRepStatus = 'C'
        GROUP BY wDeptReqRoomRid
    )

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
        wReqStatus = ISNULL(NULLIF(dp.wRepStatus, 'CL'), 'P'),
        wRequestRoomAmt = ISNULL(rr.wRequestRoomAmt, 0),
        wCompleteRoomAmt = ISNULL(cr.wCompleteRoomAmt, 0)
	FROM dbo.eDeptReqRoom AS dr 
    LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid 
    LEFT JOIN dbo.mHotelRoom AS hr ON hr.RowID = dr.wRoomRid 
    LEFT JOIN RollsMary.dbo.mAgent AS a ON a.wAgentCodeIn  = dr.wAgentCodeIn
    LEFT JOIN RollsMary.dbo.mUsr AS fu ON fu.RowID = dr.wStaffFollowedRid 
    LEFT JOIN RollsMary.dbo.mUsr AS uu ON uu.RowID = dr.wUpdBy
    LEFT JOIN (
        SELECT
            dr.wDeptReqRoomRid,
            wRepStatus = ( SELECT TOP(1) wStatus FROM @tStatusMap WHERE wMapValue = MIN(map.wMapValue))
        FROM dbo.eDeptRespRoom AS dr
        LEFT JOIN @tStatusMap AS map ON dr.wRepStatus = map.wStatus
        WHERE dr.wDeptReqRoomRid > 0 AND dr.wStatus = 'A'
        GROUP BY dr.wDeptReqRoomRid
    ) AS dp ON dp.wDeptReqRoomRid = dr.RowID
    LEFT JOIN tRequestRoom AS rr ON rr.wDeptReqRoomRid = dr.RowID
    LEFT JOIN tCompleteRoom AS cr ON cr.wDeptReqRoomRid = dr.RowID
	WHERE dr.RowID = @pRowId AND dr.wStatus = 'A'
END;