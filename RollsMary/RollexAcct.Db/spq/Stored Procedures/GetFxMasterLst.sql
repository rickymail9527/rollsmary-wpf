CREATE PROCEDURE [spq].[GetFxMasterLst]
AS
BEGIN
	SET NOCOUNT ON;
	SELECT  fm.RowID ,
			fm.wCurrCode ,
			fm.wCurrDesc ,
			fm.wUpdBy ,
			fm.wUpdDt 
	FROM    dbo.FxMaster as fm
END
