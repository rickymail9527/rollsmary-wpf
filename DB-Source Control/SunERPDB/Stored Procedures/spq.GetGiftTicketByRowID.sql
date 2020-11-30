SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftTicketByRowID]
(
	@pFilterJson					NVARCHAR(MAX)	= '[]'				-- 普通Filter Json
)
AS
BEGIN 
	SET NOCOUNT ON;

	SELECT 
		  *
	INTO #ds_FilterJson
	FROM OPENJSON(@pFilterJson) 
	WITH (			 	  
		RowID				BIGINT		'$.RowID'
	)

	DECLARE @sFilterCnt INT = (SELECT COUNT(*) FROM #ds_FilterJson);

	SELECT
		  gt.RowID
		, gt.CategoryCode
		, ISNULL(category_code.Title, '') AS CategoryCodeDesc
		, gt.IssueType
		, ISNULL(issue_type.Title, '') AS IssueTypeDesc
		, ImageData = img.FileData
		, ImageName = ISNULL(img.DocName, '')
		, ImageExt = ISNULL(img.DocExt, '')
		, IconData = icon.FileData
		, IconName = ISNULL(icon.DocName, '')
		, IconExt = ISNULL(icon.DocExt, '')
		, AgentRules = ISNULL((
			SELECT
				  gtatr.RowID
				, gtatr.AccountType
				, ISNULL(acct_type.Title, '') AS AccountTypeDesc
				, gtatr.IssueRule
				, ISNULL(ISNULL(issue_rule_once.Title, issue_rule_period.Title), '') AS IssueRuleDesc
				, gtatr.ReserveRule
				, ISNULL(reserve_rule.Title, '') AS ReserveRuleDesc
				, gtatr.Qty
                , gtatr.IsUnlimited
			FROM dbo.GiftTicketAcctTypeRule gtatr
			LEFT JOIN dbo.LookUpItem acct_type
			ON acct_type.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL'
			AND acct_type.RecCode = gtatr.AccountType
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
			WHERE gt.RowID = gtatr.GiftTicketRID
			AND gtatr.RecStatus = 'A'
			FOR JSON PATH
		), '[]')
		, Translation = ISNULL((
			SELECT
				  gtt.RowID
				, gtt.Name
				, gtt.Content
				, gtt.TermAndCondition
				, gtt.LanguageCode
			FROM dbo.GiftTicketTranslation gtt
			WHERE gt.RowID = gtt.GiftTicketRID
			AND gtt.RecStatus = 'A'
			FOR JSON PATH
		), '[]')
		, UserRoles = ISNULL((
			SELECT
				  gtur.RowID
				, gtur.UserRole
				, ISNULL(user_role.Title, '') AS UserRoleDesc
			FROM dbo.GiftTicketUserRole gtur
			LEFT JOIN dbo.LookUpItem user_role
			ON user_role.RecType = 'GIFT_TICKET_USER_ROLE'
			AND user_role.RecCode = gtur.UserRole
			WHERE gt.RowID = gtur.GiftTicketRID
			AND gtur.RecStatus = 'A'
			FOR JSON PATH
		), '[]')
		, gt.RecStatus
	    , RecStatusDesc = IIF(gt.RecStatus = 'A', N'有效', N'中止')
	FROM dbo.GiftTicket gt
	LEFT JOIN dbo.LookUpItem category_code
	ON category_code.RecType = 'GIFT_TICKET_CATEGORY_CODE'
	AND category_code.RecCode = gt.CategoryCode
	LEFT JOIN dbo.LookUpItem issue_type
	ON issue_type.RecType = 'GIFT_TICKET_ISSUE_TYPE'
	AND issue_type.RecCode = gt.IssueType
	LEFT JOIN SUNERP_Doc.dbo.Document img
	ON img.RefTable = 'GiftTicket'
	AND img.DocType = 'PHOTO'
	AND img.RefRID = gt.RowID
	AND img.RecStatus = 'A'
	LEFT JOIN SUNERP_Doc.dbo.Document icon
	ON icon.RefTable = 'GiftTicket'
	AND icon.DocType = 'ICON'
	AND icon.RefRID = gt.RowID
	AND icon.RecStatus = 'A'
	WHERE (
		@sFilterCnt = 0
	OR	EXISTS
		(
			SELECT 1 
			FROM #ds_FilterJson tmp
			WHERE gt.RowID = tmp.RowID
		)
	)

	DROP TABLE IF EXISTS #ds_FilterJson;
END
GO
