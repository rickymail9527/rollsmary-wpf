SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelbCapitalTran]
	@pTelbSessionID VARCHAR(50)
AS
	;WITH cteAllCapitalTran AS (
		SELECT RowID, wRefNo, wTelbSessionID, wTranType FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo, wTelbSessionID, wTranType FROM arch.vwCapitalTran AS vct WITH (nolock) 
	)
	SELECT wRefNo
	FROM cteAllCapitalTran
	WHERE wTelbSessionID=@pTelbSessionID AND
	      wTranType='CS'
	      
RETURN 0

GO
