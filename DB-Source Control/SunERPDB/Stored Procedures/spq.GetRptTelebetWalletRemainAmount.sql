SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptTelebetWalletRemainAmount](
 /*
	 版面:  報表->E城-> E城好e投結餘點報表
	 exec [spq].[GetRptTelebetWalletRemainAmount] '','',NULL,''
 */
 	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pRatio NUMERIC(18,4),
	@pLineGrp NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pCurrCode = ISNULL(@pCurrCode,'');

	;WITH cteTelebetWalletBal AS(
		SELECT * 
		FROM dbo.TelebetWalletBal twb  
		WHERE (@pAgentCodeIn = '' OR twb.AgentCodeIn = @pAgentCodeIn) AND 
			  (@pCurrCode = '' OR twb.CurrCode = @pCurrCode ) AND
			  (@pRatio IS NULL OR @pRatio = -1  OR twb.Ratio = @pRatio)
	),
	cteAmount AS(
		SELECT ctwb.AgentCodeIn, ctwb.CurrCode, ctwb.Ratio,					
				ISNULL(SUM(ctwb.Amount), 0) AS RemainAmount
		FROM cteTelebetWalletBal ctwb  		
		GROUP BY ctwb.AgentCodeIn, ctwb.CurrCode, ctwb.Ratio
	)
	SELECT ma.wAgentCode_Display AS AgentCode_Display, ma.wCName AS AgentCName, ca.AgentCodeIn, ca.CurrCode, ca.Ratio, ca.RemainAmount 
	FROM cteAmount AS ca 
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ca.AgentCodeIn
	WHERE (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)
	ORDER BY ma.wAgentCode_Display, ca.CurrCode, ca.Ratio;
END
GO
