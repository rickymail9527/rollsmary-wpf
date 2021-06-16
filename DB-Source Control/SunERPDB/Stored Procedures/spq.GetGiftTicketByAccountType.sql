SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftTicketByAccountType]
(
	/******    Filters : accountType and categoryCode   *******/
	@pFilterJson	NVARCHAR(MAX) = NULL,
    @pPageSize INT = NULL,
    @pPageNum INT = NULL
)
AS
BEGIN
	SET NOCOUNT ON;

    IF @pPageSize = NULL
    BEGIN
        SET @pPageSize = 50
        SET @pPageNum = 1
    END


    DECLARE
		@sAccountType			VARCHAR(255)	= N'';

	SELECT 
		  @sAccountType = ISNULL(AccountType, N'')
	FROM OPENJSON(@pFilterJson)
	WITH (			 	  
		AccountType			VARCHAR(255)	'$.AccountType'
	);

    SELECT COUNT(*) OVER() AS Totalcount, AccountType.Title as AccountTypeDesc, AccountType.RecCode as AccountType, GiftTicket = ISNULL((
			SELECT
                gtt.Name, gtatr.RowID as RulesRowID, gt.RowID, gtatr.IssueType,
                gtatr.IssueRule, ISNULL(ISNULL(issue_rule_once.Title, issue_rule_period.Title), '') AS IssueRuleDesc,
                gtatr.ReserveRule, ISNULL(reserve_rule.Title, '') AS ReserveRuleDesc,
                gtatr.Qty, gtatr.IsUnlimited
			FROM dbo.GiftTicketAcctTypeRule gtatr
            LEFT JOIN dbo.LookUpItem issue_rule_once
			ON gtatr.IssueType = 'ONE_OFF'
			AND issue_rule_once.RecType = 'GIFT_TICKET_ISSUE_RULE_ONE_OFF'
			AND issue_rule_once.RecCode = gtatr.IssueRule
			LEFT JOIN dbo.LookUpItem issue_rule_period
			ON gtatr.IssueType = 'PERIODICAL'
			AND issue_rule_period.RecType = 'GIFT_TICKET_ISSUE_RULE_PERIOD'
			AND issue_rule_period.RecCode = gtatr.IssueRule
			LEFT JOIN dbo.LookUpItem reserve_rule
			ON reserve_rule.RecType = 'GIFT_TICKET_REVERSE_RULES'
			AND reserve_rule.RecCode = gtatr.ReserveRule
            INNER JOIN dbo.GiftTicket gt ON gtatr.GiftTicketRID = gt.RowID
            INNER JOIN dbo.GiftTicketTranslation gtt
            ON gt.RowID = gtt.GiftTicketRID
            AND gtt.LanguageCode = 'zh-TW'
            WHERE gtatr.AccountType = AccountType.RecCode AND gt.RecStatus = 'A' AND gtatr.RecStatus = 'A'
			FOR JSON PATH
		), '[]') FROM 
    dbo.LookUpItem AccountType
    WHERE AccountType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL'
	AND LEN(AccountType.RecCode) >= 3
    AND AccountType.RecStatus = 'A'
    AND (@sAccountType = '' OR AccountType.RecCode = @sAccountType)
    ORDER BY AccountType.RecCode
    -- OFFSET ((@pPageNum - 1) * @pPageSize) ROWS FETCH NEXT @pPageSize ROWS ONLY


END
GO
