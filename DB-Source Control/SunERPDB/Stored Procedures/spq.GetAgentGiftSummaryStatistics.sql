SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentGiftSummaryStatistics]
(
	/******    Filters : accountType and categoryCode   *******/
	@pAgentCodeIn	VARCHAR(20) = '',
	@pRequestType	    VARCHAR(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
    CREATE TABLE #sTmpAgentGiftSummary(
        -- Ticket
        GiftTicketRID BIGINT,
        GiftTicketName NVARCHAR(500),
        CategoryCode VARCHAR(100),
        CategoryCodeDesc NVARCHAR(500),
        GiftTicketCode VARCHAR(100),

        IssueType VARCHAR(100),
        IssueTypeDesc NVARCHAR(500),
        RowID BIGINT,
        GiftTranNo VARCHAR(50),
        IssuedDT DATETIME2(7),

        RedeemedDT DATETIME2(7),
        CancelledDT DATETIME2(7),
        CancelledRemark NVARCHAR(500),
        DeletedDT DATETIME2(7),
        DeletedRemark NVARCHAR(500),
        IssuedAccountType VARCHAR(100),
        IssuedAccountTypeDesc NVARCHAR(500),

        EffectiveDT DATETIME2(7),
        ExpiryDT DATETIME2(7),
        AcquiredSource VARCHAR(20),
        AcquiredSourceDesc NVARCHAR(100),
        IsUnlimited BIT,

        TotalQty INT,
        UsedQty INT
    )   

    IF @pRequestType = 'UNUSED'
    BEGIN
        INSERT INTO #sTmpAgentGiftSummary
        SELECT
            GiftTicketRID = gt.RowID,
            GiftTicketName = ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
            gs.CategoryCode,
            CategoryCodeDesc = categoryDesc.Title,
            GiftTicketCode = gt.Code, -- Temp
            gt.IssueType,
            IssueTypeDesc = ticketIssueTypeDesc.Title,	   

            RowID = gs.RowID,
            GiftTranNo = '',
            IssuedDT = NULL,
            RedeemedDT = NULL,
            CancelledDT = NULL,
            CancelledRemark = NULL,
            DeletedDT = NULL,
            DeletedRemark = NULL,
            IssuedAccountType = gs.IssuedAccountType,
            IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
            EffectiveDT = NULL,
            ExpiryDT = NULL,
            gs.AcquiredSource,
            AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

            gs.IsUnlimited,
            TotalQty = (
                CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
            ),
            UsedQty = gs.OnHoldQty + gs.UsedQty + gs.CancelledQty + gs.DeletedQty

        FROM dbo.GiftSummary gs
        INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
        LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   		LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
        OUTER APPLY (
            SELECT TOP 1 * 
            FROM dbo.GiftTicketTranslation gtt
            WHERE gtt.GiftTicketRID = gs.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
        ) translation
        WHERE 1 = 1
        AND gs.SummaryStatus = 'ACTIVE'
        AND (gs.IsUnlimited = 1 OR gs.RemainingQty > 0)
        AND gs.RecStatus = 'A'
        AND gs.AgentCodeIn = @pAgentCodeIn
    END

    IF @pRequestType = 'ISSUED'
    BEGIN
        INSERT INTO #sTmpAgentGiftSummary
        SELECT
            GiftTicketRID = gt.RowID,
            GiftTicketName =ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
            gs.CategoryCode,
            CategoryCodeDesc = categoryDesc.Title,
            GiftTicketCode = gt.Code, -- Temp
            gt.IssueType,
            IssueTypeDesc = ticketIssueTypeDesc.Title,


            RowID = gs.RowID,
            GiftTranNo = gtran.GiftTranNo,
            IssuedDT = gtran.CrtTimestamp,
            RedeemedDT = NULL,
            CancelledDT = NULL,
            CancelledRemark = NULL,
            DeletedDT = NULL,
            DeletedRemark = NULL,
            IssuedAccountType = gs.IssuedAccountType,
            IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
            EffectiveDT = NULL,
            ExpiryDT = NULL,
            gs.AcquiredSource,
            AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

            gs.IsUnlimited,
            TotalQty = (
                CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
            ),
            gs.UsedQty
        FROM dbo.GiftTran gtran
        INNER JOIN dbo.GiftSummary gs ON gtran.GiftSummaryRID = gs.RowID
        INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
        LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   		LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
        OUTER APPLY (
            SELECT TOP 1 * 
            FROM dbo.GiftTicketTranslation gtt
            WHERE gtt.GiftTicketRID = gs.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
        ) translation
        WHERE gtran.GiftStatus = 'ISSUED'
        AND gs.AgentCodeIn = @pAgentCodeIn
    END

    IF @pRequestType = 'USED'
    BEGIN
        INSERT INTO #sTmpAgentGiftSummary
        SELECT
            GiftTicketRID = gt.RowID,
            GiftTicketName = ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
            gs.CategoryCode,
            CategoryCodeDesc = categoryDesc.Title,
            GiftTicketCode = gt.Code, -- Temp
            gt.IssueType,
            IssueTypeDesc = ticketIssueTypeDesc.Title,


            RowID = gs.RowID,
            GiftTranNo = gtran.GiftTranNo,
            IssuedDT = gtran.CrtTimestamp,
            RedeemedDT = redeemedHis.LogDT,
            CancelledDT = NULL,
            CancelledRemark = NULL,
            DeletedDT = NULL,
            DeletedRemark = NULL,
            IssuedAccountType = gs.IssuedAccountType,
            IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
            EffectiveDT = NULL,
            ExpiryDT = NULL,
            gs.AcquiredSource,
            AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

            gs.IsUnlimited,
            TotalQty = (
                CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
            ),
            gs.UsedQty
        FROM dbo.GiftTran gtran
        INNER JOIN dbo.GiftSummary gs ON gtran.GiftSummaryRID = gs.RowID
        INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
        LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   		LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
        OUTER APPLY (
            SELECT TOP 1 * 
            FROM dbo.GiftTicketTranslation gtt
            WHERE gtt.GiftTicketRID = gs.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
        ) translation
        OUTER APPLY (
            SELECT TOP 1 *
            FROM dbo.GiftTranHistory his
            WHERE his.RecStatus = 'A'
            AND his.RefRID = gtran.RowID
            AND his.GiftStatus = 'REDEEMED'
        ) redeemedHis
        WHERE gtran.GiftStatus = 'REDEEMED'
        AND gs.AgentCodeIn = @pAgentCodeIn
    

        -- For those record which have no giftTran record
        INSERT INTO #sTmpAgentGiftSummary
        SELECT
            GiftTicketRID = gt.RowID,
            GiftTicketName =ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
            gs.CategoryCode,
            CategoryCodeDesc = categoryDesc.Title,
            GiftTicketCode = gt.Code, -- Temp
            gt.IssueType,
            IssueTypeDesc = ticketIssueTypeDesc.Title,

            RowID = gs.RowID,
            -- GiftTranNo = gtran.GiftTranNo,
            GiftTranNo = 'EXCEL GENERATED',
            IssuedDT = gs.CrtTimestamp,
            RedeemedDT = gs.CrtTimestamp,
            CancelledDT = NULL,
            CancelledRemark = NULL,
            DeletedDT = NULL,
            DeletedRemark = NULL,
            IssuedAccountType = gs.IssuedAccountType,
            IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
            EffectiveDT = NULL,
            ExpiryDT = NULL,
            gs.AcquiredSource,
            AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

            gs.IsUnlimited,
            TotalQty = (
                CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
            ),
            gs.UsedQty
        FROM dbo.GiftSummary gs
        INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
        LEFT JOIN dbo.GiftTran gtt ON gtt.GiftSummaryRID = gs.RowID
        LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   	    LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
        OUTER APPLY (
            SELECT TOP 1 * 
            FROM dbo.GiftTicketTranslation gtt
            WHERE gtt.GiftTicketRID = gs.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
        ) translation
        WHERE gtt.RowID IS NULL
        AND gs.UsedQty > 0
        AND gs.AgentCodeIn = @pAgentCodeIn

    END

    IF @pRequestType = 'CANCELLED'
    BEGIN
        INSERT INTO #sTmpAgentGiftSummary
        SELECT
            GiftTicketRID = gt.RowID,
            GiftTicketName=ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
            gs.CategoryCode,
            CategoryCodeDesc = categoryDesc.Title,
            GiftTicketCode = gt.Code, -- Temp
            gt.IssueType,
            IssueTypeDesc = ticketIssueTypeDesc.Title,


            RowID = gs.RowID,
            GiftTranNo = gtran.GiftTranNo,
            IssuedDT = gtran.CrtTimestamp,
            RedeemedDT = NULL,
            CancelledDT = cancelledHis.LogDT,
            CancelledRemark = N'禮遇調整', -- cancelledHis.Remark,
            DeletedDT = NULL,
            DeletedRemark = NULL,
            IssuedAccountType = gs.IssuedAccountType,
            IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
            EffectiveDT = NULL,
            ExpiryDT = NULL,
            gs.AcquiredSource,
            AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

            gs.IsUnlimited,
            TotalQty = (
                CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
            ),
            gs.UsedQty
        FROM dbo.GiftTran gtran
        INNER JOIN dbo.GiftSummary gs ON gtran.GiftSummaryRID = gs.RowID
        INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
        LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
      	LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   		LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
        OUTER APPLY (
            SELECT TOP 1 * 
            FROM dbo.GiftTicketTranslation gtt
            WHERE gtt.GiftTicketRID = gs.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
        ) translation
        OUTER APPLY (
            SELECT TOP 1 *
            FROM dbo.GiftTranHistory his
            WHERE his.RecStatus = 'A'
            AND his.RefRID = gtran.RowID
            AND (his.GiftStatus = 'CANCELLED' OR his.GiftStatus = 'CANCEL_REDEEMED')
        ) cancelledHis
        WHERE (gtran.GiftStatus = 'CANCELLED' OR gtran.GiftStatus = 'CANCEL_REDEEMED')
        AND gtran.RecStatus = 'A'
        AND gs.AgentCodeIn = @pAgentCodeIn


        -- 另類取消

        INSERT INTO #sTmpAgentGiftSummary
        SELECT
            GiftTicketRID = gt.RowID,
            GiftTicketName = ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
            gs.CategoryCode,
            CategoryCodeDesc = categoryDesc.Title,
            GiftTicketCode = gt.Code, -- Temp
            gt.IssueType,
            IssueTypeDesc = ticketIssueTypeDesc.Title,


            RowID = gs.RowID,
            GiftTranNo = '',
            IssuedDT = NULL,
            RedeemedDT = NULL,
            CancelledDT = gs.UpdDT,
            CancelledRemark = freezeSource.Title,
            DeletedDT = NULL,
            DeletedRemark = NULL,
            IssuedAccountType = gs.IssuedAccountType,
            IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
            EffectiveDT = NULL,
            ExpiryDT = NULL,
            gs.AcquiredSource,
            AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

            gs.IsUnlimited,
            TotalQty = (
                CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
            ),
            gs.UsedQty
        FROM dbo.GiftSummary gs 
        INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
        LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
      	LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   	    LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem freezeSource ON freezeSource.RecType = 'GIFT_SUMMARY_STATUS' AND freezeSource.RecCode =  gs.SummaryStatus AND freezeSource.RecStatus = 'A'
        OUTER APPLY (
            SELECT TOP 1 * 
            FROM dbo.GiftTicketTranslation gtt
            WHERE gtt.GiftTicketRID = gs.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
        ) translation
        WHERE gs.SummaryStatus IN ('EXPIRED', 'UPGRADE_CANNCEL', 'DOWNGRADE_CANCEL', 'HOLD_SHARES_CANCEL', 'WITHDRAW_SHARES_CANCEL', 'MONTHLY_GIFT_CANCEL', 'LINE_CHANGE_CANCEL')
        AND gs.RecStatus = 'A'
        AND gs.AgentCodeIn = @pAgentCodeIn

        DECLARE @sCurrentFreezeType VARCHAR(50);
        SELECT @sCurrentFreezeType = CurrentFreezeType FROM (
            SELECT TOP 1 *
            FROM dbo.GiftFreezeLog
            WHERE AgentCodeIn = @pAgentCodeIn
            AND Category = 'GIFT'
            ORDER BY CrtTimeStamp DESC) rs
        WHERE rs.CurrentFreezeType = 'HOLD' OR rs.CurrentFreezeType = 'FREEZE'

        IF @sCurrentFreezeType IS NOT NULL 
        BEGIN
            -- 凍結取消
            INSERT INTO #sTmpAgentGiftSummary
            SELECT
                GiftTicketRID = gt.RowID,
                GiftTicketName = ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
                gs.CategoryCode,
                CategoryCodeDesc = categoryDesc.Title,
                GiftTicketCode = gt.Code, -- Temp
                gt.IssueType,
                IssueTypeDesc = ticketIssueTypeDesc.Title,


                RowID = gs.RowID,
                GiftTranNo = '',
                IssuedDT = NULL,
                RedeemedDT = NULL,
                CancelledDT = gs.UpdDT,
                CancelledRemark = freezeSource.Title,
                DeletedDT = NULL,
                DeletedRemark = NULL,
                IssuedAccountType = gs.IssuedAccountType,
                IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
                EffectiveDT = NULL,
                ExpiryDT = NULL,
                gs.AcquiredSource,
                AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

                gs.IsUnlimited,
                TotalQty = (
                    CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
                ),
                gs.UsedQty
            FROM dbo.GiftSummary gs 
            INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
            LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
            LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
            LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
            LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   	   	    LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
            LEFT JOIN dbo.LookUpItem freezeSource ON freezeSource.RecType = 'GIFT_FREEZE_STATUS' AND freezeSource.RecCode = @sCurrentFreezeType AND freezeSource.RecStatus = 'A'
            OUTER APPLY (
                SELECT TOP 1 * 
                FROM dbo.GiftTicketTranslation gtt
                WHERE gtt.GiftTicketRID = gs.GiftTicketRID
                AND gtt.LanguageCode = 'zh-TW'
            ) translation
            WHERE gs.SummaryStatus = 'ACTIVE'
            AND gs.RecStatus = 'A'
            AND gs.AgentCodeIn = @pAgentCodeIn
            AND gs.RemainingQty > 0
        END
    END

    IF @pRequestType = 'INACTIVE'
    BEGIN
        INSERT INTO #sTmpAgentGiftSummary
        SELECT
            GiftTicketRID = gt.RowID,
            GiftTicketName =ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
            gs.CategoryCode,
            CategoryCodeDesc = categoryDesc.Title,
            GiftTicketCode = gt.Code, -- Temp
            gt.IssueType,
            IssueTypeDesc = ticketIssueTypeDesc.Title,


            RowID = gs.RowID,
            GiftTranNo = '',
            IssuedDT = NULL,
            RedeemedDT = NULL,
            CancelledDT = NULL,
            CancelledRemark = NULL,
            DeletedDT = NULL,
            DeletedRemark = NULL,
            IssuedAccountType = gs.IssuedAccountType,
            IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
            EffectiveDT = gs.EffectiveDT,
            ExpiryDT = gs.ExpiryDT,
            gs.AcquiredSource,
            AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

            gs.IsUnlimited,
            TotalQty = (
                CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
            ),
            gs.UsedQty
        FROM dbo.GiftSummary gs
        INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
        LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
       	LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   	    LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
        OUTER APPLY (
            SELECT TOP 1 * 
            FROM dbo.GiftTicketTranslation gtt
            WHERE gtt.GiftTicketRID = gs.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
        ) translation
        WHERE (gs.SummaryStatus = 'EXPIRED')
        AND gs.AgentCodeIn = @pAgentCodeIn
    END

    IF @pRequestType = 'PENDINGACTIVE'
    BEGIN
        INSERT INTO #sTmpAgentGiftSummary
        SELECT
            GiftTicketRID = gt.RowID,
            GiftTicketName = ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
            gs.CategoryCode,
            CategoryCodeDesc = categoryDesc.Title,
            GiftTicketCode = gt.Code, -- Temp
            gt.IssueType,
            IssueTypeDesc = ticketIssueTypeDesc.Title,


            RowID = gs.RowID,
            GiftTranNo = '',
            IssuedDT = NULL,
            RedeemedDT = NULL,
            CancelledDT = NULL,
            CancelledRemark = NULL,
            DeletedDT = NULL,
            DeletedRemark = NULL,
            IssuedAccountType = gs.IssuedAccountType,
            IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
            EffectiveDT = gs.EffectiveDT,
            ExpiryDT = gs.ExpiryDT,
            gs.AcquiredSource,
            AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

            gs.IsUnlimited,
            TotalQty = (
                CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
            ),
            gs.UsedQty
        FROM dbo.GiftSummary gs 
        INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
        LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
       	LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   	    LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
        OUTER APPLY (
            SELECT TOP 1 * 
            FROM dbo.GiftTicketTranslation gtt
            WHERE gtt.GiftTicketRID = gs.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
        ) translation
        WHERE gs.SummaryStatus = 'PENDING_ACTIVE'
        AND gs.AgentCodeIn = @pAgentCodeIn
    END

    IF @pRequestType = 'DELETED'
    BEGIN
        INSERT INTO #sTmpAgentGiftSummary
        SELECT
            GiftTicketRID = gt.RowID,
            GiftTicketName = ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
            gs.CategoryCode,
            CategoryCodeDesc = categoryDesc.Title,
            GiftTicketCode = gt.Code, -- Temp
            gt.IssueType,
            IssueTypeDesc = ticketIssueTypeDesc.Title,
            RowID = gs.RowID,
            GiftTranNo = gtran.GiftTranNo,
            IssuedDT = gtran.CrtTimestamp,
            RedeemedDT = NULL,
            CancelledDT = NULL,
            CancelledRemark = NULL,
            DeletedDT = deletedHis.LogDT,
            DeletedRemark = deletedHis.Remark,
            IssuedAccountType = gs.IssuedAccountType,
            IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
            EffectiveDT = gs.EffectiveDT,
            ExpiryDT = gs.ExpiryDT,
            gs.AcquiredSource,
            AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

            gs.IsUnlimited,
            TotalQty = (
                CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END
            ),
            gs.UsedQty
        FROM dbo.GiftTran gtran
        INNER JOIN dbo.GiftSummary gs ON gtran.GiftSummaryRID = gs.RowID
        INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
        LEFT JOIN dbo.LookUpItem ticketIssueTypeDesc ON ticketIssueTypeDesc.RecType = 'GIFT_TICKET_ISSUE_TYPE' AND ticketIssueTypeDesc.RecCode = gt.IssueType AND ticketIssueTypeDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
        LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
   	    LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
        OUTER APPLY (
            SELECT TOP 1 * 
            FROM dbo.GiftTicketTranslation gtt
            WHERE gtt.GiftTicketRID = gs.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
        ) translation    
        OUTER APPLY (
            SELECT TOP 1 *
            FROM dbo.GiftTranHistory his
            WHERE his.RecStatus = 'A'
            AND his.RefRID = gtran.RowID
            AND his.GiftStatus = 'DELETED'
        ) deletedHis
        WHERE gtran.GiftStatus = 'DELETED'
        AND gtran.RecStatus = 'A'
        AND gs.AgentCodeIn = @pAgentCodeIn
    END
    
    SELECT * FROM #sTmpAgentGiftSummary
    DROP TABLE IF EXISTS #sTmpAgentGiftSummary
END
GO
