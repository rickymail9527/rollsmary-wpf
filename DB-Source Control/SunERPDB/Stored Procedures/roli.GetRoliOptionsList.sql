SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetRoliOptionsList]
/*
	Description:
	************
	This SP is used to integrate most of the options lists needed for Rolipad V2 project.
	special handling of Result Set structure is done in Go codes. Note that this SP only returns a
	semi-structured result set

	related option fields in Rolipad V2:
	申請類型
	稱呼
	主語言
	文字訊息
	省
	市
	縣
	種類* 
	國藉
	護照/旅遊證件
	聯系方式
	短訊電話
	賬房授權
	消費授權
	新增電話號碼 (CountryCode)
	職業 -- added on 05/10/2020
	資金來源 -- added on 05/10/2020

	Remarks: 
	********

	For locations list, there's no need for Frontend to sort by OptionType, seqNo
	
	Example Execution:
	******************
		EXEC [SUNERP].[roli].[GetRoliOptionsList]
	*/
    
AS
BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		RefRID				BIGINT, -- added on 19/07/2019
		OptionType			VARCHAR(20), 
		OptionCode			VARCHAR(30), 
		Title				NVARCHAR(50), 
		EName				VARCHAR(100),
		ExtCode				VARCHAR(10), -- [wDialCode] to be casted to varchar(10)
		RecType				VARCHAR(10), 
		SeqNo				INT
	);

	*/
    CREATE TABLE #sOptionsList (
		RowID				BIGINT, 
		RefRID				BIGINT, -- added on 19/07/2019
		OptionType			VARCHAR(20), -- wType in RollsMary.dbo.mLookUp
		OptionCode			VARCHAR(30), -- wCode in RollsMary.dbo.mLookUp ,  wCountryCode in RollsMary.dbo.mCountry
		Title				NVARCHAR(50), -- wTitle in RollsMary.dbo.mLookUp ,  wCName in RollsMary.dbo.mCountry
		EName				VARCHAR(100),
		ExtCode				VARCHAR(10), -- [wDialCode] to be casted to varchar(10)
		RecType				VARCHAR(10), -- Default, Others (new column)
		SeqNo				INT
	)


	-- 1.  INSERT all lists from RollsMary.dbo.mLookUp

	INSERT INTO #sOptionsList 
	(
		RowID,
		RefRID, -- added on 19/07/2019
		OptionType,
		OptionCode,
		Title,
		EName,
		ExtCode,
		RecType,
		SeqNo
	) 
	 SELECT 
	 lui.RowID,
	 0 AS RefID, -- added on 19/07/2019
     lui.RecType AS OptionType,
     lui.RecCode AS OptionCode,
     lui.Title,
	 '' AS EName,
	 '' AS ExtCode,
	 'Default' AS RecType,
	 lui.SeqNo
	 FROM dbo.LookUpItem lui -- updated on 31/12/2019
	 WHERE
	 lui.RecType  IN ('ACCT_APPTYPE','ACCT_TITLE','ACCT_SPOKEN','ACCT_WRITTEN','ACCT_AUTHTYPE','ACCT_PASSPTTYPE','ACCT_COMMU','ACCT_SMSTELTYPE','AG_AUTH_ACCESS','ROLI_PROFESSION','ROLI_SOURCE_OF_FUND')
	 AND
	 lui.RecStatus = 'A'


	-- added on 13/03/2020
	;WITH cteUsrSMSGroup AS (
		SELECT 
		sms.wSMSGrp 
		FROM RollsMary.dbo.mUsrSMSGroup sms 
		WHERE 
		sms.wType = 'AGENT' 
		AND
		sms.wSMSGrp <> 'SMS_GRP_TELEBET' 
		AND
        sms.wSMSGrp <> 'SMS_GRP_BOOKING'
		GROUP BY sms.wSMSGrp
	)
	INSERT INTO #sOptionsList 
	(
		RowID,
		RefRID, -- added on 19/07/2019
		OptionType,
		OptionCode,
		Title,
		EName,
		ExtCode,
		RecType,
		SeqNo
	) 
	SELECT 
		ISNULL(lui.RowID ,0) AS RowID,
		0 AS RefID, 
		'ACCT_SMSTELGROUP' AS OptionType,
		cusg.wSMSGrp AS OptionCode,
		ISNULL(lui.Title, N'') AS Title,
		'' AS EName,
		'' AS ExtCode,
		'Default' AS RecType,
		ISNULL(lui.SeqNo, 999)
	FROM cteUsrSMSGroup cusg
	LEFT JOIN dbo.LookUpItem lui
	ON cusg.wSMSGrp = lui.RecCode AND lui.RecType = 'ACCT_SMSTELTYPE' AND lui.RecStatus = 'A'

	 


	-- 2. INSERT PROVINCE/CITY/COUNTY list from RollsMary.dbo.mCountry

	;WITH cteCountryDetial AS (
		SELECT 
			mcd.RowID,
			mcd.wRefRID,
			CASE 
				WHEN mcd.wlevel = 1 THEN 'PROVI'
				WHEN mcd.wLevel = 2 THEN 'CITY'
				ELSE 'COUNTY' 
			END AS OptionType,
			mcd.wCountryDtlCode AS OptionCode,
			mcd.wCName + mcd.wCSuffix AS Title,
			mcd.wEName AS EName,
			'Default' AS RecType
			-- seqNo not necessary
		FROM 
			RollsMary.dbo.mCountryDtl mcd
		WHERE 
			wlevel IN (1,2,3)
	), cteCountryDetialWithRID AS(
		SELECT
		ROW_NUMBER() OVER(PARTITION BY ccd.OptionType ORDER BY ccd.RowID, ccd.wRefRID) AS RowNum, -- this order by follows the exact order in RollsMary.[spq].[GetAddressList] 
		ccd.RowID,
		ccd.wRefRID, -- added on 19/07/2019
		ccd.OptionType,
		ccd.OptionCode,
		ccd.Title,
		ccd.EName,
		ccd.RecType
		-- seqNo not necessary
		FROM cteCountryDetial ccd
	)
	INSERT INTO #sOptionsList 
	(
		RowID,
		RefRID, -- added on 19/07/2019
		OptionType,
		OptionCode,
		Title,
		EName,
		ExtCode,
		RecType,
		SeqNo
	) 
	SELECT 
		ccdwr.RowID,
		ccdwr.wRefRID AS RefRID, -- added on 19/07/2019
		ccdwr.OptionType,
		ccdwr.OptionCode,
		ccdwr.Title,
		ccdwr.EName,
		'' AS ExtCode,
		ccdwr.RecType,
		ccdwr.RowNum AS SeqNo
	FROM 
		cteCountryDetialWithRID ccdwr


	-- 3. Nationality List from RollsMary.dbo.mCountry
	-- use Row_num() to generate seqNo
	;WITH cteOptionsList AS (
		SELECT 
		ROW_NUMBER() OVER(ORDER BY wSeqNo) AS RowNum,
		mc.RowID,
		'NATIONALITY' AS OptionType,
		mc.wCountryCode AS OptionCode,
		mc.wCName AS Title,
		mc.wEName AS EName,
		CASE WHEN wSeqNo IN (0,1,2) THEN 'Default' 
			ELSE 'Others' END AS RecType,
		mc.wSeqNo AS SeqNo
		FROM RollsMary.dbo.mCountry mc
			
	)
	INSERT INTO #sOptionsList 
	(
		RowID,
		RefRID, -- added on 19/07/2019
		OptionType,
		OptionCode,
		Title,
		EName,
		ExtCode,
		RecType,
		SeqNo
	) 
	SELECT 
		col.RowID,
		0 AS RefRID, -- added on 19/07/2019
		col.OptionType,
		col.OptionCode,
		col.Title,
		col.EName,
		'' AS ExtCode,
		col.RecType,
		col.RowNum AS SeqNo
	FROM 
		cteOptionsList col

	-- 4. insert mobile countrycodes
	
	
	INSERT INTO #sOptionsList 
	(
		RowID,
		RefRID,
		OptionType,
		OptionCode,
		Title,
		EName,
		ExtCode,
		RecType,
		SeqNo
	) 
	SELECT
    mc.RowID,
	0 AS RefRID, -- added on 19/07/2019
	'COUNTRY_CODE' AS OptionType,
	mc.wCountryCode AS OptionCode,
	mc.wCName AS Title,
	mc.wEName AS EName,
	CAST(mc.wDialCode AS varchar(10)) AS ExtCode,
	'Default' AS RecType,
	-- OP#38487 [Rolipad] 區號排序按特定, 先按順序放以下，然後其餘沒有提定的再放最後
	CASE 
		WHEN mc.wDialCode = 86 THEN 1 
		WHEN mc.wDialCode = 853 THEN 2
		WHEN mc.wDialCode = 63 THEN 3
		WHEN mc.wDialCode = 852 THEN 4
		WHEN mc.wDialCode = 82 THEN 5
		WHEN mc.wDialCode = 855 THEN 6
		WHEN mc.wDialCode = 886 THEN 7
		WHEN mc.wDialCode = 60 THEN 8
		WHEN mc.wDialCode = 84 THEN 9
		WHEN mc.wDialCode = 65 THEN 10
		WHEN mc.wDialCode = 66 THEN 11
		ELSE 
			11 + mc.wSeqNo
	END AS SeqNo
	FROM RollsMary.dbo.mCountry mc


	-- Last Step, RETURN RESULT SETS
	SELECT	
		RowID,
		RefRID,
        OptionType,
        OptionCode,
        Title,
        EName,
		ExtCode,
        RecType,
        SeqNo 
	FROM #sOptionsList
	ORDER BY OptionType, SeqNo, RowID


	IF OBJECT_ID('tempdb..#sOptionsList') IS NOT NULL 
	DROP TABLE #sOptionsList

END
GO
