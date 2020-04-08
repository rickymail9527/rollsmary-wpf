SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCurrencyRate] (
	@pCurrCode VARCHAR(3)
	,@pToCurrCode VARCHAR(3)
	,@pDate date
	,@pYearMth VARCHAR(6)
	,@pType VARCHAR(10)
	,@pIsDefault VARCHAR(1)
	,@pPageSize INT = 20
	,@pPageNum INT = 1
	,@pSort varchar(200) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;
	--default sorting
	BEGIN 
    IF ISNULL(@pSort, '') = ''
    BEGIN
        SET @pSort = ( SELECT TOP 1
                                wDefaultSort
                        FROM     mFunctionSort
                        WHERE    wFunctionCd = 'CURRENCYRATE_LST')
	    END;


	SELECT COUNT(cp.RowID) OVER () AS wCnt
		,cp.RowID
		,cp.wCompNo
		,cp.wCageCodeIn
		,cp.wCurrCode
		,c.wCName
		,c.wEName
		,cp.wPeriodCodeIn AS wPeriodCodeIn
		,cp.wDate
		,cp.wYearMth
		,cp.wType
		,cp.wFxRate
		,cp.wFxRateDivide
		,cp.wToCurrCode
		,cp.wUpdBy
		,cp.wUpdDt
		,mu.wCName AS wUpdByCName
	FROM dbo.mCurrencyPeriod AS cp
	INNER JOIN dbo.mCurrency AS c
		ON cp.wCurrCode = c.wCurrCode
	LEFT JOIN mUsr AS mu 
	ON mu.RowID = cp.wUpdBy
	WHERE (
			cp.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
			)
		AND (
			cp.wToCurrCode = @pToCurrCode
			OR @pToCurrCode = ''
			)
		AND (
			cp.wYearMth = @pYearMth
			OR @pYearMth = ''
			)
		AND (
			@pIsDefault <> 'Y'
			OR (
				cp.wCurrCode <> cp.wToCurrCode
				)
			)
		AND (
		    @pDate IS NULL
			OR
		    cp.wDate=@pDate
		    )
		AND (
		    @pType=''
		    OR
			cp.wType=@pType
		    )
	--ORDER BY cp.wCurrCode,cp.wToCurrCode,cp.wYearMth DESC
      ORDER BY-- Sort More than one, First Sort = 1, Next Sort > 1  
		  CASE WHEN CHARINDEX('|wCurrCode_DESC|',@pSort) = 1
		  THEN cp.wCurrCode
		  END DESC,
		  CASE WHEN CHARINDEX('|wCurrCode|',@pSort) = 1
		  THEN cp.wCurrCode
		  END,
		  CASE WHEN CHARINDEX('|wCName_DESC|',@pSort) = 1
		  THEN c.wCName
		  END DESC,
		  CASE WHEN CHARINDEX('|wCName|',@pSort) = 1
		  THEN c.wCName
		  END,
		  CASE WHEN CHARINDEX('|wDate_DESC|',@pSort) = 1
		  THEN cp.wDate
		  END DESC,
		  CASE WHEN CHARINDEX('|wDate|',@pSort) = 1
		  THEN cp.wDate
		  END,
		  CASE WHEN CHARINDEX('|wToCurrCode_DESC|',@pSort) = 1
		  THEN cp.wToCurrCode
		  END DESC,
		  CASE WHEN CHARINDEX('|wToCurrCode|',@pSort) = 1
		  THEN cp.wToCurrCode
		  END,--More than one
		  CASE WHEN CHARINDEX('|wCurrCode_DESC|',@pSort) > 1
		  THEN cp.wCurrCode
		  END DESC,
		  CASE WHEN CHARINDEX('|wCurrCode|',@pSort) > 1
		  THEN cp.wCurrCode
		  END,
		  CASE WHEN CHARINDEX('|wCName_DESC|',@pSort) > 1
		  THEN c.wCName
		  END DESC,
		  CASE WHEN CHARINDEX('|wCName|',@pSort) > 1
		  THEN c.wCName
		  END,
		  CASE WHEN CHARINDEX('|wDate_DESC|',@pSort) > 1
		  THEN cp.wDate
		  END DESC,
		  CASE WHEN CHARINDEX('|wDate|',@pSort) > 1
		  THEN cp.wDate
		  END,
		  CASE WHEN CHARINDEX('|wToCurrCode_DESC|',@pSort)> 1
		  THEN cp.wToCurrCode
		  END DESC,
		  CASE WHEN CHARINDEX('|wToCurrCode|',@pSort) > 1
		  THEN cp.wToCurrCode
		  END
		 OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
	End
END
GO
