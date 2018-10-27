
CREATE PROCEDURE [spq].[GetCreditTranPresetByAgentCodeIn] 
(
	/*
	 版面: 代理臨時批額記錄

	 EXEC [spq].[GetCreditTranPresetByAgentCodeIn] '', ''
	*/
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		ectt.RowID,
        ectt.wCompNo,
        ectt.wAgentCodeIn,
        ectt.wCurrCode,
        ectt.wStatus,
        ectt.wCreditStartDate,
        ectt.wCreditEndDate,
        ectt.wCreditCapitalAmt,
        ectt.wURemark,
		ectt.wCreditCapitalAmt_Org,
		ectt.wURemark_Org,
        ectt.wRemark,
        ectt.wUpdBy,
        ectt.wUpdDt,
		p.wCName AS wUpdByCName,
		ectt.wAuthBy
	FROM dbo.eCreditTranPreset ectt
	LEFT JOIN dbo.mUsr AS p
			ON p.RowID = ectt.wUpdBy
	WHERE 
		ectt.wAgentCodeIn = @pAgentCodeIn
		AND (@pCurrCode = '' OR ectt.wCurrCode = @pCurrCode)
		--AND ectt.wStatus <> 'C'
	ORDER BY ectt.wCreditStartDate

END