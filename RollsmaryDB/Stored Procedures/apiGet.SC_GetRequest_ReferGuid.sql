SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SC_GetRequest_ReferGuid] (
	@pReferGuid varchar(50)
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.CISCO > GetRequest
	*/
	SET NOCOUNT ON;

	DECLARE @sReferGuid VARCHAR(50) = @pReferGuid

	SELECT 
	eaat.RowID AS wRequestID
	,eaatd.wQueryStr
	FROM dbo.eApiAuthTran eaat
	INNER JOIN dbo.eApiAuthTranDtl eaatd
		ON eaat.RowID = eaatd.wRefRowID
	WHERE eaat.wReferGuid = @sReferGuid
		AND eaatd.wProcessID = 'REQUEST'
		AND eaat.wType = 'SUN'
		
END




GO
