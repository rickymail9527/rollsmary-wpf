SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetCompanyList]
(	
	/*
		Finance App
		1.15 Get Company List 獲取場館列表
	*/

	-- exec [apiGet].[Finance_GetCompanyList] '','zh-TW'

	@pLocation	NVARCHAR(14) = '',
	@pLang		VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDefaultFinanceAppsCageInfo TABLE (
		CompNo INT,
		CageCName NVARCHAR(30),
		CageCAddress NVARCHAR(2000),
		CageCDesc NVARCHAR(2000),
		CageEName NVARCHAR(30),
		CageEAddress NVARCHAR(2000),
		CageEDesc NVARCHAR(2000)
	)
	INSERT INTO @sDefaultFinanceAppsCageInfo
	(
	    CompNo,
	    CageCName,
	    CageCAddress,
	    CageCDesc,
	    CageEName,
	    CageEAddress,
	    CageEDesc
	)
	SELECT faci.CompNo, 
		MAX(IIF(faci.Lang = 'zh-TW', faci.CageName, '')),
		MAX(IIF(faci.Lang = 'zh-TW', CageAddress, '')),
		MAX(IIF(faci.Lang = 'zh-TW', CageDesc, '')),
		MAX(IIF(faci.Lang = 'en-GB', faci.CageName, '')),
		MAX(IIF(faci.Lang = 'en-GB', CageAddress, '')),
		MAX(IIF(faci.Lang = 'en-GB', CageDesc, ''))
	FROM SUNERP.dbo.FinanceAppsCageInfo faci
	WHERE faci.SysStatus = 'A'
	GROUP BY faci.CompNo

	SELECT mc.RowID,
           mc.wCompNo,
		   ISNULL(CASE WHEN (ISNULL(faci.CageName, '') = '' AND @pLang IN ('zh-TW', 'zh-CN')) THEN mc.wCName
				WHEN (faci.CageName IS NULL AND @pLang NOT IN ('zh-TW', 'zh-CN')) THEN mc.wEName
				ELSE faci.CageName
		   END, '') AS wCompName,
           mc.wLocation,
		   ISNULL(CASE WHEN (ISNULL(faci.CageName, '') = '' AND @pLang IN ('zh-TW', 'zh-CN')) THEN sdfaci.CageCName
				WHEN (faci.CageName IS NULL AND @pLang NOT IN ('zh-TW', 'zh-CN')) THEN sdfaci.CageEName
				ELSE faci.CageName
		   END, '') AS CageName,
		   faci.CageCodeIn AS wCageCodeIn,
		   ISNULL(CASE WHEN (ISNULL(faci.CageAddress, '') = '' AND @pLang IN ('zh-TW', 'zh-CN')) THEN sdfaci.CageCAddress
				WHEN (faci.CageAddress IS NULL AND @pLang NOT IN ('zh-TW', 'zh-CN')) THEN sdfaci.CageEAddress
				ELSE faci.CageAddress
		   END, '') AS CageAddress,

		   ISNULL(CASE WHEN (ISNULL(faci.CageDesc, '') = '' AND @pLang IN ('zh-TW', 'zh-CN')) THEN sdfaci.CageCDesc
				WHEN (faci.CageDesc IS NULL AND @pLang NOT IN ('zh-TW', 'zh-CN')) THEN sdfaci.CageEDesc
				ELSE faci.CageDesc
		   END, '') AS CageDesc,
		   mc.wCurrCodeAvailable
	FROM RollsMary.dbo.mCompany mc
	LEFT JOIN SUNERP.dbo.FinanceAppsCageInfo faci
		ON mc.wCompNo = faci.CompNo
		AND faci.SysStatus = 'A'
		AND faci.Lang = @pLang
	LEFT JOIN @sDefaultFinanceAppsCageInfo sdfaci
		ON sdfaci.CompNo = faci.CompNo
	WHERE (mc.wLocation = @pLocation OR ISNULL(@pLocation,'') = '')

END




GO
