CREATE PROCEDURE [spq].[GetBalanceSheetReport]
(
/*
   1.只有Rollex舊版用到 - >會計 - >資產負債表(會計)
   2.RollsMary用另外一個sp: [spq].[GetRptBalanceSheet]
   EXEC [spq].[GetBalanceSheetReport] 0, '', null, null, ''
*/

    @pCompNo	  AS	int ,			-- 0 for all 
	@pDeptCode	  AS	NVARCHAR(10),	-- '' for all
    @pFromDate	  AS	DATETIME,		-- null for all 
	@pToDate	  AS	DATETIME,		-- null for all
	@pLineGrp	  AS	NVARCHAR(10)	-- '' for all
)
AS
BEGIN
	SET NOCOUNT ON
	
	SELECT  IsNull(t1.RowID, 0) as RowID, t1.wCompNo, c.wAcctCode, c.wParentAcctCode, c.wLevel, c.wAcctGrp, c.wBankAcct, c.wAcctNo, c.wAcctName
			, c.wHidden, c.wAcctType, c.wRepType, c.wNormBal, c.wTotalLvl, c.wExtraLine, c.wSplAcct, c.wSysFlag
			, c.wCurrCode, t1.wUpdBy, t1.wUpdDt, IsNull(t1.wDeptName, '') as wDeptName, IsNull(t1.wDeptCode, '') as wDeptCode
			, IsNull(t1.wCurAmt, 0) as wCurAmt, IsNull(t1.wPerAmt,0) as wPerAmt
		FROM GlCoa c
		LEFT JOIN
		(SELECT IsNull(b.wCompNo, @pCompNo) as wCompNo, b.RowID, b.wYear, b.wMonth, b.wAcctCode, b.wDeptCode, b.wCurrCode, b.wCurAmt, b.wPerAmt, b.wUpdBy, b.wUpdDt, d.wDeptName
			FROM  
				GlBalance b
			LEFT JOIN GlDept d ON d.wDeptCode = b.wDeptCode
			WHERE b.wDeptCode = (case when @pDeptCode = '' then b.wDeptCode else @pDeptCode end)
			) as t1
		ON c.wAcctCode = t1.wAcctCode
	WHERE c.wAcctGrp >= 1 AND c.wAcctGrp <= 4	
	AND (IsNull(t1.wCompNo, @pCompNo) = (case when @pCompNo = 0 then IsNull(t1.wCompNo, @pCompNo) else @pCompNo end))
	AND (c.wUpdDt >= IsNull(@pFromDate, c.wUpdDt) AND c.wUpdDt <= IsNull(@pToDate, c.wUpdDt))
END