SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

create PROCEDURE [apiGet].[RoliPad_GetCountryList]
(
	@pCountryCode CHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON;			
	
	SELECT 
		mc.RowID, mc.wCountryCode, mc.wCName, mc.wEName, mc.wDialCode, mc.wSeqNo
	FROM dbo.mCountry mc
	ORDER BY mc.wSeqNo, mc.wCountryCode
	
END





GO
