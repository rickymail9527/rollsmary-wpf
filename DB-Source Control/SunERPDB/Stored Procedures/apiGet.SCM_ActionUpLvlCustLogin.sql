SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_ActionUpLvlCustLogin]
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
	EXEC [apiGet].[SCM_ActionUpLvlCustLogin] @pLoginID = 'AA1',               -- varchar(15)
	                                    @pLoginPW = 'Hg0USYx7lVu6lfXiNGnkAA==',               -- varchar(64)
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
		TelbCustomerID VARCHAR(30),
		CustCName NVARCHAR(30),
		TelbCurrCode VARCHAR(3),
		AgentCodeIn VARCHAR(14),
		AgentID NVARCHAR(30),
		AgentName NVARCHAR(50)
	)

	IF (SELECT COUNT(1)	FROM RollsMary.dbo.mCustomer mc	WHERE (mc.wTelbCustomerID = @pLoginID OR mc.wTelbCustomerNumID = @pLoginID) AND mc.wIsTelbPremiumAcc = 'Y' AND mc.wStatus = 'A') = 0
	BEGIN
		SET @pErrCode = 4003
		SET @pErrMsg = 'ERR_CUST_NOT_FOUND'
	END
	ELSE 
	BEGIN
		IF (SELECT COUNT(1)	FROM RollsMary.dbo.mCustomer mc	WHERE (mc.wTelbCustomerID = @pLoginID OR mc.wTelbCustomerNumID = @pLoginID) AND mc.wIsTelbPremiumAcc = 'Y' AND mc.wTelbPw = @pLoginPW AND mc.wStatus = 'A') = 0
		BEGIN
			SET @pErrCode = 4006
			SET @pErrMsg = 'ERR_PASSWORD_MISMATCH'
		END
		ELSE
		BEGIN
			INSERT INTO @vRtn
			(
			    RowID,
			    TelbCustomerID,
			    CustCName,
				TelbCurrCode,
			    AgentCodeIn,
			    AgentID,
			    AgentName
			)
			SELECT mc.RowID,
				mc.wTelbCustomerID,
				mc.wCustCName,
				mc.wTelbCurrCode,
				ma.wAgentCodeIn,
				IIF(ma.wAgentCode_Old = '', ma.wAgentCode, ma.wAgentCode_Old),
				ma.wCName
			FROM RollsMary.dbo.mCustomer mc
			INNER JOIN RollsMary.dbo.mAgent ma
				ON ma.wAgentCodeIn = mc.wAgentCodeIn
			WHERE (
					mc.wTelbCustomerID = @pLoginID
					OR mc.wTelbCustomerNumID = @pLoginID
					)
				AND mc.wIsTelbPremiumAcc = 'Y'
				AND mc.wTelbPw = @pLoginPW
				AND mc.wStatus = 'A'
		END
	END

	SELECT vr.RowID,
           vr.TelbCustomerID,
           vr.CustCName,
		   vr.TelbCurrCode,
           vr.AgentCodeIn,
           vr.AgentID,
           vr.AgentName
	FROM @vRtn vr
	
END
GO
