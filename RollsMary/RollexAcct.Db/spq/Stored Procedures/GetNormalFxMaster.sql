CREATE PROCEDURE [spq].[GetNormalFxMaster]
	 
AS
BEGIN
	SET NOCOUNT ON;
	SELECT  RowID ,
			wCurrCode ,
			wCurrDesc ,
			wUpdBy ,
			wUpdDt
	FROM    dbo.FxMaster as fm
	WHERE fm.wCurrCode NOT LIKE '%MAIN%' AND
		  fm.wCurrCode <> 'ALL'
END
