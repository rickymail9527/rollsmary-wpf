SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_SetRedeemGift]
	@pAgentCodeIn VARCHAR(14),
	@pGiftSummaryRID BIGINT,
	@pGiftTicketRID BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sMainCompNo INT = 95,
		@pBaseJson NVARCHAR(MAX),
		@pSetJson NVARCHAR(MAX),
		@sDefaultUpdBy	BIGINT,
		@sGiftSummaryRID BIGINT = 0,
		@sNow	DATETIME2 = dbo.fnUTC8Now()


	----------result set-----------
	/*
		SELECT TOP(1)
			gs.RowID,
			gs.IsUnlimited,
			gs.RemainingQty,
			gtran.GiftTranNo,
			ErrCode = @pErrCode,
			ErrMsg = @pErrMsg
		FROM dbo.GiftSummary gs
		INNER JOIN dbo.GiftTran gtran
			ON gs.AgentCodeIn = gtran.AgentCodeIn
			AND gs.GiftTicketRID = gtran.GiftTicketRID
			AND gtran.GiftStatus = 'ISSUED'
			AND gtran.RecStatus = 'A'
		WHERE gs.RowID = @sGiftSummaryRID
		ORDER BY gtran.CrtTimestamp DESC
	*/
    ---------end result set--------
		SELECT @sDefaultUpdBy = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'GIFT_SFAPP_USERID'

		-- 拎最快到期的 quota 來用
		SELECT 
			@sGiftSummaryRID = RowID 
		FROM 
			dbo.GiftSummary gs 
		WHERE 
			gs.AgentCodeIn = @pAgentCodeIn 
		AND
			gs.RowID = @pGiftSummaryRID
		AND 
			gs.GiftTicketRID = @pGiftTicketRID
		AND 
			gs.RecStatus = 'A' 
		AND 
			@sNow BETWEEN ISNULL(gs.EffectiveDT, '1990-01-01') AND ISNULL(gs.ExpiryDT, '2099-12-31')
		AND
			(gs.RemainingQty > 0 OR gs.IsUnlimited = 1)
		AND
			gs.SummaryStatus = 'ACTIVE'
		ORDER BY
			ISNULL(gs.ExpiryDT, '2099-12-31')

		IF @sGiftSummaryRID = 0 BEGIN
			;THROW 51000, 'No quota to redeem', 1;  
		END

		SET @pSetJson = (
			SELECT 
				GiftSummaryRID = @sGiftSummaryRID, 
				LogDT = @sNow,
				FollowedDT = @sNow,
				UpdBy = @sDefaultUpdBy,
				FollowedBy = @sDefaultUpdBy,
				RecStatus = 'A',
				GiftStatus = 'ISSUED', 
				RecordState = 'I' 
			FOR JSON PATH
		)

		EXEC [spa].[SetGiftTran] @pBaseJson, @pSetJson, @sMainCompNo, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT
		
		SELECT TOP(1)
			gs.RowID,
			gs.IsUnlimited,
			gs.RemainingQty,
			gtran.GiftTranNo,
			ErrCode = @pErrCode,
			ErrMsg = @pErrMsg
		FROM dbo.GiftSummary gs
		INNER JOIN dbo.GiftTran gtran
			ON gs.AgentCodeIn = gtran.AgentCodeIn
			AND gs.GiftTicketRID = gtran.GiftTicketRID
			AND gtran.GiftStatus = 'ISSUED'
			AND gtran.FollowedBy = 0
			AND gtran.RecStatus = 'A'
		WHERE gs.RowID = @sGiftSummaryRID
		ORDER BY gtran.CrtTimestamp DESC
END
GO
