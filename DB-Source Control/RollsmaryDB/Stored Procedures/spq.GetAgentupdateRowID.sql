SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentupdateRowID]
	@pRowID	Bigint
AS
    SET NOCOUNT ON;
	SELECT      a.RowID,a.wAgentCodeIn,u.wUsrId AS wUsrID,u.wCName AS wUsrCName,uu.wUsrId AS wAuthID,uu.wCName AS wAuthName
    FROM        dbo.mAgent AS a LEFT OUTER JOIN
				dbo.mUsr AS u WITH (NOLOCK) ON a.wUpdBy = u.RowID LEFT OUTER JOIN
				dbo.mUsr AS uu WITH (NOLOCK) ON a.wAuthBy = uu.RowID 
	WHERE       a.RowID=@pRowID;

RETURN 0
GO
