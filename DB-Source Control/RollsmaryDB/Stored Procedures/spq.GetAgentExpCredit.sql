SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentExpCredit] (
/*
	版面:	消費->消費批額管理;
	Remark:
	exec [spq].[GetAgentExpCredit] '','',''
*/
	@pUpLvlAgentCodeIn VARCHAR(14),
	@pAgentCodeIn VARCHAR(14),
	@pLineGrp	NVARCHAR(12)='V'						--R#32101 處理  wLineGrp 20170612
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT ma.RowID,
		ma.wAgentCodeIn,
		ma.wAgentCode,
		ma.wAgentCode_Old,
		ma.wAgentCode_Display,
		isnull(mae.wExpCreditAmt, 0) AS wExpCreditAmt,
		mae.wStopExp,
		mae.wExpAutoPay,
		mae.wUpdBy,
		mae.wUpdDt
	FROM dbo.mAgent ma
	LEFT JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE (ma.wUpLvlAgentCodeIn = @pUpLvlAgentCodeIn OR @pUpLvlAgentCodeIn = '')
		AND (ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND ma.wType = 'AGENT'
		AND ma.wStatus = 'A'
		AND ma.wAgentLevel >= 3
		AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)	--R#32101 處理  wLineGrp 20170612
END
GO
