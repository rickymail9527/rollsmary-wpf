SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAdminPermissionListByUsrID]
(
	@pUsrID VARCHAR(15)
)
AS
BEGIN		
	--	 SET @pIsExistUsr=IIF((SELECT COUNT(1) FROM RollsMary.dbo.mUsr mu  WHERE mu.wUsrId=@pUsrID)>0  ,1,0)

		SELECT UserRid UserRID,
			   mu.wUsrId UsrID,
			   mu.wName UsrName,
			   FunctionCode,
			   CrtTimestamp,
			   RecStatus,
			   UpdBy,
			   UpdDT 
		FROM SUNERP.dbo.SupremeAdminPermission sap
		INNER JOIN RollsMary.dbo.mUsr mu ON sap.UserRid=mu.RowID
		 WHERE mu.wUsrId=@pUsrID AND sap.RecStatus='A' AND mu.wStatus='Active'

END
GO
