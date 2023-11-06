SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetArticleLike_ByRowID]
(						  
    @pBaseJson        nvarchar(max),
	@pRowID            BIGINT
)
AS
BEGIN
    SET NOCOUNT ON

    SET @pRowID = ISNULL(@pRowID, 0)

    DECLARE
	@sNonceToken     varchar(64),
	@sAuthByLst      nvarchar(max),
	@sAuthByGUID     UNIQUEIDENTIFIER

	SELECT 
		RowID,
        ArticleRID,
        DialCode,
        Tel,
        LikedTime
	FROM dbo.ArticleLike 
	WHERE RowID = @pRowID

END
GO
