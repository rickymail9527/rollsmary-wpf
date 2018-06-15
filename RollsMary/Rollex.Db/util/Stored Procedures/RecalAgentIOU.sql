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
				TRUNCATE TABLE mAgentIOU
			ELSE BEGIN
				INSERT INTO #sAgentCodeIn (wAgentCodeIn)
				SELECT item FROM dbo.fnSplit(@pAgentCodeInCSV, ',') WHERE item != '' GROUP BY item
			
				DELETE iou FROM mAgentIOU iou INNER JOIN #sAgentCodeIn a ON a.wAgentCodeIn = iou.wAgentCodeIn
			END

			INSERT
				mAgentIOU (
					wAgentCodeIn, wRefNo, wCompNo, wCageCodeIn, wCurDateTime, wCheckOutDateTime, 
					wCurrCode, wFxRate, wAmount, wAmountHKD, 
					wTotSetAmt, wTotSetAmtHKD, wOutstanding, wOutstandingHKD, 
					wMType, wTranType, wOverdue, wBadDebt, 
					wRefRID, wLastSettleDt, wCreditDay,wPenaltyRate,wRateType,wRollSource,wMaxIOUHoldAmt)
			SELECT 
				iou.wAgentCodeIn, 
				wRefNo,
				iou.wCompNo,
				iou.wCageCodeIn,
				wCurDateTime,
				wCheckOutDateTime,
				wCurrCode,
				wFxRate,
				wAmount, 
				wAmountHKD,
				wTotSetAmt,
				wTotSetAmtHKD,
				wOutstanding = wAmount - wTotSetAmt,
				wOutstandingHKD = wAmountHKD - wTotSetAmtHKD,
				wMType = wIOUType,
				wTranType,
				wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay, CAST(wCheckOutDateTime AS DATE)) < dbo.fnUTC8Now() THEN 'Y' ELSE 'N' END,
				wBadDebt = ISNULL(iou.wBadDebt, 'N'),
				RowID,
				wLastSettleDate,
				wCreditDay,
				wPenaltyRate = ISNULL(wPenaltyRate,0),
				wRateType,
				ISNULL(wRollSource,''),
				wMaxIOUHoldAmt				
			FROM
				eIOUTran iou (NOLOCK)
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
			UNION
			SELECT 
				iou.wAgentCodeIn, 
				wRefNo,
				iou.wCompNo,
				iou.wCageCodeIn,
				wCurDateTime,
				wCheckOutDateTime,
				wCurrCode,
				wFxRate,
				wAmount, 
				wAmountHKD,
				wTotSetAmt,
				wTotSetAmtHKD,
				wOutstanding = wAmount - wTotSetAmt,
				wOutstandingHKD = wAmountHKD - wTotSetAmtHKD,
				wMType = wType,
				wTranType,
				wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay, CAST(wCheckOutDateTime AS DATE)) < dbo.fnUTC8Now() AND wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END,
				wBadDebt = ISNULL(iou.wBadDebt, 'N'),
				wRefRID = RowID,
				wLastSettleDate,
				wCreditDay,
				wPenaltyRate = ISNULL(wPenaltyRate,0),
				wRateType,
				ISNULL(wRollSource,''),
				wMaxIOUHoldAmt
			FROM
				eSpecialIOUTran iou (NOLOCK)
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
			;WITH cteIOUFreeze AS (
				SELECT 
					wIOURefNo, wFreezeAmt = SUM(ctf.wFreezeAmt - ctf.wSettleAmt), wFreezeAmtHKD = SUM(ctf.wFreezeAmtHKD - ctf.wSettleAmtHKD)
				FROM 
					eCapitalTranFreezeDtl ctf (NOLOCK) 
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
				wFreezeAmt = f.wFreezeAmt,
				wFreezeAmtHKD = f.wFreezeAmtHKD
			FROM
				mAgentIOU iou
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
			INSERT 
				#sUpdAgentExt (wAgentCodeIn, wLastSettleDt)
			SELECT
				iou.wAgentCodeIn, MIN(iou.wCurDateTime)
			FROM
				eIOUTran iou (NOLOCK)
			LEFT JOIN
				#sAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE
				wTranType IN ('IO','SO','CIO')
			AND
				(@pAgentCodeInCSV = '' OR a.wAgentCodeIn IS NOT NULL)
			GROUP BY
				iou.wAgentCodeIn
			
			-- First SIOU
			INSERT 
				#sUpdAgentExt (wAgentCodeIn, wLastSettleDt)
			SELECT
				iou.wAgentCodeIn, MIN(ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime))
			FROM
				eSpecialIOUTran iou (NOLOCK)
			LEFT JOIN
				#sAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			WHERE
				wTranType IN ('IO','SO','CIO')
			AND
				(@pAgentCodeInCSV = '' OR a.wAgentCodeIn IS NOT NULL)
			GROUP BY
				iou.wAgentCodeIn
		
			-- Return IOU
			INSERT 
				#sUpdAgentExt (wAgentCodeIn, wLastSettleDt, wLastOverdueSettleDt)
			SELECT
				iou.wAgentCodeIn,
				wLastSettleDt = MAX(iou.wCurDateTime),
				wLastOverdueSettleDt = MAX(CASE WHEN DATEADD(DAY, iouCs.wCreditDay, ISNULL(iouCs.wCheckOutDateTime, iouCs.wCurDateTime)) > iou.wCurDateTime THEN iou.wCurDateTime ELSE NULL END)
			FROM
				eIOUTran iou (NOLOCK)
			INNER JOIN
				eIOUTran iouCs (NOLOCK) ON iouCs.wTranType IN ('IO','SO','CIO') AND iou.wRefNo = iouCs.wRefNo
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
		
			-- Return SIOU
			INSERT 
				#sUpdAgentExt (wAgentCodeIn, wLastSettleDt, wLastOverdueSettleDt)
			SELECT
				iou.wAgentCodeIn,
				wLastSettleDt = MAX(iou.wCurDateTime),
				wLastOverdueSettleDt = MAX(CASE WHEN DATEADD(DAY, iouCs.wCreditDay, ISNULL(iouCs.wCheckOutDateTime, iouCs.wCurDateTime)) > iou.wCurDateTime THEN iou.wCurDateTime ELSE NULL END)
			FROM
				eSpecialIOUTran iou (NOLOCK)
			INNER JOIN
				eSpecialIOUTran iouCs (NOLOCK) ON iouCs.wTranType IN ('IO','SO','CIO') AND iou.wRefNo = iouCs.wRefNo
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
				wLastSettleDt = g.wLastSettleDt,
				wLastOverdueSettleDt = g.wLastOverdueSettleDt
			FROM
				mAgentExt ae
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