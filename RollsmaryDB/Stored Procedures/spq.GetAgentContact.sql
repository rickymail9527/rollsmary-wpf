SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentContact] (
	/*
		版面: 代理聯絡管理


	*/
	@pAgentCodeIn VARCHAR(14),
	@pDeptRid BIGINT,
	@pTeamRid BIGINT,
	@pUsrRid BIGINT,
	@pContactMethod VARCHAR(10),
	@pFmDate DATETIME2,
    @pToDate DATETIME2,
	@pLineGrp NVARCHAR(10) ,--2017-05-15 R#30577 加上wLineGrp處理
	@pPageNum		AS int = 1,
	@pPageSize		AS int = 20
	/*
		exec [spq].[GetAgentContact] '1000010180', 24
	*/

	)
AS
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchAgentContact VARCHAR(1);

		SET @sTable = 'eAgentContact';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchAgentContact OUTPUT;	--varchar(1)

	;WITH cteAllAgentContact AS (
	   SELECT RowID, wAgentCodeIn, wCurDateTime, wDeptRid, wTeamRid, wContactMethod, wContactCategory, wContactPersonRid,
	   wContactNumber, wContactLocation, wContactDateTime, wCurrCode, wContactContent, wExpenseAmt, wTeamShare, wDeptShare,
	   wRemark, wUpdBy, wUpdDt, wStatus
	   FROM dbo.eAgentContact AS eac
	   UNION ALL
	   SELECT RowID, wAgentCodeIn, wCurDateTime, wDeptRid, wTeamRid, wContactMethod, wContactCategory, wContactPersonRid,
	   wContactNumber, wContactLocation, wContactDateTime, wCurrCode, wContactContent, wExpenseAmt, wTeamShare, wDeptShare,
	   wRemark, wUpdBy, wUpdDt, wStatus 
	   FROM arch.vwAgentContact AS vac WHERE @sUseArchAgentContact = 'Y'
	), cteAgentContact AS (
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
	FROM cteAllAgentContact eac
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
		AND eac.wCurDateTime BETWEEN @pFmDate AND @pToDate
		AND (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-15 R#30577 加上wLineGrp處理
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM cteAgentContact
	)
	SELECT eac.RowID,
		eac.wAgentCodeIn,
		eac.wAgentCode_Display,
		eac.wCurDateTime,
		eac.wDeptRid,
		eac.wDepartmentCName,
		eac.wDepartmentEName,
		eac.wTeamRid,
		eac.wTeamName,
		eac.wContactMethod,
		eac.wContactCategory,
		eac.wContactPersonRid,
		eac.wContactPersonCName,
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
		eac.wUpdByCName,
		eac.wUpdDt,
		tCount.wRecordCount
	FROM cteAgentContact eac,
		tCount
	ORDER BY RowID OFFSET(@pPageNum - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

END




GO
