SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetArticleLikeList]
(						  
    @pBaseJson        nvarchar(max),
	@pArticleRID            BIGINT,
    @pSearchOption      nvarchar(30),
    @pSortColumnName    varchar(30), -- DialCode, Tel, LikedTime
    @pIsSortAscending   bit, 
    @pPageNo            int,
    @pPageSize          int,
	@pErrCode         int = 0 OUT,
	@pErrMsg          nvarchar(200) OUT
)
AS
BEGIN
    SET NOCOUNT ON

    SET @pArticleRID = ISNULL(@pArticleRID, 0)
	SET @pSearchOption = ISNULL(@pSearchOption, '%')
    SET @pSortColumnName = ISNULL(@pSortColumnName, '')
	SET @pIsSortAscending =ISNULL(@pIsSortAscending, 0)
	SET @pPageNo = ISNULL(@pPageNo, 0)
	SET @pPageSize = ISNULL(@pPageSize, 0)

    DECLARE
	@sNonceToken     varchar(64),
	@sAuthByLst      nvarchar(max),
	@sAuthByGUID     UNIQUEIDENTIFIER,
	@sSort VARCHAR(30)

    SET @pErrCode = 0 
	SET @pErrMsg = ''

    --SELECT *
    --INTO   #BaseJsonDataTable
    --FROM
    --    dbo.fnGetBaseJson(@pBaseJson)


    CREATE TABLE #sResultTable_GetArticleLikeList
	(
		RowID bigint,
		ArticleRID bigint,
		DialCode varchar (5),
		Tel varchar (50),
		LikedTime datetime2
		--, RecordCount INT
	)

	IF @pPageNo = 0 BEGIN
        SET @pPageNo = 1
        SET @pPageSize = 2100000000
    END
    ELSE IF @pPageSize = 0 BEGIN
        SET @pPageSize = 20
    END

	IF @pSortColumnName IN ('DialCode', 'Tel', 'LikedTime') BEGIN
		SET @sSort = @pSortColumnName
	END
	ELSE IF @pSortColumnName = '' BEGIN
		SET @sSort = 'LikedTime'
	END
	ELSE BEGIN
		SET @pErrCode = 5059
		SET @pErrMsg = 'Invalid value of SortColumnName, @pSortColumnName=' + ISNULL(@pSortColumnName, 'NULL')
		RETURN -1
	END


	INSERT INTO #sResultTable_GetArticleLikeList
	(
	    RowID,
	    ArticleRID,
	    DialCode,
	    Tel,
	    LikedTime
	    --, RecordCount
	)
    SELECT
	    RowID,
	    ArticleRID,
	    DialCode,
	    Tel,
	    LikedTime
        --, RecordCount = COUNT(1) OVER()
    FROM dbo.ArticleLike
    WHERE (ArticleRID = @pArticleRID OR @pArticleRID = 0)
    AND IsLiked = 1
    AND (DialCode + Tel LIKE '%' + @pSearchOption + '%')


	--SELECT @pPageNo, @pPageSize,
	--srtgall.* FROM #sResultTable_GetArticleLikeList AS srtgall


	SELECT * FROM #sResultTable_GetArticleLikeList AS srtgal
	ORDER BY 
	CASE WHEN @sSort = 'DialCode' AND @pIsSortAscending = 0 THEN
		DialCode
	END DESC,
	CASE WHEN @sSort = 'DialCode' AND @pIsSortAscending <> 0 THEN
		DialCode
	END,
	CASE WHEN @sSort = 'Tel' AND @pIsSortAscending = 0 THEN
		Tel
	END DESC,
	CASE WHEN @sSort = 'Tel' AND @pIsSortAscending <> 0 THEN
		Tel
	END,
	CASE WHEN @sSort = 'LikedTime' AND @pIsSortAscending = 0 THEN
		LikedTime
	END	DESC,
	CASE WHEN @sSort = 'LikedTime' AND @pIsSortAscending <> 0 THEN
		LikedTime
	END

	OFFSET (@pPageNo -1) * @pPageSize ROWS FETCH NEXT @pPageSize ROWS ONLY

	DROP TABLE IF EXISTS #sResultTable_GetArticleLikeList


END
GO
