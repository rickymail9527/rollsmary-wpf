SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwSysTable]
AS
SELECT 
	t.RowID, t.wItemCode, t.wDesc, t.wValue, t.wType, t.wCompNo,t.wIsEditByUser, (case when t.wCompNo = 0 then N'集團' else  m.wCName end ) as CompName, t.wLocationGrp
FROM
	mSysTable t 
left join 
    mCompany m on t.wCompNo = m.wCompNo




GO
