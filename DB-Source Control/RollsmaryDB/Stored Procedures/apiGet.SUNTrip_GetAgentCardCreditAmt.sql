SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNTrip_GetAgentCardCreditAmt]
(
	/*
		EXEC [apiGet].[SUNTrip_GetAgentCardCreditAmt] '1000004244'

		1.9 Get Agent Card CreditAmt 

		Remark:OP#33835,[SunTrip API] 加返回信貸額
	*/	
	@pCardCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT mac.wCreditAmt
	FROM RollsMary.dbo.mAgentCard mac WITH(NOLOCK)
	WHERE mac.wCardCodeIn = @pCardCodeIn

END



GO
