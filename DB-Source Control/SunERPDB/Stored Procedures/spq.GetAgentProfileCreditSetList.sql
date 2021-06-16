SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentProfileCreditSetList]( 
/*
  版面: OP#31878  SunERP->下線獨立設定 GET批額SETTING  
  2019-07-29 10:05:56  修改  ***s***
  2019-08-04 10:23:23 SUNERP 暫時先直接/萬(10000)   ***s***

  	exec [spq].[GetAgentProfileCreditSetList] '1000010181'
*/
	@pAgentCodeIn VARCHAR(14) = ''
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT 
		apcs.RowID,
		apcs.AgentCodeIn,
		apcs.CurrCode,
		HighestCreditAmt = apcs.CreditAmt/10000,--已經審批的批額(萬)
		CreditAmtTemp = (CASE apcs.CreditStatus WHEN 'C' THEN NULL ELSE apcs.CreditAmtTemp/10000 END),--萬
		apcs.CreditStatus
		FROM    dbo.AgentProfileCreditSet apcs WITH (NOLOCK) 
		WHERE   apcs.AgentCodeIn = @pAgentCodeIn  AND  apcs.RecStatus = 'A' 
	
	
END
GO
