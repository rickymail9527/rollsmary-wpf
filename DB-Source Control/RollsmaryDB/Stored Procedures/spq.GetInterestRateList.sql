SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetInterestRateList](
@pYear varchar(4),
@pLineGrp  nvarchar(10),
@pPageSize INT = 20,
@pPageNum INT = 1,
@pSort varchar(200) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	--default sorting
    IF ISNULL(@pSort, '') = ''
    BEGIN
        SET @pSort = ( SELECT TOP 1
                                wDefaultSort
                        FROM     mFunctionSort
                        WHERE    wFunctionCd = 'INTERESTRATE_LST')
	END;
    WITH tVwResult AS(
		SELECT        b.wYear, b.RowId, b.wMonth, b.wInterestRate, b.wCurrCode, mc.wCName AS wCurrCodeName, b.wLocation, b.wUserLineGrp,
				ml.wTitle AS wLocationName, b.wUpdDt, b.wUpdBy, b.wCanModify, p.wCName AS wUpdCName
FROM            dbo.mInterestRate AS b LEFT OUTER JOIN
                         dbo.mUsr AS p ON p.RowID = b.wUpdBy LEFT OUTER JOIN
                         dbo.mLookUp AS ml ON b.wLocation = ml.wCode AND ml.wType = 'COUNTRY' LEFT OUTER JOIN
                         dbo.mCurrency AS mc ON b.wCurrCode = mc.wCurrCode
	), tResult AS (
		SELECT  [wYear]
			  ,[RowId]
			  ,[wMonth]
			  ,[wInterestRate]
			  ,[wCurrCode]
			  ,[wCurrCodeName]
			  ,[wLocation]
			  ,[wUserLineGrp]
			  ,[wLocationName]
			  ,[wUpdDt]
			  ,[wUpdBy]
			  ,[wCanModify]
			  ,[wUpdCName]
		  FROM tVwResult WHERE (wYear = @pYear OR RTRIM(LTRIM(ISNULL(@pYear,''))) = '') AND (@pLineGrp IS NULL OR wUserLineGrp = @pLineGrp)
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY -- Sort More than one, First Sort = 1, Next Sort > 1 
		  CASE WHEN CHARINDEX('|wMonth_DESC|',@pSort) = 1
		  THEN wMonth
		  END DESC,
		  CASE WHEN CHARINDEX('|wMonth|',@pSort) = 1
		  THEN wMonth
		  END,
		  CASE WHEN CHARINDEX('|wCurrCodeName_DESC|',@pSort) = 1
		  THEN wCurrCodeName
		  END DESC,
		  CASE WHEN CHARINDEX('|wCurrCodeName|',@pSort) = 1
		  THEN wCurrCodeName
		  END,--More than one
		  CASE WHEN CHARINDEX('|wMonth_DESC|',@pSort) > 1
		  THEN wMonth
		  END DESC,
		  CASE WHEN CHARINDEX('|wMonth|',@pSort) > 1
		  THEN wMonth
		  END,
		  CASE WHEN CHARINDEX('|wCurrCodeName_DESC|',@pSort) > 1
		  THEN wCurrCodeName
		  END DESC,
		  CASE WHEN CHARINDEX('|wCurrCodeName|',@pSort) > 1
		  THEN wCurrCodeName
		  END
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
	

END
GO
