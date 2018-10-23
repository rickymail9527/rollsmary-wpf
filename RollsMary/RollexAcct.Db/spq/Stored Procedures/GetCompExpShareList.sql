CREATE PROCEDURE [spq].[GetCompExpShareList]
-- 會計 -> 公司比例設定(Only RollsMary)
--  [spq].[GetCompExpShare] 1, 20
	@pSort    VARCHAR(200),
	@pPageNum INT = 1,
	@pPageSize INT = 20
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pPageSize = ISNULL(@pPageSize, 0);
    SET @pPageNum = ISNULL(@pPageNum, 1);
	
	--default sorting
	IF ISNULL(@pSort, '') = ''
		BEGIN
			SET @pSort = '|RowID_DESC|';
		END
			
	;WITH cteView AS( 
		SELECT  s.RowID, s.wCompNo, s.wShareRate, s.wEffectYearMth, s.wExpireYearMth, s.wUpdDt, 
				c.wCName AS wCompName, ceg.wGrpName
			FROM  [dbo].[CompExpShare] AS s LEFT OUTER JOIN
				  [dbo].[RollsMary_Company] AS c ON s.wCompNo = c.wCompNo LEFT OUTER  JOIN 
				  [dbo].[CompExpGrp] ceg on ceg.RowID = s.wCompGrp
	),cteData AS(
		SELECT *
			FROM cteView		
	),cteCnt AS(
		SELECT COUNT(*) AS wCnt FROM cteData
	)
	SELECT cteData.*,cteCnt.*
		FROM cteData,cteCnt
		ORDER BY 
		        CASE WHEN CHARINDEX('|wUpdDt_DESC|', @pSort) = 1
						 THEN wUpdDt
				END DESC ,
				CASE WHEN CHARINDEX('|wUpdDt|', @pSort)  = 1
					 THEN wUpdDt
				END,
				CASE WHEN CHARINDEX('|RowID_DESC|', @pSort) = 1
						 THEN RowID
				END DESC ,
				CASE WHEN CHARINDEX('|RowID|', @pSort)  = 1
					 THEN RowID
				END,
				CASE WHEN CHARINDEX('|wCompNo_DESC|', @pSort) = 1
					 THEN wCompNo
				END DESC ,
				CASE WHEN CHARINDEX('|wCompNo|', @pSort)  = 1
					 THEN wCompNo
				END,
				CASE WHEN CHARINDEX('|wShareRate_DESC|', @pSort) = 1
					 THEN wShareRate
				END DESC ,
				CASE WHEN CHARINDEX('|wShareRate|', @pSort)  = 1
					 THEN wShareRate
				END,
				CASE WHEN CHARINDEX('|wEffectYearMth_DESC|', @pSort) = 1
					 THEN wEffectYearMth
				END DESC ,
				CASE WHEN CHARINDEX('|wEffectYearMth|', @pSort)  = 1
					 THEN wEffectYearMth
				END,
				CASE WHEN CHARINDEX('|wExpireYearMth_DESC|', @pSort) = 1
					 THEN wExpireYearMth
				END DESC ,
				CASE WHEN CHARINDEX('|wExpireYearMth|', @pSort)  = 1
					 THEN wExpireYearMth
				END,
				CASE WHEN CHARINDEX('|wGrpName_DESC|', @pSort) = 1
					 THEN wGrpName
				END DESC ,
				CASE WHEN CHARINDEX('|wGrpName|', @pSort)  = 1
					 THEN wGrpName
				END,
                CASE WHEN CHARINDEX('|wCompName_DESC|', @pSort) = 1
					 THEN wCompName
				END DESC ,
				CASE WHEN CHARINDEX('|wCompName|', @pSort)  = 1
					 THEN wCompName
				END ,--More than one
				CASE WHEN CHARINDEX('|wUpdDt_DESC|', @pSort) > 1
						 THEN wUpdDt
				END DESC ,
				CASE WHEN CHARINDEX('|wUpdDt|', @pSort)  > 1
					 THEN wUpdDt
				END,
				CASE WHEN CHARINDEX('|RowID_DESC|', @pSort) > 1
						 THEN RowID
				END DESC ,
				CASE WHEN CHARINDEX('|RowID|', @pSort)  > 1
					 THEN RowID
				END,
				CASE WHEN CHARINDEX('|wCompNo_DESC|', @pSort) > 1
					 THEN wCompNo
				END DESC ,
				CASE WHEN CHARINDEX('|wCompNo|', @pSort)  > 1
					 THEN wCompNo
				END,
				CASE WHEN CHARINDEX('|wShareRate_DESC|', @pSort) > 1
					 THEN wShareRate
				END DESC ,
				CASE WHEN CHARINDEX('|wShareRate|', @pSort)  > 1
					 THEN wShareRate
				END,
				CASE WHEN CHARINDEX('|wEffectYearMth_DESC|', @pSort) > 1
					 THEN wEffectYearMth
				END DESC ,
				CASE WHEN CHARINDEX('|wEffectYearMth|', @pSort)  > 1
					 THEN wEffectYearMth
				END,
				CASE WHEN CHARINDEX('|wExpireYearMth_DESC|', @pSort) > 1
					 THEN wExpireYearMth
				END DESC ,
				CASE WHEN CHARINDEX('|wExpireYearMth|', @pSort)  > 1
					 THEN wExpireYearMth
				END,
				CASE WHEN CHARINDEX('|wGrpName_DESC|', @pSort) > 1
					 THEN wGrpName
				END DESC ,
				CASE WHEN CHARINDEX('|wGrpName|', @pSort)  > 1
					 THEN wGrpName
				END,
				CASE WHEN CHARINDEX('|wCompName_DESC|', @pSort) > 1
					 THEN wCompName
				END DESC ,
				CASE WHEN CHARINDEX('|wCompName|', @pSort)  > 1
					 THEN wCompName
				END
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		
	FETCH NEXT @pPageSize ROWS ONLY
END