CREATE PROCEDURE [spq].[GetAgentContact] (
	/*
		版面: 代理聯絡管理

		exec [spq].[GetAgentContact] '1000010180', 24, 0, 0, '', ''
	*/
	@pAgentCodeIn VARCHAR(14),
	@pDeptRid BIGINT,
	@pTeamRid BIGINT,
	@pUsrRid BIGINT,
	@pContactMethod VARCHAR(10),
	@pLineGrp NVARCHAR(10) --2017-05-15 R#30577 加上wLineGrp處理
	)
AS
BEGIN
	SELECT eac.RowID,
		eac.wAgentCodeIn,
		ma.wAgentCode_Display,
		eac.wCurDateTime,
		eac.wDeptRid,
		md.wCName AS wDepartmentCName,
		md.wEName AS wDepartmentEName,
		eac.wTeamRid,
		mt.wName AS wTeamName,
		eac.wContactMethod,
		eac.wContactCategory,
		eac.wContactPersonRid,
		mu.wCName AS wContactPersonCName,
		eac.wContactNumber,
		eac.wContactLocation,
		eac.wContactDateTime,
		eac.wContactContent,
		eac.wCurrCode,
		eac.wExpenseAmt,
		eac.wTeamShare,
		eac.wDeptShare,
		eac.wRemark,
		eac.wUpdBy,
		mu2.wCName AS wUpdByCName,
		eac.wUpdDt
	FROM dbo.eAgentContact eac
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = eac.wAgentCodeIn
	LEFT JOIN dbo.mDepartment md
		ON md.RowID = eac.wDeptRid
	LEFT JOIN dbo.mTeam mt
		ON eac.wTeamRid = mt.RowID
		AND mt.wYearMth = ''
	LEFT JOIN dbo.mUsr mu
		ON mu.RowID = eac.wContactPersonRid
	LEFT JOIN dbo.mUsr mu2
		ON mu2.RowID = eac.wUpdBy
	WHERE (
			eac.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			eac.wDeptRid = @pDeptRid
			OR @pDeptRid = 0
			)
		AND (
			eac.wTeamRid = @pTeamRid
			OR @pTeamRid = 0
			)
		AND (
			eac.wContactPersonRid = @pUsrRid
			OR @pUsrRid = 0
			)
		AND (
			eac.wContactMethod = @pContactMethod
			OR @pContactMethod = ''
			)
		AND eac.wStatus = 'A'
		AND (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-15 R#30577 加上wLineGrp處理
END