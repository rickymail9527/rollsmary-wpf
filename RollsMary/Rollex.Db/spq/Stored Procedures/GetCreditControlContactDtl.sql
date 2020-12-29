CREATE PROCEDURE [spq].[GetCreditControlContactDtl]
(
	@pContactRID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    
	SELECT
		*
	FROM
		eCreditControlContactDtl
    WHERE
    	wContactRID = @pContactRID
END