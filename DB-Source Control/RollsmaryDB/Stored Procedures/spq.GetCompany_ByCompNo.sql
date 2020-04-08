SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompany_ByCompNo]
(
	@pCompNo	AS int = 0
)
AS
BEGIN
	SELECT RowID, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wStatus, wTerminateDate, wCageCount, wDrinkGrp, wMapCompNo, wMain, wUpdBy, wUpdDt, wLastUpDt
		,wLastDownDt, wLastDownRowID, wUserGrp, wSmsStaff, wRoomId, wTel, wHaveStaff, wNotForRolling, wRollingSeq, wHavePlaceStaff, wLocationCode, wLocationGrp, wTimeZoneId
		,wSmsStaffCage, wEmail, wCurrCodeAvailable, wEmailMemberDept,wCity
		FROM dbo.mCompany WHERE wCompNo = @pCompNo;
END
GO
