CREATE PROCEDURE [spq].[GetSMSSentSuccessful]
(
	@pType		VARCHAR(50),
	@pReferRid	BIGINT
)
AS
BEGIN
	SELECT * FROM eSMS WHERE wType = @pType AND wReferRid = @pReferRid
END