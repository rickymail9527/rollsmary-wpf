SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftTicketLst]
(
	@pFilterJson					NVARCHAR(MAX)	= '[]'				-- 普通Filter Json
)
AS
BEGIN 
	SET NOCOUNT ON;

	DECLARE 
		@sName				NVARCHAR(255)	= N'',
		@sIssueType			VARCHAR(255)	= '',
		@sCategoryCode	    VARCHAR(255)	= '',
		@sAgentCodeIn	    VARCHAR(255)	= '',
		@sRecStatus			CHAR(1)			= '';

	SELECT 
		  @sName = ISNULL(Name, N'')
		, @sIssueType = ISNULL(IssueType, '')
		, @sCategoryCode = ISNULL(CategoryCode, '')
		, @sAgentCodeIn = ISNULL(AgentCodeIn, '')
		, @sRecStatus = ISNULL(RecStatus, '')
	FROM OPENJSON(@pFilterJson) 
	WITH (			 	  
		Name				NVARCHAR(255)		'$.Name', 
		IssueType			VARCHAR(255)		'$.IssueType', 	
		CategoryCode		VARCHAR(255)		'$.CategoryCode',
		AgentCodeIn		    VARCHAR(255)		'$.AgentCodeIn',
		RecStatus			CHAR(1)				'$.RecStatus'
	)

	SELECT
		  gt.RowID
		, gt.CategoryCode
		, ISNULL(category_code.Title, '') AS CategoryCodeDesc
		, gt.IssueType
		, ISNULL(issue_type.Title, '') AS IssueTypeDesc
		, gt.CrtTimestamp
		, gt.UpdDT
		, gtt.Name
		, CrtByCName = ISNULL(crtu.wCName, '')
		, UpdByCName = ISNULL(updu.wCName, '')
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
			INNER JOIN dbo.LookUpItem acct_type
			ON acct_type.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL'
			AND acct_type.RecCode = gtatr.AccountType
			AND LEN(acct_type.RecCode) >= 3 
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
		, gt.RecStatus
		, RecStatusDesc = IIF(gt.RecStatus = 'A', N'有效', N'中止')
    INTO #sTmpResult
	FROM dbo.GiftTicket gt
	INNER JOIN dbo.GiftTicketTranslation gtt
	ON gt.RowID = gtt.GiftTicketRID
	AND gtt.LanguageCode = 'zh-TW'
	LEFT JOIN dbo.LookUpItem category_code
	ON category_code.RecType = 'GIFT_TICKET_CATEGORY_CODE'
	AND category_code.RecCode = gt.CategoryCode
	LEFT JOIN dbo.LookUpItem issue_type
	ON issue_type.RecType = 'GIFT_TICKET_ISSUE_TYPE'
	AND issue_type.RecCode = gt.IssueType
	LEFT JOIN RollsMary.dbo.mUsr crtu
	ON crtu.RowID = gt.CrtBy
	LEFT JOIN RollsMary.dbo.mUsr updu
	ON updu.RowID = gt.UpdBy
	WHERE 
	(
		(@sName = '' OR gtt.Name = @sName)
        AND (@sIssueType = '' OR gt.IssueType = @sIssueType)
        AND	(@sCategoryCode = '' OR gt.CategoryCode = @sCategoryCode)
		AND (@sRecStatus = '' OR gt.RecStatus = @sRecStatus)
	)
	--AND gt.RecStatus = 'A'


    IF @sAgentCodeIn IS NOT NULL AND @sAgentCodeIn <> ''
    BEGIN
        ;WITH cteLineGrp AS (
            SELECT mclg.wLineGrp 
            FROM RollsMary.dbo.mCompanyLineGrp mclg
            WHERE mclg.wLineGrp <> ''
            AND mclg.wExpireYearMth = ''
        )
        SELECT *
        FROM #sTmpResult gt 
        WHERE gt.RowID IN (
            SELECT TOP 1 gtatr.GiftTicketRID
            FROM dbo.GiftTicketAcctTypeRule gtatr
            WHERE gtatr.AccountType = (
                SELECT TOP 1 a.wAccountType FROM RollsMary.dbo.mAgent a
                LEFT JOIN dbo.LookUpItem lookup ON lookup.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND lookup.RecCode = a.wAccountType AND lookup.RecStatus = 'A'
                LEFT JOIN cteLineGrp c
                    ON c.wLineGrp = a.wLineGrp
                LEFT JOIN cteLineGrp cc
                    ON cc.wLineGrp = a.wShareGrp
                WHERE a.wType = 'AGENT'
                AND a.wStatus IN ('A', 'I')
                AND c.wLineGrp IS NULL
                AND cc.wLineGrp IS NULL
                AND a.wAgentLevel >= 3
                
                AND a.wAgentCodeIn = @sAgentCodeIn
            )
            AND gtatr.RecStatus = 'A'
        )
    END
    ELSE
        SELECT *
        FROM #sTmpResult gt

    DROP TABLE IF EXISTS  #sTmpResult
END
GO
