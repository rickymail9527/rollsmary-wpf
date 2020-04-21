SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentFurtherInfoByAgentCode_UserControl]
(
	/*
	版面：戶口用戶控件，取得戶口大額信息
	2019-11-05，OP#35030，加大額字段
	2019-11-07，OP#35030，取大額Agent改為sp方式

	exec spq.GetAgentFurtherInfoByAgentCode_UserControl '1000010180', 0, 0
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
		--SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	DECLARE @sAgentHighDeposit TABLE (
		wAgentCodeIn	VARCHAR(14),
		wStoreCashChip  NUMERIC(18,6),
		wMthInterestAmt NUMERIC(18,6),
		wHoldChipAmt    NUMERIC(18,6),
		wHighDepositLvl VARCHAR(10)    
    )

	INSERT INTO  @sAgentHighDeposit(wAgentCodeIn,wStoreCashChip,wMthInterestAmt,wHoldChipAmt,wHighDepositLvl)
    EXEC [spq].[GetHighDepositAgentLst] @pAgentCodeIn
	     
	;WITH cteChipBBal AS (
		SELECT 
        	ab.wAgentCodeIn,
    		wStoreCashChip = SUM(ab.wStoreCashChip * cur.wFxRate), 
            wMthInterestAmt = SUM(ab.wMthInterestAmt * cur.wFxRate),
            wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * cur.wFxRate)
		FROM mAgentBal ab WITH (NOLOCK)
        LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') AS cur ON ab.wCurrCode = cur.wCurr
		WHERE ab.wAgentCodeIn = @pAgentCodeIn
        GROUP BY ab.wAgentCodeIn
	), cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCreditDay, wCreditAmt, wPercent, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		--UNION ALL
		--SELECT RowID, wAgentCodeIn, wCreditDay, wCreditAmt, wPercent, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	)
    SELECT
    	ab.wStoreCashChip, ab.wMthInterestAmt, ab.wCapitalAmt,
        ac.wCardNo,
        ct.wCreditDay, wCreditAmt = CAST(ct.wCreditAmt AS NUMERIC(18,4)), ct.wPercent,
		ISNULL(hd.wHighDepositLvl,'') AS wHighDepositLvl
	FROM
    	mAgent a
    LEFT JOIN
    	cteChipBBal ab ON a.wAgentCodeIn = ab.wAgentCodeIn
	LEFT JOIN
		mAgentCard ac WITH (NOLOCK) ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType ='30'
	LEFT JOIN
		cteAllCreditTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus='O'
	LEFT JOIN @sAgentHighDeposit hd ON hd.wAgentCodeIn = a.wAgentCodeIn
    WHERE
    	a.wAgentCodeIn = @pAgentCodeIn
END

GO
