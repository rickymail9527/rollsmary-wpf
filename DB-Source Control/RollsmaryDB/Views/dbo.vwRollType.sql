SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwRollType]
AS
select (ROW_NUMBER() OVER (PARTITION BY r.wCompNo ORDER BY r.RowID)) as wSeqNo,
	r.RowID, r.wCompNo, r.wRollTypeCode, r.wCName, r.wEName, r.wStatus, r.wTerminateDate, r.wUpdBy, r.wUpdDt,
	c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
	p.wCName as wUpdCName, p.wName as wUpdEName 
	From mRollType r
	Left Join mCompany c on c.wCompNo = r.wCompNo
	Left Join mUsr p WITH (NOLOCK) on p.RowId = r.wUpdBy




GO
