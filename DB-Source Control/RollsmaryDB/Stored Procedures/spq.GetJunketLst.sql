SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetJunketLst]
    @pJunketCode    AS varchar(10),	
	@pCName			AS nvarchar(50),
	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
	SET NOCOUNT ON;
		SET @pJunketCode = ISNULL(@pJunketCode,'');
		SET @pCName = ISNULL(@pCName, '');
		SET @pSort = ISNULL(@pSort, 'DEFAULT');
		SET @pPageSize = ISNULL(@pPageSize, 0);
		SET @pPageNum = ISNULL(@pPageNum, 1);
		IF @pPageSize <= 0
			SET @pPageSize = 0;
		WITH cteData
	    AS (
		SELECT  c.RowID ,c.wCompNo ,c.wJunketCode ,c.wCName ,c.wEName ,
		        c.wStatus ,c.wUpdBy ,c.wUpdDt,p.wCName AS wUpdCName,co.wCName AS wCompCName
		FROM [dbo].[mJunket] AS c LEFT OUTER JOIN
		     [dbo].[mUsr] AS p ON p.RowID = c.wUpdBy LEFT JOIN 
			 dbo.mCompany AS co WITH (NOLOCK) ON c.wCompNo = co.wCompNo 
		WHERE (@pJunketCode = '' OR c.wJunketCode = @pJunketCode) AND
			(@pCName = '' OR c.wCName LIKE '%'+@pCName+'%')
			)
			,cteCnt
		AS (
		    SELECT count(cd.RowID) AS wRecordCount 
		    FROM cteData cd
		)
		SELECT *
		    FROM cteData cd
			     ,cteCnt cc
		    ORDER BY wJunketCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

		    FETCH NEXT @pPageSize ROWS ONLY;
RETURN 0
GO
