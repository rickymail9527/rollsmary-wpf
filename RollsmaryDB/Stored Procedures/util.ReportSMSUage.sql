SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[ReportSMSUage]
(
	@pDateFrom		DATETIME2,
    @pDateTo		DATETIME2
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@pDateFrom)

	;With cteAllSMSDtl AS
		(
			Select RowID, wTranID, wSendDateTime, wTel from dbo.eSMSDtl WITH (nolock)
			UNION ALL
			Select RowID, wTranID, wSendDateTime, wTel from arch.vwSMSDtl WITH (nolock) WHERE @sUseArch = 'Y'
		)
	select 
		wDate = dateadd(dd, datediff(dd, 0, wSendDatetime)+0, 0), 
		wSmsCnt = COUNT(*),
		wCnt = SUM(LEN(wTel) - LEN(REPLACE(wTel, ',', '')) + 1)
	from 
		cteAllSMSDtl d 
	where 
		d.wSendDateTime BETWEEN @pDateFrom and @pDateTo AND ISNULL(wTranID,'')!='' 
	GROUP BY 
		dateadd(dd, datediff(dd, 0, wSendDatetime)+0, 0)
	ORDER by 
		wDate

END



GO
