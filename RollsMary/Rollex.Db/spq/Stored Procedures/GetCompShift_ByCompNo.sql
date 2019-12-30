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
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT TOP 10
		cs.wCompNo, cs.wCageCodeIn, cs.wDate, cs.wShift
		, cs.wStartDateTime, cs.wEndDateTime
	FROM eCompShift AS cs
	WHERE cs.wCompNo = @pCompNo AND cs.wCageCodeIn = @pCageCodeIn
	ORDER BY wStartDateTime DESC

END