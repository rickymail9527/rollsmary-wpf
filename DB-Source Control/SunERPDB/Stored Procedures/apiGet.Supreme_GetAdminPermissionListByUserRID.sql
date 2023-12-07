SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAdminPermissionListByUserRID]
(
	@pUserRID BIGINT=0
)
AS
BEGIN		

		SELECT UserRid,
			   FunctionCode,
			   CrtTimestamp,
			   RecStatus,
			   UpdBy,
			   UpdDT 
		FROM SUNERP.dbo.SupremeAdminPermission
		 WHERE UserRid=@pUserRID AND RecStatus='A'

END
GO
