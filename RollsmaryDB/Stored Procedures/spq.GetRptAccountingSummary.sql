SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAccountingSummary]
(
	--版面：會計報表>會計總表
	@pYearMth VARCHAR(6)	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	;With cteAllRollTran AS
	(
		Select RowID, wCustWinLoss, wRolling, wCompNo, wDate from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wCustWinLoss, wRolling, wCompNo, wDate from dbo.eRollTran WITH (nolock)
	)
	SELECT	SUM(ert.wCustWinLoss) AS wWinLossAmt,
			SUM(ert.wRolling) AS wRollingAmt,
			0 AS wNumOfCustomers,
			ert.wCompNo,
			ert.wDate,
			CASE WHEN mc.wLocation = 'macau' THEN 'N' ELSE 'Y' END AS wIsForeign,
			mc.wCName as wCompCName
	FROM cteAllRollTran ert WITH (nolock)
	INNER JOIN mCompany mc
		ON mc.wCompNo = ert.wCompNo
	WHERE LEFT(CONVERT(VARCHAR, ert.wDate, 112), 6) = @pYearMth
	GROUP BY	ert.wCompNo,
				ert.wDate,
				mc.wLocation,
				mc.wCName
	ORDER BY ert.wCompNo,
		ert.wDate
END
GO
