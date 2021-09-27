SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalAgentIOU] (
--2019-12-23,OP#35026, 欠M60日有變化計算會籍升降級

	@pAgentCodeInCSV		VARCHAR(MAX) = ''
    -- EXEC util.RecalAgentIOU '1000010180,1000001234'
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sBeginTranCount		INT = 0,
		@sNow                   DATETIME2 = dbo.fnUTC8Now();	

	BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

			SET @pAgentCodeInCSV = ISNULL(@pAgentCodeInCSV, '')
			CREATE TABLE #sAgentCodeIn (
				wAgentCodeIn		VARCHAR(14) PRIMARY KEY
			);

			--2019-12-23，OP#35026, FEATURE [新會籍] 欠M 60/100天內容優化
			CREATE TABLE #sDayPassedBefore_RecalAgentIOU (
				wAgentCodeIn		VARCHAR(14),
				wDayPassed			INT,
				wRefRid             BIGINT
			);
			CREATE TABLE #sDayPassedAfter_RecalAgentIOU (
				wAgentCodeIn		VARCHAR(14),
				wDayPassed			INT,
				wRefRid             BIGINT
			);
			CREATE TABLE #sUpdateAgent_RecalAgentIOU (
				wAgentCodeIn		VARCHAR(14),
				wDayPassed			INT,
				wRefRid             BIGINT,
				RowNum              INT
			);

			IF @pAgentCodeInCSV <> '' BEGIN
			    INSERT INTO #sAgentCodeIn (wAgentCodeIn)
				SELECT item FROM dbo.fnSplit(@pAgentCodeInCSV, ',') WHERE item != '' GROUP BY item
			END

			;WITH cteAgentOverdueLst AS (
				SELECT DISTINCT iou.wAgentCodeIn
				FROM dbo.mAgentIOU iou
				LEFT JOIN #sAgentCodeIn sa ON sa.wAgentCodeIn = iou.wAgentCodeIn
				WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
				AND iou.wOverdue = 'Y'
				AND ISNULL(iou.wMType,'') <> 'CH'
				AND (@pAgentCodeInCSV = '' OR sa.wAgentCodeIn IS NOT NULL)
			),cteDayPassed AS (
				SELECT 
					iou.wAgentCodeIn,
					(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed,
					iou.wRefRID,
					ROW_NUMBER() OVER(PARTITION BY iou.wAgentCodeIn ORDER BY ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) AS RowNum
				FROM dbo.mAgentIOU iou	
				INNER JOIN cteAgentOverdueLst saol
					ON saol.wAgentCodeIn = iou.wAgentCodeIn
				WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
					AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)
			)  
			INSERT INTO #sDayPassedBefore_RecalAgentIOU(wAgentCodeIn, wDayPassed,wRefRID )
			SELECT wAgentCodeIn,wDayPassed,wRefRID 
			FROM  cteDayPassed
			WHERE RowNum = 1
			
			----END ----------2019-12-23，OP#35026, FEATURE [新會籍] 欠M 60/100天內容優化

			IF @pAgentCodeInCSV = ''
				TRUNCATE TABLE dbo.mAgentIOU
			ELSE BEGIN
				--INSERT INTO #sAgentCodeIn (wAgentCodeIn)
				--SELECT item FROM dbo.fnSplit(@pAgentCodeInCSV, ',') WHERE item != '' GROUP BY item
			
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

             --2019-12-23，OP#35026, FEATURE [新會籍] 欠M 60/100天內容優化, 12月31日後才生效，欠M60日有變化計算升降級
            ;WITH cteAgentOverdueLst AS (
				SELECT DISTINCT iou.wAgentCodeIn
				FROM dbo.mAgentIOU iou
				LEFT JOIN #sAgentCodeIn sa ON sa.wAgentCodeIn = iou.wAgentCodeIn
				WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
				AND iou.wOverdue = 'Y'
				AND ISNULL(iou.wMType,'') <> 'CH'
				AND (@pAgentCodeInCSV = '' OR sa.wAgentCodeIn IS NOT NULL)
			),cteDayPassed AS (
				SELECT 
					iou.wAgentCodeIn,
					(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed,
					iou.wRefRID,
					ROW_NUMBER() OVER(PARTITION BY iou.wAgentCodeIn ORDER BY ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) AS RowNum
				FROM dbo.mAgentIOU iou	
				INNER JOIN cteAgentOverdueLst saol
					ON saol.wAgentCodeIn = iou.wAgentCodeIn
				WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
					AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)
			)  
            INSERT INTO #sDayPassedAfter_RecalAgentIOU(wAgentCodeIn, wDayPassed,wRefRID)
			SELECT wAgentCodeIn,wDayPassed,wRefRID 
			FROM cteDayPassed
			WHERE RowNum = 1 

			INSERT INTO #sUpdateAgent_RecalAgentIOU(wAgentCodeIn, wDayPassed,wRefRID, RowNum)
			SELECT dpb.wAgentCodeIn, dpb.wDayPassed, dpb.wRefRID, RowNum = ROW_NUMBER() OVER (ORDER BY dpb.wAgentCodeIn)  
			FROM #sDayPassedBefore_RecalAgentIOU dpb 
			LEFT JOIN #sDayPassedAfter_RecalAgentIOU dpa ON dpb.wAgentCodeIn = dpa.wAgentCodeIn
			WHERE dpb.wDayPassed >= 60 AND ISNULL(dpa.wDayPassed,0) < 60

			DECLARE @vCompNo INT,
					@vTranNo NVARCHAR(20),
					@vAgentCodeIn varchar(14),
					@vUpdBy BIGINT,
					@vXML XML,
					@vSpParam NVARCHAR(MAX),
					@vSpJson NVARCHAR(max),
					@vRid BIGINT,
					@vRowCount INT,
					@vRunIndex INT,
					@pErrCode INT,
					@pErrMsg NVARCHAR(200);
             
			SELECT @vRowCount = COUNT(*) FROM #sUpdateAgent_RecalAgentIOU
			SET @vRunIndex = @vRowCount;
			WHILE(@vRunIndex > 0) BEGIN
				SELECT TOP 1
					@vRid = iou.RowID,
					@vCompNo = iou.wCompNo, 
					@vTranNo = iou.wRefNo, 
					@vAgentCodeIn = iou.wAgentCodeIn, 
					@vUpdBy = iou.wUpdBy  
				FROM #sUpdateAgent_RecalAgentIOU ua 
				INNER JOIN dbo.eIOUTran iou ON ua.wRefRID = iou.RowID
				WHERE ua.RowNum = @vRunIndex

				SELECT @vSpJson = (
					SELECT pDate = @sNow, TestModel = 0, UpdDataSource = 'util.RecalAgentIOU',
							UpdDataAction = 'RETURNIOU', UpdDataTableName = 'eIOUTran', UpdDataTableRid = @vRid,
							Remark = N'回M升級',SysRemark = CONCAT(N'#RF109 回M REF#', @vTranNo) ,UpdBy = @vUpdBy,
							ReturnResultSet = 'Y'
							FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				);

				SET @vSpParam = CONCAT('@pAgentList=''', @vAgentCodeIn,'''', ', @pJson=N''',@vSpJson,  '''');
				SELECT @vXML = (
						SELECT @vCompNo AS wCompNo,
							'DEFAULT' AS wProcsType,
							'spa.ImmediatelyAgentAccountTypeUpDownV4' AS wSpName,
							@vSpParam AS wSpParam,
							@vUpdBy AS wUpdBy
						FOR XML RAW('Record'),ROOT('DataSet'))

				EXEC [spa].[SetQueProcs] 'DEFAULT',@vXML,@pErrCode OUTPUT,@pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END	 

				SET @vRunIndex = @vRunIndex - 1;
			END
			--End -----------------2019-12-23，OP#35026, FEATURE [新會籍] 欠M 60/100天內容優化, 12月31日後才生效，欠M60日有變化計算升降級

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
