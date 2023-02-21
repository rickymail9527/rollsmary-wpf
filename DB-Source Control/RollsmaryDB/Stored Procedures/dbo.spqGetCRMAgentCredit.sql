SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCRMAgentCredit]
(
	@pAgentCodeIn		varchar(18)
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE
    	@sTotalCredit			NUMERIC(18, 4) = 0,
        @sCashIOU				NUMERIC(18, 4) = 0,
        @sSoleIOU				NUMERIC(18, 4) = 0,
        @sOverCreidt			NUMERIC(18, 4) = 0,
        @sOverdueIOU			NUMERIC(18, 4) = 0,
        @sNotCheckedOUT			NUMERIC(18, 4) = 0,
        @sTempStore				NUMERIC(18, 4) = 0
    
   	SELECT 
		@sTotalCredit = ct.wCreditAmt + ct.wCreditCapitalAmt + ct.wCapitalAmt + ct.wMthInterestAmt + ct.wMasterCasinoCreditAmt
	FROM
		eCreditTran ct WITH (NOLOCK)
	WHERE
		ct.wSTatus = 'O'
	AND
		ct.wAgentCodeIn = @pAgentCodeIn
        
    SELECT
    	@sCashIOU = SUM(CASE WHEN wIOUType = 'CH' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END),
        @sSoleIOU = SUM(wAmountHKD - wTotSetAmtHKD),
        @sOverdueIOU = SUM(CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))) < DATEADD(HOUR, 8, GETUTCDATE()) THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END)
	FROM
    	eIOUTran iou WITH (NOLOCK)
    WHERE
    	iou.wAgentCodeIn = @pAgentCodeIn
    AND
    	RIGHT(iou.wTranType, 1) = 'O'
    AND
    	iou.wStatus = 'O'
    
    SELECT
    	@sNotCheckedOUT = SUM(CASE WHEN wTranType = 'CWO' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END),
        @sTempStore = SUM(CASE WHEN WTranType = 'TSO' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END)
    FROM
    	eSpecialIOUTran siou WITH (NOLOCK)
    WHERE
    	siou.wAgentCodeIn = @pAgentCodeIn
	AND
		RIGHT(wTranType, 1) = 'O'
    AND
    	wStatus = 'O'
    
    SELECT
    	wTotalCredit = @sTotalCredit,
        wCashIOU = @sCashIOU,
        wSoleIOU = @sSoleIOU,
        wOverCredit = @sOverCreidt,
        wOverdueIOU = @sOverdueIOU,
        wNotCheckedOut = @sNotCheckedOUT,
        wTempStore = @sTempStore
    
END


GO
