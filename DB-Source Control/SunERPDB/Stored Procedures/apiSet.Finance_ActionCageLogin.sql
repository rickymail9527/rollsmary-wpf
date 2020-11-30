SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_ActionCageLogin]
/*
	版面: API
*/
(
    @pLoginID VARCHAR(50),
	@pLoginPW VARCHAR(64),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
	
	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [apiGet].[Finance_ActionCageLogin] @pLoginID = 'lily',               -- varchar(15)
	                                    @pLoginPW = 'jr1IR3PSSWebnxjrgDbzd20wO3Q=',               -- varchar(64)
	                                    @pErrCode = @pErrCode OUTPUT, -- int
	                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	select @pErrCode, @pErrMsg
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pErrCode = 0
	SET @pErrMsg = ''

	DECLARE @vRtn TABLE (
		CageUserRID BIGINT,
		CageUserID VARCHAR(15),
		CageUserCName NVARCHAR(30)
	)

	IF (SELECT COUNT(1) FROM RollsMary.dbo.mUsr mu WHERE mu.wUsrId = @pLoginID AND mu.wStatus = 'ACTIVE' AND mu.wLineGrp = '') = 0
	BEGIN
		SET @pErrCode = 4005
		SET @pErrMsg = 'ERR_CAGE_NOT_FOUND'
	END
	ELSE 
	BEGIN
		IF (SELECT COUNT(1) FROM RollsMary.dbo.mUsr mu WHERE mu.wUsrId = @pLoginID AND mu.wPass = @pLoginPW AND mu.wStatus = 'ACTIVE' AND mu.wLineGrp = '') = 0
		BEGIN
			SET @pErrCode = 4006
			SET @pErrMsg = 'ERR_PASSWORD_MISMATCH'
		END
		ELSE
		BEGIN
			INSERT INTO @vRtn
			(
			    CageUserRID,
			    CageUserID,
			    CageUserCName
			)
			SELECT mu.RowID AS CageUserRID,
				mu.wUsrId AS CageUserID,
				mu.wCName AS CageUserCName
			FROM RollsMary.dbo.mUsr mu
			WHERE mu.wUsrId = @pLoginID
				AND mu.wPass = @pLoginPW
				AND mu.wStatus = 'ACTIVE'
				AND mu.wLineGrp = ''
		END
	END

	SELECT vr.CageUserRID,
           vr.CageUserID,
           vr.CageUserCName 
	FROM @vRtn vr
END
GO
