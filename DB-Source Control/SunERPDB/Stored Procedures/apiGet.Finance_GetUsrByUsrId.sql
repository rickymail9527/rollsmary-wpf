SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [apiGet].[Finance_GetUsrByUsrId]
(
/*
	版面: API
*/
	@pUsrId			VARCHAR(15),
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pErrCode = 0
	SET @pErrMsg = ''
	DECLARE @cnt INT = 0

	DECLARE @vRtn TABLE (
		UsrRid BIGINT,
		UsrCName NVARCHAR(20),
		UsrLoginId NVARCHAR(50)
	)

	SELECT @cnt = COUNT(1)
	FROM RollsMary.dbo.mUsr mu
	WHERE mu.wUsrId = @pUsrId
		AND mu.wStatus = 'ACTIVE'
	
	IF (@cnt = 1)
	BEGIN
		INSERT INTO @vRtn
		(
		    UsrRid,
		    UsrCName,
		    UsrLoginId
		)
		SELECT mu.RowID,
			mu.wCName,
			mu.wUsrId
		FROM RollsMary.dbo.mUsr mu
		WHERE mu.wUsrId = @pUsrId
			AND mu.wStatus = 'ACTIVE'
	END
	ELSE BEGIN 
	    SET @pErrCode = 4005
		SET @pErrMsg = 'ERR_CAGE_NOT_FOUND'
	END

	SELECT vr.UsrRid,
           vr.UsrCName,
           vr.UsrLoginId
	FROM @vRtn vr
END
GO
