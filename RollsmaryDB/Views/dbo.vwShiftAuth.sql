SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwShiftAuth]
AS

SELECT
	sa.RowID, sa.wCageCodeIn, sa.wCompNo, sa.wDate, sa.wLineGrp, sa.wAuthCompNo, sa.wShift, sa.wUpdBy, sa.wUpdDt, sa.wUserRID,
    c.wCName AS wCompCName, c.wEName AS wCompEName,
    cc.wCName AS wAuthCompCName, cc.wEName AS wAuthCompEName,
    u.wUsrId AS wAuthUsrId, u.wCName AS wAuthCName,
    uu.wCName AS wUpdByCName
FROM
	eShiftAuth sa
LEFT JOIN
	mCompany c ON c.wCompNo = sa.wCompNo
LEFT JOIN
	mCompany cc ON sa.wAuthCompNo = cc.wCompNo
LEFT JOIN
	musr u WITH (NOLOCK) ON sa.wUserRID = u.RowID
LEFT JOIN
	musr uu WITH (NOLOCK) ON sa.wUpdBy = uu.RowID





GO
