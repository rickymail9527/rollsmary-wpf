SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetOpsSettlePeriod_ByDateTime]
(
/*用于OP#20207  OPSMAN 營運總匯SMS 6/29 取得全月的開始時間, 結束時間
DECLARE @sDate  AS Datetime =  dbo.fnUTC8Now();
 exec  [apiGet].[OP_GetOpsSettlePeriod_ByDateTime] @sDate
*/
	@pDateTime	AS datetime2(7)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt
		FROM dbo.mSettlePeriod msp
		WHERE  @pDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95;
END
GO
