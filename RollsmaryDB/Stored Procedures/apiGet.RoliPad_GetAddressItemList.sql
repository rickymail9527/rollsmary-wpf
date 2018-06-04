SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

create PROCEDURE [apiGet].[RoliPad_GetAddressItemList]
(
	@pStr NVARCHAR(40),
	@pCountryCode VARCHAR(10),
	@pCountryDtlCode VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @sReferRid BIGINT;

	SELECT @sReferRid = mc.RowID FROM dbo.mCountry mc
	WHERE mc.wCountryCode = @pCountryCode

	SELECT 
		mcd.RowID, 
		mcd.wCountryDtlCode AS wCode, 
		mcd.wCName + mcd.wCSuffix AS wTitle, 
		mcd.wEName AS wTitle_Eng, 
		mcd.wLevel 
	FROM dbo.mCountryDtl mcd
	WHERE 
		(
			mcd.wCName LIKE '%' + @pStr + '%' 
			OR mcd.wEName LIKE '%' + @pStr + '%'
			OR @pStr = '')
		AND 
		(
			ISNULL(@sReferRid, 0) != 0
			AND mcd.wRefRID = @sReferRid)
	ORDER BY mcd.RowID
END





GO
