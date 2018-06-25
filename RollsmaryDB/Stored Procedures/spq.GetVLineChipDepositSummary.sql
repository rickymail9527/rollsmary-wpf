SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetVLineChipDepositSummary]
(
	-- exec [spq].[GetVLineChipDepositSummary] 1000, 1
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


	;WITH cteAllChipTran AS (
		SELECT RowID, wAgentCodeIn, wCompNo, wCashChip, wTotSetAmt_Cash, wFxRate, wType, wTranType, wStatus 
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCompNo, wCashChip, wTotSetAmt_Cash, wFxRate, wType, wTranType, wStatus  
		FROM arch.vwChipTran AS vct WITH (nolock) 
	), cteChipIBal AS (
		SELECT  
			wAgentCodeIn, wCompNo, wCashChip = SUM((ct.wCashChip - ct.wTotSetAmt_Cash) * ct.wFxRate)
		FROM 
        	cteAllChipTran ct WITH (NOLOCK)
		WHERE 
        	wType = 'I' AND wTranType = 'CS' AND wStatus = 'O'
        GROUP BY
        	wAgentCodeIn, wCompNo
	), tGroup AS(
	 SELECT 
     	ROW_NUMBER() OVER(ORDER BY 
						--a.wAgentCode, 
						a.wAgentCode_Old, 
						c.wCompNo) AS wRowNum, 
        --a.wAgentCode, 
		a.wAgentCode_Old as wAgentCode, 
        c.wCompNo,
     	wChipBBalance = ISNULL(ab.wStoreCashChip  * ISNULL(cp.wFxRate, 1), 0),
		wChipIBalance = ISNULL(ct.wCashChip, 0)
		FROM 
        	mAgent a
		FULL JOIN
        	mCompany c ON 1=1
        LEFT JOIN 
        	cteChipIBal ct ON ct.wAgentCodeIn = a.wAgentCodeIn AND ct.wCompNo = c.wCompNo
        LEFT JOIN
        	mAgentBal ab WITH (NOLOCK) ON ab.wAgentCodeIn = a.wAgentCodeIn AND ab.wCompNo = c.wCompNo
		LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
		) cp
		ON ab.wCurrCode = cp.wCurr

        WHERE
        	a.wLineGrp = 'V'
        AND
        	(ISNULL(ab.wStoreCashChip, 0) > 0 OR ISNULL(ct.wCashChip, 0) > 0)
	)
	,tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tGroup
	)
	SELECT wAgentCode, wCompNo, wChipBBalance, wChipIBalance, tCount.wRecordCount 
		FROM tGroup, tCount
		--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum
		OFFSET (@pPageNo -1) *@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END
GO
