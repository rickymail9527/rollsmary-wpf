SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalAgentIOU] (
	@pAgentCodeInCSV		VARCHAR(MAX) = ''
    -- EXEC util.RecalAgentIOU '1000010180,1000001234'
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sBeginTranCount		INT = 0

	BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

			SET @pAgentCodeInCSV = ISNULL(@pAgentCodeInCSV, '')
			CREATE TABLE #sAgentCodeIn (
				wAgentCodeIn		VARCHAR(14) PRIMARY KEY
			);

			IF @pAgentCodeInCSV = ''
				TRUNCATE TABLE dbo.mAgentIOU
			ELSE BEGIN
				INSERT INTO #sAgentCodeIn (wAgentCodeIn)
				SELECT item FROM dbo.fnSplit(@pAgentCodeInCSV, ',') WHERE item != '' GROUP BY item
			
				DELETE iou FROM dbo.mAgentIOU iou INNER JOIN #sAgentCodeIn a ON a.wAgentCodeIn = iou.wAgentCodeIn
			END

			;WITH cteAllIOUTran AS (
				SELECT wAgentCodeIn, wRefNo, wCompNo, wCageCodeIn, wCurDateTime, wCheckOutDateTime, wCurrCode,
				wFxRate, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wIOUType, wTranType, wCreditDay, wBadDebt, RowID,
				wLastSettleDate, wPenaltyRate, wRateType, wRollSource, wMaxIOUHoldAmt, wStatus, wIsVoid,wSourceCurrCode,wSourceFxRate FROM dbo.eIOUTran AS eit WITH (NOLOCK)
				UNION ALL
				SELECT wAgentCodeIn, wRefNo, wCompNo, wCageCodeIn, wCurDateTime, wCheckOutDateTime, wCurrCode,
				wFxRate, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wIOUType, wTranType, wCreditDay, wBadDebt, RowID,
				wLastSettleDate, wPenaltyRate, wRateType, wRollSource, wMaxIOUHoldAmt, wStatus, wIsVoid,wSourceCurrCode,wSourceFxRate FROM arch.vwIOUTran AS vit WITH (NOLOCK)
			),
			cteAllSpecialIOUTran AS (
				SELECT wAgentCodeIn, wRefNo, wCompNo, wCageCodeIn, wCurDateTime, wCheckOutDateTime, wCurrCode, wType,
				wFxRate, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wIOUType, wTranType, wCreditDay, wBadDebt, RowID,
				wLastSettleDate, wPenaltyRate, wRateType, wRollSource, wMaxIOUHoldAmt, wStatus, wIsVoid,wSourceCurrCode,wSourceFxRate FROM dbo.eSpecialIOUTran AS eit WITH (NOLOCK)
				UNION ALL
				SELECT wAgentCodeIn, wRefNo, wCompNo, wCageCodeIn, wCurDateTime, wCheckOutDateTime, wCurrCode, wType,
				wFxRate, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wIOUType, wTranType, wCreditDay, wBadDebt, RowID,
				wLastSettleDate, wPenaltyRate, wRateType, wRollSource, wMaxIOUHoldAmt, wStatus, wIsVoid,wSourceCurrCode,wSourceFxRate FROM arch.vwSpecialIOUTran AS vit WITH (NOLOCK)
			)
			INSERT
				dbo.mAgentIOU (
					wAgentCodeIn, wRefNo, wCompNo, wCageCodeIn, wCurDateTime, wCheckOutDateTime, 
					wCurrCode, wFxRate, wAmount, wAmountHKD, 
					wTotSetAmt, wTotSetAmtHKD, wOutstanding, wOutstandingHKD, 
					wMType, wTranType, wOverdue, wBadDebt, 
					wRefRID, wLastSettleDt, wCreditDay,wPenaltyRate,wRateType,wRollSource,wMaxIOUHoldAmt,wSourceCurrCode,wSourceFxRate)
			SELECT 
				iou.wAgentCodeIn, 
				iou.wRefNo,
				iou.wCompNo,
				iou.wCageCodeIn,
				iou.wCurDateTime,
				iou.wCheckOutDateTime,
				iou.wCurrCode,
				iou.wFxRate,
				iou.wAmount, 
				iou.wAmountHKD,
				iou.wTotSetAmt,
				iou.wTotSetAmtHKD,
				wOutstanding = iou.wAmount - iou.wTotSetAmt,
				wOutstandingHKD = iou.wAmountHKD - iou.wTotSetAmtHKD,
				wMType = iou.wIOUType,
				iou.wTranType,
				wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay, CAST(iou.wCheckOutDateTime AS DATE)) < dbo.fnUTC8Now() THEN 'Y' ELSE 'N' END,
				wBadDebt = ISNULL(iou.wBadDebt, 'N'),
				iou.RowID,
				iou.wLastSettleDate,
				iou.wCreditDay,
				wPenaltyRate = ISNULL(iou.wPenaltyRate,0),
				iou.wRateType,
				ISNULL(iou.wRollSource,''),
				iou.wMaxIOUHoldAmt,
				iou.wSourceCurrCode,
				iou.wSourceFxRate			
			FROM
				cteAllIOUTran iou 
			LEFT JOIN
				#sAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE
				iou.wTranType IN ('IO','SO','CIO','PO')
			AND
				iou.wStatus = 'O'
			AND
				ISNULL(iou.wIsVoid, 'N') = 'N'
			AND
				(@pAgentCodeInCSV = '' OR a.wAgentCodeIn IS NOT NULL)
			UNION
			SELECT 
				iou.wAgentCodeIn, 
				iou.wRefNo,
				iou.wCompNo,
				iou.wCageCodeIn,
				iou.wCurDateTime,
				iou.wCheckOutDateTime,
				iou.wCurrCode,
				iou.wFxRate,
				iou.wAmount, 
				iou.wAmountHKD,
				iou.wTotSetAmt,
				iou.wTotSetAmtHKD,
				wOutstanding = iou.wAmount - iou.wTotSetAmt,
				wOutstandingHKD = iou.wAmountHKD - iou.wTotSetAmtHKD,
				wMType = iou.wType,
				iou.wTranType,
				wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay, CAST(iou.wCheckOutDateTime AS DATE)) < dbo.fnUTC8Now() AND iou.wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END,
				wBadDebt = ISNULL(iou.wBadDebt, 'N'),
				wRefRID = iou.RowID,
				iou.wLastSettleDate,
				iou.wCreditDay,
				wPenaltyRate = ISNULL(iou.wPenaltyRate,0),
				iou.wRateType,
				ISNULL(iou.wRollSource,''),
				iou.wMaxIOUHoldAmt,
				iou.wSourceCurrCode,
				iou.wSourceFxRate
			FROM
				cteAllSpecialIOUTran iou (NOLOCK)
			LEFT JOIN
				#sAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE
				iou.wTranType IN ('IO','SO','CIO')
			AND
				iou.wStatus = 'O'
			AND
				ISNULL(iou.wIsVoid, 'N') = 'N'
			AND
				(@pAgentCodeInCSV = '' OR a.wAgentCodeIn IS NOT NULL)


			---------------------------------------------------------------
			-- Freeze Amount
			---------------------------------------------------------------
			;WITH cteAllCapitalTranFreezeDtl AS (
				SELECT wIOURefNo, wFreezeAmt, wSettleAmt, wFreezeAmtHKD, wSettleAmtHKD, wIOUAgentCodeIn FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (NOLOCK) 
				UNION ALL
				SELECT wIOURefNo, wFreezeAmt, wSettleAmt, wFreezeAmtHKD, wSettleAmtHKD, wIOUAgentCodeIn FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (NOLOCK) 
			),
			cteIOUFreeze AS (
				SELECT 
					ctf.wIOURefNo, wFreezeAmt = SUM(ctf.wFreezeAmt - ctf.wSettleAmt), wFreezeAmtHKD = SUM(ctf.wFreezeAmtHKD - ctf.wSettleAmtHKD)
				FROM 
					cteAllCapitalTranFreezeDtl ctf 
				LEFT JOIN
					#sAgentCodeIn a ON ctf.wIOUAgentCodeIn = a.wAgentCodeIn
				WHERE 
					ctf.wFreezeAmt != ctf.wSettleAmt 
				AND
					(@pAgentCodeInCSV = '' OR a.wAgentCodeIn IS NOT NULL)
				GROUP BY 
					ctf.wIOURefNo
			)
		
			UPDATE
				iou
			SET
				iou.wFreezeAmt = f.wFreezeAmt,
				iou.wFreezeAmtHKD = f.wFreezeAmtHKD
			FROM
				dbo.mAgentIOU iou
			INNER JOIN
				cteIOUFreeze f ON iou.wRefNo = f.wIOURefNo   

			---------------------------------------------------------------
			-- UPDATE mAgentExt for the last settlement date time
			---------------------------------------------------------------
			CREATE TABLE #sUpdAgentExt (
				wAgentCodeIn			VARCHAR(14),
				wLastSettleDt			DATETIME2,
				wLastOverdueSettleDt	DATETIME2
			)
		
			-- First IOU
			;WITH cteAllIOUTran AS (
				SELECT wAgentCodeIn, wCurDateTime, wTranType FROM dbo.eIOUTran AS eit WITH (NOLOCK)
				UNION ALL
				SELECT wAgentCodeIn, wCurDateTime, wTranType FROM arch.vwIOUTran AS vit WITH (NOLOCK)
			)
			INSERT 
				#sUpdAgentExt (wAgentCodeIn, wLastSettleDt)
			SELECT
				iou.wAgentCodeIn, MIN(iou.wCurDateTime)
			FROM
				cteAllIOUTran iou (NOLOCK)
			LEFT JOIN
				#sAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE
				iou.wTranType IN ('IO','SO','CIO','PO')
			AND
				(@pAgentCodeInCSV = '' OR a.wAgentCodeIn IS NOT NULL)
			GROUP BY
				iou.wAgentCodeIn
			
			-- First SIOU
			;WITH cteAllSpecialIOUTran AS (
				SELECT wAgentCodeIn, wCurDateTime, wTranType, wCheckOutDateTime FROM dbo.eSpecialIOUTran AS eit WITH (NOLOCK)
				UNION ALL
				SELECT wAgentCodeIn, wCurDateTime, wTranType, wCheckOutDateTime FROM arch.vwSpecialIOUTran AS vit WITH (NOLOCK)
			)
			INSERT 
				#sUpdAgentExt (wAgentCodeIn, wLastSettleDt)
			SELECT
				iou.wAgentCodeIn, MIN(ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))
			FROM
				cteAllSpecialIOUTran iou (NOLOCK)
			LEFT JOIN
				#sAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE
				iou.wTranType IN ('IO','SO','CIO')
			AND
				(@pAgentCodeInCSV = '' OR a.wAgentCodeIn IS NOT NULL)
			GROUP BY
				iou.wAgentCodeIn
		
			-- Return IOU
			;WITH cteAllIOUTran AS (
				SELECT wAgentCodeIn, wCurDateTime, wTranType, wCreditDay, wCheckOutDateTime, wRefNo, wIsVoid FROM dbo.eIOUTran AS eit WITH (NOLOCK)
				UNION ALL
				SELECT wAgentCodeIn, wCurDateTime, wTranType, wCreditDay, wCheckOutDateTime, wRefNo, wIsVoid FROM arch.vwIOUTran AS vit WITH (NOLOCK)
			)
			INSERT 
				#sUpdAgentExt (wAgentCodeIn, wLastSettleDt, wLastOverdueSettleDt)
			SELECT
				iou.wAgentCodeIn,
				wLastSettleDt = MAX(iou.wCurDateTime),
				wLastOverdueSettleDt = MAX(CASE WHEN DATEADD(DAY, iouCs.wCreditDay, ISNULL(iouCs.wCheckOutDateTime, iouCs.wCurDateTime)) > iou.wCurDateTime THEN iou.wCurDateTime ELSE NULL END)
			FROM
				cteAllIOUTran iou (NOLOCK)
			INNER JOIN
				cteAllIOUTran iouCs (NOLOCK) ON iouCs.wTranType IN ('IO','SO','CIO','PO') AND iou.wRefNo = iouCs.wRefNo
			LEFT JOIN
				#sAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE
				iou.wTranType IN ('IR','SR','CIR','PR')
			AND
				ISNULL(iou.wIsVoid, 'N') = 'N'
			AND
				(@pAgentCodeInCSV = '' OR a.wAgentCodeIn IS NOT NULL)
			GROUP BY
				iou.wAgentCodeIn
		
			-- Return SIOU
			;WITH cteAllSpecialIOUTran AS (
				SELECT wAgentCodeIn, wCurDateTime, wTranType, wCheckOutDateTime, wCreditDay, wRefNo, wIsVoid FROM dbo.eSpecialIOUTran AS eit WITH (NOLOCK)
				UNION ALL
				SELECT wAgentCodeIn, wCurDateTime, wTranType, wCheckOutDateTime, wCreditDay, wRefNo, wIsVoid FROM arch.vwSpecialIOUTran AS vit WITH (NOLOCK)
			)
			INSERT 
				#sUpdAgentExt (wAgentCodeIn, wLastSettleDt, wLastOverdueSettleDt)
			SELECT
				iou.wAgentCodeIn,
				wLastSettleDt = MAX(iou.wCurDateTime),
				wLastOverdueSettleDt = MAX(CASE WHEN DATEADD(DAY, iouCs.wCreditDay, ISNULL(iouCs.wCheckOutDateTime, iouCs.wCurDateTime)) > iou.wCurDateTime THEN iou.wCurDateTime ELSE NULL END)
			FROM
				cteAllSpecialIOUTran iou (NOLOCK)
			INNER JOIN
				cteAllSpecialIOUTran iouCs (NOLOCK) ON iouCs.wTranType IN ('IO','SO','CIO') AND iou.wRefNo = iouCs.wRefNo
			LEFT JOIN
				#sAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE
				iou.wTranType IN ('IR','SR','CIR')
			AND
				ISNULL(iou.wIsVoid, 'N') = 'N'
			AND
				(@pAgentCodeInCSV = '' OR a.wAgentCodeIn IS NOT NULL)
			GROUP BY
				iou.wAgentCodeIn
			
			;WITH cteGroup AS (
				SELECT
					wAgentCodeIn, wLastSettleDt = MAX(wLastSettleDt), wLastOverdueSettleDt = MAX(wLastSettleDt)
				FROM
					#sUpdAgentExt
				GROUP BY 
					wAgentCodeIn
			)
		
			UPDATE
				ae
			SET
				ae.wLastSettleDt = g.wLastSettleDt,
				ae.wLastOverdueSettleDt = g.wLastOverdueSettleDt
			FROM
				dbo.mAgentExt ae
			INNER JOIN
				cteGroup g ON ae.wAgentCodeIn = g.wAgentCodeIn
			WHERE 
				ae.wLastSettleDt != g.wLastSettleDt OR 
				ae.wLastOverdueSettleDt != g.wLastOverdueSettleDt

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END

	    END TRY
	    BEGIN CATCH
			DECLARE 
	        	@sErrorNum INT, 
	            @sCatchErrorMessage NVARCHAR(4000), 
	            @xstate INT,
	            @sProcedureName VARCHAR(100),
	            @sRtnCodeLog INT,
	            @sErrMessageLog NVARCHAR(4000)

			SELECT 
	        	@sErrorNum = ERROR_NUMBER(), 
	            @sCatchErrorMessage = ERROR_MESSAGE(), 
	            @xstate = XACT_STATE(), 
	            @sProcedureName = OBJECT_NAME(@@PROCID)

	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END

	        -- Write Log
	  		EXEC spa.WriteErrorLog 99, 99, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END CATCH
		IF object_id('tempdb..#sUpdAgentExt') IS NOT NULL
			DROP TABLE #sUpdAgentExt
END





GO
