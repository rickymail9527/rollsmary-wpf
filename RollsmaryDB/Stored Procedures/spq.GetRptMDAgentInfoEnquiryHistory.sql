SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDAgentInfoEnquiryHistory]
(
	@pStartDate DATETIME2 = null,
	@pEndDate DATETIME2 = null,
	@pAgentCodeIn varchar(14) = null,
	@pAgentCName NVARCHAR(300) = null,
	@pRefNo VARCHAR(30) = null
)
AS
BEGIN
/*
	exec [spq].[GetRptMDAgentInfoEnquiryHistory] '','','','',''
	exec [spq].[GetRptMDAgentInfoEnquiryHistory] '2018-09-18 12:04:38.2951190','2018-09-19 12:04:38.2951190','','',''
	exec [spq].[GetRptMDAgentInfoEnquiryHistory] '2018-09-18 12:04:38.2951190','2018-09-19 12:04:38.2951190','',N'戶口姓名AA1',''
	exec [spq].[GetRptMDAgentInfoEnquiryHistory] '2018-09-18 12:04:38.2951190','2018-09-19 12:04:38.2951190','',N'戶口姓名AA1','1000010180-2'
*/
	;WITH cteTeam AS (
		SELECT tm.*,t.wName FROM
        dbo.eTeamMembers tm
		INNER JOIN dbo.mTeam t ON tm.wTeamRID = t.RowID AND t.wStatus = 'A' AND t.wYearMth = '' AND tm.wStatus = 'A' AND tm.wYearMth = ''
	),
	cteTeamCombineByUsrRid AS(
		SELECT t2.wUsrRID,  wTeamName = STUFF(
             (SELECT ',' + t1.wName 
              FROM cteTeam t1
              WHERE t1.wUsrRID = t2.wUsrRID
              FOR XML PATH (''))
             , 1, 1, '') from cteTeam t2
		GROUP by t2.wUsrRID
	)
	--SELECT * FROM cteTeamCombine
	SELECT 
	--euel.RowID,
	eam.wRefNo,
	CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN eami.wCName ELSE ma.wCName END AS wCName, 
	ma.wAgentCode_Display, 
	eam.wIDNo,
	CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN eami.wBirthDate ELSE ma.wBirthDate END AS wBirthDate, 
	CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN eami.wSex ELSE ma.wSex END AS wSex, 
	CASE WHEN eam.wStatus = 'C' OR eam.wAgentCodeIn = '' THEN eami.wNationality ELSE ma.wNationality END AS wNationality, 
	mc.wCName AS wNationalityCName, 
	u.wCName AS wEnquiryUsrCName,
	u.wUsrId AS wEnquiryUsrId,
	tm.wTeamName AS wEnquiryUsrTeamName,
	euel.wDateTime,
	u_FollowBy.wCName AS wFollowByCName,
	tm_FollowBy.wTeamName AS wFollowByTeamName
	FROM 
	RollsMary_Sync.dbo.eUserEnquiryLog euel INNER JOIN eAgentMD eam ON CONVERT(BIGINT,euel.wActionDesc) = eam.RowID AND euel.wPage = 'MDAGENTINFO' AND euel.wAction = 'EDIT' 
	INNER JOIN eAgentMDInfo eami ON eam.RowID = eami.wRefRID
	LEFT JOIN dbo.mAgent ma ON eam.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mCountry mc ON mc.wCountryCode = eami.wNationality
	INNER JOIN dbo.mUsr u ON euel.wUserRID = u.RowID
	INNER JOIN cteTeamCombineByUsrRid tm ON tm.wUsrRID = u.RowID
	--INNER JOIN dbo.eTeamMembers tm ON tm.wUsrRID = u.RowID AND tm.wStatus = 'A' AND tm.wYearMth = ''
	--INNER JOIN dbo.mTeam t ON tm.wTeamRID = t.RowID AND t.wStatus = 'A' AND t.wYearMth = ''
	INNER JOIN dbo.mUsr u_FollowBy ON eam.wFollowBy = u_FollowBy.RowID
	INNER JOIN cteTeamCombineByUsrRid tm_FollowBy ON tm_FollowBy.wUsrRID = u_FollowBy.RowID
	--INNER JOIN dbo.eTeamMembers tm_FollowBy ON tm_FollowBy.wUsrRID = u_FollowBy.RowID AND tm_FollowBy.wStatus = 'A' AND tm_FollowBy.wYearMth = ''
	--INNER JOIN dbo.mTeam t_FollowBy ON tm_FollowBy.wTeamRID = t_FollowBy.RowID AND t_FollowBy.wStatus = 'A' AND t_FollowBy.wYearMth = ''
	WHERE
		((ISNULL(@pStartDate,'') = '' OR ISNULL(@pEndDate,'') = '') OR (CONVERT(DATE,euel.wDateTime) BETWEEN CONVERT(DATE,@pStartDate) AND CONVERT(DATE,@pEndDate))) AND
		((ISNULL(@pAgentCodeIn,'') = '') OR (eam.wAgentCodeIn = @pAgentCodeIn)) AND
        ((ISNULL(@pAgentCName,'') = '') OR (ma.wCName = @pAgentCName)) AND
		((ISNULL(@pRefNo,'') = '') OR (eam.wRefNo = @pRefNo)) 
	ORDER BY euel.wDateTime desc
END

GO
