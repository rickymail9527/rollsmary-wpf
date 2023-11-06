SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLineGrp]
	@pUserId VARCHAR(15), 
	--@pCompMainNo INT, 
	--@pCageMainCodeIn  VARCHAR(14), 
	--@pFromIPadUserId VARCHAR(15),
	@oLineGrp NVARCHAR(10) OUTPUT
AS
BEGIN
	SET @oLineGrp = '*'
	IF @pUserId IS NOT NULL AND @pUserId != ''
	BEGIN
		SELECT @oLineGrp = wLineGrp FROM mUsr WHERE wUsrId = @pUserId AND wStatus = 'ACTIVE';
	END
	--IF @pFromIPadUserId IS NOT NULL AND @pFromIPadUserId != ''
	--BEGIN
	--	SELECT @oLineGrp = wLineGrp FROM mUsr WHERE wUsrId = @pFromIPadUserId AND wStatus = 'ACTIVE';
	--END
END



GO
