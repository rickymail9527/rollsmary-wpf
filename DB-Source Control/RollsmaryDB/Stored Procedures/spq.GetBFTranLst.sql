SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFTranLst]
(
	/*
		版面:月結-->積分調整Dtl
		Remark:這個是積分調整的時候,獲取可搬積分的數據

		EXEC [spq].[GetBFTranLst] 'macau','mac01','HKD',1,'NORMAL','1000010180','201405'
	*/
	@pCompLocation VARCHAR(50),
	@pCompLocationGrp VARCHAR(15),
	@pCurrCode VARCHAR(3),
	@pIsShare BIT,
	@pPointType VARCHAR(20),
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheBFTran VARCHAR(1);

	SET @sTable = 'eBFTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBFTran OUTPUT; 	
	;WITH cteAllBFTran AS (
	   SELECT 
		  wAgentCodeIn, wCompNo, wCageCodeIn, wPointType, wCurrCode, wInAmt, wTotSetAmt, wPeriodCodeIn, wActionType, wItemGrp, wStatus, wExpirePeriod
	   FROM dbo.eBFTran AS ebt
	   UNION ALL 
	   SELECT 
		  wAgentCodeIn, wCompNo, wCageCodeIn, wPointType, wCurrCode, wInAmt, wTotSetAmt, wPeriodCodeIn, wActionType, wItemGrp, wStatus, wExpirePeriod
	   FROM arch.vwBFTran AS vbt WHERE @sUseArcheBFTran = 'Y'
	)
	SELECT b.wCompNo, c.wCName, b.wCageCodeIn, cg.wCName AS wCageCName,
	 b.wPointType, CASE WHEN (c.wDrinkGrp = 0) THEN N'共用' ELSE N'不共用' END AS wDrinkGrpStr, b.wCurrCode, SUM(b.wInAmt - b.wTotSetAmt) AS wOutstandingBFPointAmt
	FROM cteAllBFTran b
	INNER JOIN mSettlePeriod m ON m.wPeriodCodeIn = b.wPeriodCodeIn
	LEFT JOIN mCompany c ON c.wCompNo = b.wCompNo
	LEFT JOIN mCage cg ON cg.wCageCodeIn = b.wCageCodeIn
	WHERE (ISNULL(@pCompLocation, '') = '' OR c.wLocation = @pCompLocation) AND 
	      (ISNULL(@pCompLocationGrp, '') = '' OR c.wLocationGrp = @pCompLocationGrp) AND 
		  (ISNULL(@pCurrCode, '') = '' OR b.wCurrCode = @pCurrCode) AND
		  ((@pIsShare = 1 AND c.wDrinkGrp = 0) OR (@pIsShare = 0 AND c.wDrinkGrp = 1)) AND --是否通用根據wDrinkGrp判斷，1表示永利，0表示通用
		   (ISNULL(@pPointType, '') = '' OR b.wPointType = @pPointType) AND
		 (m.wYear + m.wMonth) <= @pYearMth AND 
          b.wActionType = '' AND b.wItemGrp = N'DRINK' AND b.wStatus = 'O' AND
          b.wExpirePeriod >= @pYearMth AND
		  b.wAgentCodeIn = @pAgentCodeIn
	GROUP BY b.wCompNo, c.wCName, b.wCageCodeIn, cg.wCName, b.wPointType, CASE WHEN (c.wDrinkGrp = 0) THEN N'共用' ELSE N'不共用' END, b.wCurrCode
	ORDER BY b.wCurrCode, b.wCompNo,b.wCageCodeIn, b.wPointType
END
GO
