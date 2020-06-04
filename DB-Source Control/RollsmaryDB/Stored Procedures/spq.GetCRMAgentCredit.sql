SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMAgentCredit]
(
	@pAgentCodeIn varchar(14)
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
    
	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wStatus, wCreditAmt, wCreditCapitalAmt, wCapitalAmt, wMthInterestAmt, wMasterCasinoCreditAmt 
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wStatus, wCreditAmt, wCreditCapitalAmt, wCapitalAmt, wMthInterestAmt, wMasterCasinoCreditAmt  
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	)
   	SELECT 
		@sTotalCredit = ct.wCreditAmt + ct.wCreditCapitalAmt + ct.wCapitalAmt + ct.wMthInterestAmt + ct.wMasterCasinoCreditAmt
	FROM
		cteAllCreditTran ct WITH (NOLOCK)
	WHERE
		ct.wSTatus = 'O'
	AND
		ct.wAgentCodeIn = @pAgentCodeIn
       
    ;WITH cteAllIOUTran AS (
		  SELECT RowID, wIOUType, wAmountHKD, wTotSetAmtHKD, wCreditDay, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wTranType, wStatus FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wIOUType, wAmountHKD, wTotSetAmtHKD, wCreditDay, wCheckOutDateTime, wCurDateTime, wAgentCodeIn, wTranType, wStatus FROM arch.vwIOUTran AS vit WITH (NOLOCK)
    ) 
    SELECT
    	@sCashIOU = SUM(CASE WHEN wIOUType = 'CH' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END),
        @sSoleIOU = SUM(wAmountHKD - wTotSetAmtHKD),
        @sOverdueIOU = SUM(CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))) < DATEADD(HOUR, 8, GETUTCDATE()) THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END)
	FROM
    	cteAllIOUTran iou
    WHERE
    	iou.wAgentCodeIn = @pAgentCodeIn
    AND
    	RIGHT(iou.wTranType, 1) = 'O'
    AND
    	iou.wStatus = 'O'
    
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wTranType, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wStatus FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wTranType, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wStatus FROM arch.vwSpecialIOUTran AS vsit
	)
    SELECT
    	@sNotCheckedOUT = SUM(CASE WHEN wTranType = 'CWO' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END),
        @sTempStore = SUM(CASE WHEN WTranType = 'TSO' THEN wAmountHKD - wTotSetAmtHKD ELSE 0 END)
    FROM
    	cteAllSpecialIOUTran siou WITH (NOLOCK)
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
