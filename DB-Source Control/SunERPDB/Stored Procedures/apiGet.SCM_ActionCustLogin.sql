SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_ActionCustLogin]
/*
	版面: API
*/
(
    @pLoginID VARCHAR(50),
	@pLoginPW VARCHAR(64),
	@pByPassLogin VARCHAR(1),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
	
	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [apiGet].[SCM_ActionCustLogin] @pLoginID = 'AA0910-0533',               -- varchar(15)
	                                    @pLoginPW = 'b4wT9zAdWBoDB0sMU+tRkw==',               -- varchar(64)
										@pByPassLogin = 'N',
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
		RowID BIGINT,
		TelbCustomerID VARCHAR(30)
	)

	IF (SELECT COUNT(1)	FROM RollsMary.dbo.mCustomer mc	WHERE (mc.wTelbCustomerID = @pLoginID OR mc.wTelbCustomerNumID = @pLoginID) AND mc.wStatus = 'A') = 0
	BEGIN
		SET @pErrCode = 4003
		SET @pErrMsg = 'ERR_CUST_NOT_FOUND'
	END
	ELSE 
	BEGIN
		IF (@pByPassLogin = 'Y')
		BEGIN
			INSERT INTO @vRtn
			(
				RowID,
				TelbCustomerID
			)
			SELECT mc.RowID,
				mc.wTelbCustomerID
			FROM RollsMary.dbo.mCustomer mc
			WHERE (
					mc.wTelbCustomerID = @pLoginID
					OR mc.wTelbCustomerNumID = @pLoginID
					)
				AND mc.wStatus = 'A'
		END
		ELSE
		BEGIN
			IF (SELECT COUNT(1)	FROM RollsMary.dbo.mCustomer mc	WHERE (mc.wTelbCustomerID = @pLoginID OR mc.wTelbCustomerNumID = @pLoginID) AND mc.wTelbPw = @pLoginPW AND mc.wStatus = 'A') = 0 
			BEGIN
				SET @pErrCode = 4006
				SET @pErrMsg = 'ERR_PASSWORD_MISMATCH'
			END
			ELSE
			BEGIN
				INSERT INTO @vRtn
				(
					RowID,
					TelbCustomerID
				)
				SELECT mc.RowID,
					mc.wTelbCustomerID
				FROM RollsMary.dbo.mCustomer mc
				WHERE (
						mc.wTelbCustomerID = @pLoginID
						OR mc.wTelbCustomerNumID = @pLoginID
						)
					AND mc.wTelbPw = @pLoginPW
					AND mc.wStatus = 'A'
			END
		END

		
	END

	SELECT vr.RowID,
          vr.TelbCustomerID
	FROM @vRtn vr
	
END
GO
