SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCard_ByCardCodeIn]
/*BNU api*/
	@pCardCodeIn varchar(14),
	@pAgentCodeIn varchar(14)
AS
BEGIN
	SET NOCOUNT ON;


	SELECT
		ac.RowID, 
		ac.wCompNo, 
		ac.wAgentCodeIn, 
		ac.wMainCardCodeIn, 
		ac.wCardCodeIn, 
		ac.wCardNo, 
		ac.wCName_First, 
		ac.wCName_Last, 
		ac.wEName_First, 
		ac.wEName_Last, 
		ac.wBirthDay, 
		ac.wIdNo, 
		ac.wTelCountryCode, 
		ac.wTelNo, 
		ac.wShowIOU, 
		ac.wShowIOU_DnLv, 
		ac.wShowDeposit, 
		ac.wShowDepositCard, 
		ac.wShowRoll, 
		ac.wShowRoll_DnLv, 
		ac.wShowExp, 
		ac.wShowComm, 
		ac.wShowDrink, 
		ac.wCardPass, 
		ac.wCreditType, 
		ac.wCreditAmt, 
		ac.wRemark, 
		ac.wType, 
		ac.wStatus, 
		ac.wExpireDate, 
		ac.wUpdBy, 
		ac.wUpdDt, 
		ac.wIsReceive,
		ac.wCardGroup
	FROM
		mAgentCard ac		
	WHERE 
		ac.wCardCodeIn = @pCardCodeIn
	AND 
		ac.wAgentCodeIn = @pAgentCodeIn
END

GO
