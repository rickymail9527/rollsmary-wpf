SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCompShift_ByCompNo]
	@pCompNo int,
	@pCageCodeIn varchar(14)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllCompShift
	AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime
		FROM dbo.eCompShift AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime
		FROM arch.vwCompShift AS vct WITH (nolock) 
	)
	SELECT TOP 10
		cs.wCompNo, cs.wCageCodeIn, cs.wDate, cs.wShift
		, cs.wStartDateTime, cs.wEndDateTime
	FROM cteAllCompShift AS cs
	WHERE cs.wCompNo = @pCompNo AND cs.wCageCodeIn = @pCageCodeIn
	ORDER BY wStartDateTime DESC

END
GO
