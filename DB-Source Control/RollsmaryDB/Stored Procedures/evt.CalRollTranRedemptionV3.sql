SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [evt].[CalRollTranRedemptionV3]
	@pDate date,
	@pAgentCodeIn varchar(14),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sNow datetime2(7) = dbo.fnUTC8Now()
	DECLARE @sFmDateTime datetime2(7), @sToDateTime datetime2(7)
	DECLARE @sStartDateTime datetime2(7) = '2017-07-01 08:00:00'
	DECLARE @sEndDateTime datetime2(7) = '2099-10-01 08:00:00'
	
	DECLARE @sInsertRollTranRedemptionXml XML

	DECLARE @sAUDCNYFxRate NUMERIC(12,6)

	SET @sFmDateTime = @pDate
	SET @sToDateTime = DATEADD(DAY,1, @pDate)

	SET @sFmDateTime = DATEADD(HOUR,8,@sFmDateTime)
	SET @sToDateTime = DATEADD(HOUR,8,@sToDateTime)

	CREATE TABLE #tmpRollTranRedemption(
		wRollTranRID bigint,
		wCompNo int,
		wAgentCodeIn varchar(14),
		wDate date,
		wRollingKey numeric(22,4),
		wRolling numeric(22,4),
		wRollingKeyCNY numeric(22,4),
		wRollingCNY numeric(22,4),
		wRollingRatio numeric(12,4),
		wIsOverdueHoldComm char(1),
		wIsOverdue char(1),
		wIsPenalty char(1)
	)


	CREATE TABLE #tmpRollDtlLst(
		wAgentCodeIn VARCHAR(14),
		wRollTranRID BIGINT,
		wRollTranDtlRID BIGINT,
		wSeqNo INT,
		wSetType varchar(5),
		wRollSource VARCHAR(15),
		wCurrCode varchar(3),
		wFxRate NUMERIC(12,6),
		wFxRateChip NUMERIC(12,6)
	)

	CREATE TABLE #tmpRollTran(
		wAgentCodeIn VARCHAR(14),
		wRollTranRID BIGINT,
		wRollSource VARCHAR(15)
	)

	CREATE TABLE #tmpRollCashSum(
		wRollTranRID BIGINT,
		wTotRollInput NUMERIC(22,4),
		wTotRollRatio NUMERIC(22,4)
	)

	CREATE TABLE #tmpRollHoldCommSum(
		wRollTranRID BIGINT,
		wTotRollInput NUMERIC(22,4),
		wTotRollRatio NUMERIC(22,4)
	)

	CREATE TABLE #tmpIOUPenalty(
		wAgentCodeIn VARCHAR(14),
		wIOUPenalty NUMERIC(18,4)
	)

	CREATE TABLE #tmpAgentIOU(
		wAgentCodeIn VARCHAR(14),
		wRollSource VARCHAR(15),
		wOutstandingHKD NUMERIC(18,4)
	)

	SELECT wCurrCode,
           wCName,
           wEName,
           wFxRate,
           wFxRateDivide,
           wFxRate_Mth,
           wFxRateDivide_Mth,
           wToCurrCode,
           wCurrCodeAvailable
    INTO #sCurrLst
    FROM dbo.fnGetCurrList_All('AUD', 'CNY', '', '');

	SELECT @sAUDCNYFxRate = scl.wFxRate FROM #sCurrLst AS scl WHERE scl.wCurrCode = 'AUD' AND scl.wToCurrCode = 'CNY'

	IF @pDate < '2099-09-30' BEGIN
		
		INSERT INTO #tmpRollDtlLst
		(wAgentCodeIn, wRollTranRID, wRollTranDtlRID, wSeqNo, wSetType, wRollSource, wCurrCode, wFxRate, wFxRateChip)
		SELECT 
			ert.wAgentCodeIn, ert.RowID AS wRollTranRID, ertd.RowID AS wRollTranDtlRID, ertd.wSeqNo, ertd.wSetType, ertd.wRollSource, ert.wCurrCode, ert.wFxRate, ertd.wFxRateChip
		FROM 
			dbo.eRollTran ert WITH (NOLOCK)
		INNER JOIN 
			dbo.eRollTranDtl ertd  WITH (NOLOCK) ON ertd.wTranNo = ert.wTranNo
		INNER JOIN 
			dbo.mAgent ma  WITH (NOLOCK) ON ma.wAgentCodeIn = ert.wAgentCodeIn
		WHERE 
			ma.wLineGrp NOT IN ('V','Q','F','N','S','U','P')
		AND 
			ISNULL(ert.wShowType,'') IN ('','BX')
		AND 
			ISNULL(ert.wTelbSessionID,0) = 0
		--AND 
		--	ISNULL(ert.wRefNoOperate,'') = ''
		AND 
			(ert.wOutDateTime BETWEEN @sFmDateTime AND @sToDateTime
			OR 
			(ert.wInDateTime > @sStartDateTime AND @pDate = '2017-09-29' AND ISNULL(ert.wOutDateTime,'') = ''))
		AND 
			(@pAgentCodeIn = ert.wAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
		AND
			ISNULL(ertd.wSettleInstantTranNo,'') = ''
		AND
			ISNULL(ert.wSettleInstantTranNo,'') = ''
		AND 
			ertd.wRollDateTime BETWEEN @sStartDateTime AND @sEndDateTime
		ORDER BY ert.RowID, ertd.wSeqNo

		INSERT INTO #tmpRollTran
		(
		    wAgentCodeIn,
		    wRollTranRID,
			wRollSource
		)
		SELECT tmp.wAgentCodeIn, tmp.wRollTranRID, tmp.wRollSource
		FROM #tmpRollDtlLst tmp
		GROUP BY tmp.wAgentCodeIn, tmp.wRollTranRID, tmp.wRollSource

		--Cash Rolling
		INSERT INTO #tmpRollCashSum
		(wRollTranRID,wTotRollInput,wTotRollRatio)
		SELECT crdl.wRollTranRID, SUM(ertdr.wRollInput) AS wTotRollInput, SUM(ertdr.wRollRatio) AS wTotRollRatio
		FROM 
			#tmpRollDtlLst crdl
		INNER JOIN dbo.eRollTranDtlRatio ertdr  WITH (NOLOCK) ON crdl.wRollTranDtlRID = ertdr.wReferRID AND ertdr.wRollTypeCode = 'C'
		GROUP BY crdl.wRollTranRID
		
		--Hold Comm Rolling---------------------------------------------------------------------------------------------------------------------------------
		DECLARE @sTmpRollTranRID bigint = 0, @sTmpRollTypeCode varchar(5) = '', @sHoldRollInput NUMERIC(22,4) = 0, @sTotRollInput NUMERIC(22,4) = 0, @sTotRollRatio NUMERIC(22,4) = 0

		DECLARE @sRollTranRID bigint = 0, @sSetType varchar(5) = '', @sRollSource VARCHAR(15) = '', @sRollTypeCode varchar(5) = '', @sRollInput NUMERIC(22,4) = 0, @sRollRatio NUMERIC(22,4) = 0
		
		DECLARE cuRollTranDtlRatio CURSOR FORWARD_ONLY
		FOR
		SELECT trdl.wRollTranRID, ertd.wSetType, ertd.wRollSource, ertdr.wRollTypeCode, ertdr.wRollInput, ertdr.wRollRatio
		FROM #tmpRollTran trdl
		INNER JOIN dbo.eRollTran ert WITH (NOLOCK) ON ert.RowID = trdl.wRollTranRID
		INNER JOIN dbo.eRollTranDtl ertd  WITH (NOLOCK) ON ertd.wTranNo = ert.wTranNo
		INNER JOIN dbo.eRollTranDtlRatio ertdr  WITH (NOLOCK) ON ertdr.wReferRID = ertd.RowID
		WHERE 
			trdl.wRollSource = 'HOLD_COMM' AND ertdr.wRollTypeCode <> 'C'
		AND
			ISNULL(ertd.wSettleInstantTranNo,'') = ''
		AND 
			ertd.wRollDateTime BETWEEN @sStartDateTime AND @sEndDateTime
		ORDER BY trdl.wRollTranRID, ertdr.wRollTypeCode, ertd.wSeqNo

		OPEN cuRollTranDtlRatio

		FETCH NEXT
		FROM cuRollTranDtlRatio
		INTO @sRollTranRID,@sSetType,@sRollSource,@sRollTypeCode,@sRollInput,@sRollRatio

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			--SELECT @sRollTranRID,@sSetType,@sRollSource,@sRollTypeCode,@sRollInput,@sRollRatio

			IF @sTmpRollTranRID <> @sRollTranRID OR @sTmpRollTypeCode <> @sRollTypeCode BEGIN
				SET @sHoldRollInput = 0;
				SET @sTotRollInput = 0;
				SET @sTotRollRatio = 0;
				
				IF @sTmpRollTranRID <> @sRollTranRID BEGIN
					INSERT INTO #tmpRollHoldCommSum
					(
					    wRollTranRID,
					    wTotRollInput,
					    wTotRollRatio
					)
					VALUES
					(
					    @sRollTranRID, -- wRollTranRID - BIGINT
					    0, -- wTotRollInput - NUMERIC
					    0 -- wTotRollRatio - NUMERIC
					)
				END
			END

			SET @sTmpRollTranRID = @sRollTranRID;
			SET @sTmpRollTypeCode = @sRollTypeCode;

			SET @sHoldRollInput = @sHoldRollInput + CASE WHEN @sRollSource = 'HOLD_COMM' THEN @sRollInput ELSE 0 END
			SET @sTotRollInput = @sTotRollInput + @sRollInput

			IF @sTotRollInput > 0 BEGIN
				SET @sTotRollRatio = @sTotRollRatio + (CASE WHEN @sRollSource = 'HOLD_COMM' THEN @sRollRatio ELSE 
														(CASE WHEN @sSetType = 'KEY' AND  @sRollSource <> 'HOLD_COMM' THEN 0 
														ELSE (@sHoldRollInput / @sTotRollInput) * @sRollRatio END) END)
			END
			--SELECT @sTmpRollTranRID, @sHoldRollInput, @sTotRollInput, @sTotRollRatio

			UPDATE tmp SET
				wTotRollInput = @sTotRollInput,
				wTotRollRatio = @sTotRollRatio
			FROM
				#tmpRollHoldCommSum tmp 
			WHERE tmp.wRollTranRID = @sRollTranRID

			fetch next from cuRollTranDtlRatio INTO @sRollTranRID,@sSetType,@sRollSource,@sRollTypeCode,@sRollInput,@sRollRatio 
		END

		CLOSE cuRollTranDtlRatio

		DEALLOCATE cuRollTranDtlRatio

		--Check Marker
		;WITH cteAgent AS (
			SELECT trdl.wAgentCodeIn FROM #tmpRollDtlLst trdl GROUP BY trdl.wAgentCodeIn
		)
		INSERT INTO #tmpAgentIOU
			(wAgentCodeIn,wRollSource,wOutstandingHKD)
		SELECT 
			ca.wAgentCodeIn, mai.wRollSource, SUM(mai.wOutstandingHKD)
		FROM 
			cteAgent ca
		INNER JOIN 
			dbo.mAgentIOU mai WITH (NOLOCK) ON ca.wAgentCodeIn = mai.wAgentCodeIn AND mai.wOverdue = 'Y'
		GROUP BY ca.wAgentCodeIn, mai.wRollSource

		--Check Penalty
		;WITH cteAgent AS (
			SELECT trdl.wAgentCodeIn FROM #tmpRollDtlLst trdl GROUP BY trdl.wAgentCodeIn
		)
		INSERT INTO #tmpIOUPenalty
			(wAgentCodeIn, wIOUPenalty)
		SELECT 
			ca.wAgentCodeIn, SUM(ISNULL(ip.wCurPenaltyHKD,0) - ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
			cteAgent ca
		INNER JOIN 
			dbo.eIOUPenalty ip WITH (NOLOCK) ON ca.wAgentCodeIn = ip.wAgentCodeIn
		WHERE 
			ip.wActionType = ''
		AND
			ip.wDisable_Current != 1
		AND
			ip.wDisable_Permanent != 1
		AND 
			ip.wStatus = 'O'
		GROUP BY
			ca.wAgentCodeIn

		;WITH cteAgentRollTran AS (
			SELECT 
				trdl.wAgentCodeIn,trdl.wRollTranRID, trdl.wFxRateChip
			FROM 
				#tmpRollDtlLst trdl 
			GROUP BY 
				trdl.wAgentCodeIn, trdl.wRollTranRID, trdl.wFxRateChip
		), cteAgentHoldCommIOU AS (
			SELECT tai.wAgentCodeIn, (CASE WHEN SUM(tai.wOutstandingHKD) > 0 THEN 'Y' ELSE 'N' END) AS wIsHoldCommOverdue
			FROM #tmpAgentIOU tai
			WHERE tai.wRollSource = 'HOLD_COMM'
			GROUP BY tai.wAgentCodeIn
		), cteAgentIOU AS (
			SELECT tai.wAgentCodeIn, (CASE WHEN SUM(tai.wOutstandingHKD) > 0 THEN 'Y' ELSE 'N' END) AS wIsOverdue
			FROM #tmpAgentIOU tai
			WHERE tai.wRollSource <> 'HOLD_COMM'
			GROUP BY tai.wAgentCodeIn
		)
		INSERT INTO #tmpRollTranRedemption
		(
		    wRollTranRID,
		    wCompNo,
		    wAgentCodeIn,
		    wDate,
		    wRollingKey,
		    wRolling,
			wRollingKeyCNY,
		    wRollingCNY,
		    wRollingRatio,
		    wIsOverdueHoldComm,
			wIsOverdue,
			wIsPenalty
		)
		SELECT
			cart.wRollTranRID, ert.wCompNo, cart.wAgentCodeIn, @pDate, 
			(ISNULL(trcs.wTotRollInput,0) + ISNULL(trhcs.wTotRollInput,0)) * ert.wFxRate * cart.wFxRateChip, 
			(ISNULL(trcs.wTotRollRatio,0) + ISNULL(trhcs.wTotRollRatio,0)) * ert.wFxRate * cart.wFxRateChip, 
			(ISNULL(trcs.wTotRollInput,0) + ISNULL(trhcs.wTotRollInput,0)) * (CASE WHEN ert.wCompNo = 53 AND ert.wCurrCode = 'AUD' THEN @sAUDCNYFxRate ELSE (CASE WHEN ert.wCurrCode = 'CNY' THEN 1 ELSE 0 END) END),  
			(ISNULL(trcs.wTotRollRatio,0) + ISNULL(trhcs.wTotRollRatio,0)) * (CASE WHEN ert.wCompNo = 53 AND ert.wCurrCode = 'AUD' THEN @sAUDCNYFxRate ELSE (CASE WHEN ert.wCurrCode = 'CNY' THEN 1 ELSE 0 END) END),
			CASE WHEN (ISNULL(trcs.wTotRollInput,0) + ISNULL(trhcs.wTotRollInput,0)) > 0 THEN (((ISNULL(trcs.wTotRollRatio,0) + ISNULL(trhcs.wTotRollRatio,0)) * ert.wFxRate * cart.wFxRateChip)/((ISNULL(trcs.wTotRollInput,0) + ISNULL(trhcs.wTotRollInput,0))* ert.wFxRate * cart.wFxRateChip)) ELSE 0 END, 
			ISNULL(cahci.wIsHoldCommOverdue,'N'),ISNULL(cai.wIsOverdue, 'N'),
			(CASE WHEN ISNULL(ti.wIOUPenalty,0) = 0 THEN 'N' ELSE 'Y' END)
		FROM 
			cteAgentRollTran cart
		INNER JOIN 
			dbo.eRollTran ert WITH (NOLOCK) ON ert.RowID = cart.wRollTranRID
		LEFT JOIN 
			#tmpRollCashSum trcs ON cart.wRollTranRID = trcs.wRollTranRID
		LEFT JOIN 
			#tmpRollHoldCommSum trhcs ON trhcs.wRollTranRID = cart.wRollTranRID
		LEFT JOIN
			#tmpIOUPenalty ti ON ti.wAgentCodeIn = cart.wAgentCodeIn
		LEFT JOIN 
			cteAgentHoldCommIOU cahci ON cahci.wAgentCodeIn = cart.wAgentCodeIn
		LEFT JOIN
			cteAgentIOU cai ON cai.wAgentCodeIn = cart.wAgentCodeIn
		--WHERE 
		--	ISNULL(ti.wIOUPenalty,0) = 0
		--AND
		--	ISNULL(cai.wIsOverdue, 'N') = 'N'

		--SELECT * FROM #tmpRollTranRedemption
	END

	SELECT @sInsertRollTranRedemptionXml = (
		SELECT 
			0 AS RowID, @sNow AS wCurDateTime, trtr.wAgentCodeIn AS wAgentCodeIn, trtr.wCompNo AS wCompNo, @pDate AS wDate, 
			trtr.wRollTranRID AS wRollTranRID, trtr.wRollingKey AS wRollingKey, trtr.wRolling AS wRolling, trtr.wRollingRatio AS wRollingRatio, trtr.wIsOverdueHoldComm AS wIsOverdueHoldComm, 
			trtr.wIsOverdue AS wIsOverdue, trtr.wIsPenalty AS wIsPenalty,
			ISNULL(mst.wValue,'1000000000') AS wUpdBy, @sNow AS wUpdDt, 'I' AS RecordState
		FROM 
			#tmpRollTranRedemption trtr
		LEFT JOIN dbo.mSysTable mst ON mst.wItemCode = 'SYSTEM_USER_RID'
		WHERE trtr.wRollingKey > 0
		FOR XML RAW('Record'), ROOT('DataSet'));

	--SELECT @sUpdateGiftTranXml = (SELECT * 
	--				FROM #tmpUpdateGiftTran
	--				WHERE #tmpUpdateGiftTran.wActionType = 'U'
	--				FOR XML RAW('Record'), ROOT('DataSet'));

	 BEGIN TRY
	
	        BEGIN TRAN
			
				EXEC evt.SetRollTranRedemption @sInsertRollTranRedemptionXml,95,'',@pErrCode output,@pErrMsg OUTPUT
				
				IF @pErrCode > 0 BEGIN
					RAISERROR ('Insert RollTranRedemption Tran ERROR', 16, 1);
				END
				
				DECLARE @sSyncRowID bigint, @dDataStr NVARCHAR(max) = N'', @dDataBodyStr NVARCHAR(max) = N'', @dBodyCount int
				DECLARE @dSyncUrl NVARCHAR(3000)
				DECLARE @dErrCode INT
				DECLARE @dErrMsg  NVARCHAR(200)	

				/*
				SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_LUCKY_DRAWV2_URL';

				DECLARE @sSyncAgentCodeIn varchar(14), @sSyncAgentRID bigint, @sSyncAgentCName nvarchar(30), @sSyncAgentCode_Display nvarchar(30)
				DECLARE @sSyncCompCName nvarchar(30), @sSyncInDateTime datetime2(7), @sSyncOutDateTime datetime2(7), @sSyncIsHoldCommOverdue char(1), 
						@sSyncRollingKey numeric(22,4), @sSyncRolling numeric(22,4),@sSyncRollingKeyCNY numeric(22,4), @sSyncRollingCNY numeric(22,4),  @sSyncRollRatio numeric(12,4), @sSyncCompNo bigint, 
						@sSyncCurrCode varchar(3), @sSyncLocation varchar(50)

				DECLARE cuRollAgent CURSOR FORWARD_ONLY
				FOR
				SELECT trtr.wAgentCodeIn, ma.RowID, ma.wCName, ma.wAgentCode_Display
				FROM #tmpRollTranRedemption trtr
				INNER JOIN dbo.mAgent ma WITH (NOLOCK) ON trtr.wAgentCodeIn = ma.wAgentCodeIn
				WHERE trtr.wIsOverdue = 'N' AND trtr.wIsPenalty = 'N' AND trtr.wRollingKey > 0
				GROUP BY trtr.wAgentCodeIn, ma.RowID, ma.wCName, ma.wAgentCode_Display

				OPEN cuRollAgent

				FETCH NEXT
				FROM cuRollAgent
				INTO @sSyncAgentCodeIn, @sSyncAgentRID, @sSyncAgentCName, @sSyncAgentCode_Display

				WHILE (@@FETCH_STATUS = 0)
				BEGIN
					 SET @dDataStr = '';
					 SET @dDataBodyStr = '';
					 SET @dBodyCount = 0;
					 -----------------------
					 DECLARE cuRollBody CURSOR FORWARD_ONLY
					 FOR
					 SELECT mc.wCName,mc.wCompNo,mc.wLocation, ert.wInDateTime, ert.wOutDateTime, trtr.wIsOverdueHoldComm, trtr.wRollingKey, trtr.wRolling,trtr.wRollingKeyCNY,trtr.wRollingCNY, trtr.wRollingRatio,ert.wCurrCode
					 FROM #tmpRollTranRedemption trtr
					 INNER JOIN dbo.eRollTran ert WITH (NOLOCK) ON ert.RowID = trtr.wRollTranRID
					 INNER JOIN dbo.mCompany mc ON mc.wCompNo = trtr.wCompNo
					 WHERE trtr.wAgentCodeIn = @sSyncAgentCodeIn AND trtr.wIsOverdue = 'N' AND trtr.wIsPenalty = 'N'

					 OPEN cuRollBody
					 
					 FETCH NEXT
					 FROM cuRollBody
					 INTO @sSyncCompCName,@sSyncCompNo, @sSyncLocation, @sSyncInDateTime, @sSyncOutDateTime, @sSyncIsHoldCommOverdue, @sSyncRollingKey, @sSyncRolling,@sSyncRollingKeyCNY,@sSyncRollingCNY, @sSyncRollRatio,
						@sSyncCurrCode
					 
					 WHILE (@@FETCH_STATUS = 0)
					 BEGIN
						IF @dBodyCount > 0 BEGIN
						 SET @dDataBodyStr = @dDataBodyStr + ','
						END

					 	SET @dDataBodyStr = @dDataBodyStr + '{"Comp_Name":"' + @sSyncCompCName 
															+ '","Checkin_Time":"' + CAST (@sSyncInDateTime AS varchar(30))
															+ '","Exit_Time":"' + CAST (@sSyncOutDateTime AS varchar(30))
															+'","Is_HoldM_Expired":"'+ @sSyncIsHoldCommOverdue
															+'","Total_Buyin":"'+ CAST(@sSyncRollingKey AS varchar(28))
															+'","Total_Rolling":"'+CAST(@sSyncRolling AS varchar(28))
															+'","Total_Buyin_CNY":"'+ CAST(@sSyncRollingKeyCNY AS varchar(28))
															+'","Total_Rolling_CNY":"'+CAST(@sSyncRollingCNY AS varchar(28))
															+'","Rolling_Ratio":"'+ CAST( CAST(ROUND(@sSyncRollRatio, 0, 1) AS INT) AS varchar(12))
															+'","CurrCode":"'+ @sSyncCurrCode
															+'","Location":"'+ @sSyncLocation 
															+'","Comp_No":"'+ CAST(@sSyncCompNo AS varchar(10))
															+'"}'

						SET @dBodyCount = @dBodyCount + 1
					 	fetch next from cuRollBody INTO @sSyncCompCName,@sSyncCompNo, @sSyncLocation, @sSyncInDateTime, @sSyncOutDateTime, @sSyncIsHoldCommOverdue, @sSyncRollingKey, @sSyncRolling, @sSyncRollingKeyCNY, @sSyncRollingCNY,  @sSyncRollRatio,
						@sSyncCurrCode
					 END
					 
					 CLOSE cuRollBody
					 
					 DEALLOCATE cuRollBody
					--------------------------
					SET @dDataStr = '{"Agent_CodeIn":"' + @sSyncAgentCodeIn 
													+ '","Agent_Code":"' + @sSyncAgentCode_Display
													+ '","Agent_CnName":"' + @sSyncAgentCName
													+'","Gaming_Date":"'+ CAST(@pDate AS varchar(10))
													+'","Records":['+ @dDataBodyStr +']}'

					EXEC [spa].[WriteApiLog] 
					@pCompNo = 10,
					@pApiName = 'LUCKY_DRAW',
					@pQueryStr = @dSyncUrl,
					@pPostData = @dDataStr,
					@pTranType = 'O',
					@pSrc = 'LUCKY',
					@pResponse = '',
					@pFailCnt = 0,
					@pReferRID = @sSyncAgentRID,
					@pStatus = 'O',
					@pActionDt = NULL,
					@pType = 'SYNC',
					@pRtnCode = @dErrCode OUTPUT,
					@pErrMsg = @dErrMsg OUTPUT

					fetch next from cuRollAgent INTO @sSyncAgentCodeIn,@sSyncAgentRID,@sSyncAgentCName,@sSyncAgentCode_Display
				END

				CLOSE cuRollAgent

				DEALLOCATE cuRollAgent
				*/

				/*
				SET @dDataStr = '{"currency":"HKD","token":"' + @dSyncBNUToken + '","buy":"' + cast(@sSyncRate AS varchar(50))+'"}'

				EXEC [spa].[WriteApiLog] 
					@pCompNo = 10,
					@pApiName = 'LUCKY_DRAW',
					@pQueryStr = @dSyncUrl,
					@pPostData = @dDataStr,
					@pTranType = 'O',
					@pSrc = 'LUCKY',
					@pResponse = '',
					@pFailCnt = 0,
					@pReferRID = @sSyncRowID,
					@pStatus = 'O',
					@pActionDt = NULL,
					@pType = 'SYNC',
					@pRtnCode = @dErrCode OUTPUT,
					@pErrMsg = @dErrMsg OUTPUT
				*/
			COMMIT
			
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
	
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	    	SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
	    IF (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	    
	    -- Write Log
	  	EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#tmpRollTranRedemption') IS NOT NULL
	DROP TABLE #tmpRollTranRedemption
	IF OBJECT_ID('tempdb..#tmpRollDtlLst') IS NOT NULL
	DROP TABLE #tmpRollDtlLst
	IF OBJECT_ID('tempdb..#tmpRollCashSum') IS NOT NULL
	DROP TABLE #tmpRollCashSum
	IF OBJECT_ID('tempdb..#tmpRollHoldCommSum') IS NOT NULL
	DROP TABLE #tmpRollHoldCommSum
	IF OBJECT_ID('tempdb..#tmpIOUPenalty') IS NOT NULL
	DROP TABLE #tmpIOUPenalty
	IF OBJECT_ID('tempdb..#tmpAgentIOU') IS NOT NULL
	DROP TABLE #tmpAgentIOU
	IF OBJECT_ID('tempdb..#tmpRollTran') IS NOT NULL
	DROP TABLE #tmpRollTran
	IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
	DROP TABLE #sCurrLst
END
GO
