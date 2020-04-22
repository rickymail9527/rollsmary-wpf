SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetCapitalTranDtl_ByComp]  '1000010180','M','O', 0,'','','CNY',1,20
CREATE PROCEDURE [spq].[GetCapitalTranDtl_ByComp] 
	@pAgentCodeIn VARCHAR(14),
	@pType CHAR(1),
	@pStatus CHAR(1),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
    @pCurrCode CHAR(3),
	@pToCurrCode CHAR(3),
	@pPageNum INT,
	@pPageSize INT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @dFirstRow AS INT,
		@dLastRow AS INT;

	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');

	IF @pPageSize <= 0
		SET @pPageSize = 0;

	SELECT @dFirstRow = (@pPageNum - 1) * @pPageSize + 1,
		@dLastRow = @pPageNum * @pPageSize;

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wCompNo, wAgentCodeIn, wDayIssueInterest,wCurrCode, wRefNo, wAmount, wRemark, wSysRemark, wUpdDt,
			   wCurDateTime, wCageCodeIn, wUpdBy, wType, wStatus
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wAgentCodeIn, wDayIssueInterest,wCurrCode, wRefNo, wAmount, wRemark, wSysRemark, wUpdDt,
			   wCurDateTime, wCageCodeIn, wUpdBy, wType, wStatus 
		FROM arch.vwCapitalTran AS vct WITH (nolock)
	),
	cteData as (
	SELECT 
		ct.wCompNo,
		m.wCName as wCompCName,
		cg.wCageCodeIn,
		cg.wCName as wCageCName,
		ct.wAgentCodeIn,
		a.wAgentCode_Display,
		ct.wRefNo,
		a.wCName AS wAgentCName,
		ct.wDayIssueInterest,
		ct.wCurrCode,
		cu.wCName AS wCurrCName,
		ct.wAmount,
		ct.wRemark,
		ct.wSysRemark,
		ct.wUpdDt,
		u.wCName AS wUpdByCName,
		ct.wCurDateTime,
		@pToCurrCode as wToCurrCode,
		wAmount * ISNULL(mcp.wFxRate, 1) AS wAmountRatedTo
	FROM cteAllCapitalTran AS ct WITH (NOLOCK)
	LEFT JOIN dbo.mCompany AS m WITH (NOLOCK)
		ON m.wCompNo = ct.wCompNo
	LEFT JOIN dbo.mCage AS cg WITH (NOLOCK)
		ON cg.wCageCodeIn = ct.wCageCodeIn
	LEFT JOIN dbo.mAgent AS a WITH (NOLOCK)
		ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mUsr AS u WITH (NOLOCK)
		ON ct.wUpdBy = u.RowID
	LEFT JOIN dbo.mCurrency AS cu
		ON ct.wCurrCode = cu.wCurrCode
	LEFT JOIN
        dbo.fnGetCurrListByDate('', @pToCurrCode, dbo.fnUTC8Now()) AS mcp ON mcp.wCurr = ct.wCurrCode
	where 
		(ISNULL(@pAgentCodeIn,'') = '' OR ct.wAgentCodeIn = @pAgentCodeIn)
		AND (ISNULL(@pType,'') = '' OR ct.wType = @pType)
		AND (ISNULL(@pStatus,'') = '' OR ct.wStatus = @pStatus)
		AND (@pCompNo = '' OR ct.wCompNo = @pCompNo)
		AND (@pCageCodeIn = '' OR cg.wCageCodeIn = @pCageCodeIn)
		AND (@pCurrCode = '' OR ct.wCurrCode = @pCurrCode)


	),
	cteCnt
	AS (
		SELECT count(cd.wAgentCodeIn) AS wRecordCount
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY cd.wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
		OPTION (RECOMPILE)

END


GO
