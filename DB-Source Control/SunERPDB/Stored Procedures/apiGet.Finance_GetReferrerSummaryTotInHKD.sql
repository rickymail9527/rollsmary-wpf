SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[Finance_GetReferrerSummaryTotInHKD]
(
  
	/*
		Finance App
		30.1 Get Referrer Summary Total in HKD 推薦人戶口概況(概覽) [折算成HKD]

		EXEC [apiGet].[Finance_GetReferrerSummaryTotInHKD] '10000000015857'
	*/

	  @pReferrerID VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sRtnLst AS TABLE
	  ( 
	
		TotalStoreCashChipHKD	 NUMERIC(18, 4)  NOT NULL,	--總存款
		TotalInterestHKDCurMth	 NUMERIC(18, 4)  NOT NULL,	--總回贈(本月)
		TotalInterestHKDLastMth  NUMERIC(18, 4)  NOT NULL,	--總回贈(上月)
		TotalPointsHKD			 NUMERIC(18, 4)  NOT NULL,	--總積分
		TotalExpenseHKD			 NUMERIC(18, 4)  NOT NULL	--總消費

	);

	--FOR DBML 
	--Select * from @sRtnLst
	--RETURN
	
	DECLARE @sTotalStoreCashChipHKD NUMERIC(18, 4),
			@sTotalInterestHKDCurMth NUMERIC(18, 4),
			@sTotalInterestHKDLastMth NUMERIC(18, 4),
			@sTotalPointsHKD NUMERIC(18, 4),
			@sTotalExpenseHKD NUMERIC(18, 4)

	--------------------------------------------------

	SET @sTotalStoreCashChipHKD = 100;
	SET @sTotalInterestHKDCurMth = 110000;
	SET @sTotalInterestHKDLastMth = 140000;
	SET @sTotalPointsHKD = 20000;
	SET @sTotalExpenseHKD = 30000;

	--------------------------------------------------



	INSERT INTO @sRtnLst
	 (
		TotalStoreCashChipHKD,
		TotalInterestHKDCurMth,
		TotalInterestHKDLastMth,
		TotalPointsHKD,
		TotalExpenseHKD
	) 
	SELECT ISNULL(@sTotalStoreCashChipHKD,0),
	       ISNULL(@sTotalInterestHKDCurMth,0),
	       ISNULL(@sTotalInterestHKDLastMth,0),
	       ISNULL(@sTotalPointsHKD,0),
	       ISNULL(@sTotalExpenseHKD,0)

	SELECT * FROM @sRtnLst



END






GO
