SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFTranTransferLst]
	/*
		版面：月結-->積分調整管理Lst

		EXEC [spq].[GetBFTranTransferLst] 'macau','mac01','','','','HKD',1,'','',NULL,1,20
	*/
	@pCompLocation VARCHAR(50),
	@pCompLocationGrp VARCHAR(15),
	@pFrAgentCodeIn VARCHAR(14),
	@pToAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6),
	@pCurrCode VARCHAR(3),
	@pIsShare BIT,
	@pPointType VARCHAR(20),
	@pLineGrp NVARCHAR(10), --2017-05-16 R#30577 加上wLineGrp處理
	@pSort VARCHAR(20),
	@pPageNum INT,
	@pPageSize INT
AS
BEGIN
	SET NOCOUNT ON;
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	;WITH cteAllBFTranTransfer AS (
	   SELECT RowID, wGuid, wLocation, wLocationGrp, wFrAgentCodeIn,  wPeriodCodeIn, wCurrCode, wIsShare, wPointType, wRemark,
	   wCurDateTime, wUpdBy, wUpdDt, wToAgentCodeIn, wTotalAmt 
	   FROM dbo.eBFTranTransfer AS ebtt WITH (nolock)
	--    UNION ALL
	--    SELECT RowID, wGuid, wLocation, wLocationGrp, wFrAgentCodeIn,  wPeriodCodeIn, wCurrCode, wIsShare, wPointType, wRemark,
	--    wCurDateTime, wUpdBy, wUpdDt, wToAgentCodeIn, wTotalAmt  
	--    FROM arch.vwBFTranTransfer AS vbtt WITH (nolock) WHERE @sUseArch = 'Y'
	),
	cteView
	AS (
		SELECT bft.RowID, bft.wGuid, bft.wLocation, bft.wLocationGrp, bft.wFrAgentCodeIn, 
			   bft.wToAgentCodeIn, bft.wTotalAmt, SUBSTRING(bft.wPeriodCodeIn, 4, 6) AS wYearMth, bft.wCurrCode,
			   bft.wIsShare, bft.wPointType, bft.wRemark, bft.wCurDateTime, bft.wUpdBy, bft.wUpdDt,
			   a.wAgentCode AS wFrAgentCode,a.wCName AS wFrAgentCName,a.wAgentCode_Display AS wFrAgentCode_Display,
			   ma.wAgentCode AS wToAgentCode,ma.wCName AS wToAgentCName,ma.wAgentCode_Display AS wToAgentCode_Display,
			   ISNULL(ml.wTitle, bft.wLocation) AS wLocationCName, u.wCName AS wUpdCName
		FROM cteAllBFTranTransfer bft
		LEFT JOIN mUsr u ON u.RowId = bft.wUpdBy
		LEFT JOIN mAgent a ON a.wAgentCodeIn = bft.wFrAgentCodeIn AND upper(a.wType) = 'AGENT'
		LEFT JOIN mAgent ma ON ma.wAgentCodeIn = bft.wToAgentCodeIn AND upper(a.wType) = 'AGENT'
		LEFT JOIN mLookUp ml ON ml.wCode = bft.wLocation
		WHERE (ISNULL(@pCompLocation, '') = '' OR bft.wLocation = @pCompLocation) AND 
			  (ISNULL(@pCompLocationGrp, '') = '' OR bft.wLocationGrp = @pCompLocationGrp) AND 
			  (ISNULL(@pFrAgentCodeIn, '') = '' OR bft.wFrAgentCodeIn = @pFrAgentCodeIn) AND 
			  (ISNULL(@pToAgentCodeIn, '') = '' OR bft.wToAgentCodeIn = @pToAgentCodeIn) AND 
			  (ISNULL(@pYearMth, '') = '' OR SUBSTRING(bft.wPeriodCodeIn, 4, 6) = @pYearMth) AND
		      (ISNULL(@pCurrCode, '') = '' OR bft.wCurrCode = @pCurrCode) AND
			  ((@pIsShare IS NOT NULL AND bft.wIsShare = @pIsShare) OR (@pIsShare IS NULL)) AND
			  (ISNULL(@pPointType, '') = '' OR bft.wPointType = @pPointType) AND
			  ml.wType = 'COUNTRY' AND
		      ml.wActive = 'Y' AND
			  (@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) AND--2017-05-16 R#30577 加上wLineGrp處理
			  (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-16 R#30577 加上wLineGrp處理
	),tResult
	AS (
		SELECT CASE @pSort WHEN 'DEFAULT' THEN ROW_NUMBER() OVER (
							ORDER BY wCurDateTime DESC
							) END AS wRowNum,
			cteView.*
		FROM cteView
		),
	tCount
	AS (
		SELECT COUNT(*) AS wRecordCount
		FROM tResult
		)
	SELECT tResult.*,
		wRecordCount
	FROM tResult,
		tCount
	ORDER BY wRowNum OFFSET(@pPageNum - 1) * @pPageSize ROWS

	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
