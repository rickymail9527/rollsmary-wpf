SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRole_ByRowID] (@pRowID Bigint)
--2019-12-12,OP#35774,權限加停用,加wStatus,wUserCount字段
AS
BEGIN
SELECT r.RowID, r.wCompNo, r.wCageCodeIn, r.wRoleCd, r.wTitle, r.wLineGrp, r.wCrtBy, r.wCrtDt, r.wUpdBy, r.wUpdDt,r.wCheckActionMode
      ,r.wStatus, wUserCount = CASE WHEN wStatus = 'T' THEN 0 ELSE (SELECT COUNT(1) FROM mUsr WHERE wRoleCd = r.wRoleCd AND wStatus = 'ACTIVE') END
	FROM [dbo].[mRole] AS r
	WHERE r.RowID = @pRowID;
END
GO
