SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwChip]
AS
Select cp.RowID, cp.wCompNo, cp.wCageCodeIn, cp.wChipCode, cp.wCName, cp.wEName, cp.wStatus, cp.wTerminateDate, cp.wUpdBy, cp.wUpdDt,
	c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
	p.wCName as wUpdCName, p.wName as wUpdEName
	From mChip cp
	Left Join mCompany c on c.wCompNo = cp.wCompNo
	Left Join mUsr p on p.RowId = cp.wUpdBy




GO
