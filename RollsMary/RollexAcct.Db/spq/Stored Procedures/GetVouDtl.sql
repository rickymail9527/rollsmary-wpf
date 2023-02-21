--spqGetVwVouDtl
CREATE PROCEDURE [spq].[GetVouDtl]
(
  --會計 ->票單管理
  @_vouId AS int
)
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteView AS(
		SELECT  vd.RowID, vd.wVouId, vd.wCompNo, vd.wDeptCode, vd.wAcctCode, vd.wShare, vd.wRefNo, vd.wVouDesc, vd.wBalType, vd.wVouAmt, vd.wCurrCode, vd.wCurrRate, 
                vd.wVouAmtMain, vd.wUpdBy, vd.wUpdDt, vd.wIsAutoGen, c.wAcctName, d.wDeptName, (CASE WHEN vd.wCompNo = 0 THEN N'集團' ELSE rc.wCName END) 
                AS wCompName, vd.wVouDtlId, v.wVouYearMth, vd.wEventCode, rc.wLocationGrp
		FROM    dbo.GlVouDtl AS vd LEFT OUTER JOIN
				dbo.GlVou AS v ON vd.wVouId = v.wVouId LEFT OUTER JOIN
				dbo.GlCoa AS c ON vd.wAcctCode = c.wAcctCode LEFT OUTER JOIN
				dbo.GlDept AS d ON vd.wDeptCode = d.wDeptCode LEFT OUTER JOIN
				dbo.RollsMary_Company AS rc ON vd.wCompNo = rc.wCompNo
	) 
	SELECT *
	FROM cteView AS w
	WHERE (w.wVouId = @_vouId OR @_vouId=-1)			
END