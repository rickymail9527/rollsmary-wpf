SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranCompLst]
(
	/*
		版面：營運-->營運管理Lst佔成的顯示, 營運-->營運管理Dtl佔成列表
		Remark: 因為同一張單，不同局的時候佔成可以不同，所以表eOperateTranComp加了一個wOperateTranDtlRID的字段

		EXEC [spq].[GetOperateTranCompLst] 57,52,'|wUpdDt_DESC|'
	*/
	@pOperateTranRID  AS  BIGINT,
	@pOperateTranDtlRID AS BIGINT,
	@pSectionNo			AS INT = 0,  --局數,  -1 取得所有，0 從[eOperateTranDtl]取得, > 0取得相關的局數
	@pSort			  AS  VARCHAR(200) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sSectionNo  INT;

	SET @pSort = ISNULL(@pSort,'');
	SET @sSectionNo = @pSectionNo;
	IF @sSectionNo = 0
	BEGIN
		SELECT @sSectionNo = wLastSectionNo FROM [dbo].[eOperateTranDtl] WHERE RowID = @pOperateTranDtlRID;
	END

	;WITH cteData
	AS(
       SELECT 
			otc.RowID, otc.wOperateTranRID, otc.wOperateCompRID, otc.wRatio, otc.wCommRate, otc.wFromApp, otc.wAgentCodeInBid, 
			otc.wUpdBy, otc.wUpdDt, oc.wCompGroup, otc.wLock, otc.wOperateTranDtlRID,otc.wSectionNo,
			oc.wCName,oc.wIsOutside, oc.wCredit,CAST( 0  AS numeric(18,4))AS wCreditBalHKD, oc.wIsMainComp
       FROM 
			eOperateTranComp otc
       INNER JOIN 
			mOperateComp oc ON otc.wOperateCompRID = oc.RowID AND (@pSectionNo  = -1 OR otc.wSectionNo = @sSectionNo)
      -- LEFT JOIN
			--eOperateCompCredit occ ON otc.wOperateCompRID = occ.wOperateCompRID AND occ.wStatus = 'O'  --保證金移除eOperateCompCredit相關的Table不用
       WHERE otc.wOperateTranRID = @pOperateTranRID AND
			 (otc.wOperateTranDtlRID = @pOperateTranDtlRID OR otc.wOperateTranDtlRID = -1)
	),
	cteCnt
	AS(
		SELECT COUNT(RowID) AS wCnt
			FROM cteData
	)

	SELECT cd.*,cc.wCnt FROM
		cteData cd,
		cteCnt cc
	--ORDER BY wUpdDt DESC 
	ORDER BY
	CASE WHEN CHARINDEX('|wCName_DESC|',@pSort) = 1
	THEN wCName
	END DESC,
	CASE WHEN CHARINDEX('|wCName|',@pSort)  = 1
	THEN wCName
	END,
	CASE WHEN CHARINDEX('|wRatio_DESC|',@pSort)  = 1
	THEN wRatio
	END DESC,
	CASE WHEN CHARINDEX('|wRatio|',@pSort)  = 1
	THEN wRatio
	END,
	CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort)  = 1
	THEN wUpdDt
	END DESC,
	CASE WHEN CHARINDEX('|wUpdDt|',@pSort)  = 1
	THEN wUpdDt
	END,--More than one
	CASE WHEN CHARINDEX('|wCName_DESC|',@pSort) > 1
	THEN wCName
	END DESC,
	CASE WHEN CHARINDEX('|wCName|',@pSort)  > 1
	THEN wCName
	END,
	CASE WHEN CHARINDEX('|wRatio_DESC|',@pSort)  > 1
	THEN wRatio
	END DESC,
	CASE WHEN CHARINDEX('|wRatio|',@pSort)  > 1
	THEN wRatio
	END,
	CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort)  > 1
	THEN wUpdDt
	END DESC,
	CASE WHEN CHARINDEX('|wUpdDt|',@pSort)  > 1
	THEN wUpdDt
	END	                 
END

GO
