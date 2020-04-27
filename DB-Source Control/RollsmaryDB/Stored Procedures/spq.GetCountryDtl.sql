SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountryDtl]
(
	@pLevel int
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
	  [RowID]
	  ,[wCountryDtlCode]
	  ,[wRefRID]
      ,[wCName]
      ,[wEName]
      ,[wLevel]
    FROM [dbo].[mCountryDtl]
	WHERE
		@pLevel IS NULL OR [wLevel] = @pLevel
    ORDER BY 
    	[wCName], [wCountryDtlCode]
END

GO
