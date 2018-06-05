SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwCompany]
AS
Select  
	c.RowID, c.wCompNo, c.wCName, c.wEName, c.wShortName, c.wSortSeq, c.wCurrCode, c.wLocation, c.wStatus, c.wTerminateDate, 
	c.wCageCount,c.wDrinkGrp,c.wMapCompNo,c.wMain, c.wUpdBy, c.wUpdDt,c.wLastUpDt,c.wLastDownDt,c.wLastDownRowID,c.wUserGrp,c.wSmsStaff,c.wRoomId,c.wTel,
	c.wNotForRolling, c.wHavePlaceStaff, c.wSmsStaffCage, c.wEmail, c.wEmailMemberDept,
    c.wCurrCodeAvailable,
	wLocationCName = country.wCName,
    wCurrCodeCName = curr.wCName,
	p.wCName as wUpdCName, p.wName as wUpdEName
	From 
    	mCompany c
    LEFT JOIN
    	mCountry country ON c.wLocation = country.wCountryCode
    LEFT JOIN
    	mCurrency curr ON c.wCurrCode = curr.wCurrCode
	Left Join 
    	mUsr p on p.RowId = c.wUpdBy




GO
