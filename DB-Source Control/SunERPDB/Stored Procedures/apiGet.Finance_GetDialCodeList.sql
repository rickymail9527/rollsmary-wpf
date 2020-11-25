SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--版面: 15.6 [BO] 獲取電話區號列表
CREATE PROCEDURE [apiGet].[Finance_GetDialCodeList]
AS
BEGIN
	SET NOCOUNT ON;

	SELECT  CONVERT(VARCHAR(5), mc.wDialCode) AS wDialCode,
			mc.wCountryCode,
			mc.wCName
	FROM  Rollsmary.dbo.mCountry mc
	ORDER BY wSeqNo

END
GO
