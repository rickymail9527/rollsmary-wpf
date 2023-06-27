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

	-- exec [apiGet].[Finance_GetCompanyList] '','en-GB'

	@pLocation	NVARCHAR(14) = '',
	@pLang		VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sRtn TABLE ( 
		[RowID] bigint, 
		[wCompNo] int, 
		[wCompName] nvarchar(40), 
		[wLocation] varchar(50), 
		[CageName] nvarchar(30), 
		[wCageCodeIn] varchar(14), 
		[CageAddress] nvarchar(2000), 
		[CageDesc] nvarchar(2000), 
		[wCurrCodeAvailable] varchar(50),
		[wIsForGeneral] BIT,
		[wIsForSMS] BIT
	)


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

	INSERT INTO @sRtn
	(
	    RowID,
	    wCompNo,
	    wCompName,
	    wLocation,
	    CageName,
	    wCageCodeIn,
	    CageAddress,
	    CageDesc,
	    wCurrCodeAvailable,
		wIsForGeneral,
	    wIsForSMS
	)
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
		   mc.wCurrCodeAvailable,
		   1 AS wIsRealComp, 
		   1 AS IsForSMS
	FROM RollsMary.dbo.mCompany mc
	INNER JOIN RollsMary.dbo.mCage mc2
		ON mc2.wCompNo = mc.wCompNo
	LEFT JOIN SUNERP.dbo.FinanceAppsCageInfo faci
		ON mc.wCompNo = faci.CompNo
		AND faci.CageCodeIn = mc2.wCageCodeIn
		AND faci.SysStatus = 'A'
		AND faci.Lang = @pLang
	LEFT JOIN @sDefaultFinanceAppsCageInfo sdfaci
		ON sdfaci.CompNo = faci.CompNo
	WHERE (mc.wLocation = @pLocation OR ISNULL(@pLocation,'') = '')
	
	INSERT INTO @sRtn
	(
	    RowID, wCompNo, wCompName, wLocation, CageName,
	    wCageCodeIn, CageAddress, CageDesc, wCurrCodeAvailable, 
		wIsForGeneral, wIsForSMS
	)
	SELECT lul.RecCode, lul.RecCode, lul.Title, '', lul.Title, 
	    '', N'', N'', '', 
		0, 1 
	FROM dbo.LookUpLang lul
	WHERE lul.RecType = 'SF_SMS_OPTION'
		AND lul.Lang = @pLang

	SELECT *
	FROM @sRtn sr

END






GO
