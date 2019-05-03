SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetVwCompShiftList]
(
	@pCompNo int,
	@pCageCodeIn varchar(14),
	@pTop int
)
AS
BEGIN
	IF(@pTop>0)
		SELECT TOP(@pTop) wStartDateTime,wEndDateTime,wDate,wShift 
		FROM vwCompShift
		WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn 
		ORDER BY wDate DESC,wShift DESC
	ELSE
		SELECT  wStartDateTime,wEndDateTime,wDate,wShift 
		FROM vwCompShift 
		WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn 
		ORDER BY wDate DESC,wShift DESC
END



GO
