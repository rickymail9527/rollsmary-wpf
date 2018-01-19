
CREATE PROCEDURE [spq].[GetDeptRequestRoomByRowId]
(
    @pRowId BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @pRowId = ISNULL(@pRowId, 0);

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
    LEFT JOIN ( SELECT rr.wDeptReqRoomRid ,wRepStatus,wUpdBy 
                FROM dbo.eDeptRespRoom rr 
				WHERE wUpdDt = ( SELECT TOP(1) MAX(wUpdDt) 
                                    FROM dbo.eDeptRespRoom 
                                    WHERE wDeptReqRoomRid = rr.RowID
                                    GROUP BY wDeptReqRoomRid)) AS dp ON dp.wDeptReqRoomRid = dr.RowID
	WHERE dr.RowID = @pRowId
END;