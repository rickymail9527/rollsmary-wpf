CREATE PROCEDURE [spq].[GetCompExpGrp] 
--會計->公司比例設定-->公司組Combox
-- EXEC [spq].[GetCompExpGrp]
AS
BEGIN
	SET NOCOUNT ON;
	
	SELECT  RowID,
			wGrpName,
			wUpdBy,
			wUpdDt
		FROM dbo.CompExpGrp;
END
