SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SCM_SetCustomerLoginPw]
(
/*
	版面: API
*/
	@pCustID   BIGINT,
    @pOldPassword	VARCHAR(64),
    @pNewPassword	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pErrCode = 0
	SET @pErrMsg = ''
    DECLARE @sOldPassword VARCHAR(64);

	DECLARE @sReturnRowID TABLE (
    	RowID		BIGINT
    )
    
    --For dbml
    --SELECT * FROM @sReturnRowID; RETURN;

	IF (SELECT COUNT(1) FROM RollsMary.dbo.mCustomer mc WHERE mc.RowID = @pCustID AND mc.wStatus = 'A' AND mc.wIsTelbet = 'Y') = 0
	BEGIN
		SET @pErrCode = 4003
		SET @pErrMsg = 'ERR_CUST_NOT_FOUND'
	END
	ELSE
	BEGIN
	   SELECT @sOldPassword = mc.wTelbPw 
	   FROM RollsMary.dbo.mCustomer mc 
	   WHERE mc.RowID = @pCustID AND mc.wStatus = 'A' AND mc.wIsTelbet = 'Y'

	   IF (@sOldPassword = @pOldPassword)
		BEGIN
			UPDATE mc
			SET mc.wTelbPw = @pNewPassword, mc.wIsSysTelbPw = 'N'
			FROM RollsMary.dbo.mCustomer mc
			WHERE mc.RowID = @pCustID
				AND mc.wStatus = 'A'
				AND mc.wIsTelbet = 'Y'
				
		END
		ELSE
		BEGIN
			SET @pErrCode = 4006
			SET @pErrMsg = 'ERR_PASSWORD_MISMATCH'
		END	
	   
	END
END
GO
