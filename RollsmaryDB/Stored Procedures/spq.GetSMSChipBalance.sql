SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetSMSChipBalance]
(
	/*
		exec spq.GetSMSChipBalance 1000010180
	
	*/
	@pAgentCodeIn AS			NVARCHAR(18)
)
AS
BEGIN
	SET NOCOUNT ON;
    
		DECLARE @results varchar(500)
		SELECT @results = coalesce(@results + ',', '') +  wCurrCodeAvailable
		FROM mCompany GROUP BY wCurrCodeAvailable

		
		;WITH cteStore AS(
			SELECT cur.item + ',' + CAST(ISNULL(SUM(mab.wStoreCashChip),0) AS NVARCHAR(30)) AS wAmt  
				
			FROM (SELECT DISTINCT item FROM dbo.fnSplit(@results,',')) cur
			LEFT JOIN dbo.mAgentBal mab  WITH (NOLOCK)
			ON cur.item = mab.wCurrCode AND mab.wAgentCodeIn = @pAgentCodeIn
			GROUP BY cur.item,wCurrCode
		)

		SELECT  @pAgentCodeIn AS wAgentCodeIn,ISNULL((SELECT wAmt + '||' FROM (
			SELECT * FROM cteStore 
			) mab 
		GROUP BY wAmt FOR XML PATH('')), '') AS wChipBalance
END




GO
