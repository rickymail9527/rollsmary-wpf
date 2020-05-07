SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetShiftUser_SameOperate_Test] (
	/*
		版面：跟單員工List- 新增跟單員工(撞貨)  Get
		Remark: 參考舊版[dbo].[spqGetShiftUser_SameOperate]
	*/
	
	@pOperateRefNo VARCHAR(20)='',
	@pOrgOperateRefNo VARCHAR(20)=''
	)
AS

BEGIN
	SET NOCOUNT ON;
	;WITH cteStaffLst AS (
		SELECT eot.wRefNo,ecwls.RowID, ecwls.wFollowBy, CAST(NULL AS NVARCHAR(30)) AS wCName, ecwls.wStatus--,esu.wDutyCompNo,esu.wOperateLocationGrp
			FROM dbo.eOperateTran eot 
			INNER JOIN dbo.eOperateTranDtl eotd ON eot.RowID = eotd.wOperateTranRID
			INNER JOIN dbo.eOperateTranStaff ecwls ON eotd.RowID = ecwls.wOperateTranDtlRID
			--LEFT JOIN RollsMary..eShiftUser AS esu ON esu.wUserRID = ecwls.wFollowBy
			--LEFT JOIN RollsMary..mUsr mu ON ecwls.wFollowBy = mu.RowID AND mu.RowID = esu.wUserRID 
			WHERE eot.wRefNo = @pOperateRefNo AND( ecwls.wStatus = 'O' OR ecwls.wStatus = 'S' )
			-- AND  ((@pType = 'OPERATE'  AND esu.wOperateLocationGrp = @pOperateLocationGrp) OR (@pType = 'PLACE'   AND  mu.wDept = 'FRONT' AND esu.wDutyCompNo = @pCompNo)) 
			GROUP BY eot.wRefNo, ecwls.RowID,ecwls.wFollowBy,ecwls.wStatus,eotd.wSeqNo, ecwls.wStartDt
			--ORDER BY eotd.wSeqNo DESC, ecwls.wStartDt DESC
	)
	,
	cteOrgStaffLst AS (
	SELECT eot.wRefNo,ecwls.RowID, ecwls.wFollowBy,  ecwls.wStatus --,esu.wDutyCompNo,esu.wOperateLocationGrp
			FROM dbo.eOperateTran eot 
			INNER JOIN dbo.eOperateTranDtl eotd ON eot.RowID = eotd.wOperateTranRID
			INNER JOIN dbo.eOperateTranStaff ecwls ON eotd.RowID = ecwls.wOperateTranDtlRID
			--LEFT JOIN RollsMary..eShiftUser AS esu ON esu.wUserRID = ecwls.wFollowBy
			--LEFT JOIN RollsMary..mUsr mu ON ecwls.wFollowBy = mu.RowID AND mu.RowID = esu.wUserRID 
			WHERE eot.wRefNo = @porgOperateRefNo AND ( ecwls.wStatus = 'O' OR ecwls.wStatus = 'S' OR ecwls.wStatus = 'P' )
			-- AND  ((@pType = 'OPERATE'  AND esu.wOperateLocationGrp = @pOperateLocationGrp) OR (@pType = 'PLACE'   AND  mu.wDept = 'FRONT' AND esu.wDutyCompNo = @pCompNo)) 
			GROUP BY eot.wRefNo, ecwls.RowID,ecwls.wFollowBy,ecwls.wStatus,eotd.wSeqNo, ecwls.wStartDt
			--ORDER BY eotd.wSeqNo DESC, ecwls.wStartDt DESC	
	)

	SELECT s.wFollowBy ,CAST(NULL AS NVARCHAR(30)) AS wCName FROM cteStaffLst AS s
	FULL OUTER JOIN cteOrgStaffLst AS o ON s.wFollowBy = o.wFollowBy
	WHERE o.wFollowBy IS NULL
END




GO
