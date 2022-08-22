SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spq].[GetSMSIOUWarnOneDayToOverdue](
	@pRefNo VARCHAR(15)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14),
			@sAgentFollowStr NVARCHAR(500)

	SELECT @sAgentCodeIn = iou.wAgentCodeIn
	FROM dbo.mAgentIOU iou
	WHERE wRefNo = @pRefNo

	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM dbo.eTeamMembers AS etm WITH (nolock)
		UNION ALL
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM arch.vwTeamMembers AS vtm WITH (nolock)
	),cteAgentFollow AS (
		SELECT ROW_NUMBER() OVER(ORDER BY mt.RowID, mafd.wIsMainInCharge DESC) AS wRowNum,maf.wTeamRid,mafd.wUsrRid, mu.wCName AS wUsrCName, md.wCName AS wDeptCName, mt.wName AS wTeamName, mafd.wIsMainInCharge
		FROM dbo.mAgentFollow maf WITH (NOLOCK)
		INNER JOIN dbo.mAgentFollowDtl mafd WITH (NOLOCK) ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
		INNER JOIN dbo.mUsr mu WITH (NOLOCK) ON mu.RowID = mafd.wUsrRid
		INNER JOIN cteAllTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN dbo.mTeam AS mt WITH (NOLOCK) ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN dbo.mDepartment AS md WITH (NOLOCK) ON md.RowID = maf.wDeptRid
		WHERE
			maf.wAgentCodeIn = @sAgentCodeIn
		AND
			maf.wStatus = 'A'
		AND 
			mafd.wStatus = 'A' 
		AND maf.wYearMth = '' 
	),cteAgentFollowMsg AS(
		SELECT aft.wTeamRid, 0 AS wMsgIndex, CONCAT(aft.wDeptCName,' - ',aft.wTeamName) AS wMsg
		FROM cteAgentFollow aft
		GROUP BY aft.wTeamRid, CONCAT(aft.wDeptCName,' - ',aft.wTeamName)

		UNION ALL

		SELECT afu.wTeamRid, IIF(afu.wIsMainInCharge = 'Y',1,2), CONCAT('- ',afu.wUsrCName,IIF(afu.wIsMainInCharge = 'Y',N'(主)',''))
		FROM cteAgentFollow afu
	),cteAgentFollowMsgOrderBy AS(
		SELECT ROW_NUMBER() OVER(ORDER BY afm.wTeamRid, afm.wMsgIndex) AS wRowNum, afm.wMsg
		FROM cteAgentFollowMsg afm
	)
	SELECT @sAgentFollowStr = CONCAT(@sAgentFollowStr,IIF(afmob.wRowNum = 1,'',CONCAT(CHAR(13),CHAR(10))),afmob.wMsg)
	FROM cteAgentFollowMsgOrderBy afmob
	ORDER BY afmob.wRowNum



	SELECT iou.wAgentCodeIn,
		   iou.wRefNo, --借貸單號
		   FORMAT(iou.wAmount/10000,'##,##0.##') AS wAmountStr, --金額
		   FORMAT(iou.wOutstanding/10000,'##,##0.##') AS wOutstandingStr, --尚欠
		   iou.wCurrCode, --貨幣
		   FORMAT(DATEADD(DAY, iou.wCreditDay - 1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))),'yyyy/MM/dd') AS wDueDateStr, --到期日
		   ma.wAgentCode_Display,
		   ma.wCName AS wAgentCName,
		   ma.wNickName AS wAgentNickName,
		   ma.wLang1,
		   ISNULL(maMD.wCName,'') AS wMDBOSS_CName,
		   ISNULL(maMD.wNickName,'') AS wMDBOSS_NickName,
		   maUp.wAgentCodeIn AS wLvlAgentCodeIn,
		   maUp.wAgentCode_Display AS wLvlAgentCode_Display,
		   maUp.wCName AS wLvlAgentCName,
		   maUp.wNickName AS wLvlAgentNickName,
		   ISNULL(maUpMD.wCName,'') AS wLvlMDBOSS_CName,
		   ISNULL(maUpMD.wNickName,'') AS wLvlMDBOSS_NickName,
		   @sAgentFollowStr AS wAgentFollowStr
	FROM dbo.mAgentIOU iou WITH (NOLOCK)
	INNER JOIN dbo.mAgent ma WITH (NOLOCK) ON iou.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mAgent maMD WITH (NOLOCK) ON maMD.wType = 'AUTH' AND maMD.wAuthIdentity = 'MDBOSS' AND ma.wAgentCodeIn = maMD.wUpLvlAgentCodeIn --幕後老闆
	INNER JOIN mAgent maUp WITH (NOLOCK) ON ma.wUpLvlAgentCodeIn = maUp.wAgentCodeIn
	LEFT JOIN dbo.mAgent maUpMD WITH (NOLOCK) ON maUpMD.wType = 'AUTH' AND maUpMD.wAuthIdentity = 'MDBOSS' AND maUp.wAgentCodeIn = maUpMD.wUpLvlAgentCodeIn --上線幕後老闆
	WHERE iou.wRefNo = @pRefNo
END 
GO
