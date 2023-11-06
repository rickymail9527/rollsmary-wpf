SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetTransferCentreDetail]
(
/*
	Finance App
	3.3  Get Transfer Centre Detail 轉賬-轉帳詳情

	EXEC [apiGet].[FinApp_GetTransferCentreDetail] @pRowID = '264'
*/
	@pRowID		VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sGUID			VARCHAR(30)

	SET @sGUID = (SELECT UUID FROM dbo.FinanceAppsTransferHist fath WHERE fath.RowID = @pRowID)



	SELECT fath.TransferDt,
			fath.CurrCode,
			fath.Amount AS TotalAmount,
			fAgent.wAgentCode AS wFromAgentCode,
			fAgent.wAgentCode_Src AS wFromAgentCode_Src,
			fAgent.wAgentCodeIn AS wFromAgentCodeIn,
			fAgent.wCName AS wFromAgentCName,
			fAgent.wAgentCode_Display AS wFromAgentCodeDisplay,
			fAgent.wAgentCode_Old AS wFromAgentCode_Old,
			'' AS wFromLocation,
			fatdh.CurrCode,
			fatdh.Amount,
			tAgent.wAgentCode,
			tAgent.wAgentCode_Src,
			tAgent.wAgentCodeIn,
			tAgent.wCName,
			tAgent.wAgentCode_Old AS wAgentCode_Old,
			fatdh.Location AS wToLocation
	FROM dbo.FinanceAppsTransferHist fath
	RIGHT JOIN dbo.FinanceAppsTransferDtlHist fatdh ON fatdh.AppsTransferHistRid = fath.RowID
	LEFT JOIN RollsMary.dbo.mAgent fAgent ON fatdh.AgentCodeIn = fAgent.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent tAgent ON fatdh.ToAgentCodeIn = tAgent.wAgentCodeIn
	WHERE fath.RowID = @pRowID


	

END



GO
