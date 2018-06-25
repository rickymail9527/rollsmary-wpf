CREATE PROCEDURE [spq].[GetVouPrefixList]
AS
BEGIN
	SET NOCOUNT ON;
	SELECT  v.RowID ,v.wVouPrefix, v.wVouPrefixDesc 
	FROM    dbo.VouPrefix as v
END
