SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFilterSettingList]
(
	/*
		*** Search Panel ***
		係FilterSet入面拎Setting
		如果係ListBox / ComboBox等, 要係Table拎Data, 就另外再做 ... 砌做Json放入SourceData
		React睇返唔同ParamType去砌個Search Panel
		LangCode唔Set, 當出中文

		*** LangCode暫時放住先, 遲下先有用


		exec [spq].[GetFilterSettingList] 'CREDITCONTROL', ''
	*/
	@pFilterCode			VARCHAR(30) = '',
	@pLangCode				VARCHAR(10) = ''
)
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE
		@sFilterCode			VARCHAR(30),
		@sLangCode				VARCHAR(10)

	/*
		DECLARE @sResult TABLE (
			FilterCode		VARCHAR(50), 
			SeqNo			INT, 
			ParamData		VARCHAR(200), 
			ParamType		VARCHAR(100), 
			DataType		VARCHAR(30), 
			FilterDesc		NVARCHAR(500), 
			DisplayName		NVARCHAR(100),
			RefSourceCode	VARCHAR(100), 
			SourceData		NVARCHAR(MAX),
			HasCustomOption CHAR(1), 
			IsAdvanced		CHAR(1),
			CanNegative		CHAR(1)
		)
	--*/

	SELECT 
		@sFilterCode = @pFilterCode,
		@sLangCode = @pLangCode

	IF ISNULL(@sLangCode, '') = ''
	BEGIN
		SET @sLangCode = 'zh-TW'
	END

	CREATE TABLE #sFilterSet (
		RowID			INT,
		FilterCode		VARCHAR(50), 
		SeqNo			INT, 
		ParamData		VARCHAR(200), 
		ParamType		VARCHAR(100), 
		DataType		VARCHAR(30), 
		FilterDesc		NVARCHAR(500), 
		DisplayName		NVARCHAR(100),
		RefSource		VARCHAR(100), 
		RefSourceCode	VARCHAR(100), 
		SourceData		NVARCHAR(MAX),
		HasAllOption	CHAR(1), 
		HasCustomOption CHAR(1), 
		IsAdvanced		CHAR(1),
		CanNegative		CHAR(1)
	)

	CREATE TABLE #sSourceDataList (
		RefSourceCode	VARCHAR(100), 
		SourceData		NVARCHAR(MAX)
	)

	INSERT INTO #sFilterSet
	(
	    RowID,
	    FilterCode,
	    SeqNo,
	    ParamData,
	    ParamType,
	    DataType,
	    FilterDesc,
	    DisplayName,
	    RefSource,
	    RefSourceCode,
	    SourceData,
	    HasAllOption,
	    HasCustomOption,
	    IsAdvanced,
		CanNegative
	)
	SELECT 
		fs.RowID,
        fs.FilterCode,
        fs.SeqNo,
        fs.ParamData,
        fs.ParamType,
        fs.DataType,
        fs.FilterDesc,
        fs.DisplayName,
        fs.RefSource,
        fs.RefSourceCode,
		'',
        fs.HasAllOption,
        fs.HasCustomOption,
        fs.IsAdvanced,
		CanNegative
	FROM dbo.FilterSet fs
	WHERE 
		fs.FilterCode = @sFilterCode
		AND fs.RecStatus = 'A'

	IF (SELECT COUNT(*) FROM #sFilterSet sfs WHERE sfs.RefSource = 'LookUpItem') > 0
	BEGIN
		-- 係LookUpItem拎Option, 再轉做Json
		;WITH cteLookupValue AS (
			SELECT 
				DISTINCT
				lui.RecType, 
				lui.RecCode AS RecKey, 
				lui.Title AS RecTitle, 
				lui.SeqNo
			FROM #sFilterSet sfs
			INNER JOIN dbo.LookUpItem lui
				ON sfs.RefSourceCode = lui.RecType
			WHERE 
				sfs.RefSource = 'LookUpItem'

			UNION ALL
    
			SELECT 
				DISTINCT
				sfs.RefSourceCode AS RecType,
				lui.RecCode AS RecKey, 
				lui.Title AS RecTitle, 
				0 AS SeqNo
			FROM #sFilterSet sfs, dbo.LookUpItem lui
			WHERE 
				sfs.RefSource = 'LookUpItem'
				AND lui.RecType = 'FILTER_ALL'
				AND sfs.HasAllOption = 'Y'
		)
		INSERT INTO #sSourceDataList
		(
			RefSourceCode,
			SourceData
		)
		SELECT 
			clv.RecType AS RefSourceCode,
			(SELECT clv2.RecKey, clv2.RecTitle FROM cteLookupValue clv2 WHERE clv2.RecType = clv.RecType ORDER BY clv2.RecType, clv2.SeqNo FOR JSON AUTO) AS SourceData
		FROM cteLookupValue clv
		GROUP BY clv.RecType
	END

	IF (SELECT COUNT(*) FROM #sFilterSet sfs WHERE sfs.ParamType = 'UC_CREDITTEAM') > 0
	BEGIN
		;WITH cteCreditTeam AS (
			SELECT 
				DISTINCT
				'UC_CREDITTEAM' AS ParamType,
				lui.RecCode AS RecKey, 
				lui.Title AS RecTitle, 
				-1 AS SeqNo
			FROM #sFilterSet sfs, dbo.LookUpItem lui
			WHERE 
				sfs.RefSource = 'LookUpItem'
				AND lui.RecType = 'FILTER_ALL'
				AND sfs.HasAllOption = 'Y'

			UNION ALL

			SELECT
				'UC_CREDITTEAM' AS ParamType,
				'N' AS RecKey,
				N'沒有跟進人' AS RecTitle,
				0 AS SeqNo

			UNION ALL
            
			SELECT 
				DISTINCT
				'UC_CREDITTEAM' AS ParamType,
				CAST(mu.RowID AS VARCHAR(14)) AS RecKey,
				mu.wCName AS RecTitle,
				1 AS SeqNo
			FROM dbo.CreditTeam ct
			INNER JOIN dbo.CreditTeamMember ctm
				ON ct.RowID = ctm.TeamRID
			INNER JOIN RollsMary.dbo.mUsr mu
				ON mu.RowID = ctm.UserRID
			WHERE
				ct.RecStatus = 'A'
		)		
		UPDATE sfs
		SET sfs.SourceData = (SELECT clv2.RecKey, clv2.RecTitle FROM cteCreditTeam clv2 ORDER BY clv2.SeqNo FOR JSON AUTO)
		FROM cteCreditTeam clv
		INNER JOIN #sFilterSet sfs
			ON sfs.ParamType = clv.ParamType
	END

	IF (SELECT COUNT(*) FROM #sFilterSet sfs WHERE sfs.ParamType = 'UC_CURRLIST') > 0
	BEGIN
		;WITH cteCreditTeam AS (
			SELECT 
				DISTINCT
				'UC_CURRLIST' AS ParamType,
				mc.wCurrCode AS RecKey, 
				mc.wCName AS RecTitle, 
				ROW_NUMBER() OVER (ORDER BY mc.RowID) AS SeqNo
			FROM RollsMary.dbo.mCurrency mc
		)		
		UPDATE sfs
		SET sfs.SourceData = (SELECT clv2.RecKey, clv2.RecTitle FROM cteCreditTeam clv2 ORDER BY clv2.SeqNo FOR JSON AUTO)
		FROM cteCreditTeam clv
		INNER JOIN #sFilterSet sfs
			ON sfs.ParamType = clv.ParamType
	END

	-- Update返SourceData
	UPDATE sfs SET sfs.SourceData = ssdl.SourceData
	FROM #sFilterSet sfs
	INNER JOIN #sSourceDataList ssdl
		ON ssdl.RefSourceCode = sfs.RefSourceCode

	-- Output Result
	SELECT 
        sfs.FilterCode,
        sfs.SeqNo,
        sfs.ParamData,
        sfs.ParamType,
        sfs.DataType,
        sfs.FilterDesc,
        sfs.DisplayName,
        sfs.RefSourceCode,
        sfs.SourceData,
        sfs.HasCustomOption,
        sfs.IsAdvanced,
		sfs.CanNegative
	FROM #sFilterSet sfs
	ORDER BY sfs.SeqNo


	IF object_id('tempdb..#sFilterSet') IS NOT NULL
		DROP TABLE #sFilterSet

	IF object_id('tempdb..#sSourceDataList') IS NOT NULL
		DROP TABLE #sSourceDataList
END 

GO
