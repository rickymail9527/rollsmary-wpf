SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetAgentLabel]
	@pXML			XML	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	 --EXEC spq.GetAgentLabel @pXML = N'<DataSet><Record AgentCodeIn="1000010180"></Record><Record AgentCodeIn="1000048719"></Record><Record AgentCodeIn="1000048718"></Record><Record AgentCodeIn="1000048634"></Record><Record AgentCodeIn="1000048634"></Record></DataSet>' -- xml

	DECLARE 
		@sXML			XML		= @pXML,
		@sNow			DATE	= dbo.fnUTC8Now(),
		@sAgentCodeIn	VARCHAR(14)
 

 

	/*
	DECLARE @sResult TABLE (
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(20),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15),
	)
	--*/
	
	DECLARE @vDataSet_XML TABLE(
        AgentCodeIn				VARCHAR(14)
    );

	

	CREATE TABLE #sDataLabelList (
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(100),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15)
	)

	CREATE TABLE #sTmpDataList (
		AgentCodeIn			VARCHAR(14),
		LabelCodeDisplay	VARCHAR(150),
	)

	CREATE TABLE #sAgentLst (
		AgentCodeIn			VARCHAR(14),
		AccountType			VARCHAR(10),
		-- AgentType			VARCHAR(15), --removed on 13/01/2020
		StoreCashChip		NUMERIC(22, 4),
		CapitalAmt			NUMERIC(22, 4),
		MthInterestAmt		NUMERIC(22, 4),
		CreateDate			DATETIME2(7),
		AgentStatus			CHAR(1)
	)

	CREATE TABLE #sAgentLabel (
		AgentCodeIn				VARCHAR(14),
		IsNewAgentCode			VARCHAR(20),
		-- AgentTypeCode			VARCHAR(20), --removed on 13/01/2020
		IsStarCode				VARCHAR(20),
		IsHighlyValuedCode		VARCHAR(20),
		IsMthInterestCode		VARCHAR(20),
		IsCapitalCode			VARCHAR(20),
		IsStoreCashChipCode		VARCHAR(20),
		FreezeGiftCode			VARCHAR(20), -- added on 13/01/2020
		IsCFInactive			VARCHAR(20), -- added on 26/01/2021
		IsCFNonStandard			VARCHAR(20), -- added on 26/01/2021
		IsInactive				VARCHAR(20),-- added on 26/01/2021
		AccountTitleCode		VARCHAR(50),
	)

	CREATE TABLE #sAgentRollLabelLst (
		AgentCodeIn			VARCHAR(14),
		IsHighlyValued		CHAR(1),
		IsStar				CHAR(1),
		IsCFInactive		CHAR(1),
		IsCFNonStandard		CHAR(1),
		IsInactive			CHAR(1),
	)

	CREATE TABLE #sHighDepositAgentList (
		AgentCodeIn				VARCHAR(14),
		StoreCashChip			NUMERIC(18,4),
		MthInterestAmt			NUMERIC(18,4),
		HoldChipAmt				NUMERIC(18,4),
		HighDepositLvl			VARCHAR(10)
	)

	CREATE TABLE #sFreezeGiftList(
		AgentCodeIn				VARCHAR(14)
	)

	INSERT INTO @vDataSet_XML
	(
	    AgentCodeIn	
	)
	SELECT DISTINCT AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')
	FROM @sXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL;

	INSERT INTO #sAgentLst
	(	
		AgentCodeIn,
	    AccountType,
	    -- AgentType, --removed on 13/01/2020
	    StoreCashChip,
	    CapitalAmt,
	    MthInterestAmt,
		CreateDate,
		AgentStatus
	)
	SELECT 
		ma.wAgentCodeIn,
		ma.wAccountType,
		-- ma.wAgentType, --removed on 13/01/2020
		SUM(ISNULL(mab.wStoreCashChip, 0)) AS wStoreCashChip,
		SUM(ISNULL(mab.wCapitalAmt, 0)) AS wCapitalAmt,
		SUM(ISNULL(mab.wMthInterestAmt, 0)) AS wMthInterestAmt,
		ma.wCreateDate,
		ma.wStatus
	FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)	
	INNER JOIN @vDataSet_XML vdsx ON vdsx.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgentBal mab WITH (NOLOCK)
		ON mab.wAgentCodeIn = ma.wAgentCodeIn
	GROUP BY 
		ma.wAgentCodeIn,
        ma.wAccountType,
        -- ma.wAgentType, ----removed on 13/01/2020
		ma.wCreateDate,
		ma.wStatus

	DECLARE @pOutputRsultJson NVARCHAR(max)
	IF (SELECT COUNT(*) FROM @vDataSet_XML vdsx) = 1
	BEGIN		
		SELECT TOP 1 @sAgentCodeIn = vdsx.AgentCodeIn FROM @vDataSet_XML vdsx
		EXEC RollsMary.spq.GetHighDepositAgentLst @sAgentCodeIn, 'Y', @pOutputRsultJson OUTPUT
	END
	ELSE
	BEGIN
		EXEC RollsMary.spq.GetHighDepositAgentLst '', 'Y', @pOutputRsultJson OUTPUT
	END

	INSERT INTO #sHighDepositAgentList
	(
		AgentCodeIn,
		StoreCashChip,
		MthInterestAmt,
		HoldChipAmt,
		HighDepositLvl
	)
	SELECT 
		wAgentCodeIn,
		wStoreCashChip,
		wMthInterestAmt,
		wHoldChipAmt,
		wHighDepositLvl
	FROM OPENJSON(@pOutputRsultJson) 
	WITH (			 	  
		-- ***基本
		wAgentCodeIn				VARCHAR(14)		'$.wAgentCodeIn',
		wStoreCashChip				NUMERIC(18,4)	'$.wStoreCashChip',
		wMthInterestAmt				NUMERIC(18,4)	'$.wMthInterestAmt',
		wHoldChipAmt				NUMERIC(18,4)	'$.wHoldChipAmt',
		wHighDepositLvl				VARCHAR(10)		'$.wHighDepositLvl'
	)


	INSERT INTO #sAgentRollLabelLst
	(
		AgentCodeIn,
		IsHighlyValued,
		IsStar,
		IsCFInactive,
		IsCFNonStandard
	)
	SELECT 
		vdsx.AgentCodeIn,
		ISNULL(mai.wValue, 'N'),
		ISNULL(mai2.wValue, 'N'),
		ISNULL(mai3.wValue, 'N'),
		ISNULL(mai4.wValue, 'N')
	FROM @vDataSet_XML vdsx
	LEFT JOIN RollsMary.dbo.mAgentIdentity mai
		ON mai.wAgentCodeIn = vdsx.AgentCodeIn
		AND mai.wType = 'HIGHLY_VALUED'
	LEFT JOIN RollsMary.dbo.mAgentIdentity mai2
		ON mai2.wAgentCodeIn = vdsx.AgentCodeIn
		AND mai2.wType = 'STAR'
	LEFT JOIN RollsMary.dbo.mAgentIdentity mai3
		ON mai3.wAgentCodeIn = vdsx.AgentCodeIn
		AND mai3.wType = 'CF_INACTIVE'
	LEFT JOIN RollsMary.dbo.mAgentIdentity mai4
		ON mai4.wAgentCodeIn = vdsx.AgentCodeIn
		AND mai4.wType = 'CF_NON_STANDARD'
       

	-- 加一個 "凍" 來顯示特批凍結禮遇這個是用查數易內的 "凍結禮遇", "特批凍結" 的 label.
	-- 特批凍結禮遇
	-- added on 13/01/2020
	INSERT INTO #sFreezeGiftList
	(
	    AgentCodeIn
	)
	SELECT
	vdsx.AgentCodeIn
	FROM @vDataSet_XML vdsx
	INNER JOIN RollsMary.dbo.mAgentIdentity mai 
		ON vdsx.AgentCodeIn = mai.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mDepartment dm	
		ON mai.wDeptRid = dm.RowID 
		AND dm.wCode = 'MEMBER'
	WHERE 
	mai.wType =  'FREEZE_GIFT'
	AND
	mai.wValue = 'Y'

	INSERT INTO #sAgentLabel
	(
	    AgentCodeIn,
	    IsNewAgentCode,
	    -- AgentTypeCode, -- removed on 13/01/2020
	    IsStarCode,
	    IsHighlyValuedCode,
	    IsMthInterestCode,
	    IsCapitalCode,
	    IsStoreCashChipCode,
		FreezeGiftCode, -- added on 13/01/2020
		IsCFInactive, -- added on 26/01/2021
		IsCFNonStandard, -- added on 26/01/2021
		IsInactive, -- added on 26/01/2021
		AccountTitleCode
	)
	SELECT 
		sarl.AgentCodeIn,
		CASE WHEN DATEDIFF(DAY, salst.CreateDate, @sNow) < 15 THEN 'NEWAGENT,' ELSE '' END ,
		-- CASE WHEN salst.AgentType = 'GAMBLERS' THEN 'GAMBLER,'ELSE 'AGENT,' END , -- removed on 13/01/2020
		CASE WHEN sarl.IsStar = 'Y' THEN 'STAR,' ELSE '' END,
		CASE WHEN sarl.IsHighlyValued = 'Y' THEN 'HIGHVALUED,' ELSE '' END,
		CASE WHEN salst.MthInterestAmt > 0 THEN 'MTHINTEREST,' ELSE '' END,
		CASE WHEN salst.CapitalAmt > 0 THEN 'CAPITAL,' ELSE '' END,
		ISNULL(shdal.HighDepositLvl + ',', ''),
		CASE WHEN sfgl.AgentCodeIn IS NOT NULL THEN 'FREEZEGIFT,' ELSE '' END, -- added on 13/01/2020
		CASE WHEN sarl.IsCFInactive = 'Y' THEN 'CF_INACTIVE,' ELSE '' END, -- added on 26/01/2021
		CASE WHEN sarl.IsCFNonStandard = 'Y' THEN 'CF_NON_STANDARD,' ELSE '' END, -- added on 26/01/2021
		CASE WHEN salst.AgentStatus = 'I' THEN 'INACTIVE,' ELSE '' END,
		'ACCTYPE' + mlu.wCode
	FROM #sAgentLst salst
	INNER JOIN #sAgentRollLabelLst sarl 
		ON sarl.AgentCodeIn = salst.AgentCodeIn
	INNER JOIN RollsMary.dbo.mLookUp mlu 
		ON mlu.wCode = salst.AccountType
	LEFT JOIN #sHighDepositAgentList shdal
		ON shdal.AgentCodeIn = salst.AgentCodeIn
	LEFT JOIN #sFreezeGiftList sfgl
		ON sfgl.AgentCodeIn = salst.AgentCodein
	WHERE mlu.wType = 'AGENT_ACCT_TYPE'


	  
	INSERT INTO #sTmpDataList
	(
	    AgentCodeIn,
	    LabelCodeDisplay
	)
	SELECT AgentCodeIn, IsNewAgentCode + IsStarCode + IsHighlyValuedCode + IsMthInterestCode + IsCapitalCode + IsStoreCashChipCode + FreezeGiftCode + IsCFInactive + IsCFNonStandard + IsInactive + AccountTitleCode FROM #sAgentLabel


	INSERT INTO #sDataLabelList
	(
	    AgentCodeIn,
		LabelCode,
	    LabelName,
	    TagColor,
	    FontColor
	)
	SELECT 
		A.AgentCodeIn,
		Split.a.value('.', 'VARCHAR(100)'),
		N'',
		'',
		''
	FROM
	(
		SELECT AgentCodeIn,
		CAST('<M>' + REPLACE(stdl.LabelCodeDisplay, ',', '</M><M>') + '</M>' AS XML) AS LabelCode
		FROM #sTmpDataList stdl
	) AS A
	CROSS APPLY LabelCode.nodes('/M') AS Split(a)

	UPDATE sdl 
	SET 
		sdl.LabelName = al.LabelTitle,
		sdl.TagColor = al.BackgroundColor,
		sdl.FontColor = al.FontColor 
	FROM #sDataLabelList sdl
	INNER JOIN dbo.AgentLabel al 
		ON al.LabelCode = sdl.LabelCode
		AND al.RecStatus = 'A'
	
	

	SELECT sdl.AgentCodeIn,
          sdl.LabelCode,
          sdl.LabelName,
          sdl.TagColor,
          sdl.FontColor 
	FROM #sDataLabelList sdl
	WHERE LabelName <> ''
	


 	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
		DROP TABLE #sAgentLst

	IF OBJECT_ID('tempdb..#sAgentLabel') IS NOT NULL 
		DROP TABLE #sAgentLabel

	IF OBJECT_ID('tempdb..#sAgentRollLabelLst') IS NOT NULL 
		DROP TABLE #sAgentRollLabelLst

	IF OBJECT_ID('tempdb..#sTmpDataList') IS NOT NULL 
		DROP TABLE #sTmpDataList

	IF OBJECT_ID('tempdb..#sDataLabelList') IS NOT NULL 
		DROP TABLE #sDataLabelList

	IF OBJECT_ID('tempdb..#sHighDepositAgentList') IS NOT NULL 
		DROP TABLE #sHighDepositAgentList		
	
	IF OBJECT_ID('tempdb..#sFreezeGiftList') IS NOT NULL 
		DROP TABLE #sFreezeGiftList


END
GO
