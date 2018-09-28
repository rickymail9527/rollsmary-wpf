	
CREATE PROCEDURE [spq].[GetDeptResponseRoomLst]
(
    @pDeptReqRoomRid BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        dr.RowID,
        dr.wDeptReqRoomRid,
        dr.wHotelRid,
        dr.wRoomRid,
        dr.wBigBedCount,
        dr.wTwinBedCount,
        dr.wSetRoomCount,
        dr.wDayOfStay,
        dr.wStartDate ,
        dr.wEndDate,
        dr.wStatus,
        dr.wRepStatus,
        dr.wRemark,
        dr.wTotalAmount,
        dr.wIsApproved,
        dr.wCrtDt,
        dr.wCrtBy,
        dr.wUpdDt,
        dr.wUpdBy,
        wHotelName = h.wName,
        wRoomName = r.wName
    FROM dbo.eDeptRespRoom AS dr 
    LEFT JOIN dbo.mHotel AS h ON dr.wHotelRid = h.RowID 
    LEFT JOIN dbo.mHotelRoom AS r ON dr.wRoomRid = r.RowID
    WHERE dr.wDeptReqRoomRid = @pDeptReqRoomRid AND dr.wStatus = 'A';
END;