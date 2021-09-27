SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftUserRoleByRecCode]
(
	@pFilterJson					NVARCHAR(MAX)	= '[]'				-- 普通Filter Json
)
AS
BEGIN 
	SET NOCOUNT ON;

	DECLARE
		@sUserRole			VARCHAR(255)	= N'',
		@sName				NVARCHAR(255)	= N'';

	SELECT 
		  @sUserRole = ISNULL(UserRole, N'')
		, @sName = ISNULL(Name, '')
	FROM OPENJSON(@pFilterJson) 
	WITH (			 	  
		UserRole			VARCHAR(255)	'$.UserRole',
		Name				NVARCHAR(255)	'$.Name'
	);
	SELECT
		  gtur.UserRole
		, ISNULL(category_code.Title, '') AS UserRoleDesc
		, ISNULL(gtt.Name, '') GiftTicketName
		, gt.CategoryCode
		, ISNULL(category_code.Title, '') AS CategoryCodeDesc
		, gt.IssueType
		, ISNULL(issue_type.Title, '') AS IssueTypeDesc
		, IconData = icon.FileData
		, IconName = ISNULL(icon.DocName, '')
		, IconExt = ISNULL(icon.DocExt, '')
	FROM dbo.GiftTicket gt
	INNER JOIN dbo.GiftTicketUserRole gtur
	ON gt.RowID = gtur.GiftTicketRID
	AND gtur.RecStatus = 'A'
	INNER JOIN dbo.LookUpItem user_role
	ON	user_role.RecType = 'GIFT_TICKET_USER_ROLE'
	AND gtur.UserRole = user_role.RecCode
	AND gt.RecStatus = 'A'
	INNER JOIN dbo.GiftTicketTranslation gtt
	ON gt.RowID = gtt.GiftTicketRID
	AND gtt.LanguageCode = 'zh-TW'
	AND gtt.RecStatus = 'A'
	LEFT JOIN dbo.LookUpItem category_code
	ON category_code.RecType = 'GIFT_TICKET_CATEGORY_CODE'
	AND category_code.RecCode = gt.CategoryCode
	LEFT JOIN dbo.LookUpItem issue_type
	ON issue_type.RecType = 'GIFT_TICKET_ISSUE_TYPE'
	AND issue_type.RecCode = gt.IssueType
	LEFT JOIN SUNERP_Doc.dbo.Document icon
	ON icon.RefTable = 'GiftTicket'
	AND icon.DocType = 'ICON'
	AND icon.RefRID = gt.RowID
	AND icon.RecStatus = 'A'
	WHERE (
		(@sUserRole = '' OR gtur.UserRole = @sUserRole)
	AND	(@sName = '' OR gtt.Name = @sName)
	)
	AND gt.RecStatus = 'A';

END
GO
