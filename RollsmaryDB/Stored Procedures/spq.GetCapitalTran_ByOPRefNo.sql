SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCapitalTran_ByOPRefNo] (
	@pOperateRefNo		VARCHAR(30)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wAmount, wOperateRefNo, wAgentCodeIn FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAmount, wOperateRefNo, wAgentCodeIn FROM arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT SUM(ect.wAmount) AS wHoldAmt
	FROM cteAllCapitalTran ect
	WHERE ect.wOperateRefNo = @pOperateRefNo
	GROUP BY ect.wAgentCodeIn

END


GO
