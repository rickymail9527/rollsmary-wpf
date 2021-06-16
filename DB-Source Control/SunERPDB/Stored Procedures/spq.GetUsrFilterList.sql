SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsrFilterList]
AS
BEGIN
	SET NOCOUNT ON;

    SELECT RowID, UsrID = wUsrId, RoleCd = wRoleCd, CName = wCName, [Name] = wName
    FROM RollsMary.dbo.mUsr
END
GO
