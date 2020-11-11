SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetRptTelebetAgentWalletRemainAmount](
 /*
	 版面:  報表->好E投-> 好e投結餘點報表
	 exec [telb].[GetRptTelebetAgentWalletRemainAmount] '','',NULL,''
 */
 	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pRatio NUMERIC(18,4),
	@pLineGrp NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pCurrCode = ISNULL(@pCurrCode,'');

	;WITH telebetAgentWalletBal AS(
				SELECT * FROM telb.eTelebetAgentWalletBal  
					WHERE ((@pAgentCodeIn = '') OR wAgentCodeIn = @pAgentCodeIn) AND 
						  (@pCurrCode = '' OR wCurrCode = @pCurrCode ) AND
						  (@pRatio IS NULL OR @pRatio = -1  OR wRatio = @pRatio)
			),
		cteAmount AS(
			SELECT awb.wAgentCodeIn,awb.wCurrCode,awb.wRatio,					
					ISNULL(SUM(awb.wAmount), 0) AS wRemainAmount
			FROM telebetAgentWalletBal AS awb  		
			GROUP BY awb.wAgentCodeIn, awb.wCurrCode,awb.wRatio
		)
		SELECT 	ma.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName AS wAgentCName, amt.wAgentCodeIn, amt.wCurrCode, amt.wRatio, amt.wRemainAmount 
			FROM cteAmount AS amt INNER JOIN
                 dbo.mAgent AS ma ON amt.wAgentCodeIn = ma.wAgentCodeIn 
				WHERE (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)
				ORDER BY ma.wAgentCode_Display,amt.wCurrCode,amt.wRatio;


END
GO
