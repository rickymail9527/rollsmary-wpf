SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentListForSMS_Label]
(
	/*
		SUN CRM 1.23 GetAgentListForSMS
		EXEC [apiGet].[SUNCRM_GetAgentListForSMS_Label] '20*','','Y'
	*/

	@pSearchKeyword AS		NVARCHAR(20),
	@pUsrId AS VARCHAR(15),
	@pIsAllowWildcardSearch  VARCHAR(1) = 'Y'   --OP#15851 GetAgentListForSMS isAllowWildcardSearch : "Y" /"N"  這個值是用來判斷這次search 時, 是否允使用 "*" 作為 widecard 符號來做search.
)
AS
BEGIN

DECLARE @sAgentLst TABLE ( [wAgentCodeIn] varchar(14), [wAgentCode_Display] nvarchar(30), [wCName] nvarchar(50), [wMDBOSS_CName] nvarchar(30), [wIsResponsibleAgent] CHAR(1) )

	INSERT INTO @sAgentLst
	EXEC apiGet.SUNCRM_GetAgentCodeIn @pSearchParam = @pSearchKeyword,@pUsrId = @pUsrId, @pIsAllowWildcardSearch = @pIsAllowWildcardSearch -- nvarchar(20)
	
	-- Exclude V line Agent by Luis 2018-07-05
	DELETE sal
	--SELECT * 
	FROM @sAgentLst sal
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = sal.wAgentCodeIn
	WHERE ma.wLineGrp = 'V'

	DECLARE @sYearMth VARCHAR(6) = FORMAT(GETDATE(),'yyyyMM')

	DECLARE @sLabelLst TABLE (
		wLabel VARCHAR(20)
	)
	INSERT INTO @sLabelLst VALUES ('ISDIRECTCREDITACC')
	INSERT INTO @sLabelLst VALUES ('NEWACCOUNT')
	INSERT INTO @sLabelLst VALUES ('HIGHDEPOSIT')


	;WITH cteAgentBal AS (
	   SELECT
		  ab.wAgentCodeIn,
		  wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
		  wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1))
	   FROM @sAgentLst al
	   INNER JOIN mAgentBal ab WITH (NOLOCK)
	   ON ab.wAgentCodeIn = al.wAgentCodeIn
	   LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp 
	   ON ab.wCurrCode = cp.wCurr
	   GROUP BY ab.wAgentCodeIn
	)

	SELECT al.wAgentCodeIn, ll.wLabel AS wLabel
	FROM dbo.mAgent ma WITH (NOLOCK)
	INNER JOIN @sAgentLst al
	ON ma.wAgentCodeIn = al.wAgentCodeIn
	LEFT JOIN cteAgentBal ab
	ON al.wAgentCodeIn = ab.wAgentCodeIn
	INNER JOIN @sLabelLst ll
	ON 1=1
	WHERE (ll.wLabel = 'ISDIRECTCREDITACC' AND ma.wIsDirectCreditAcc = 'Y')
	OR (ll.wLabel = 'NEWACCOUNT' AND ma.wCreateDate > DATEADD(DAY,-15,GETDATE()))
	OR (ll.wLabel = 'HIGHDEPOSIT' AND (ab.wStoreCashChip + ab.wMthInterestAmt) >= 10000000)
	
	UNION ALL

	SELECT sal.wAgentCodeIn, mac.wType AS wLabel 
	FROM dbo.mAgentCategory mac WITH (NOLOCK)
	INNER JOIN @sAgentLst sal
	ON mac.wValue = sal.wAgentCodeIn
	AND (mac.wYearMth = '' OR mac.wYearMth = @sYearMth)

END
GO
