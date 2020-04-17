SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4Label] (
	/*
		MD Report用
		exec [spq].[GetRptMDLabel] '1000010180'
	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
--DECLARE @pAgentCodeIn VARCHAR(14) = '9500029949'
BEGIN
	SET NOCOUNT ON;

	/*
	DECLARE @rtnTable TABLE 
	(
		wAgentCodeIn	varchar(14),
		wLabel			varchar(20),
		wSeq			int,
		wColorA			varchar(20),
		wColorB			varchar(20),
		wTitle			nvarchar(100),
		wTextColor		varchar(20)
	)
	SELECT * FROM @rtnTable
	RETURN
	--*/

	DECLARE @LabelList TABLE (
		wAgentCodeIn VARCHAR(14),
		wLabel VARCHAR(30),
		wSeq INT,
		wColorA VARCHAR(20),
		wColorB VARCHAR(20),
		wTitle NVARCHAR(100),
		wTextColor VARCHAR(20)
		)

	DECLARE @sDepositAmt NUMERIC(18, 4) = 0

	-- 月息
	INSERT INTO @LabelList ( wAgentCodeIn, wLabel)
	SELECT DISTINCT mab.wAgentCodeIn, 'MONTHLYINT' FROM dbo.mAgentBal mab
	WHERE mab.wAgentCodeIn = @pAgentCodeIn
	AND mab.wMthInterestAmt > 0



	-- MD轉介
	;WITH cteDeptCount AS (
		SELECT maf.wAgentCodeIn, SUM(CASE WHEN maf.wDeptRid = 22 THEN 1 ELSE 2 END) AS wDeptCount FROM dbo.mAgentFollowDtl mafd
		INNER JOIN dbo.mAgentFollow maf
			ON maf.RowID = mafd.wAgentFollowRid
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.wAgentCodeIn
		WHERE mafd.wIsMainInCharge = 'Y'
			AND maf.wStatus = 'A'
			--AND ma.wAgentType = 'GAMBLERS'
			AND maf.wAgentCodeIn = @pAgentCodeIn
		GROUP BY maf.wAgentCodeIn
		HAVING SUM(CASE WHEN maf.wDeptRid = 22 THEN 1 ELSE 2 END) = 1
	)
	INSERT INTO @LabelList ( wAgentCodeIn, wLabel)
	SELECT cd.wAgentCodeIn, 'MD_REFERRAL'
	FROM cteDeptCount cd
	WHERE cd.wDeptCount = 1


	-- 大額
	;WITH cteAgentBal
	AS (
		SELECT ab.wAgentCodeIn,
			wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
			wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1))
		FROM mAgentBal ab WITH (NOLOCK)
		LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp
			ON ab.wCurrCode = cp.wCurr
		INNER JOIN (
			SELECT wAgentCodeIn,
				wUpLvlAgentCodeIn
			FROM mAgent
			WHERE wAgentCodeIn = @pAgentCodeIn
			) AS aFil
			ON ab.wAgentCodeIn = aFil.wAgentCodeIn
				OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
		GROUP BY ab.wAgentCodeIn
		)
	SELECT @sDepositAmt = ISNULL(ab.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0)
	FROM dbo.mAgent ma
	LEFT JOIN cteAgentBal ab
		ON ab.wAgentCodeIn = ma.wAgentCodeIn
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sDepositAmt >= 10000000)
	BEGIN
		INSERT INTO @LabelList ( wAgentCodeIn, wLabel)
		SELECT @pAgentCodeIn, 'HIGHDEPOSIT'
	END 

	DECLARE @sSTOPM CHAR(1), @sBLACKLIST CHAR(1)

	SELECT @sSTOPM = mae.wStopM, @sBLACKLIST = mae.wCreditBlackList
	FROM dbo.mAgentExt mae 
	WHERE mae.wAgentCodeIn = @pAgentCodeIn

	IF(@sSTOPM = 'Y')
	BEGIN
		INSERT INTO @LabelList ( wAgentCodeIn, wLabel)
		SELECT @pAgentCodeIn, 'STOPM'
	END

	IF(@sBLACKLIST = 'Y')
	BEGIN
		INSERT INTO @LabelList ( wAgentCodeIn, wLabel)
		SELECT @pAgentCodeIn, 'BLACKLIST'
	END

	-- 市場部Label
	INSERT INTO @LabelList ( wAgentCodeIn, wLabel)
	SELECT mai.wAgentCodeIn, mai.wType FROM dbo.mAgentIdentity mai
	INNER JOIN dbo.mDepartment md
		ON md.RowID = mai.wDeptRid
	WHERE mai.wAgentCodeIn = @pAgentCodeIn
	AND md.wCode = 'DEVELOP' AND mai.wType NOT IN ('BOSS_CUSTOMER')
	AND mai.wValue = 'Y'

	
	UPDATE ll
	SET 
		ll.wSeq = mal.wSeqNo,
		ll.wColorA = mal.wBackGroundColorA,
		ll.wColorB = mal.wBackGroundColorB,
		ll.wTitle = mal.wLabelTitle,
		ll.wTextColor = mal.wForeGroundColor
	FROM @LabelList ll
	INNER JOIN dbo.mAgentLabel mal
		ON ll.wLabel = mal.wLabelCode

	
	UPDATE ll SET ll.wSeq = 1
	FROM @LabelList ll
	WHERE ll.wLabel = 'HIGHLY_VALUED'

	UPDATE ll SET ll.wSeq = 2
	FROM @LabelList ll
	WHERE ll.wLabel = 'MD_REFERRAL'


	SELECT * FROM @LabelList ll
	ORDER BY ll.wSeq

END
GO
