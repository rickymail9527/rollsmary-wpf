SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompEnquiryTel]
	@pCompNo int = 0
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllUsrSMSTel AS (
		SELECT RowID, wDialCode, wTel, wType, wSMSGrp FROM dbo.eUsrSMSTel AS eust WITH (nolock)
		WHERE eust.wStatus <>'T'
		-- UNION ALL
		-- SELECT RowID, wDialCode, wTel, wType, wSMSGrp FROM arch.vwUsrSMSTel AS vust WITH (nolock)
	)
	SELECT '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel
	FROM cteAllUsrSMSTel eus
	WHERE 
	eus.wType = 'MANAGE'
	AND eus.wSMSGrp = 'SMS_GRP_MANAGE_ENQUIRYTEL_'+ CAST(@pCompNo AS varchar(10))
END

GO
