SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftUserRoleLst]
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
	)

	SELECT 
		  RecCode AS UserRole
		, Title AS UserRoleDesc
	INTO #tmp_UserRole
	FROM dbo.LookUpItem
	WHERE RecType = 'GIFT_TICKET_USER_ROLE'
	AND RecStatus = 'A'

	SELECT
		  tmp_ur.UserRole
		, tmp_ur.UserRoleDesc
		, GiftTicketCnt = (
			SELECT COUNT(*)
			FROM dbo.GiftTicket gt
			INNER JOIN GiftTicketUserRole gtur
			ON gt.RowID = gtur.GiftTicketRID
			AND gtur.RecStatus = 'A'
			INNER JOIN dbo.GiftTicketTranslation gtt
			ON gt.RowID = gtt.GiftTicketRID
			AND　gtt.LanguageCode = 'zh-TW'
			AND gtt.RecStatus = 'A'
			WHERE gt.RecStatus = 'A'
			AND gtur.UserRole = tmp_ur.UserRole
			AND (@sName = '' OR gtt.Name = @sName)
		)
	FROM #tmp_UserRole tmp_ur
	WHERE 
	(@sUserRole = '' OR tmp_ur.UserRole = @sUserRole);

	DROP TABLE IF EXISTS #tmp_UserRole;
END
GO
