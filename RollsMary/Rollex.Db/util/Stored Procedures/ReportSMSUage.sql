CREATE PROCEDURE [util].[ReportSMSUage]
(
	@pDateFrom		DATETIME2,
    @pDateTo		DATETIME2
)
AS
BEGIN
	SET NOCOUNT ON;
    
select 
	wDate = dateadd(dd, datediff(dd, 0, wSendDatetime)+0, 0), 
    wSmsCnt = COUNT(*),
    wCnt = SUM(LEN(wTel) - LEN(REPLACE(wTel, ',', '')) + 1)
from 
	eSmsDtl d 
where 
	d.wSendDateTime BETWEEN @pDateFrom and @pDateTo AND ISNULL(wTranID,'')!='' 
GROUP BY 
	dateadd(dd, datediff(dd, 0, wSendDatetime)+0, 0)
ORDER by 
	wDate

END