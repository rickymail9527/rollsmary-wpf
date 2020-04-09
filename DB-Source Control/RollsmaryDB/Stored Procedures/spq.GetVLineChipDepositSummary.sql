SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetVLineChipDepositSummary]
(
	-- exec [spq].[GetVLineChipDepositSummary] 10, 1
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1
)
AS
BEGIN
	SET NOCOUNT ON; 
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END

	;WITH tGroup AS (
	 SELECT 
     	ROW_NUMBER() OVER(ORDER BY 
						a.wAgentCode_Old, 
						c.wCompNo) AS wRowNum, 
		a.wAgentCode_Old as wAgentCode, 
        c.wCompNo,
		ab.wCurrCode,
     	wChipBBalanceHKD = ISNULL(CAST(ab.wStoreCashChip  * ISNULL(cp.wFxRate, 1) AS NUMERIC(18, 4)), 0),
		wChipIBalanceHKD = ISNULL(CAST(ab.wStoreChip * ISNULL(cp.wFxRate, 1) AS NUMERIC(18, 4)), 0),
     	wChipBBalance = ISNULL(ab.wStoreCashChip, 0),
		wChipIBalance = ISNULL(ab.wStoreChip, 0)
		FROM 
        	dbo.mAgent a
		FULL JOIN
        	dbo.mCompany c ON 1=1
        LEFT JOIN
        	dbo.mAgentBal ab WITH (NOLOCK) ON ab.wAgentCodeIn = a.wAgentCodeIn AND ab.wCompNo = c.wCompNo
		LEFT JOIN 
			dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
        WHERE
        	a.wLineGrp = 'V'
        AND
        	(ISNULL(ab.wStoreCashChip, 0) > 0 OR ISNULL(ab.wStoreChip, 0) > 0)
	)
	,tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tGroup
	)
	SELECT wAgentCode, wCompNo, wCurrCode, wChipBBalanceHKD, wChipIBalanceHKD, wChipBBalance, wChipIBalance, tCount.wRecordCount 
		FROM tGroup, tCount
		--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum
		OFFSET (@pPageNo -1) *@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END
GO
