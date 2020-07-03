SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditLabelHistoryList]
(
	/*
		壞帳戶口紀錄List
		exec [spq].[GetCreditLabelHistoryList]
		@pFilterJson = N'
		{
			"AgentCodeIn": "",
			"LabelCode": "",
			"DateTimeStart":null,
			"DateTimeEnd":null
		}'
	*/
	@pFilterJson					NVARCHAR(MAX)	= ''					-- 普通Filter Json
)
AS
BEGIN 
	SET NOCOUNT ON;

	/*
		DECLARE @RtnResult TABLE  (
			AgentCodeIn				VARCHAR(14),
			AgentCodeDisplay		NVARCHAR(30),
			AgentName				NVARCHAR(100),
			RecStatus				VARCHAR(1),			
			LabelTitle				NVARCHAR(100),
			UpdDT					DATETIME2(7),
			UpdBy					BIGINT,
			UpdByName				NVARCHAR(30)
		)
	--*/

	DECLARE
		@sFilterJson					NVARCHAR(MAX)	= ISNULL(@pFilterJson, ''),		-- Filter
		
		-- Filter
		@sAgentCodeIn					VARCHAR(14) = '',		-- 戶口號碼		
		@sLabelCode						VARCHAR(30) = '',		-- 標籤
		@sDateTimeStart					DATETIME2(7) = NULL,
		@sDateTimeEnd					DATETIME2(7) = NULL


	IF (@sFilterJson <> '') BEGIN
		SELECT
			@sAgentCodeIn = ISNULL(AgentCodeIn, ''),
			@sLabelCode = ISNULL(LabelCode, ''),
			@sDateTimeStart = DateTimeStart,
			@sDateTimeEnd = DateTimeEnd
		FROM OPENJSON(@sFilterJson) 
		WITH (
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 			
			LabelCode				VARCHAR(30)		'$.LabelCode',
			DateTimeStart			DATETIME2(7)	'$.DateTimeStart',
			DateTimeEnd				DATETIME2(7)	'$.DateTimeEnd'
		);
	END

	SELECT
		alsl.AgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay,
		ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE ' (' + ISNULL(ma.wNickName, '') + ')' END AS AgentName,
		alsl.RecStatus,
		ll.LabelTitle,
		alsl.UpdDT,
		alsl.UpdBy,
		ISNULL(mu.wCName, '') AS UpdByName
	FROM dbo.AgentLabelSnapshot_Log alsl
	INNER JOIN dbo.LabelLang ll
		ON ll.LabelCode = alsl.LabelCode
		AND ll.Lang = 'zh-TW'
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = alsl.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = alsl.UpdBy
	WHERE 
		alsl.LabelCode IN ('BLACKLIST', 'SUGGESTBADDEBT', 'CREDITBADDEBT')
		AND (@sAgentCodeIn = '' OR alsl.AgentCodeIn = @sAgentCodeIn)
		AND (@sLabelCode = '' OR alsl.LabelCode = @sLabelCode)
		AND 
			((@sDateTimeStart IS NULL AND @sDateTimeEnd IS NULL)
			OR alsl.UpdDT BETWEEN @sDateTimeStart AND @sDateTimeEnd)
	ORDER BY alsl.UpdDT DESC
END
GO
