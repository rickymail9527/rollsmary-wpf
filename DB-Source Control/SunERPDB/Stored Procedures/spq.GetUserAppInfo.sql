SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUserAppInfo]
	@pUserRID		BIGINT,
	@pMacAddress	VARCHAR(100)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
	@sUserRID		BIGINT = @pUserRID,
	@sMacAddress	VARCHAR(100) = @pMacAddress

	DECLARE	
		@sStatus			INT

	/*
		0 - 相同機Login
		1 - 未有Login
		2 - 係其他機Login
	*/

	IF (SELECT COUNT(*) FROM RollsMary.dbo.mUsr mu WHERE mu.RowID = @sUserRID AND mu.wUsrId = 'Admin10') > 0 BEGIN
		SELECT 0 AS UserStatus
		RETURN;
	END

	IF (SELECT COUNT(uail.RowID) FROM dbo.UserAppInfoLog uail
		WHERE 
			uail.UserRID = @sUserRID
			AND uail.MacAddress = @sMacAddress
			AND uail.AppAction = 'LOGIN'
			AND uail.RecStatus = 'A') > 0
	BEGIN
		SET @sStatus = 0;
	END

	IF (SELECT COUNT(uail.RowID) FROM dbo.UserAppInfoLog uail
		WHERE 
			uail.UserRID = @sUserRID
			AND uail.MacAddress = @sMacAddress
			AND uail.AppAction = 'LOGIN'
			AND uail.RecStatus = 'A') = 0
	BEGIN
		SET @sStatus = 1;
	END

	IF (SELECT COUNT(uail.RowID) FROM dbo.UserAppInfoLog uail
		WHERE 
			uail.UserRID = @sUserRID
			AND uail.MacAddress <> @sMacAddress
			AND uail.AppAction = 'LOGIN'
			AND uail.RecStatus = 'A') > 0
	BEGIN
		SET @sStatus = 2;
	END

	SELECT @sStatus AS UserStatus

END
GO
