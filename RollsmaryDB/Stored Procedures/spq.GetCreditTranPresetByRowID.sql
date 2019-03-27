SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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

	;WITH cteAllCreditTranPreset AS (
		SELECT RowID, wCompNo, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wCreditCapitalAmt, wURemark,
		wCreditCapitalAmt_Org, wURemark_Org, wRemark, wUpdBy, wUpdDt, wAuthBy
		FROM dbo.eCreditTranPreset AS ectp WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wCreditCapitalAmt, wURemark,
		wCreditCapitalAmt_Org, wURemark_Org, wRemark, wUpdBy, wUpdDt, wAuthBy
		FROM arch.vwCreditTranPreset AS vctp WITH (nolock)
	)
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
	FROM cteAllCreditTranPreset ectt
	WHERE 
		ectt.RowID = @pRowID

END

GO
