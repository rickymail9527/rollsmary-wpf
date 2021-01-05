SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetGiftTranDtl]
	@pAgentCodeIn VARCHAR(16),
	@pGiftSummaryRID BIGINT,
	@pGiftTicketRID BIGINT,
	@pLangCd VARCHAR(5)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sCurTime  DATETIME2 = dbo.fnUTC8Now(),
		@sIssueRule VARCHAR(20) = NULL

	SELECT 
		@sIssueRule = gr.IssueRule
	FROM dbo.GiftTicketAcctTypeRule gr
		INNER JOIN dbo.GiftSummary gs
			ON gs.GiftTicketRID = gr.GiftTicketRID
			AND gs.GiftTicketAcctType = gr.AccountType
	WHERE 
		gs.RowID = @pGiftSummaryRID
		AND gr.GiftTicketRID = @pGiftTicketRID
		AND gr.RecStatus = 'A'
		AND gs.RecStatus = 'A'

	SELECT 
		gs.RowID AS GiftSummaryRID, gs.GiftTicketRID, ISNULL(gs.GiftTicketAcctType, gs.IssuedAccountType) AS GiftTicketAcctType, gs.IsUnlimited, (gs.OnHoldQty + gs.UsedQty) AS UsedQty, gs.RemainingQty, ISNULL(@sIssueRule, 'MANUAL') AS IssueRule, gs.ExpiryDT, tt.Name, tt.Content, tt.TermAndCondition, doc.FileData
	FROM dbo.GiftSummary gs
		LEFT JOIN dbo.GiftTicket gt
			ON gt.RowID = gs.GiftTicketRID
			AND gt.RecStatus = 'A'
		LEFT JOIN dbo.GiftTicketTranslation tt
			ON tt.GiftTicketRID = gs.GiftTicketRID
			AND tt.RecStatus = 'A'
		LEFT JOIN  SUNERP_Doc.dbo.Document doc
			ON doc.RefRID = gs.GiftTicketRID
			AND doc.RefTable = 'GiftTicket'
			AND doc.DocType = 'PHOTO'
			AND doc.RecStatus = 'A'
		WHERE
			gs.RowID = @pGiftSummaryRID
			AND gs.AgentCodeIn = @pAgentCodeIn
			AND gs.GiftTicketRID = @pGiftTicketRID
			AND tt.LanguageCode = @pLangCd
	----------------
END
GO
