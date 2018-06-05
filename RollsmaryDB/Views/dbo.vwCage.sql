SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE VIEW [dbo].[vwCage]
AS
select cg.RowID, cg.wCompNo, cg.wCageCode, cg.wCageCodeIn, cg.wCName, cg.wEName, cg.wStatus, cg.wTerminateDate, cg.wUpdBy, cg.wUpdDt,
	c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
	p.wCName as wUpdCName, p.wName as wUpdEName 
	From mCage cg
	Left Join mCompany c on c.wCompNo=cg.wCompNo
	Left Join mUsr p on p.RowId = cg.wUpdBy 









GO
