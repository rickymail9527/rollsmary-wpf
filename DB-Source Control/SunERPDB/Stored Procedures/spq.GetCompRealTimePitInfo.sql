SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompRealTimePitInfo]
/*
	Description:
	************


	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCompRealTimePitInfo] 10, '1000000001'
	exec [spq].[GetCompRealTimePitInfo] 50, '5000000001'

	-- OP#44758, 實時在場數 改用Calendar Datetime

	*/
    @pCompNo INT,
	@pCageCodeIn VARCHAR(14)
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		PitTranRID			BIGINT,
		CompNo				INT,
		CompName			NVARCHAR(30),
		CageCodeIn			VARCHAR(14),
		CageName			NVARCHAR(30),
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		AgentNameDisplay	NVARCHAR(200),
		CustNameDisplay		NVARCHAR(100),
		CapitalDisplay		NVARCHAR(2000),
		CurrCode			VARCHAR(3),
		WinLoss				NUMERIC(18,4),
		Rolling				NUMERIC(18,4),
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT
		PitCount			INT,
		PitLeaveCount		INT, 
		UpdDT				DATETIME2(7)
	)

	SELECT * FROM @sResult RETURN;
	*/

	DECLARE	
		@sCurrShiftEndDT		DATETIME2(7) = dbo.fnShiftCurrEndDT(),
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
		@sCurrPitDate			DATE,
		@sCompNo				INT = @pCompNo,
		@sCageCodeIn			VARCHAR(14) = @pCageCodeIn,
		@sTranNoJsonList		VARCHAR(MAX),
		@sCurrDate				DATETIME2(7) = CONVERT(DATE, dbo.fnUTC8Now());



	CREATE TABLE #sPitTran(
		RecType			VARCHAR(30), -- 'PITCOUNT' / 'PITLEAVECOUNT'
		PitTranRID		BIGINT,
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		AgentCodeIn		VARCHAR(14),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		CurrCode		VARCHAR(3),
		CheckInDT		DATETIME2(7),
		CheckOutDT		DATETIME2(7),
		PitDate			DATE,
		IsEnableContact CHAR(1)
	)

	CREATE TABLE #sPitCustTmpList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName			NVARCHAR(50),
		CustNickName		NVARCHAR(50),
		CustNameDisplay		NVARCHAR(110)
	)

	-- for comDone icon in client
	CREATE TABLE #sAgentRollLst(
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		RollTranSection		INT,
		OnSiteContactBy		BIGINT,
		FollowBy			BIGINT
	)

	CREATE TABLE #sPitTranRoll (
		PitTranRID			BIGINT,
		WinLoss				NUMERIC(18,4),
		Rolling				NUMERIC(18,4)
	)

	CREATE TABLE #sCapitalDisplay (
		PitTranRID			BIGINT,
		CashAmt			NUMERIC(18, 4),
		CapitalDisplay		NVARCHAR(2000),
		IsAddCapital		CHAR(1),
		IsCash				CHAR(1)
	)

	CREATE TABLE #sPitTranCapital(
		PitTranRID			BIGINT,
		Amt					NUMERIC(18,4),
		AmtType				VARCHAR(10),
		RecType				VARCHAR(10),
		IsAddCapital		CHAR(1)
	)

	CREATE TABLE #sTeamTypeList (
		TeamType			NVARCHAR(50),
		DeptCode			VARCHAR(30)
	)

	CREATE TABLE #sTeamNameDisplayList (
		AgentCodeIn			VARCHAR(14),
		TeamNameDisplay		NVARCHAR(2000)
	)

	-- 新舊數本金display用
	CREATE TABLE #sSCC_CapitalList (
		BatchGuid			VARCHAR(30),
		TranNo				VARCHAR(14),
		SCC_Capital_ttl		NUMERIC(18,4) DEFAULT 0,
		SCC_Capital_before	NUMERIC(18,4) DEFAULT 0,
		SCC_Capital_after	NUMERIC(18,4) DEFAULT 0,
		SCC_Capital_cash	NUMERIC(18,4) DEFAULT 0
	)

	CREATE TABLE #sCompCustDisplay (
		CageCodeIn			VARCHAR(14),
		CompDisplayName		NVARCHAR(30)
	)

	INSERT INTO #sCompCustDisplay
	(
	    CageCodeIn,
	    CompDisplayName
	)
	VALUES
	( '6100000001', N'永利' ),
	( '1600000001', N'MGM' ),
	( '8600000001', N'美獅' ),
	( '3400000002', N'晨麗' ),
	( '3600000002', N'COD' ),
	( '2100000001', N'銀河' )


	INSERT INTO #sTeamTypeList
	(
	    TeamType,
	    DeptCode
	)
	VALUES
	(   N'MD', 'DEVELOP'  ),
	(   N'VIP', 'HOUSEKEEPER'  )
	


	SELECT 
		@sCurrPitDate = ps.PitDate
	FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @sCompNo
		AND ps.CageCodeIn = @sCageCodeIn
		AND ps.EndDT = @sCurrShiftEndDT 

	
	INSERT INTO #sPitTran
	(
	    RecType,
	    PitTranRID,
	    CompNo,
	    CageCodeIn,
	    AgentCodeIn,
		RollTranNo,
		RollTranSection,
		CurrCode,
	    CheckInDT,
	    CheckOutDT,
	    PitDate,
	    IsEnableContact
	)
	SELECT
		CASE
			WHEN pt.RecStatus = 'A' THEN 'PITCOUNT' ELSE 'PITLEAVECOUNT'
		END AS RecType,
		pt.RowID AS PitTranRID,
		pt.CompNo,
		pt.CageCodeIn,
		pt.AgentCodeIn,
		pt.RollTranNo,
		pt.RollTranSection,
		pt.CurrCode,
		pt.CheckInDT,
		pt.CheckOutDT,
		pt.PitDate,
		pt.IsEnableContact
	FROM dbo.PitTran AS pt
	INNER JOIN RollsMary.dbo.mAgent ma 
		ON ma.wAgentCodeIn = pt.AgentCodeIn -- 跟 GetPitTranWinLossSum
	WHERE 
		(pt.RecStatus = 'A' -- 在場
		OR (pt.RecStatus = 'T' -- 離場
			--AND pt.CheckOutPitDate >= @sCurrPitDate))
			AND pt.CheckOutDT >= @sCurrDate))
		--AND	pt.PitDate <= @sCurrPitDate -- 現更/之前入場
		AND pt.CompNo = @sCompNo
		AND pt.CageCodeIn = @sCageCodeIn

	-- #sPitTranCapital , 離埸先拎
	INSERT INTO #sPitTranCapital
	(
	    PitTranRID,
	    Amt,
		AmtType,
	    RecType,
	    IsAddCapital
	)
	SELECT
		ptc.PitTranRID,
		ptc.Amt,
		ptc.AmtType,
		ptc.RecType,
		ptc.IsAddCapital
	FROM dbo.PitTranCapital AS ptc
	INNER JOIN #sPitTran AS spt
		ON ptc.PitTranRID = spt.PitTranRID
	WHERE
		ptc.RecType IN ('CAPITAL', 'LEAVE' )
		AND ptc.RecStatus = 'A'
	

	-- #sAgentRollLst
	INSERT INTO #sAgentRollLst
	(
	    AgentCodeIn,
	    RollTranNo,
	    RollTranSection,
	    OnSiteContactBy,
	    FollowBy
	)
	SELECT DISTINCT
		ert.wAgentCodeIn,
		ert.wTranNo,
		ISNULL(ertd.wSection, 1) AS RollTranSection,
		ISNULL(emcn.wOnSiteContactBy, 0) AS OnSiteContactBy,		
		ISNULL(emcn.wFollowBy, 0) AS FollowBy
	FROM RollsMary.dbo.eRollTran ert
	LEFT JOIN RollsMary.dbo.eRollTranDtl ertd
		ON ertd.wTranNo = ert.wTranNo
	INNER JOIN #sPitTran AS spt
		ON ert.wTranNo = spt.RollTranNo
	LEFT JOIN RollsMary.dbo.eMDContactNotes emcn
		ON emcn.wRollTranNo = ert.wTranNo
	WHERE 
		ert.wCompNo = @sCompNo
		AND (ert.wCageCodeIn = @sCageCodeIn OR @sCompNo IN (10,54) )  -- OP ##29169 [柬埔寨西港] & [柬埔寨西港2] 帳房開數都統一開到 [柬埔寨西港] 場面管理V3上面(星2,西港2) (跟 [spq].[GetPitTranList])

	-- PitTranCust
	INSERT INTO #sPitCustTmpList
	(
	    PitTranRID,
	    CustType,
	    ReferRID,
	    CustName,
	    CustNickName,
	    CustNameDisplay
	)
	SELECT
		ptc.PitTranRID,
		ptc.CustType,
		ptc.ReferRID,
		ISNULL(ptc.CustName, ''),
		ptc.NickName,
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN ' (' + ptc.NickName + ')' ELSE '' END AS CustNameDisplay
	FROM dbo.PitTranCust AS ptc
	INNER JOIN #sPitTran spt
		ON spt.PitTranRID = ptc.PitTranRID
	WHERE ptc.IsCust = 'Y'


	-- UPDATE CUSTNAME
	-- 拎戶主, 幕老, 伙記名
	UPDATE spctl
	SET spctl.CustNameDisplay = ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType IN ( 'OWNER', 'BOSS', 'AUTH' );

	-- 電投
	UPDATE spctl
	SET CustNameDisplay = mc.wTelbCustomerID + CASE WHEN mc.wCustCName <> '' THEN ' (' + mc.wCustCName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON mc.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType = 'TELBCUST'

	-- 拎實名客人
	UPDATE spctl
	SET CustNameDisplay = c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')'	ELSE ''	END
	FROM #sPitCustTmpList spctl
	INNER JOIN dbo.Customer c
		ON spctl.ReferRID = c.RowID
	LEFT JOIN dbo.CustomerMemberClub cmc 
		ON cmc.CustomerRID = spctl.ReferRID
	WHERE 
		spctl.CustType = 'CUST';



	-- PitTranRoll
	;WITH ctePitTranRoll AS (
		SELECT
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.PitTranRID, 
			ptr.WinLoss,
			ptr.Rolling
		FROM dbo.PitTranRoll ptr
		INNER JOIN #sPitTran AS spt
			ON spt.PitTranRID = ptr.PitTranRID
		WHERE 
			ptr.PitDate = @sCurrPitDate
	)
	INSERT INTO	#sPitTranRoll
	(
	    PitTranRID,
	    WinLoss,
		Rolling
	)
	SELECT
		cptr.PitTranRID,
		cptr.WinLoss,
		Rolling
	FROM ctePitTranRoll cptr
	WHERE 
		cptr.RowNum = 1


	-- PitTranCapital
	;WITH ctePitTranCapital AS (
		SELECT
			ptc.PitTranRID,
			ptc.RecType,
			ptc.Amt,
			ptc.AmtType
		FROM #sPitTranCapital AS ptc
		INNER JOIN #sPitTran AS spt
			ON ptc.PitTranRID = spt.PitTranRID
		WHERE 
			ptc.RecType = 'CAPITAL'
	), 
	cteCaptialRemark AS (
		SELECT
			cptl.PitTranRID,
			cptl.Amt,
			cptl.AmtType,
			CAST(FORMAT(cptl.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(sll.wValue, '')  AS CapitalDisplay
		FROM ctePitTranCapital cptl
		-- 跟足sms
		--LEFT JOIN dbo.LookUpItem lui
		--	ON lui.RecCode = cptl.AmtType
		--	AND lui.RecType = 'PIT_CAPITAL_TYPE'
		LEFT JOIN dbo.SMSLexL3 sll
			ON sll.wTemplateType = 'GLOBAL' 
			AND sll.wLang = 'zh-TW'
			AND sll.wTemplateName = 'txtRemark_'+cptl.AmtType
	)
	INSERT INTO #sCapitalDisplay
	(
	    PitTranRID,
	    CashAmt,
	    CapitalDisplay,
	    IsAddCapital,
		IsCash
	)
	SELECT 
		ccr.PitTranRID,
		SUM(CASE WHEN ccr.AmtType IN ('C', 'CA', 'CC', 'WC') THEN ccr.Amt ELSE 0 END),
		STRING_AGG(ccr.CapitalDisplay,  ' + ') AS CapitalDisplay,
		CASE WHEN COUNT(ccr.PitTranRID) > 1 THEN 'Y' ELSE 'N' END,
		MAX(CASE WHEN ccr.AmtType IN ('C', 'CA', 'CC', 'WC') THEN 'Y' ELSE 'N' END)
	FROM cteCaptialRemark ccr
	GROUP BY ccr.PitTranRID



	-- Get 新舊數Ratio
	SET @sTranNoJsonList = ''
	SELECT @sTranNoJsonList = (
		SELECT 
			spt.RollTranNo AS TranNo 
		FROM #sPitTran spt
		FOR JSON AUTO
		)
	
	INSERT INTO #sSCC_CapitalList	
	EXEC [spq].[GetRollingCentreWithdrawRatio_ByTranList] @pTranNoJsonList = @sTranNoJsonList -- varchar(max)
	

	;WITH cteAgentList AS (
		SELECT 
			DISTINCT
			spt.AgentCodeIn
		FROM #sPitTran spt
	),
	cteAgentFollow AS (
		SELECT 
			DISTINCT
			maf.wAgentCodeIn AS AgentCodeIn,
			maf.wTeamRid AS TeamRid,
			sttl.TeamType,
			mu.wCName AS AgentFollowCName,
			mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel AS AgentFollowTel,
			sttl.TeamType +' - '+ ISNULL(mt.wName, N'') + ' - ' + mu.wCName AS TeamNameDisplay
		FROM Rollsmary.dbo.mAgentFollow maf
		INNER JOIN cteAgentList cal
			ON maf.wAgentCodeIn = cal.AgentCodeIn			
		INNER JOIN  Rollsmary.dbo.mAgentFollowDtl mafd
			ON maf.RowID = mafd.wAgentFollowRid 
			AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
		INNER JOIN  Rollsmary.dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.wAgentCodeIn		
		INNER JOIN Rollsmary.dbo.mDepartment md 
			ON md.RowID = maf.wDeptRid 
		INNER JOIN #sTeamTypeList sttl
			ON md.wCode = sttl.DeptCode
		LEFT JOIN  Rollsmary.dbo.mTeam mt
			ON mt.RowID = maf.wTeamRid
			AND mt.wYearMth = ''
		LEFT JOIN  Rollsmary.dbo.mUsr mu
			ON mafd.wUsrRid = mu.RowID
		WHERE 
			maf.wYearMth = '' 
			AND maf.wStatus = 'A'
	)
	INSERT INTO #sTeamNameDisplayList
	(
	    AgentCodeIn,
	    TeamNameDisplay
	)
	SELECT 
		caf.AgentCodeIn,
		STRING_AGG(caf.TeamNameDisplay,  CHAR(13)+CHAR(10)) AS TeamNameDisplay
	FROM cteAgentFollow caf
	GROUP BY caf.AgentCodeIn


	;WITH ctePitCount AS (
		SELECT
			COUNT(1) AS PitCount
		FROM #sPitTran AS spt
		WHERE spt.RecType = 'PITCOUNT'
	),
	ctePitLeaveCount AS (
		SELECT
			COUNT(1) AS PitLeaveCount
		FROM #sPitTran AS spt
		WHERE spt.RecType = 'PITLEAVECOUNT'
	),
	cteCapitalSum AS (
		SELECT
			ptc.PitTranRID,
			SUM(ptc.Amt) AS CapitalSum
		FROM #sPitTranCapital ptc
		INNER JOIN #sPitTran AS spt
			ON ptc.PitTranRID = spt.PitTranRID
		WHERE 
			ptc.RecType = 'CAPITAL' 
			AND ptc.IsAddCapital = 'Y' 
		GROUP BY ptc.PitTranRID
	),
	cteLeaveSum AS (
		SELECT
			ptc.PitTranRID,
			SUM(ptc.Amt) AS LeaveSum
		FROM #sPitTranCapital ptc
		INNER JOIN #sPitTran AS spt
			ON ptc.PitTranRID = spt.PitTranRID
		WHERE 
			ptc.RecType = 'LEAVE' 
		GROUP BY ptc.PitTranRID
	),
	cteWinloss AS (
		SELECT
			spt.PitTranRID,
			SUM( ISNULL(cls.LeaveSum, 0)- ISNULL(ccs.CapitalSum, 0 )) AS Winloss
		FROM #sPitTran AS spt
		LEFT JOIN cteCapitalSum ccs 
			ON ccs.PitTranRID = spt.PitTranRID
		LEFT JOIN cteLeaveSum cls
			ON cls.PitTranRID = spt.PitTranRID
		GROUP BY spt.PitTranRID
	),
	cteResult AS (
		SELECT
			spt.PitTranRID,
			spt.CompNo,
			ISNULL(sccd.CompDisplayName, c.wCName) AS CompName,
			spt.CageCodeIn,
			ISNULL(sccd.CompDisplayName, mc.wCName) AS CageName,
			spt.AgentCodeIn,
			ma.wAgentCode_Old AS AgentCodeOld,
			ma.wAgentCode AS AgentCode,
			ma.wAgentCode_Display AS AgentCodeDisplay,
			ma.wCName AS AgentName,
			ISNULL(ma.wNickName, '') AS AgentNickName,
			ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END AS AgentNameDisplay,
			ISNULL(spctl.CustName, '') AS CustName,
			ISNULL(spctl.CustNickName, '') AS CustNickName,
			ISNULL(spctl.CustNameDisplay, N'') AS CustNameDisplay,
			-- 跟足sms
			CASE WHEN ISNULL(scd.IsAddCapital, '') = 'N' AND ISNULL(scd.IsCash, '') = 'Y' AND ISNULL(sscl.SCC_Capital_before, 0) = 100 THEN N'舊' ELSE '' END +
			ISNULL(scd.CapitalDisplay, N'') +
			CASE WHEN ISNULL(scd.CapitalDisplay, N'') <> '' THEN ' ' + sll.wValue ELSE '' END +
			CASE WHEN ISNULL(scd.CashAmt, 0) = 0 OR (ISNULL(scd.IsAddCapital, '') = 'N' AND (ISNULL(sscl.SCC_Capital_after, 0) = 100 OR ISNULL(sscl.SCC_Capital_after, 0) = 0)) OR (ISNULL(sscl.SCC_Capital_before, 0) = 0 AND ISNULL(sscl.SCC_Capital_after, 0) = 0)
			--ISNULL(scd.CashAmt, 0) > 0 AND (ISNULL(scd.IsAddCapital, '') = 'Y' OR (ISNULL(sscl.SCC_Capital_before, 0) > 0 OR ISNULL(sscl.SCC_Capital_after, 0) > 0)) 
			THEN 
				'' -- 無現金, 無加彩 + 得新數, 咩都唔出
			ELSE 
				' (' +
				CASE WHEN ISNULL(sscl.SCC_Capital_before, 0) > 0 THEN N'舊' + CAST(FORMAT(ISNULL(scd.CashAmt, 0) * ISNULL(sscl.SCC_Capital_before, 0) / 100 / 10000, '0.####') AS VARCHAR(10)) ELSE '' END +
				CASE WHEN ISNULL(sscl.SCC_Capital_before, 0) > 0 AND ISNULL(sscl.SCC_Capital_after, 0) > 0 THEN ' + ' ELSE '' END +
				CASE WHEN ISNULL(sscl.SCC_Capital_after, 0) > 0 THEN CAST(FORMAT(ABS(ISNULL(scd.CashAmt, 0) * ISNULL(sscl.SCC_Capital_after, 0) / 100) / 10000, '0.####') AS VARCHAR(10)) ELSE '' END +
				')'
			END 
			AS CapitalDisplay,
			--spt.CurrCode,
			'' AS CurrCode,
			ISNULL(CASE WHEN spt.RecType ='PITCOUNT'THEN 0 ELSE cwl.WinLoss END, 0) AS WinLoss, -- 在唔SHOW WINLOSS
			ISNULL(sptr.Rolling, 0) AS Rolling,
			spt.CheckInDT,
			spt.CheckOutDT,
			ISNULL(sarl.OnSiteContactBy, 0) AS OnSiteContactBy,
			ISNULL(sarl.FollowBy, 0) AS FollowBy,
			ISNULL(stndl.TeamNameDisplay, '') AS TeamNameDisplay
		FROM #sPitTran AS spt
		INNER JOIN RollsMary.dbo.mCompany c
			ON c.wCompNo = spt.CompNo
		INNER JOIN RollsMary.dbo.mCage AS mc
			ON mc.wCageCodeIn = spt.CageCodeIn
		INNER JOIN RollsMary.dbo.mAgent ma
			ON ma.wAgentCodeIn = spt.AgentCodeIn
		INNER JOIN dbo.SMSLexL3 sll
			ON 'txt'+spt.CurrCode = sll.wTemplateName
			AND sll.wTemplateType = 'GLOBAL'
			AND sll.wLang = 'zh-TW'
		LEFT JOIN #sAgentRollLst sarl
			ON sarl.AgentCodeIn = spt.AgentCodeIn
			AND sarl.RollTranNo = spt.RollTranNo
			AND sarl.RollTranSection = spt.RollTranSection
		LEFT JOIN #sCapitalDisplay AS scd
			ON scd.PitTranRID = spt.PitTranRID
		LEFT JOIN #sPitCustTmpList AS spctl
			ON spctl.PitTranRID = spt.PitTranRID
		LEFT JOIN #sPitTranRoll AS sptr
			ON sptr.PitTranRID = spt.PitTranRID
		LEFT JOIN cteWinloss cwl
			ON cwl.PitTranRID = spt.PitTranRID
		LEFT JOIN #sTeamNameDisplayList stndl
			ON stndl.AgentCodeIn = spt.AgentCodeIn
		LEFT JOIN #sSCC_CapitalList sscl
			ON spt.RollTranNo = sscl.TranNo
		LEFT JOIN #sCompCustDisplay sccd
			ON sccd.CageCodeIn = spt.CageCodeIn
	)
	SELECT
		cr.PitTranRID,
		cr.CompNo,
		cr.CompName,
		cr.CageCodeIn,
		cr.CageName,
		cr.AgentCodeIn,
		cr.AgentCodeOld,
		cr.AgentCode,
		cr.AgentCodeDisplay,
		cr.AgentName,
		cr.AgentNickName,
		cr.AgentNameDisplay,
		cr.CustName,
		cr.CustNickName,
		cr.CustNameDisplay,
		cr.CapitalDisplay,
		cr.CurrCode,
		cr.WinLoss,
		cr.Rolling,
		cr.CheckInDT,
		cr.CheckOutDT,
		cr.OnSiteContactBy,
		cr.FollowBy,
		cr.TeamNameDisplay,
		cpc.PitCount,
		cplc.PitLeaveCount,	
		@sUpdDT AS UpdDT
	FROM cteResult cr, ctePitCount cpc, ctePitLeaveCount cplc
	ORDER BY cr.CheckInDT



	IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL
		DROP TABLE #sPitTran
	IF OBJECT_ID('tempdb..#sPitCustTmpList') IS NOT NULL
		DROP TABLE #sPitCustTmpList
	IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL
		DROP TABLE #sPitTranRoll
	IF OBJECT_ID('tempdb..#sAgentRollLst') IS NOT NULL
		DROP TABLE #sAgentRollLst
	IF OBJECT_ID('tempdb..#sPitTranCapital') IS NOT NULL
		DROP TABLE #sPitTranCapital
	IF OBJECT_ID('tempdb..#sCapitalDisplay') IS NOT NULL
		DROP TABLE #sCapitalDisplay
	IF OBJECT_ID('tempdb..#sTeamTypeList') IS NOT NULL
		DROP TABLE #sTeamTypeList
	IF OBJECT_ID('tempdb..#sTeamNameDisplayList') IS NOT NULL
		DROP TABLE #sTeamNameDisplayList
	IF OBJECT_ID('tempdb..#sSCC_CapitalList') IS NOT NULL
		DROP TABLE #sSCC_CapitalList

END
GO
