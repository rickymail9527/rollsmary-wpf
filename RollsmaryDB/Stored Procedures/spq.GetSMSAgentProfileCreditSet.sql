SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentProfileCreditSet](   
/*
	版面:  call api: 1.1.16 SetRequestIDV2 for  SET_AG_DOWN_CONDITIONSET 後call sp: [apiSet].[SUN_SetAgentProfileDownConditionSet] 後發SMS,
					 或者React取消申請的時候發
	Remark: R#60557, OP#31878, 通知信息SMS,有新的批額要處理會發SunPeople訊息到信貸部的群組中和股東的MD/VIP跟進人
	exec [spq].[GetSMSAgentProfileCreditSet] 99000000010227,'C'
*/
	@pRowID BIGINT, --SUNERP.dbo.AgentProfileCreditSetHist.RowID
	@pCreditStatus VARCHAR(1) --發SMS時的狀態，O待審批 / C已完成 /R已取消
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentFollowStr NVARCHAR(200)

	DECLARE @sRtn TABLE(
		RowID BIGINT NOT NULL,
		wFromCreditAmt NUMERIC(18,4) NOT NULL,
		wToCreditAmt NUMERIC(18,4) NOT NULL,
		wFromCreditAmt10kStr VARCHAR(30),
		wToCreditAmt10kStr VARCHAR(30),
		wShareAgentCodeIn VARCHAR(14),
		wShareAgentCode_Display NVARCHAR(30),
		wShareAgentCName NVARCHAR(50),
		wDownLvlAgentCodeIn VARCHAR(14),
		wDownLvlAgentCode_Display NVARCHAR(30),
		wDownLvlAgentCName NVARCHAR(50),
		wAgentFollowStr NVARCHAR(200),
		wCurrCode VARCHAR(3),
		wCreditStatus VARCHAR(1),
		wCrtTimestamp DATETIME2(7) NOT NULL
	)

	INSERT INTO @sRtn
	(
	    RowID,
	    wFromCreditAmt,
	    wToCreditAmt,
	    wFromCreditAmt10kStr,
	    wToCreditAmt10kStr,
	    wShareAgentCodeIn,
	    wShareAgentCode_Display,
	    wShareAgentCName,
	    wDownLvlAgentCodeIn,
	    wDownLvlAgentCode_Display,
	    wDownLvlAgentCName,
	    wAgentFollowStr,
	    wCurrCode,
	    wCreditStatus,
	    wCrtTimestamp
	)
	SELECT apcsh.RowID,
		apcsh.OrgCreditAmt,
		apcsh.CreditAmt,
		FORMAT(apcsh.OrgCreditAmt/10000,'#,##0.####'),
		FORMAT(apcsh.CreditAmt/10000,'#,##0.####'),
		mauplvl.wAgentCodeIn,
		mauplvl.wAgentCode_Display,
		mauplvl.wCName AS wShareAgentCName,
		ma.wAgentCodeIn AS wDownLvlAgentCodeIn,
		ma.wAgentCode_Display AS wDownLvlAgentCode_Display,
		ma.wCName AS wDownLvlAgentCName,
		N'',
		apcsh.CurrCode AS wCurrCode,
		ISNULL(@pCreditStatus,apcsh.CreditStatus) AS wCreditStatus,
		apcsh.CrtTimestamp AS wCrtTimestamp
	FROM SUNERP.dbo.AgentProfileCreditSetHist apcsh WITH(NOLOCK)
	LEFT JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = apcsh.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent mauplvl WITH(NOLOCK) ON mauplvl.wAgentCodeIn = ma.wUpLvlAgentCodeIn
	WHERE apcsh.RowID = @pRowID

	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM dbo.eTeamMembers etm WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM arch.vwTeamMembers vtm WITH (NOLOCK)
	),cteAgentFollow AS(
		SELECT ROW_NUMBER() OVER(ORDER BY mu.wDept, mt.wName, mu.wCName) AS wRowNum, 
			   CONCAT(mt.wName,'-',mu.wCName,IIF(mu.wDept = 'DEVELOP','(MD)','(VIP)')) AS wAgentFollowStr
		FROM @sRtn sr
		INNER JOIN dbo.mAgentFollow maf WITH(NOLOCK) ON maf.wAgentCodeIn = sr.wShareAgentCodeIn
		INNER JOIN dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
		INNER JOIN cteAllTeamMembers etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN dbo.mTeam mt WITH(NOLOCK) ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = mafd.wUsrRid
		WHERE maf.wStatus = 'A' AND
			mafd.wStatus = 'A'  AND		
			mu.wDept IN ('DEVELOP', 'HOUSEKEEPER') AND
			mafd.wIsMainInCharge = 'Y' AND
			maf.wYearMth = '' 
	)
	SELECT @sAgentFollowStr = CONCAT(@sAgentFollowStr,IIF(wRowNum = 1,'',CONCAT(CHAR(13),CHAR(10))),caf.wAgentFollowStr)
	FROM cteAgentFollow caf
	ORDER BY caf.wRowNum

	UPDATE @sRtn
	SET wAgentFollowStr = ISNULL(@sAgentFollowStr,'')

	SELECT *
	FROM @sRtn

END
GO
