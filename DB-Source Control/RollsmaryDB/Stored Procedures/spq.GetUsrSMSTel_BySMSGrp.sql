SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrSMSTel_BySMSGrp]
	@pSMSGrp varchar(50) = '',
	@pType varchar(10)
	
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllUsrSMSTel AS (
		SELECT RowID, wDialCode, wTel, wSMSGrp, wType FROM dbo.eUsrSMSTel AS eust WITH (nolock)
		WHERE eust.wStatus <> 'T'
		-- UNION ALL
		-- SELECT RowID, wDialCode, wTel, wSMSGrp, wType FROM arch.vwUsrSMSTel AS vust WITH (nolock)
	)
	SELECT '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp
	FROM cteAllUsrSMSTel eus 
	WHERE eus.wSMSGrp = @pSMSGrp
	AND 
		eus.wType = @pType
END

GO
