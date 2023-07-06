SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCRMRightBarGiftList]
	@pAgentCodeIn VARCHAR(20)
AS
BEGIN
	SELECT gs.IssuedAccountType, gs.CategoryCode, gtt.Name, gs.Qty,  gs.UsedQty,  
	gs.OnHoldQty, gs.RemainingQty, gs.CancelledQty,  gs.IsUnlimited, gs.UpdDT
	FROM dbo.GiftSummary gs
	LEFT JOIN dbo.GiftTicketTranslation gtt
	ON gs.GiftTicketRID = gtt.GiftTicketRID
	AND gtt.RecStatus = 'A'
	WHERE
	gs.AgentCodeIn = @pAgentCodeIn
	AND gs.RecStatus = 'A'
	AND gs.SummaryStatus = 'ACTIVE'

	SET NOCOUNT ON;

END
GO
