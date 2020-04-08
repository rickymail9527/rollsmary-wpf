SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SCM_GetTelebetWalletBal] (
	@pAgentCodeIn varchar(14)
	/*
	EXEC [spq].[GetTelebetWalletBal] @pAgentCodeIn = '1000010180' -- varchar(14)
	*/
)
AS
BEGIN
    SET NOCOUNT ON;	  	

	SELECT
		twb.AgentCodeIn,
		twb.CurrCode,
		twb.Ratio,
		SUM(twb.Amount) AS WalletAmount
	FROM dbo.TelebetWalletBal twb WITH (NOLOCK)
	WHERE (
			twb.AgentCodeIn = @pAgentCodeIn
			OR ISNULL(@pAgentCodeIn, '') = ''
			)
	GROUP BY twb.AgentCodeIn,
		twb.CurrCode,
		twb.Ratio
                    
END;
GO
