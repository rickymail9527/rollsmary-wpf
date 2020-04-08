SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	--//============================================
	-- For demo
	--//============================================	
	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC [apiGet].[SCM_IntCheckTelebetCustomer] @pLoginID = 'AA1',              
											@pErrCode = @pErrCode OUTPUT, 
											@pErrMsg = @pErrMsg OUTPUT    

		select @pErrCode, @pErrMsg
	*/

-- =============================================
-- API	
-- =============================================
CREATE PROCEDURE [apiGet].[SCM_IntCheckTelebetCustomer]
(
    @pLoginID NVARCHAR(100),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	--//============================================
	--//Val
	--//============================================
	SET NOCOUNT ON;

	SET @pErrCode = 0
	SET @pErrMsg = ''

	DECLARE @vRtn TABLE (	
		telbPw	VARCHAR(64)
	)
	--//============================================
	--//Check	
	--//============================================
	IF (SELECT COUNT(1)	
		FROM RollsMary.dbo.mCustomer mc	
		WHERE (mc.wTelbCustomerID = @pLoginID OR mc.wTelbCustomerNumID = @pLoginID) 
			   AND mc.wStatus = 'A') = 1 
		BEGIN
				INSERT INTO @vRtn
				(
					telbPw
				)
				SELECT  
					mc.wTelbPw
				FROM RollsMary.dbo.mCustomer mc
				WHERE (mc.wTelbCustomerID = @pLoginID OR mc.wTelbCustomerNumID = @pLoginID)
					AND mc.wStatus = 'A'
		END
	ELSE 
		BEGIN
			SET @pErrCode = 4003;
			SET @pErrMsg = 'ERR_CUST_NOT_FOUND';
		END

	--//============================================
	--//Export result	
	--//============================================
	SELECT vr.*
	FROM @vRtn vr

END
GO
