SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwOperateCompCredit]
AS
Select c.RowID, c.wOperateCompRID, comp.wCName as wOperateCompCName, c.wPeriodCodeIn, c.wDate, c.wCurDateTime, c.wCredit, c.wCreditBal,
		c.wStatus, c.wCurrCode, c.wFxRate, c.wCreditHKD, c.wCreditBalHKD, c.wRemark, c.wUpdBy, upd.wCName as wUpdByCName, c.wUpdDt
From   eOperateCompCredit c
		INNER JOIN mOperateComp comp on comp.RowID = c.wOperateCompRID
		LEFT JOIN mUsr upd on upd.RowID = c.wUpdBy




GO
