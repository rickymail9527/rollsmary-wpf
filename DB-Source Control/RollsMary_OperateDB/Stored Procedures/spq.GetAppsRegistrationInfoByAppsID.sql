SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAppsRegistrationInfoByAppsID](
/*
版面:	運營管理Dtl
Remark:  用於SaveData		@SaveData   function
*/
	@pAppsID AS VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;
	SELECT DISTINCT r.wRegistrationID
	FROM dbo.eAppsRegistrationInfo r
	WHERE r.wAppsID = @pAppsID
END

GO
