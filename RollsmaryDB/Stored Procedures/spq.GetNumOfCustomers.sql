SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetNumOfCustomers]
	--版面：會計報表>會計總表
	@pYearMth VARCHAR(6)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wDate from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.wDate,
		  COUNT(wAgentCodeIn) as wTotalCust
	FROM cteAllRollTranDtl rtd WITH (nolock)
	WHERE LEFT(CONVERT(varchar, rtd.wDate, 112), 6) = @pYearMth
	GROUP BY rtd.wDate
	order by rtd.wDate
END
GO
