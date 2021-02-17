SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetTransferCentreAccHistory]
(
/*
	Finance App
	8.5 Get Transfer Centre Account History 轉帳-戶口歷史

	EXEC [apiGet].[Finance_GetTransferCentreAccHistory] @pAgentCodeIn = '10000000015819'
*/
	@pAgentCodeIn		VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn   VARCHAR(14) = @pAgentCodeIn

	SELECT wAgentCodeIn = atdh.AgentCodeIn, 
		   wAgentCodeIn_To = atdh.ToAgentCodeIn, 
		   wAgentCodeOld_To = ma.wAgentCode_Old,
			CASE WHEN aafl.AgentCodeIn IS NULL THEN 'N' ELSE 'Y'  END AS wIsFriend,
			CASE WHEN aafl.AgentCName_Friend IS NULL THEN '' ELSE aafl.AgentCName_Friend END AS wAgentCName_To

	FROM   [SUNERP].[dbo].[FinanceAppsTransferDtlHist] atdh 
		   LEFT JOIN Rollsmary.dbo.mAgent ma 
				  ON ma.wAgentCodeIn = atdh.ToAgentCodeIn 
		   LEFT JOIN SUNERP.dbo.FinanceAppsAgentFriendLst aafl
				  ON atdh.AgentCodeIn = aafl.AgentCodeIn AND atdh.ToAgentCodeIn =  aafl.AgentCodeIn_Friend AND aafl.SysStatus = 'Y'
	WHERE  atdh.AgentCodeIn = @sAgentCodeIn
		   AND ma.wStatus = 'A' 
		   AND atdh.DisplayStatus <> 'T'
	GROUP  BY atdh.AgentCodeIn, 
			  atdh.ToAgentCodeIn, 
			  ma.wAgentCode_Old, 
			  CASE WHEN aafl.AgentCodeIn IS NULL THEN 'N' ELSE 'Y'  END,
			  CASE WHEN aafl.AgentCName_Friend IS NULL THEN '' ELSE aafl.AgentCName_Friend END

END



GO
