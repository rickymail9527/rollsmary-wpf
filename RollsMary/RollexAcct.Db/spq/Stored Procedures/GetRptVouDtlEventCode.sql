------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Sum
-- Procedure Name: [spq].[GetVouList]
------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptVouDtlEventCode] 
(
	@pEventCode AS NVARCHAR(50)
)

AS
SET NOCOUNT ON
SET XACT_ABORT ON

SELECT ROW_NUMBER() OVER (
		ORDER BY wEventCode
		) AS RowID,
	RTRIM(LTRIM(wEventCode)) AS wEventCodeType,
	wEventCode
FROM dbo.GlVouDtl gvd
WHERE ISNULL(wEventCode, '') <> ''
AND (@pEventCode = '' OR gvd.wEventCode = @pEventCode)
GROUP BY wEventCode