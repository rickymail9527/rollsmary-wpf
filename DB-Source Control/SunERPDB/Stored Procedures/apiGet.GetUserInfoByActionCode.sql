SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetUserInfoByActionCode]
	@pActionCode	VARCHAR(100),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT

	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [apiGet].[GetUserInfoByActionCode] @pActionCode = 'JxO4tmu0M2M0IPBfyo5zPQ==',            -- varchar(100)
	                                        @pErrCode = @pErrCode OUTPUT, -- int
	                                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	select @pErrCode, @pErrMsg
	*/
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pErrCode = 0
	SET @pErrMsg = ''

	DECLARE @vRtn TABLE (
		UserRID BIGINT,
		UserID VARCHAR(15),
		UserName NVARCHAR(30),
		IsSCGunner CHAR(1)
	)

	IF (SELECT COUNT(1) FROM RollsMary.dbo.mUsr u WHERE wActionCode = @pActionCode AND u.wStatus = 'ACTIVE') = 0
	BEGIN
		SET @pErrCode = 1001 
		SET @pErrMsg = 'ERR_INVALID_ACTION_CODE'
	END
	ELSE 
	BEGIN
		DECLARE @sCustGunnerGrp VARCHAR(500) = ''

		SELECT @sCustGunnerGrp = mst.wValue 
		FROM RollsMary.dbo.mSysTable mst
		WHERE mst.wItemCode = 'CUST_GUNNER_GROUP'

		INSERT INTO @vRtn
		(
		    UserRID,
		    UserID,
		    UserName,
		    IsSCGunner
		)
		SELECT 
			RowID,
			u.wUsrId,
			u.wCName,
			IIF(@sCustGunnerGrp LIKE '%' + u.wRoleCd + '%', 'N', 'Y')
		FROM RollsMary.dbo.mUsr u
		WHERE wActionCode = @pActionCode
			AND u.wStatus = 'ACTIVE';
	END

	SELECT vr.UserRID,
           vr.UserID,
           vr.UserName,
           vr.IsSCGunner
	FROM @vRtn vr
END
GO
