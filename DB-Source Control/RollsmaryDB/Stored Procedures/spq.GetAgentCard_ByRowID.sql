SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCard_ByRowID]
/*會員卡管理 & BTM Visa卡管理 & BNU Api*/
	@pRowID Bigint
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteACA AS (
	   --SELECT
		  --vaca.wAgentCodeIn,
		  --vaca.wCardCodeIn,
		  --vaca.wNameOnCard,
		  --vaca.wGender,
		  --vaca.wApplicationType,
		  --vaca.wCardCollection
	   --FROM arch.vwAgentCardApplication AS vaca
	   --WHERE vaca.wApplicationType = 'A'
	   --UNION ALL
	   SELECT
		  eaca.wAgentCodeIn,
		  eaca.wCardCodeIn,
		  eaca.wNameOnCard,
		  eaca.wGender,
		  eaca.wApplicationType,
		  eaca.wCardCollection
	   FROM dbo.eAgentCardApplication AS eaca
	   WHERE eaca.wApplicationType = 'A'
	)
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
		ac.wCardGroup,
		ac.wCardIdentity,
		eaca.wNameOnCard,
		eaca.wCardCollection,
		eaca.wGender
	FROM
		mAgentCard ac		
	LEFT JOIN cteACA eaca ON eaca.wAgentCodeIn = ac.wAgentCodeIn AND eaca.wCardCodeIn = ac.wCardCodeIn AND eaca.wApplicationType = 'A'
	WHERE 
		ac.RowID = @pRowID

	
END

GO
