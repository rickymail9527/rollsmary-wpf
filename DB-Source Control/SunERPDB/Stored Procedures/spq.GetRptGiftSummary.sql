SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptGiftSummary]
(
	@pGiftTicketLstJSON NVARCHAR(MAX) OUTPUT
)
AS
BEGIN
	CREATE TABLE #tmpGiftSummaryExist (
		AgentCodeIn VARCHAR(14) NOT NULL,
		GiftTicketRID BIGINT NOT NULL,
		GiftTicketName NVARCHAR(MAX) NOT NULL,
		IssueType NVARCHAR(50) NOT NULL,
		CategoryCode NVARCHAR(50) NOT NULL,
		IssueRule NVARCHAR(50) NOT NULL,
		Qty INT NOT NULL,
		UsedQty INT NOT NULL,
		RemainingQty INT NOT NULL
	)

	DECLARE @sDefaultLanguageCode VARCHAR(20);

	SELECT @sDefaultLanguageCode = gl.Code
	FROM dbo.GiftLanguage gl 
	WHERE gl.IsDefault = 1

	INSERT INTO #tmpGiftSummaryExist
	SELECT tmpGS.AgentCodeIn AgentCodeIn, 
		tmpGT.GiftTicketRID, 
		tmpGT.GiftTicketName, 
		tmpGT.IssueType, 
		tmpGT.CategoryCode, 
		tmpGS.IssueRule, 
		ISNULL(tmpGS.Qty, 0) Qty, 
		ISNULL(tmpGS.UsedQty, 0) UsedQty, 
		ISNULL(tmpGS.RemainingQty, 0) RemainingQty
	FROM (
		SELECT gt.RowID GiftTicketRID, ISNULL(gtt.[Name], '') GiftTicketName, gt.IssueType, gt.CategoryCode FROM DBO.GiftTicket gt
		LEFT JOIN  dbo.GiftTicketTranslation gtt ON gt.RowID = gtt.GiftTicketRID AND gtt.RecStatus = 'A' AND gtt.LanguageCode = @sDefaultLanguageCode
	) tmpGT
	INNER JOIN
	(
		SELECT gs.AgentCodeIn, gs.GiftTicketRID, IIF(gtatr.IssueType = 'ONE_OFF', 'ONE_OFF', gtatr.IssueRule) IssueRule, IIF(MAX(CAST(gs.IsUnlimited as INT)) = 1, -1, SUM(gs.Qty)) Qty, SUM(gs.UsedQty) UsedQty, IIF(MAX(CAST(gs.IsUnlimited as INT)) = 1, -1, SUM(gs.RemainingQty)) RemainingQty 
		FROM DBO.GiftSummary gs
		INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = gs.GiftTicketRID 
		AND gtatr.AccountType = gs.GiftTicketAcctType --AND gs.AcquiredSource = 'SYSTEM'
		WHERE gs.SummaryStatus = 'ACTIVE'

		GROUP BY gs.AgentCodeIn, gs.GiftTicketRID, IIF(gtatr.IssueType = 'ONE_OFF', 'ONE_OFF', gtatr.IssueRule)
	) tmpGS ON tmpGT.GiftTicketRID = tmpGS.GiftTicketRID

	ORDER BY tmpGS.AgentCodeIn, tmpGT.GiftTicketRID

	--SELECT GIFT Ticket List

	;WITH cteGiftTicketLst AS (
		SELECT gt.RowID GiftTicketRID, 
			ISNULL(MAX(gtt.[Name]), '') GiftTicketName, 
			IIF(gtatr.IssueType = 'ONE_OFF', 'ONE_OFF', gtatr.IssueRule) IssueRule, 
			MAX(gt.CategoryCode) CategoryCode
		FROM DBO.GiftTicket gt
		LEFT JOIN dbo.GiftTicketTranslation gtt ON gt.RowID = gtt.GiftTicketRID AND gtt.RecStatus = 'A' AND gtt.LanguageCode = @sDefaultLanguageCode
		INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = gt.RowID AND gtatr.IssueType <> ''
		LEFT JOIN dbo.GiftSummary gs ON gtatr.GiftTicketRID = gs.GiftTicketRID AND gtatr.AccountType = gs.GiftTicketAcctType AND gs.SummaryStatus = 'ACTIVE'
		WHERE (gtatr.RecStatus = 'A' AND gt.RecStatus = 'A')
			AND (gs.RowID IS NOT NULL)
		GROUP BY gt.RowID, IIF(gtatr.IssueType = 'ONE_OFF', 'ONE_OFF', gtatr.IssueRule)
	)
	SELECT @pGiftTicketLstJSON = (
		SELECT *
		FROM cteGiftTicketLst cte
		ORDER BY CASE cte.IssueRule
			WHEN 'ONE_OFF' THEN 1
			WHEN 'MONTHLY' THEN 2
			WHEN 'YEARLY' THEN 3
			ELSE 99
		END ASC
		FOR JSON PATH
	)


	SELECT tmp.AgentCodeIn,
		STRING_AGG (CONCAT(tmp.DeptCode, ' | ', tmp.AgentFollow), ',') AgentFollowLst
	INTO #tmpGiftAgentFollow
	FROM (
		SELECT
			maf.wAgentCodeIn AgentCodeIn,
			md.wDeptCode_Display AS DeptCode,
			STRING_AGG (CONCAT(mt.wName, /*'|',md.wCName,*/ '-', mu.wCName, IIF(mafd.wIsMainInCharge = 'Y', N'(主)', '')), ',') AgentFollow
		FROM RollsMary.dbo.mAgentFollow AS maf
		INNER JOIN RollsMary.dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.RowID
		INNER JOIN RollsMary.dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid
		INNER JOIN RollsMary.dbo.eTeamMembers AS etm ON etm.wTeamRID = mt.RowID
										AND etm.wUsrRID = mafd.wUsrRid
		INNER JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = etm.wUsrRID
		INNER JOIN RollsMary.dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
		WHERE maf.wStatus = 'A'
			AND maf.wYearMth = ''
			AND mafd.wStatus = 'A'
			AND mafd.wYearMth = ''
			AND mt.wStatus = 'A'
			AND mt.wYearMth = ''
			AND etm.wStatus = 'A'
			AND etm.wYearMth = ''
			AND mu.wStatus = 'ACTIVE'
		GROUP BY maf.wAgentCodeIn, md.wDeptCode_Display
	) tmp
	GROUP BY tmp.AgentCodeIn
	ORDER BY tmp.AgentCodeIn
	
	;WITH cteLineGrp AS (
		SELECT mclg.wLineGrp 
		FROM RollsMary.dbo.mCompanyLineGrp mclg
		WHERE mclg.wLineGrp <> ''
		AND mclg.wExpireYearMth = ''
	), cteAgent AS (
		SELECT ma.wAgentCodeIn, ma.wAgentCode, ma.wAccountType, ma.wAgentCode_Display FROM RollsMary.dbo.mAgent ma
		LEFT JOIN cteLineGrp c
			ON c.wLineGrp = ma.wLineGrp
		LEFT JOIN cteLineGrp cc
			ON cc.wLineGrp = ma.wShareGrp
		WHERE ma.wType = 'AGENT'
			AND ma.wStatus IN ('A','I') 
			AND c.wLineGrp IS NULL
			AND cc.wLineGrp IS NULL
	)
	SELECT ma.wAgentCodeIn AS AgentCodeIn, 
		ma.wAgentCode_Display AS AgentCode, 
		freezeGift.Title AS GiftStatus, 
		freezeSev.Title AS ServiceStatus, 
		ma.wAccountType AS CurrentAccountType, 
		aatt1.wUpdDt AS CurrentAccountTypeUpdDt, 
		ISNULL(aatt2.wAccountTypeTo, '') AS LastAccountType, 
		aatt2.wUpdDt AS LastAccountTypeUpdDt,
		ISNULL(tgaf.AgentFollowLst, '') AS AgentFollowLst,
		ISNULL(tmp.GiftTicketRID, 0) AS GiftTicketRID,
		ISNULL(tmp.GiftTicketName, '') AS GiftTicketName,
		ISNULL(tmp.IssueType, '') AS IssueType,
		ISNULL(tmp.CategoryCode, '') AS CategoryCode,
		ISNULL(tmp.IssueRule, '') AS IssueRule,
		IIF(tmp.Qty = -1 , N'無限制',CAST (ISNULL(tmp.Qty, 0) AS NVARCHAR(100))) AS Qty,
		ISNULL(tmp.UsedQty, 0) AS UsedQty,
		IIF(tmp.RemainingQty = -1 , N'無限制',CAST (ISNULL(tmp.RemainingQty, 0) AS NVARCHAR(100))) AS RemainingQty
	FROM cteAgent ma
	LEFT JOIN #tmpGiftAgentFollow tgaf ON tgaf.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.DBO.eAgentAccountTypeTranV2 aatt1 
	ON aatt1.RowID = (
		SELECT TOP 1 a1.RowID 
		FROM RollsMary.DBO.eAgentAccountTypeTranV2 a1
		WHERE a1.wAgentCodeIn = ma.wAgentCodeIn AND a1.wAccountTypeFm <> a1.wAccountTypeTo
		ORDER BY a1.RowID DESC
	)
	LEFT JOIN RollsMary.DBO.eAgentAccountTypeTranV2 aatt2
	ON aatt2.RowID = (
		SELECT a2.RowID 
		FROM RollsMary.DBO.eAgentAccountTypeTranV2 a2
		WHERE a2.wAgentCodeIn = ma.wAgentCodeIn AND a2.wAccountTypeFm <> a2.wAccountTypeTo
		ORDER BY a2.RowID DESC
		OFFSET 1 ROW
		FETCH NEXT 1 ROW ONLY
	)
	LEFT JOIN dbo.LookUpItem freezeSev ON freezeSev.RowID = (
		SELECT TOP(1) lui.RowID
		FROM dbo.LookUpItem lui
		LEFT JOIN dbo.GiftFreezeLog gfls ON gfls.AgentCodeIn = ma.wAgentCodeIn  AND gfls.Category = 'SERVICE'
		WHERE ISNULL(gfls.CurrentFreezeType, '') = lui.RecCode AND lui.RecType = 'GIFT_FREEZE_STATUS' 
		ORDER BY gfls.RowID DESC
	)
	LEFT JOIN dbo.LookUpItem freezeGift ON freezeGift.RowID = (
		SELECT TOP(1) lui.RowID
		FROM dbo.LookUpItem lui
		LEFT JOIN dbo.GiftFreezeLog gfls ON gfls.AgentCodeIn = ma.wAgentCodeIn  AND gfls.Category = 'GIFT'
		WHERE ISNULL(gfls.CurrentFreezeType, '') = lui.RecCode AND lui.RecType = 'GIFT_FREEZE_STATUS' 
		ORDER BY gfls.RowID DESC
	)
	LEFT JOIN #tmpGiftSummaryExist tmp ON tmp.AgentCodeIn = ma.wAgentCodeIn
	ORDER BY ma.wAgentCodeIn

    DROP TABLE IF EXISTS 
		#tmpGiftAgentFollow,
		#tmpGiftSummaryExist;
END

GO
