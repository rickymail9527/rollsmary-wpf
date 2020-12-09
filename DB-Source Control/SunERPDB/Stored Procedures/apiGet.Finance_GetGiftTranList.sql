SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetGiftTranList]
	@pAgentCodeIn VARCHAR(16),
	@pLangCd VARCHAR(5),
	@pGiftStatus VARCHAR(200),
	@pPageSize INT = 50, 
	@pPageNum INT = 1
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE

		@pCurTime  DATETIME2 = dbo.fnUTC8Now(),
		@sCountFreeze INT = 0,
		@sTotalCount INT = 0

	DECLARE @sGiftTranList TABLE(
		GiftSummaryRID BIGINT,
		GiftTicketRID BIGINT,
		GiftTicketAcctType VARCHAR(20),
		Name nvarchar(200),
		GiftTranNo VARCHAR(50),
		GiftStatus VARCHAR(200)
	)
	-------------------------------------------Get Unused Gift
	IF @pGiftStatus = 'UNUSED'
		BEGIN
			-------------Check Agent Freeze, if exist no list item return
			SELECT 
				@sCountFreeze = COUNT(*) 
			FROM (
				SELECT 
					gs.RowID, gs.AgentCodeIn
				FROM dbo.GiftSummary gs
				WHERE
					gs.AgentCodeIn = @pAgentCodeIn
					AND @pCurTime BETWEEN ISNULL(gs.EffectiveDT, '1900-01-01') AND ISNULL(gs.ExpiryDT, '2099-12-31')
					AND gs.SummaryStatus = 'ACTIVE'
					AND gs.RecStatus = 'A'
				) summaryInfo
				INNER JOIN (
					SELECT TOP(1) AgentCodeIn, CurrentFreezeType
					FROM dbo.GiftFreezeLog
					WHERE Category = 'GIFT'
					ORDER BY CrtTimeStamp DESC
				) giftStatus 
					ON giftStatus.AgentCodeIn = summaryInfo.AgentCodeIn
				LEFT JOIN dbo.LookUpItem li
					ON li.RecCode = giftStatus.CurrentFreezeType
					AND li.RecType = 'GIFT_FREEZE_STATUS'
			-----------------------
			IF @sCountFreeze = 0 
			BEGIN
				INSERT INTO @sGiftTranList
				SELECT
					gs.RowID AS GiftSummaryRID, gt.RowID AS GiftTicketRID, ISNULL(gs.GiftTicketAcctType, gs.IssuedAccountType) AS GiftTicketAcctType ,tt.Name, GiftTranNo = NULL, gs.SummaryStatus
				FROM dbo.GiftSummary gs
					INNER JOIN dbo.GiftTicket gt
						ON gt.RowID = gs.GiftTicketRID
						AND gt.RecStatus = 'A'
					INNER JOIN dbo.GiftTicketTranslation tt
						ON tt.GiftTicketRID = gs.GiftTicketRID
						AND tt.RecStatus = 'A'
						AND tt.LanguageCode = @pLangCd
				WHERE
					gs.AgentCodeIn = @pAgentCodeIn
					AND gs.RecStatus = 'A'
					AND @pCurTime BETWEEN ISNULL(gs.EffectiveDT, '1900-01-01') AND ISNULL(gs.ExpiryDT, '2099-12-31')
					AND (gs.RemainingQty > 0 OR gs.IsUnlimited = 1)
					AND gs.SummaryStatus = 'ACTIVE'
			END
		END
	------------------------------------------Get Cancelled Gift
	IF @pGiftStatus = 'CANCELLED'
		BEGIN
			--------------------------Get Freeze Gift
			INSERT INTO @sGiftTranList
			SELECT 
				gsin.RowID, gsin.GiftTicketRID, gsin.GiftTicketAcctType, gsin.Name, GiftTranNo = NULL, li.RecCode 
			FROM (
				SELECT 
					gs.RowID, gs.AgentCodeIn, gs.GiftTicketRID, ISNULL(gs.GiftTicketAcctType, gs.IssuedAccountType) AS GiftTicketAcctType, tt.Name
				FROM dbo.GiftSummary gs
					INNER JOIN dbo.GiftTicket gt
						ON gt.RowID = gs.GiftTicketRID
						AND gt.RecStatus = 'A'
					INNER JOIN dbo.GiftTicketTranslation tt
						ON tt.GiftTicketRID = gs.GiftTicketRID
						AND tt.LanguageCode = @pLangCd
						AND tt.RecStatus = 'A'
				WHERE 
					gs.AgentCodeIn = @pAgentCodeIn
					AND gs.SummaryStatus = 'ACTIVE'
					AND gs.RecStatus = 'A'
				) gsin
				INNER JOIN (
					SELECT TOP(1) AgentCodeIn, CurrentFreezeType
					FROM dbo.GiftFreezeLog
					WHERE Category = 'GIFT'
					ORDER BY CrtTimeStamp DESC
				) giftStatus 
					ON giftStatus.AgentCodeIn = gsin.AgentCodeIn
				LEFT JOIN dbo.LookUpItem li
					ON li.RecCode = giftStatus.CurrentFreezeType
					WHERE giftStatus.CurrentFreezeType = 'HOLD'
			--------------------------Get Cancel
			INSERT INTO @sGiftTranList
			SELECT 
				gs.RowID, gs.GiftTicketRID, ISNULL(gs.GiftTicketAcctType, gs.IssuedAccountType) AS GiftTicketAcctType, tt.Name, GiftTranNo = NULL, gs.SummaryStatus
			FROM dbo.GiftSummary gs
				INNER JOIN dbo.GiftTicket gt
					ON gt.RowID = gs.GiftTicketRID
					AND gt.RecStatus = 'A'
				INNER JOIN dbo.GiftTicketTranslation tt
					ON tt.GiftTicketRID = gs.GiftTicketRID
					AND tt.RecStatus = 'A'
					AND tt.LanguageCode = @pLangCd
			WHERE 
				gs.AgentCodeIn = @pAgentCodeIn
				AND gs.SummaryStatus <> 'ACTIVE'
				AND gs.SummaryStatus <> 'PENDING_ACTIVE'
				AND gs.RecStatus = 'A'
			--------------------------Get Cancelled and Cancel
			INSERT INTO @sGiftTranList
			SELECT
				gs.RowID AS GiftSummaryRID, gtran.GiftTicketRID, ISNULL(gs.GiftTicketAcctType, gs.IssuedAccountType) , tt.Name, gtran.GiftTranNo, gtran.GiftStatus
			FROM dbo.GiftTran gtran
				INNER JOIN dbo.GiftSummary gs
					ON gtran.GiftSummaryRID = gs.RowID
					AND gs.RecStatus = 'A'
				INNER JOIN dbo.GiftTicket gt
					ON gtran.GiftTicketRID = gt.RowID
					AND gt.RecStatus = 'A'
				INNER JOIN dbo.GiftTicketTranslation tt
					ON gt.RowID = tt.GiftTicketRID
					AND tt.LanguageCode = @pLangCd
					AND tt.RecStatus = 'A'
			WHERE gtran.AgentCodeIn = @pAgentCodeIn
				AND tt.LanguageCode = @pLangCd
				AND (gtran.GiftStatus = 'CANCELLED' OR gtran.GiftStatus = 'CANCEL_REDEEMED')
				AND gtran.RecStatus = 'A'
		END
			--------------------------Get Cancelled and Cancel
	ELSE
		BEGIN
			INSERT INTO @sGiftTranList
			SELECT
				gs.RowID AS GiftSummaryRID, gtran.GiftTicketRID, ISNULL(gs.GiftTicketAcctType, gs.IssuedAccountType) , tt.Name, gtran.GiftTranNo, gtran.GiftStatus
			FROM dbo.GiftTran gtran
				INNER JOIN dbo.GiftSummary gs
					ON gtran.GiftSummaryRID = gs.RowID
					AND gs.RecStatus = 'A'
				INNER JOIN dbo.GiftTicket gt
					ON gtran.GiftTicketRID = gt.RowID
					AND gt.RecStatus = 'A'
				INNER JOIN dbo.GiftTicketTranslation tt
					ON gt.RowID = tt.GiftTicketRID
					AND tt.LanguageCode = @pLangCd
					AND tt.RecStatus = 'A'
			WHERE gtran.AgentCodeIn = @pAgentCodeIn
				AND gtran.GiftStatus = @pGiftStatus
				AND gtran.RecStatus = 'A'
		END
			--------------------------Get Cancelled and Cancel
	SELECT @sTotalCount = COUNT(GiftSummaryRID) FROM @sGiftTranList

	SELECT *, @sTotalCount AS TotalCount FROM @sGiftTranList gtl
	ORDER BY gtl.GiftSummaryRID OFFSET @pPageSize * (@pPageNum -1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END

GO
