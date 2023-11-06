SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAdminPermissionList]
(
	@pUsrID VARCHAR(15)=''
)
AS
BEGIN		

		SELECT 
			   supremea.UserRid UserRID,
			   ms.wUsrId UsrID,
			   ms.wCName UsrName,
			   supremea.UpdBy,
			   supremea.UpdDT
		FROM  dbo.SupremeAdmin supremea
		INNER JOIN RollsMary.dbo.mUsr ms ON ms.RowID=supremea.UserRid AND ms.wStatus='Active' 
		WHERE (wUsrId=@pUsrID OR ISNULL(@pUsrID,'')='') AND   		
		RecStatus='A'



END
GO
