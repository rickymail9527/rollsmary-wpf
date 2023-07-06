SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE View [dbo].[vwActionCheck]
AS
SELECT     RowID AS wRowID, wCompNo, wCageCodeIn, wUsrId, wActionCode, wLineGrp, wUpdDt
FROM         dbo.mUsr
WHERE     (wStatus = 'ACTIVE')

GO
