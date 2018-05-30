SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetTelebetCustomerIDAmountInfo] 
(
/*
版面:  Click 客人錢包點數(萬) -->POPUP的頁面(電投登入戶口 &  客人錢包點數)

exec [telb].[GetTelebetCustomerIDAmountInfo]  '1000049894','CNY', 50
*/
 @pAgentCodeIn	VARCHAR(14),
 @pCurrCode		VARCHAR(3),
 @pRatio		NUMERIC(18,4)
)
AS
BEGIN
   ---Return dbml
	--DECLARE @rtnTable AS TABLE(
	-- wTelbCustomerID  VARCHAR(30),
	-- wCustCName  NVARCHAR(30),
	-- wAmount  NUMERIC(18,4)
	--);
	--SELECT *  FROM @rtnTable;
	--End Return dbml

	SELECT c.wTelbCustomerID,c.wCustCName,tawt.wAmount
			 FROM dbo.eTelebetTranDtl dtl INNER JOIN
               dbo.eTelebettran t ON dtl.wTelebetTranRid = t.RowID INNER JOIN
               telb.eTelebetAgentWalletTran tawt ON dtl.wGuid = tawt.wGuid AND tawt.wActionType = 'ASSIGN_POINT'  INNER JOIN
			   dbo.mCustomer c ON t.wCustomerRid = c.RowID		  
			WHERE t.wStatus = 'O' AND dtl.wType = 'FUND_IN' AND t.wAgentCodeIn = @pAgentCodeIn AND t.wCurrCode = @pCurrCode AND t.wRatio = @pRatio;



END

GO
