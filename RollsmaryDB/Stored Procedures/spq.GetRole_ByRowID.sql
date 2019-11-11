SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRole_ByRowID] (@pRowID Bigint)
AS
BEGIN
SELECT r.RowID, r.wCompNo, r.wCageCodeIn, r.wRoleCd, r.wTitle, r.wLineGrp, r.wCrtBy, r.wCrtDt, r.wUpdBy, r.wUpdDt,r.wCheckActionMode
	FROM [dbo].[mRole] AS r
	WHERE r.RowID = @pRowID;
END
GO
