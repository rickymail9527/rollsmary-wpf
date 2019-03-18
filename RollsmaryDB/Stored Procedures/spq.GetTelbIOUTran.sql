SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelbIOUTran]
	@pTelbSessionID VARCHAR(35)
AS
     WITH cteAllIOUTran AS (
		  SELECT wRefNo, wTelbSessionID, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wTelbSessionID, wTranType FROM arch.vwIOUTran AS vit
	)
	SELECT wRefNo
	FROM cteAllIOUTran
	WHERE wTelbSessionID=@pTelbSessionID AND
	      wTranType LIKE '%O'
RETURN 0
GO
