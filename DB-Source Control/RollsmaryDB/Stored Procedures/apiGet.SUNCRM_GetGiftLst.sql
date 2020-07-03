SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNCRM_GetGiftLst]
    @pAgentCodeIn   VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;
        
        SET @pAgentCodeIn = NULLIF(@pAgentCodeIn, '');

        SELECT
            g.RowID,
            g.wReqDeptCd,
            g.wReqStaffRid,
            g.wReqAgentCodeIn,
            g.wDate,
            g.wRecipient,
            g.wCurrCode,
            g.wAmount,
            g.wType,
            g.wSubType,
            g.wIsReceived,
            g.wRemark,
            g.wEventCodeRid,
            g.wReasonCd,
            g.wDebitCounterRid,
            g.wCost,
            g.wStatus,
            g.wCrtDt,
            g.wCrtBy,
            g.wUpdDt,
            g.wUpdBy
        FROM CRM.dbo.eGift g
        WHERE @pAgentCodeIn = g.wReqAgentCodeIn
    END
GO
