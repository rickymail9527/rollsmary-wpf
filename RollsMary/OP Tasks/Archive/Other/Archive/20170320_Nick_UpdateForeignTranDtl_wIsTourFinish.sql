SELECT eftd.wIsTourFinish, * 
--UPDATE eftd SET eftd.wIsTourFinish = 'Y' 
FROM dbo.eForeignTranDtl eftd
WHERE wDate < '2017-02-11'
