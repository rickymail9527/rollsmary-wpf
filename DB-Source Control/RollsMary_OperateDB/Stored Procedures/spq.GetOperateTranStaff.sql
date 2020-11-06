SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranStaff] (
/*  版面：營運管理Dtl->跟單員工
	Exec  [spq].[GetOperateTranStaff]  30138
*/
	@pOperateTranDtlRID BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT 	opts.RowID,opts.wOperateTranDtlRID, opts.wFollowBy, opts.wType, 
			opts.wStartDt,opts.wEndDt,opts.wStatus,opts.wUpdDt,opts.wAuthBy, opts.wRemark,
			-- 因為分DB,  wFollowByCName要從RollsMary取得，即SELECT wCName FROM RollsMary.dbo.mUsr WHERE RowID = wFollowBy
			-- RollsMary->[apiGet].[Op_GetValue_GetOpUsr_ByKeyList]
			CAST(NULL AS NVARCHAR) AS wFollowByCName	
		FROM dbo.eOperateTranStaff opts
		WHERE opts.wOperateTranDtlRID = @pOperateTranDtlRID 
		ORDER BY opts.RowID DESC;
END

GO
