CREATE PROCEDURE [spq].[GetCompanyLineGrp]
AS
BEGIN
	SELECT * FROM mCompanyLineGrp WHERE wExpireYearMth = ''
END
