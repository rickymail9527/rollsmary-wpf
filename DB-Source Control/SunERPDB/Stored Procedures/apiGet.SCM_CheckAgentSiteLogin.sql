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
		EXEC [apiGet].[SCM_CheckAgentSiteLogin] @pLoginID = 'AA1',              
											@pErrCode = @pErrCode OUTPUT, 
											@pErrMsg = @pErrMsg OUTPUT    

		select @pErrCode, @pErrMsg
	*/

-- =============================================
-- API	
-- =============================================
CREATE PROCEDURE  [apiGet].[SCM_CheckAgentSiteLogin]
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
		outUserTypeCd VARCHAR(1)	--A for Agent , C for customer
	)
	--//============================================
	--//Check User And Export result	
	--//============================================

	IF (SELECT COUNT(1) 
		FROM RollsMary.dbo.mAgent ma 
		WHERE (ma.wAgentCode_Src = @pLoginID OR ma.wAgentCode_Old = @pLoginID OR ma.wAgentCode = @pLoginID)
			AND ma.wStatus = 'A' 
			AND ma.wType = 'AGENT'
		) = 1
		--check agent account
		BEGIN
				SELECT
					outUserTypeCd = 'A'
				Return
		END
	ELSE IF (SELECT COUNT(1)
			FROM RollsMary.dbo.mCustomer mc
			WHERE (mc.wTelbCustomerID = @pLoginID OR mc.wTelbCustomerNumID = @pLoginID) 
				AND mc.wIsTelbPremiumAcc = 'Y'
				AND mc.wStatus = 'A'
			) = 1
		--Check customer account
		BEGIN
				SELECT 	
					outUserTypeCd = 'C'
				Return
		END
	ELSE
		BEGIN
				SET @pErrCode = 4008
				SET @pErrMsg = 'ERR_USER_NOT_FOUND'
				Return
		END

END
GO
