SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_GetTelebetWalletTranByRowID]
(
/*

		版面: 電投 - > 好易投錢包管理v3
		Remark: 
		[telb].[SCMv3_GetTelebetWalletTranByRowID] 0
*/
	@pRowID	BIGINT
)
AS
    BEGIN
        SET NOCOUNT ON;


        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
	    EXEC [SUNERP].[spq].[GetTelebetWalletTranByRowID] @pRowID

  --      SELECT  awt.RowID, awt.wCompNo, awt.wCageCodeIn, awt.wDate, awt.wShift, awt.wCurDateTime, awt.wAgentCodeIn,ma.wAgentCode_Display,ma.wAgentCode,ma.wCName AS wAgentCName, awt.wTranType, 
		--		awt.wActionType, awt.wType, awt.wCapitalType, awt.wCurrCode, awt.wRatio, awt.wAmount, awt.wAmount_C, awt.wAmount_S, awt.wAmount_I, awt.wAmount_CI,
		--		awt.wAmount_MI, awt.wRemark, awt.wGuid, awt.wChipGuid, awt.wIOUGuid, awt.wUpdBy, awt.wAuthBy, awt.wUpdDt,awt.wStatus
		--FROM dbo.eTelebetAgentWalletTran AS awt
		--		LEFT JOIN dbo.mAgent AS ma ON awt.wAgentCodeIn = ma.wAgentCodeIn
		--WHERE  awt.RowID = @pRowID         

    END;
GO
