SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OPDB_GetShiftRollingAmt_GetOperationCounterBalAudit]
/*
	版面: 轉碼->營運櫃數表 [spq].[GetOperationCounterBalAudit]->ShiftRollingAmt
*/
	@pCompNo	INT,
	@pDate		DATETIME2(6),
	@pShift		VARCHAR(1),
	@pExcludeAgentCodeIn VARCHAR(MAX),
	@sShiftRollingAmt NUMERIC(18,4) OUTPUT
AS
BEGIN
	SELECT
    	@sShiftRollingAmt = SUM(rtd.wRolling)
    FROM
    	eOperateTranDtl rtd
    INNER JOIN
    	eOperateTran rt ON rtd.wOperateTranRID = rt.RowID
	WHERE
    	rt.wAgentCodeIn NOT IN (SELECT item FROM dbo.fnSplit(@pExcludeAgentCodeIn,','))
    AND
    	rtd.wCompNo = @pCompNo
    AND
		(rtd.wDate = @pDate AND (@pShift IS NULL OR rtd.wShift<=@pShift))
END

GO
