SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SC_GetRequest] (
	@pRequestID BIGINT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.SC > GetRequest
	*/
	SET NOCOUNT ON;

	SELECT eaatd.wQueryStr,
		ma.wIVRPwd,
		eaat2.RowID AS wOtherRequest
	FROM dbo.eApiAuthTran eaat
	INNER JOIN dbo.eApiAuthTranDtl eaatd
		ON eaat.RowID = eaatd.wRefRowID
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = CASE WHEN ISNULL(eaat.wAgentCodeIn_Auth, '') = '' THEN eaat.wAgentCodeIn ELSE eaat.
					wAgentCodeIn_Auth END
	LEFT JOIN dbo.eApiAuthTran eaat2 
		ON eaat.wReferGuid = eaat2.wReferGuid
		AND eaat.RowID != eaat2.RowID
		AND eaat.wType != eaat2.wType
	WHERE eaat.RowID = @pRequestID
		AND eaatd.wProcessID = 'REQUEST'
		
END

GO
