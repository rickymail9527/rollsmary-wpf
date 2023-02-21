SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[RoliPad_GetCompList]
(
	@pCompNo INT
)
AS
BEGIN
	SET NOCOUNT ON;			
	
	SELECT mc.RowID, mc.wCompNo, mc.wCName, mc.wEName, mc.wShortName, mc.wSortSeq, mc.wCurrCode, mc.wLocation, mc.wStatus,
			mc.wTerminateDate, mc.wCageCount, mc.wDrinkGrp, mc.wMapCompNo, mc.wMain, mc.wUpdBy, mc.wUpdDt, mc.wLastUpDt,
			mc.wLastDownDt, mc.wLastDownRowID, mc.wUserGrp, mc.wSmsStaff, mc.wRoomId, mc.wTel, mc.wHaveStaff,
			mc.wNotForRolling, mc.wRollingSeq, mc.wHavePlaceStaff, mc.wLocationCode, mc.wLocationGrp, mc.wTimeZoneId,
			mc.wSmsStaffCage, mc.wEmail, mc.wCurrCodeAvailable, mc.wEmailMemberDept 
	FROM dbo.mCompany mc
	WHERE mc.wStatus = 'A'
	ORDER BY mc.wSortSeq
	
END





GO
