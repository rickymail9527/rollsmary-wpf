CREATE PROCEDURE [spq].[GetCreditControlContact_ByRowID]
(
	@pRowID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
    
	SELECT
		*,
		wIOUOutstadningTTL = wIOUOutstanding + wIOUOutstandingF + wIOUOutstandingY
	FROM
		eCreditControlContact
    WHERE
    	RowID = @pRowID
END