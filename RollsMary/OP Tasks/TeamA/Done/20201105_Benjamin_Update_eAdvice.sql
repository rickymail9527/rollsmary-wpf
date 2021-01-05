USE CRM

BEGIN	 TRAN
SELECT wAdviceStatus, wClosedDt, wDealDt, * 
--UPDATE ad SET wClosedDt=wDealDt
FROM dbo.eAdvice ad
WHERE wAdviceStatus='CLOSE'

COMMIT