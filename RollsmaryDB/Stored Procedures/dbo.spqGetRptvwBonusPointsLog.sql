SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- spqGetRptvwBonusPointsLog '201405','A'
CREATE PROCEDURE [dbo].[spqGetRptvwBonusPointsLog]
(	
	@pYearMth varchar(6),
	@pStatusA as varchar(1)
)
AS
BEGIN
	-- select top 1000 * from vwBonusPointsLog
	SET @pStatusA = ISNULL(@pStatusA,'');
	
	SELECT * FROM vwBonusPointsLog
	WHERE (@pYearMth = wYearMth)
	AND (@pStatusA = '' OR @pStatusA = wStatusA)
	
END


GO
