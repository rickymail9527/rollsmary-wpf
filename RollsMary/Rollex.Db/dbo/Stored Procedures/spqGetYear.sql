CREATE PROCEDURE [dbo].[spqGetYear]
AS
BEGIN
	SET NOCOUNT ON;

	SELECT STUFF ((
		SELECT DISTINCT ',' + wYear
			FROM [dbo].[mSettlePeriod] FOR XML PATH('')), 1, 1, '') AS wYear;
END