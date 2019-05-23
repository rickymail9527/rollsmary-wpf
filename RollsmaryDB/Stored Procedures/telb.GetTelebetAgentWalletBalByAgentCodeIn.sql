SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetTelebetAgentWalletBalByAgentCodeIn]
(
/*

		版面: 電投 - > 好易投錢包管理Dtl
		Remark:  OP#17393  好E投錢包記錄增加顯示戶口的貨幣,點數,佔成  20180517
		[telb].[GetTelebetAgentWalletBalByAgentCodeIn] ''
*/

	@pAgentCodeIn	VARCHAR(14)
)
AS
    BEGIN
        SET NOCOUNT ON;


        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
		SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');


		SELECT awb.wAgentCodeIn,ma.wCName AS wAgentCName,ma.wAgentCode,ma.wAgentCode_Display,awb.wCurrCode,awb.wRatio,
				SUM(IIF(awb.wActionType IN('CASH_IN','CASH_OUT'),awb.wAmount,0)) AS wInAmount,
				SUM(IIF(awb.wActionType = 'ASSIGN_POINT',ABS(awb.wAmount),0)) AS wOutAmount,
				SUM (awb.wAmount) AS wRemainAmount
		FROM telb.eTelebetAgentWalletBal AS awb
		LEFT JOIN dbo.mAgent AS ma ON awb.wAgentCodeIn = ma.wAgentCodeIn
		WHERE (@pAgentCodeIn = '' OR awb.wAgentCodeIn = @pAgentCodeIn)
		GROUP BY awb.wAgentCodeIn,ma.wCName,ma.wAgentCode,ma.wAgentCode_Display,awb.wCurrCode,awb.wRatio
		     

    END;




GO
