CREATE PROCEDURE [spq].[GetGlVou_ByRowID](
	/*
	  exec [spq].[GetGlVou_ByVouID] 30
	*/
    @pRowID	Bigint
)
AS
	SET NOCOUNT ON;
	SELECT RowID, wVouId, wVouPrefix, wVouYearMth, wVouNo, wVouDate,
	       wRemark, wVouImage, wUpdBy, wUpdDt, wIsReviewed, wReviewUpdBy,
		   wLocationGrp
		FROM [dbo].[GlVou]
		WHERE RowID = @pRowID;

RETURN 0
