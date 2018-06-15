SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE   [dbo].[spqGetVLineChipDepositSummary]
(
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END

	SELECT @dFirstRow = (@pPageNo -1)*@pPageSize +1,
			@dLastRow = @pPageNo * @pPageSize;

	;WITH cteChipIBal AS (
		SELECT  
			wAgentCodeIn, wCompNo, wCashChip = SUM((ct.wCashChip - ct.wTotSetAmt_Cash) * ct.wFxRate)
		FROM 
        	eChipTran ct WITH (NOLOCK)
		WHERE 
        	wType = 'I' AND wTranType = 'CS' AND wStatus = 'O'
        GROUP BY
        	wAgentCodeIn, wCompNo
	), tGroup AS(
	 SELECT 
     	ROW_NUMBER() OVER(ORDER BY a.wAgentCode, c.wCompNo) AS wRowNum, 
        a.wAgentCode, 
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
		WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum;
END



GO
