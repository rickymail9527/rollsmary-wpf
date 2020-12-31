CREATE PROCEDURE [spq].[GetFxRateList]
(
-- 會計->匯率管理List
--EXEC [spq].[GetFxRateList] '', '', '', 1, 30
	@pCurrCode	 AS varchar(5),
	@pToCurrCode AS varchar(5),
	@pSort		 AS VARCHAR(200),
	@pPageNum	 AS INT = 1,
	@pPageSize	 AS INT = 20
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pCurrCode = ISNULL(@pCurrCode, '');
	SET @pToCurrCode = ISNULL(@pToCurrCode, '');
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pPageSize = ISNULL(@pPageSize,0);

	IF ISNULL(@pSort,'')=''
	BEGIN
       SET @pSort = '|wYearMth_DESC|wCurrCode|wToCurrCode|' 
    END ;

	WITH cteData AS(
		 SELECT f.RowID, f.wCurrCode, m.wCurrDesc, (f.wYear + f.wMonth) AS wYearMth, f.wCurrRate, f.wCurrRateDivide, f.wToCurrCode
			FROM [dbo].[FxRate] AS f INNER JOIN
				 [dbo].[FxMaster] AS m ON f.wCurrCode = m.wCurrCode
			WHERE (@pCurrCode = '' OR f.wCurrCode = @pCurrCode) AND 
					(@pToCurrCode = '' OR wToCurrCode = @pToCurrCode) AND
					ISNULL((f.wYear + f.wMonth),'') <> '' AND f.wCurrCode <> f.wToCurrCode
	), cteCnt AS(
		SELECT COUNT(cd.RowID)  AS wRecordCount
			FROM cteData AS cd
	)
	SELECT * 
		FROM cteData AS cd, cteCnt AS cc
		--ORDER BY cd.wYearMth,cd.wCurrCode, cd.wToCurrCode
		ORDER BY
        CASE WHEN CHARINDEX('|wYearMth_DESC|',@pSort) = 1
		THEN wYearMth
		END DESC,
		CASE WHEN CHARINDEX('|wYearMth|',@pSort) = 1
		THEN wYearMth  
		END ,    
        CASE WHEN CHARINDEX('|wCurrCode_DESC|',@pSort) = 1
		THEN wCurrCode
		END DESC,
		CASE WHEN CHARINDEX('|wCurrCode|',@pSort) = 1
		THEN wCurrCode
		END, 
	    CASE WHEN CHARINDEX('|wToCurrCode_DESC|',@pSort) = 1
		THEN wToCurrCode
		END DESC,
		CASE WHEN CHARINDEX('|wToCurrCode|',@pSort) = 1
		THEN wToCurrCode
		END,
		CASE WHEN CHARINDEX('|wCurrDesc_DESC|',@pSort) = 1
		THEN wCurrDesc
		END DESC,
		CASE WHEN CHARINDEX('|wCurrDesc|',@pSort) = 1
		THEN wCurrDesc
		END,				
		CASE WHEN CHARINDEX('|wCurrRate_DESC|',@pSort) = 1
		THEN wCurrRate
		END DESC,
		CASE WHEN CHARINDEX('|wCurrRate|',@pSort) = 1
		THEN wCurrRate
		END,
		CASE WHEN CHARINDEX('|wCurrRateDivide_DESC|',@pSort) = 1
		THEN wCurrRateDivide
		END DESC,
		CASE WHEN CHARINDEX('|wCurrRateDivide|',@pSort) = 1
		THEN wCurrRateDivide
		END,--More than one
		CASE WHEN CHARINDEX('|wYearMth_DESC|',@pSort) > 1
		THEN wYearMth
		END DESC,
		CASE WHEN CHARINDEX('|wYearMth|',@pSort) > 1
		THEN wYearMth  
		END ,    
        CASE WHEN CHARINDEX('|wCurrCode_DESC|',@pSort) > 1
		THEN wCurrCode
		END DESC,
		CASE WHEN CHARINDEX('|wCurrCode|',@pSort) > 1
		THEN wCurrCode
		END, 
	    CASE WHEN CHARINDEX('|wToCurrCode_DESC|',@pSort) > 1
		THEN wToCurrCode
		END DESC,
		CASE WHEN CHARINDEX('|wToCurrCode|',@pSort) > 1
		THEN wToCurrCode
		END,
		CASE WHEN CHARINDEX('|wCurrDesc_DESC|',@pSort) > 1
		THEN wCurrDesc
		END DESC,
		CASE WHEN CHARINDEX('|wCurrDesc|',@pSort) > 1
		THEN wCurrDesc
		END,				
		CASE WHEN CHARINDEX('|wCurrRate_DESC|',@pSort) > 1
		THEN wCurrRate
		END DESC,
		CASE WHEN CHARINDEX('|wCurrRate|',@pSort) > 1
		THEN wCurrRate
		END,
		CASE WHEN CHARINDEX('|wCurrRateDivide_DESC|',@pSort) > 1
		THEN wCurrRateDivide
		END DESC,
		CASE WHEN CHARINDEX('|wCurrRateDivide|',@pSort) > 1
		THEN wCurrRateDivide
		END

		OFFSET (@pPageNum -1) *@pPageSize ROWS 
		FETCH NEXT @pPageSize ROWS ONLY;

END