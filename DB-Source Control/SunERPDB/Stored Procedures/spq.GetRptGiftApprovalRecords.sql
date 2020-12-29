SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptGiftApprovalRecords]
(

	@pFilterJson NVARCHAR(MAX) = N''
	/*
	Example:
	EXEC  [spq].[GetRptGiftApprovalRecords] @pFilterJson = N'
		{
		"AgentCodeIn": "",
		"AgentIdentityTypes": ["%_CANCEL"],
		"CategoryCodes": ["GIFT", "SERVICE"]
		}
	'
	*/
)
AS
BEGIN 
	SET NOCOUNT ON;

	DECLARE 
		@pAgentCodeIn VARCHAR(14) = '',
		@pAgentIdentityTypes NVARCHAR(MAX) = '[]',
		@pCategoryCodes NVARCHAR(MAX) = '[]',
		@pFmDate      DATETIME2 = NULL,
		@pToDate      DATETIME2 = NULL;

	SELECT 
		  @pAgentCodeIn = ISNULL(AgentCodeIn, '')
		, @pAgentIdentityTypes = ISNULL(AgentIdentityTypes, N'[]')
		, @pCategoryCodes = ISNULL(CategoryCodes, N'[]')
		, @pFmDate = FmDate
		, @pToDate = ToDate
	FROM    
			OPENJSON(@pFilterJson)	
	WITH (
		AgentCodeIn			VARCHAR(255)	'$.AgentCodeIn',
		AgentIdentityTypes	NVARCHAR(MAX)	'$.AgentIdentityTypes' AS JSON,
		CategoryCodes		NVARCHAR(MAX)	'$.CategoryCodes' AS JSON,
		FmDate				DATETIME2		'$.FmDate',
		ToDate				DATETIME2		'$.ToDate'
	)

	SELECT 
		AgentIdentityType = ait.Value
	INTO #tmp_AgentIdentityTypes
	FROM    
			OPENJSON(@pAgentIdentityTypes)	ait


	SELECT 
		CategoryCode = cc.Value
	INTO #tmp_CategoryCodes
	FROM    
			OPENJSON(@pCategoryCodes)	cc


	-- Display 
	DECLARE @sSymbol NVARCHAR(50) = N'→',
			@sGift NVARCHAR(50) = N'禮遇',
			@sService NVARCHAR(50) = N'服務';



	CREATE TABLE #temp_DataSet (
		AgentCode NVARCHAR(200),
		AgentCodeIn VARCHAR(200),
		IssueDT DATETIME2,
		CategoryType NVARCHAR(50),
		ApprovalAction NVARCHAR(200),
		ApprovedBy NVARCHAR(200)
	);

	INSERT INTO #temp_DataSet
	SELECT 
		  ma.wAgentCode_Display
		, ma.wAgentCodeIn
		, gfl.CrtTimestamp
		, IIF(gfl.Category = 'GIFT', @sGift, @sService)
		, CONCAT(from_gift_freeze_status.Title, N' ', @sSymbol, N' ', gift_freeze_status.Title)
		, ISNULL(mu.wCName, '')
	FROM SUNERP.dbo.GiftFreezeLog gfl
	INNER JOIN RollsMary.dbo.mAgent ma
	ON ma.wAgentCodeIn = gfl.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
	ON mu.RowID = gfl.UpdBy
	LEFT JOIN dbo.LookUpItem gift_freeze_status
	ON gift_freeze_status.RecType = 'GIFT_FREEZE_STATUS'
	AND gfl.FreezeType LIKE gift_freeze_status.RecCode
	LEFT JOIN dbo.LookUpItem from_gift_freeze_status
	ON from_gift_freeze_status.RecType = 'GIFT_FREEZE_STATUS'
	AND gfl.FromFreezeType LIKE from_gift_freeze_status.RecCode
	WHERE  (@pAgentCodeIn = '' OR ma.wAgentCodeIn = @pAgentCodeIn)
	AND ( 
		(SELECT COUNT(*) FROM #tmp_AgentIdentityTypes) = 0
	OR	EXISTS (
			SELECT 1
			FROM #tmp_AgentIdentityTypes
			WHERE gfl.FromFreezeType LIKE AgentIdentityType
			OR gfl.FreezeType LIKE AgentIdentityType
		)
	)
	AND ( 
		(SELECT COUNT(*) FROM #tmp_CategoryCodes) = 0
	OR	EXISTS (
			SELECT 1
			FROM #tmp_CategoryCodes
			WHERE CategoryCode = ''
			OR CategoryCode = gfl.Category
		)
	)
	AND (@pFmDate IS NULL OR @pFmDate <=  gfl.CrtTimestamp)
	AND (@pToDate IS NULL OR @pToDate >  gfl.CrtTimestamp)


	SELECT 
		  AgentCode
		, IssueDT
		, CategoryType
		, ApprovalAction
		, ApprovedBy
	FROM #temp_DataSet
	ORDER BY AgentCodeIn, IssueDT;

	DROP TABLE IF EXISTS #temp_DataSet;
	DROP TABLE IF EXISTS #tmp_AgentIdentityTypes;
	DROP TABLE IF EXISTS #tmp_CategoryCodes;

END
GO
