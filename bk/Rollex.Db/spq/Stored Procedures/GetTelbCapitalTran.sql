CREATE PROCEDURE [spq].[GetTelbCapitalTran]
	@pTelbSessionID VARCHAR(50)
AS
	SELECT wRefNo
	FROM eCapitalTran
	WHERE wTelbSessionID=@pTelbSessionID AND
	      wTranType='CS'
	      
RETURN 0