SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetMainCompCage]
(
	@sMainCompNo int
)
RETURNS varchar(14)
AS
BEGIN
	DECLARE @sMainCageCodeIn varchar(14)
	
	SET @sMainCageCodeIn = (SELECT TOP 1 mc.wCageCodeIn FROM mCage mc WHERE mc.wCompNo = @sMainCompNo ORDER BY mc.wCageCode)

	RETURN @sMainCageCodeIn
END
GO
