SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [test].[GetAgentLabel_tuning]
	@pXML			XML	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	 --EXEC spq.GetAgentLabel @pXML = N'<DataSet><Record AgentCodeIn="1000010180"></Record><Record AgentCodeIn="1000048719"></Record><Record AgentCodeIn="1000048718"></Record><Record AgentCodeIn="1000048634"></Record><Record AgentCodeIn="1000048634"></Record></DataSet>' -- xml

DECLARE @sXML			XML	= @pXML
DECLARE @sNow DATE  = dbo.fnUTC8Now()
 

 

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

	

	--CREATE TABLE #sDataLabelList (
	--	AgentCodeIn			VARCHAR(14),
	--	LabelCode			VARCHAR(100),
	--	LabelName			NVARCHAR(50),
	--	TagColor			VARCHAR(15),
	--	FontColor			VARCHAR(15)
	--)

	CREATE TABLE #sTmpDataList (
	AgentCodeIn			VARCHAR(14),
	LabelCode			VARCHAR(100),
	)

	--CREATE TABLE #sAgentLst (
	--	AgentCodeIn			VARCHAR(14),
	--	AccountType			VARCHAR(10),
	--	AgentType			VARCHAR(15),
	--	StoreCashChip		NUMERIC(22, 4),
	--	CapitalAmt			NUMERIC(22, 4),
	--	MthInterestAmt		NUMERIC(22, 4),
	--	CreateDate			DATETIME2(7),
	--)

	--CREATE TABLE #sAgentLabel (
	--	AgentCodeIn				VARCHAR(14),
	--	IsNewAgentCode		VARCHAR(20),
	--	AgentTypeCode		VARCHAR(20),
	--	IsStarCode			VARCHAR(20),
	--	IsHighlyValuedCode	VARCHAR(20),
	--	IsMthInterestCode	VARCHAR(20),
	--	IsCapitalCode		VARCHAR(20),
	--	IsStoreCashChipCode	VARCHAR(20),
	--	AccountTitleCode			VARCHAR(50)
	--)

	--CREATE TABLE #sAgentRollLabelLst (
	--	AgentCodeIn			VARCHAR(14),
	--	IsHighlyValued		CHAR(1),
	--	IsStar				CHAR(1)
	--)

	INSERT INTO @vDataSet_XML
	(
	    AgentCodeIn
	
	)
	SELECT DISTINCT AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')
	FROM @sXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL;

	--INSERT INTO #sAgentLst
	--(	AgentCodeIn,
	--    AccountType,
	--    AgentType,
	--    StoreCashChip,
	--    CapitalAmt,
	--    MthInterestAmt,
	--	CreateDate
	--)
	--SELECT 
	--	ma.wAgentCodeIn,
	--	ma.wAccountType,
	--	ma.wAgentType,
	--	SUM(ISNULL(mab.wStoreCashChip, 0)) AS wStoreCashChip,
	--	SUM(ISNULL(mab.wCapitalAmt, 0)) AS wCapitalAmt,
	--	SUM(ISNULL(mab.wMthInterestAmt, 0)) AS wMthInterestAmt,
	--	ma.wCreateDate
	--FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)	
	--INNER JOIN @vDataSet_XML vdsx ON vdsx.AgentCodeIn = ma.wAgentCodeIn
	--LEFT JOIN RollsMary.dbo.mAgentBal mab WITH (NOLOCK)
	--	ON mab.wAgentCodeIn = ma.wAgentCodeIn
	--GROUP BY 
	--	ma.wAgentCodeIn,
 --       ma.wAccountType,
 --       ma.wAgentType,
	--	ma.wCreateDate
	


		--INSERT INTO #sAgentRollLabelLst
		--(
		--    AgentCodeIn,
		--    IsHighlyValued,
		--    IsStar
		--)
		--SELECT 
		--vdsx.AgentCodeIn,
		--ISNULL(mai.wValue, 'N'),
		--ISNULL(mai2.wValue, 'N')
		--FROM @vDataSet_XML vdsx
		--LEFT JOIN RollsMary.dbo.mAgentIdentity mai
		--ON mai.wAgentCodeIn = vdsx.AgentCodeIn
		--AND mai.wType = 'HIGHLY_VALUED'
		--LEFT JOIN RollsMary.dbo.mAgentIdentity mai2
		--ON mai2.wAgentCodeIn = vdsx.AgentCodeIn
		--AND mai2.wType = 'STAR'
       
	
	INSERT INTO #sTmpDataList
	SELECT t.AgentCodeIn, t.LabelCode FROM
	(SELECT sarl.AgentCodeIn,
		CASE WHEN DATEDIFF(DAY, salst.wCreateDate, @sNow) < 15 THEN 'NEWAGENT' ELSE NULL END AS IsNewAgentCode,
		CASE WHEN salst.wAgentType = 'GAMBLERS' THEN 'GAMBLER' ELSE 'AGENT' END AS AgentTypeCode,
		CASE WHEN sarl.IsStar = 'Y' THEN 'STAR' ELSE NULL END AS IsStarCode,
		CASE WHEN sarl.IsHighlyValued = 'Y' THEN 'HIGHVALUED' ELSE NULL END AS IsHighlyValuedCode,
		CASE WHEN salst.MthInterestAmt > 0 THEN 'MTHINTEREST' ELSE NULL END AS IsMthInterestCode,
		CASE WHEN salst.CapitalAmt > 0 THEN 'CAPITAL' ELSE NULL END AS IsCapitalCode,
		CASE WHEN salst.StoreCashChip + MthInterestAmt >= 10000000  THEN 'HIGHDEPOSIT' ELSE NULL END AS IsStoreCashChipCode,
		'ACCTYPE' + mlu.wCode AS AccountTitleCode
	FROM (
		SELECT 
			ma.wAgentCodeIn,
			ma.wAccountType,
			ma.wAgentType,
			SUM(ISNULL(mab.wStoreCashChip, 0)) AS StoreCashChip,
			SUM(ISNULL(mab.wCapitalAmt, 0)) AS CapitalAmt,
			SUM(ISNULL(mab.wMthInterestAmt, 0)) AS MthInterestAmt,
			ma.wCreateDate
		FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)	
		INNER JOIN @vDataSet_XML vdsx ON vdsx.AgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mAgentBal mab WITH (NOLOCK)
			ON mab.wAgentCodeIn = ma.wAgentCodeIn
		GROUP BY 
			ma.wAgentCodeIn,
			ma.wAccountType,
			ma.wAgentType,
			ma.wCreateDate
	) salst
	INNER JOIN (
		SELECT 
			vdsx.AgentCodeIn,
			ISNULL(mai.wValue, 'N') AS IsHighlyValued,
			ISNULL(mai2.wValue, 'N') AS IsStar
		FROM @vDataSet_XML vdsx
		LEFT JOIN RollsMary.dbo.mAgentIdentity mai
		ON mai.wAgentCodeIn = vdsx.AgentCodeIn
		AND mai.wType = 'HIGHLY_VALUED'
		LEFT JOIN RollsMary.dbo.mAgentIdentity mai2
		ON mai2.wAgentCodeIn = vdsx.AgentCodeIn
		AND mai2.wType = 'STAR'
	) sarl ON sarl.AgentCodeIn = salst.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mLookUp mlu ON mlu.wCode = salst.wAccountType
	WHERE mlu.wType = 'AGENT_ACCT_TYPE') tmp
	CROSS APPLY (
		VALUES
			(AgentCodeIn, IsNewAgentCode),
			(AgentCodeIn, AgentTypeCode),
			(AgentCodeIn, IsStarCode),
			(AgentCodeIn, IsHighlyValuedCode),
			(AgentCodeIn, IsMthInterestCode),
			(AgentCodeIn, IsCapitalCode),
			(AgentCodeIn, IsStoreCashChipCode),
			(AgentCodeIn, AccountTitleCode)
	) t(AgentCodeIn, LabelCode)

	--INSERT INTO #sTmpDataList
	--(
	--    AgentCodeIn,
	--    LabelCodeDisplay
	--)
	--SELECT AgentCodeIn, IsNewAgentCode + AgentTypeCode + IsStarCode + IsHighlyValuedCode + IsMthInterestCode + IsCapitalCode + IsStoreCashChipCode + AccountTitleCode  FROM #sAgentLabel


	--INSERT INTO #sDataLabelList
	--(
	--    AgentCodeIn,
	--	LabelCode,
	--    LabelName,
	--    TagColor,
	--    FontColor
	--)
	--SELECT A.AgentCodeIn,
	--Split.a.value('.', 'VARCHAR(100)'),
	--N'',
	--'',
	--''
	--FROM #sTmpDataList A
	--   CROSS APPLY LabelCode.nodes('/M') AS Split(a)

	   SELECT
	   sal.AgentCodeIn,
	   al.LabelCode,
	   al.LabelTitle AS LabelName,
	   al.BackgroundColor AS TagColor,
	   al.FontColor 
	   FROM #sTmpDataList sal
		INNER JOIN dbo.AgentLabel al 
		ON al.LabelCode  = sal.LabelCode
		AND al.RecStatus = 'A'

	--SELECT sdl.AgentCodeIn,
 --         sdl.LabelCode,
 --         sdl.LabelName,
 --         sdl.TagColor,
 --         sdl.FontColor 
	--FROM #sDataLabelList sdl
	--WHERE LabelName <> ''
	


 	--IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL 
		--DROP TABLE #sAgentLst

	--IF OBJECT_ID('tempdb..#sAgentLabel') IS NOT NULL 
	--	DROP TABLE #sAgentLabel

	--IF OBJECT_ID('tempdb..#sAgentRollLabelLst') IS NOT NULL 
	--	DROP TABLE #sAgentRollLabelLst

	IF OBJECT_ID('tempdb..#sTmpDataList') IS NOT NULL 
		DROP TABLE #sTmpDataList

	--IF OBJECT_ID('tempdb..#sDataLabelList') IS NOT NULL 
	--	DROP TABLE #sDataLabelList


		


END











GO
