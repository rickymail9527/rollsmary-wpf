
CREATE PROCEDURE [spq].[GetCreditTranPresetByRowID] 
(
	/*
	 版面: 代理臨時批額記錄

	 EXEC [spq].[GetCreditTranPresetByRowID] 0
	*/
	@pRowID bigint
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		ectt.RowID ,
        ectt.wCompNo ,
        ectt.wAgentCodeIn ,
        ectt.wCurrCode ,
        ectt.wStatus ,
        ectt.wCreditStartDate ,
        ectt.wCreditEndDate ,
        ectt.wCreditCapitalAmt ,
        ectt.wURemark ,
		ectt.wCreditCapitalAmt_Org,
		ectt.wURemark_Org,
        ectt.wRemark ,
        ectt.wUpdBy ,
        ectt.wUpdDt,
		ectt.wAuthBy
	FROM dbo.eCreditTranPreset ectt
	WHERE 
		ectt.RowID = @pRowID

END