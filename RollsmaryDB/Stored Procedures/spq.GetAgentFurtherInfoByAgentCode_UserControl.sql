SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentFurtherInfoByAgentCode_UserControl]
(
	/*
		exec spq.GetAgentFurtherInfoByAgentCode_UserControl 'AAV616', '1000010180', 0, 0
	*/
    @pAgentCodeIn AS	VARCHAR(14),
    @pCompNo AS			INT = 0,
    @pUserRid AS		BIGINT = 0,
	@pIncludeTerminate	VARCHAR = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
        
	WITH cteChipBBal AS (
		SELECT 
        	ab.wAgentCodeIn,
    		wStoreCashChip = SUM(ab.wStoreCashChip * cur.wFxRate), 
            wMthInterestAmt = SUM(ab.wMthInterestAmt * cur.wFxRate),
            wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * cur.wFxRate)
		FROM
    		mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
        	mCompany mc ON ab.wCompNo = mc.wCompNo
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') AS cur ON ab.wCurrCode = cur.wCurr
		WHERE
    		ab.wAgentCodeIn = @pAgentCodeIn
        GROUP BY
        	ab.wAgentCodeIn
	), cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCreditDay, wCreditAmt, wPercent, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		--UNION ALL
		--SELECT RowID, wAgentCodeIn, wCreditDay, wCreditAmt, wPercent, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
    
    SELECT
    	ab.wStoreCashChip, ab.wMthInterestAmt, ab.wCapitalAmt,
        ac.wCardNo,
        ct.wCreditDay, wCreditAmt = CAST(ct.wCreditAmt AS NUMERIC(18,4)), ct.wPercent
	FROM
    	mAgent a
    LEFT JOIN
    	cteChipBBal ab ON a.wAgentCodeIn = ab.wAgentCodeIn
	LEFT JOIN
		mAgentCard ac WITH (NOLOCK) ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType ='30'
	LEFT JOIN
		cteAllCreditTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus='O'
    WHERE
    	a.wAgentCodeIn = @pAgentCodeIn

	

END

GO
