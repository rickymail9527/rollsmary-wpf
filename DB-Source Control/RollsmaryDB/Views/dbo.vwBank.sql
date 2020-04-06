SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE VIEW [dbo].[vwBank]
AS
Select b.RowID, b.wCompNo, b.wCageCodeIn, b.wBankCode, b.wCName, b.wEName, b.wUpdBy, b.wUpdDt,
	c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
	p.wCName as wUpdCName, p.wName as wUpdEName
	From mBank b
	Left Join mCompany c on c.wCompNo = b.wCompNo
	Left Join mUsr p on p.RowId = b.wUpdBy 











GO
