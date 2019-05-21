
CREATE PROCEDURE [spq].[GetIOUTran_BPlay] (@pBPlayTranRefNo VARCHAR(20))
AS
BEGIN
	SET NOCOUNT ON;

	SELECT wRefNo
		,wAmount
	FROM eIOUTran
	WHERE wBPlayRefNo = @pBPlayTranRefNo
		AND wTranType IN ('IO', 'CIO', 'SO')
		AND ISNULL(wIsVoid,'N') = 'N'

END