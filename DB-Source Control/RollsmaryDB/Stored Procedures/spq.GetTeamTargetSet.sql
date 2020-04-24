SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetTeamTargetSet] '',0,'','',0,'201710'
CREATE PROCEDURE [spq].[GetTeamTargetSet] (
	/*
		版面: 組別目標設定
	*/
	@pTeamName NVARCHAR(30) = N'',
	@pDeptRid BIGINT = 0,
	@pDeptCode VARCHAR(20) = '',
	@pLineGrp NVARCHAR(10) = N'',
	@pTeamRid BIGINT,
	@pYearMth VARCHAR(6) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamTarget VARCHAR(1);

		SET @sTable = 'eTeamTarget';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTeamTarget OUTPUT;	--varchar(1)

	;WITH cteAllTeamTarget AS (
		SELECT RowID, wDeptRid, wCurDateTime, wTeamRid, wYearMth, wType, wTarget, wPoint, wStatus, wUpdBy, wUpdDt
		FROM dbo.eTeamTarget AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wDeptRid, wCurDateTime, wTeamRid, wYearMth, wType, wTarget, wPoint, wStatus, wUpdBy, wUpdDt 
		FROM arch.vwTeamTarget AS vtt WITH (nolock) WHERE @sUseArchTeamTarget = 'Y'
	)
	SELECT ett.RowID,
		ett.wDeptRid,
		md.wCode AS wDeptCode,
        md.wUserLineGrp,
		md.wCName AS wDeptName,
		ett.wCurDateTime,
		ett.wTeamRid,
		mt.wName AS wTeamName,
		ett.wYearMth,
		ett.wType,
		ett.wTarget,
		ett.wPoint,
		ett.wStatus,
		ett.wUpdBy,
		mu.wCName as wUpdByCName,
		ett.wUpdDt
	FROM cteAllTeamTarget ett
	INNER JOIN dbo.mDepartment md
		ON ett.wDeptRid = md.RowID
	LEFT JOIN dbo.mTeam mt
		ON ett.wTeamRid = mt.RowID
		AND mt.wYearMth = ''
	LEFT OUTER JOIN mUsr mu
		ON ett.wUpdBy = mu.RowID
	WHERE (
			ett.wDeptRid = @pDeptRid
			OR @pDeptRid = 0
			)
		AND (
			ett.wTeamRID = @pTeamRid
			OR ISNULL(@pTeamRid, 0) = 0
			)
		AND (
			md.wCode = @pDeptCode
			OR @pDeptCode = ''
			)
		AND (
			mt.wName LIKE N'%' + @pTeamName + N'%'
			OR @pTeamName = N''
			)
		AND (
			md.wUserLineGrp = @pLineGrp
			OR @pLineGrp = ''
			)
		AND (
			ett.wYearMth = @pYearMth
			OR @pYearMth= ''
		)
		AND ett.wStatus = 'A'
END;



GO
