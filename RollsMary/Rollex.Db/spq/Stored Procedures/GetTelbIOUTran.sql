CREATE PROCEDURE [spq].[GetTelbIOUTran]
	@pTelbSessionID VARCHAR(35)
AS
	SELECT wRefNo
	FROM eIOUTran
	WHERE wTelbSessionID=@pTelbSessionID AND
	      wTranType LIKE '%O'
RETURN 0