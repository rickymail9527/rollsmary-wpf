
CREATE PROCEDURE [spq].[GetCapitalTran_BPlay] (@pBPlayTranRefNo VARCHAR(20))
AS
BEGIN
	SET NOCOUNT ON;

	SELECT wRefNo
		,wAmount
	FROM eCapitalTran
	WHERE wBPlayRefNo = @pBPlayTranRefNo
		AND wType = 'H'
		AND ISNULL(wIsVoid,'N') = 'N'
END