	
CREATE PROCEDURE [spq].[GetDeptResponseRoomLst]
(
	@pDeptReqRoomRid bigint
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        dr.RowID,
        re.wRequestNo,
        dr.wHotelRid,
        dr.wRoomRid,
        dr.wBigBedCount,
        dr.wTwinBedCount,
        dr.wSetRoomCount,
        dr.wDayOfStay,
        dr.wStartDate ,
        dr.wEndDate,
        dr.wStatus,
        wRepStatus,
        dr.wRemark,
        dr.wCrtDt,
        dr.wCrtBy,
        dr.wUpdDt,
        dr.wUpdBy,
        h.wName AS wHotelName,
        r.wName AS wRoomName
    FROM dbo.eDeptRespRoom AS dr 
    LEFT JOIN dbo.mHotel AS h ON dr.wHotelRid = h.RowID 
    LEFT JOIN dbo.mHotelRoom AS r ON dr.wRoomRid = r.RowID
	LEFT JOIN dbo.eDeptReqRoom AS re ON dr.wDeptReqRoomRid = re.RowID
    WHERE dr.wDeptReqRoomRid = @pDeptReqRoomRid AND dr.wStatus = 'A';
END;