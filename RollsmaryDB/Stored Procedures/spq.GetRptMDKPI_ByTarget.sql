SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDKPI_ByTarget] (
	@pYearMth AS VARCHAR (6)) 
	AS
BEGIN
    SET NOCOUNT ON;
	/* ----Agent Group----
	BOOKING_AGENT_RATIO_TARGET
	CASH_ROLLING_RATIO_TARGET
	CNY_ROLLING_RATIO_TARGET
	CREDIT_ROLLING_RATIO_TARGET
	FOREIGN_ROLLING_RATIO_TARGET
	--GROUP_TTL_ROLLING_RATIO_TARGET
	MARKER_RTN_RATIO_TARGET
	OPERATE_ROLLING_RATIO_TARGET
	OVERSEA_ROLLING_RATIO_TARGET
	RETENTION_RATIO_TARGET

	---Player Group----
	BOOKING_AGENT_RATIO_TARGET
	--CASH_ROLLING_RATIO_TARGET
	CNY_ROLLING_RATIO_TARGET
	--CREDIT_ROLLING_RATIO_TARGET
	FOREIGN_ROLLING_RATIO_TARGET
	GROUP_TTL_ROLLING_RATIO_TARGET
	MARKER_RTN_RATIO_TARGET
	OPERATE_ROLLING_RATIO_TARGET
	OVERSEA_ROLLING_RATIO_TARGET
	RETENTION_RATIO_TARGET
	*/

	;WITH cteRole AS (
		SELECT rt.wRole, rt.wGroupID
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType LIKE '%_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
		GROUP BY rt.wRole, rt.wGroupID
	), cteBOOKING_AGENT AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'BOOKING_AGENT_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	), cteCASH_ROLLING AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'CASH_ROLLING_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	), cteCNY_ROLLING AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'CNY_ROLLING_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	), cteCREDIT_ROLLING AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'CREDIT_ROLLING_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	), cteFOREIGN_ROLLING AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'FOREIGN_ROLLING_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	), cteGROUP_TTL_ROLLING AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'GROUP_TTL_ROLLING_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	), cteMARKER_RTN AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'MARKER_RTN_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	), cteOPERATE_ROLLING AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'OPERATE_ROLLING_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	), cteOVERSEA_ROLLING AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'OVERSEA_ROLLING_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	), cteRETENTION AS (
		SELECT rt.wRole, rt.wGroupID, rt.wTarget
		FROM dbo.eRoleTarget rt
		INNER JOIN dbo.mDepartment md ON md.RowID = rt.wDeptRid
		WHERE rt.wType = 'RETENTION_RATIO_TARGET' AND rt.wStatus = 'A' 
		AND rt.wYearMth = @pYearMth
		AND md.wCode = 'DEVELOP'
	)
	SELECT cr.wRole, 
		cr.wGroupID,
		ISNULL(cba.wTarget,0) AS wBookingAgent,
		ISNULL(ccra.wTarget,0) AS wCashRolling,
		ISNULL(ccrl.wTarget,0) AS wCNYRolling,
		ISNULL(ccdr.wTarget,0) AS wCreditRolling,
		ISNULL(cfr.wTarget,0) AS wForeignRolling,
		ISNULL(cgtr.wTarget,0) AS wGroupTTLRolling,
		ISNULL(cmr.wTarget,0) AS wMarkerReturn,
		ISNULL(copr.wTarget,0) AS wOperateRolling,
		ISNULL(cor.wTarget,0) AS wOverseaRolling,
		ISNULL(crt.wTarget,0) AS wRetention
	FROM cteRole cr
	LEFT JOIN cteBOOKING_AGENT cba ON cba.wRole = cr.wRole AND cba.wGroupID = cr.wGroupID
	LEFT JOIN cteCASH_ROLLING ccra ON ccra.wRole = cr.wRole AND ccra.wGroupID = cr.wGroupID
	LEFT JOIN cteCNY_ROLLING ccrl ON ccrl.wRole = cr.wRole AND ccrl.wGroupID = cr.wGroupID
	LEFT JOIN cteCREDIT_ROLLING ccdr ON ccdr.wRole = cr.wRole AND ccdr.wGroupID = cr.wGroupID
	LEFT JOIN cteFOREIGN_ROLLING cfr ON cfr.wRole = cr.wRole AND cfr.wGroupID = cr.wGroupID
	LEFT JOIN cteGROUP_TTL_ROLLING cgtr ON cgtr.wRole = cr.wRole AND cgtr.wGroupID = cr.wGroupID
	LEFT JOIN cteMARKER_RTN cmr ON cmr.wRole = cr.wRole AND cmr.wGroupID = cr.wGroupID
	LEFT JOIN cteOPERATE_ROLLING copr ON copr.wRole = cr.wRole AND copr.wGroupID = cr.wGroupID
	LEFT JOIN cteOVERSEA_ROLLING cor ON cor.wRole = cr.wRole AND cor.wGroupID = cr.wGroupID
	LEFT JOIN cteRETENTION crt ON crt.wRole = cr.wRole AND crt.wGroupID = cr.wGroupID

END;
GO
