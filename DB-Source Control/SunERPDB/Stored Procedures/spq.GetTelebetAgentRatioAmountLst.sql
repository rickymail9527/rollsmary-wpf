SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetAgentRatioAmountLst](
	/*
		版面：E城出碼 確認後 -->好E投錢包管理Flow完成-->call api 和 sp需要的參數

		EXEC [spq].[GetTelebetApprovalFundInCompleteByRowID] 34000000010000
	*/
	@pAgentCodeIn VARCHAR(14)
) AS 
BEGIN
	SET NOCOUNT ON;

	SELECT tt.CurrCode,tt.Ratio,SUM(twt.Amount) AmountActual ,SUM(tbtd.Amount)  Amount FROM SUNERP.dbo.TelebetWalletTran	twt
		INNER JOIN SUNERP.dbo.TelebetTranDtl tbtd	ON tbtd.UUId=twt.UUID
		INNER JOIN SUNERP.dbo.TelebetTran tt ON tbtd.AdmissionID=tt.AdmissionID
		WHERE twt.ActionType IN('TB_ASSIGN_POINT','ASSIGN_POINT') AND 
		(twt.AgentCodeIn= @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')='')		AND tbtd.SysStatus='O'							
		GROUP BY tt.CurrCode, tt.Ratio

END

GO
