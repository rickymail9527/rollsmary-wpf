SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompShift_FirstRow_Queue]
(	/*Get 所有Field,  SELECT * FROM eCompShift
	For sync to Cali*/
	@pCompNo int,
	@pCageCodeIn varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT TOP 1
		cs.wCompNo, cs.wCageCodeIn, cs.wDate, cs.wShift
		, cs.wStartDateTime, cs.wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp
		FROM eCompShift AS cs
		WHERE cs.wCompNo = @pCompNo AND cs.wCageCodeIn = @pCageCodeIn
		ORDER BY wDate DESC, wShift DESC;
END
GO
