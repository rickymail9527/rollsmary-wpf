CREATE PROCEDURE [util].[RecalSettleIOUPenaltyAgentDtlTran]
(
	/*
		exec [util].[RecalAgentBalWithLineGrp_Agent] 'N', 'xxxxxx'
	*/
	@pSettleTranNo varchar(14) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
	RowID
	,wPenaltyRID
	,wPenaltyDtlRID
	,wPenaltySettleRID
	,wAgentCodeIn
	,wCurDateTime
	,wFreezeRate
	,wCurrCode
	,wFxRate
	,wAmount
	,wAmountHKD
	,wType
	,wStatus
	,wTotSettleAmt
	,wTotSettleAmtHKD
	,wUpdBy
	,wUpdDt
	INTO #InsertAdjData
	FROM dbo.eIOUPenaltyAgentDtlTran 
	WHERE 1=0
	
	
	CREATE TABLE #AdjData (
	TmpID INT
	,wAgentCodeIn VARCHAR(14)
	,wCurDateTime DATETIME2
	,wRtnPenaltyRID BIGINT
	,wRtnPenaltyDtlRID BIGINT
	,wRtnPenaltySettleRID BIGINT
	,wTtlOutAmt NUMERIC(18,4)
	,wRtnAmt NUMERIC(18,4)
	,wCurrCode VARCHAR(3)
	,wFxRate NUMERIC(12,6)
	,wUpdBy bigint
	,wUpdDt datetime2(7)
	)
	CREATE CLUSTERED INDEX AdjData_idx ON #AdjData (TmpID ASC,wRtnPenaltyRID ASC)
	
	CREATE TABLE #tmp_IOUP_AgentDtl(
	TmpID int
	,RowID bigint
	,wPenaltyRID  bigint
	,wPenaltyDtlRID  bigint
	,wPenaltySettleRID  bigint
	,wAgentCodeIn  varchar(14)
	,wCurDateTime  datetime2
	,wFreezeRate  numeric(18,4)
	,wCurrCode  varchar(3)
	,wFxRate  numeric(12,6)
	,wAmount  numeric(18,4)
	,wAmountHKD  numeric(18,4)
	,wType  varchar(3)
	,wStatus  char(1)
	,wTotSettleAmt  numeric(18,4)
	,wTotSettleAmtHKD  numeric(18,4)
	,wUpdBy  BIGINT
	,wUpdDt DATETIME2
	,wRtnAmt NUMERIC(18,4)
	,wFreezeDtlRID bigint
	)
	CREATE CLUSTERED INDEX IOUP_AgentDtl_idx ON #tmp_IOUP_AgentDtl (TmpID ASC, wPenaltyRID)
	
	CREATE TABLE #IOUP_AgentDtl(
	RowID bigint
	,wPenaltyRID  bigint
	,wPenaltyDtlRID  bigint
	,wPenaltySettleRID  bigint
	,wAgentCodeIn  varchar(14)
	,wCurDateTime  datetime2
	,wFreezeRate  numeric(18,4)
	,wCurrCode  varchar(3)
	,wFxRate  numeric(12,6)
	,wAmount  numeric(18,4)
	,wAmountHKD  numeric(18,4)
	,wType  varchar(3)
	,wStatus  char(1)
	,wTotSettleAmt  numeric(18,4)
	,wTotSettleAmtHKD  numeric(18,4)
	,wUpdBy  BIGINT
	,wUpdDt DATETIME2
	,wFreezeDtlRID bigint
	)
	CREATE CLUSTERED INDEX IOUP_AgentDtl_idx ON #IOUP_AgentDtl(RowID,wPenaltyDtlRID)
	CREATE NONCLUSTERED INDEX IOUP_AgentDtl_idx02 ON #IOUP_AgentDtl(wPenaltyRID,wStatus,wPenaltyDtlRID)
	
	--------------------------------------------------------------------------------------------------------------------------------
	
	INSERT INTO #AdjData
	SELECT ROW_NUMBER() OVER (ORDER BY ioup.wCurDateTime, ioups.wAmount desc) AS TmpID
	,ioup.wAgentCodeIn
	,ioup.wCurDateTime
	,ioups.wPenaltyRID AS wRtnPenaltyRID
	,NULL AS wRtnPenaltyDtlRID
	,ioups.wSettleRID AS wRtnPenaltySettleRID
	,ioup.wOutAmt AS wTtlOutAmt
	,ioups.wAmount AS wRtnAmt
	,ioups.wCurrCode
	,ioups.wFxRate
	,ioup.wUpdBy
	,ioup.wUpdDt
	FROM dbo.eIOUPenalty ioup WITH (NOLOCK)
	INNER JOIN dbo.eIOUPenaltySettle ioups WITH (NOLOCK)
	ON ioup.RowID = ioups.wSettleRID
	WHERE ioup.wActionType = 'ADJ' 
	AND (ioup.wSettleTranNo = @pSettleTranNo AND @pSettleTranNo != '')
	
	INSERT INTO #IOUP_AgentDtl
	SELECT 
	eia.RowID
	,eia.wPenaltyRID
	,eia.wPenaltyDtlRID
	,eia.wPenaltySettleRID
	,eia.wAgentCodeIn
	,eia.wCurDateTime
	,eia.wFreezeRate
	,eia.wCurrCode
	,eia.wFxRate
	,eia.wAmount
	,eia.wAmountHKD
	,eia.wType
	,'O' AS wStatus
	,0 AS wTotSettleAmt
	,0 AS wTotSettleAmtHKD
	,eia.wUpdBy
	,eia.wUpdDt
	,eia.wFreezeDtlRID
	FROM dbo.eIOUPenalty ei
	INNER JOIN dbo.eIOUPenaltySettle eis ON eis.wSettleRID = ei.RowID
	INNER JOIN eIOUPenaltyAgentDtlTran eia WITH (NOLOCK) ON eia.wPenaltyRID = eis.wPenaltyRID
	WHERE ei.wSettleTranNo = @pSettleTranNo AND @pSettleTranNo != ''
	AND eia.wType != 'ADJ'
	
	BEGIN TRY
		BEGIN TRAN
			-------------------------------------------------------------------
			--Check only one dtl
			
			SELECT Adj.wRtnPenaltyRID , MAX(Dtl.wPenaltyDtlRID) AS wPenaltyDtlRID 
			INTO #OnePenalty
			FROM #AdjData Adj
			INNER JOIN #IOUP_AgentDtl Dtl
			ON Adj.wRtnPenaltyRID = Dtl.wPenaltyRID
			GROUP BY Adj.wRtnPenaltyRID
			HAVING COUNT(Dtl.wPenaltyDtlRID) = 1
			
			UPDATE adj SET 
			wRtnPenaltyDtlRID = op.wPenaltyDtlRID
			FROM #OnePenalty op
			INNER JOIN #AdjData adj
			ON op.wRtnPenaltyRID = adj.wRtnPenaltyRID
			
			--SELECT * FROM #OnePenalty
			
			-----------------------------------------------------------------------------
			
			UPDATE DTL SET wStatus = CASE WHEN ADJ.wRtnAmt >= (DTL.wAmount - DTL.wTotSettleAmt) THEN 'C' ELSE 'O' END 
			, DTL.wTotSettleAmt = DTL.wTotSettleAmt + ADJ.wRtnAmt
			, DTL.wTotSettleAmtHKD = DTL.wTotSettleAmtHKD + (ADJ.wRtnAmt * ADJ.wFxRate)
			FROM #IOUP_AgentDtl DTL 
			INNER JOIN #AdjData ADJ 
			ON DTL.wPenaltyRID = ADJ.wRtnPenaltyRID
			AND DTL.wPenaltyDtlRID = ADJ.wRtnPenaltyDtlRID
			
			INSERT INTO #InsertAdjData
				( RowID ,
					wPenaltyRID ,
					wPenaltyDtlRID ,
					wPenaltySettleRID ,
					wAgentCodeIn ,
					wCurDateTime ,
					wFreezeRate ,
					wCurrCode ,
					wFxRate ,
					wAmount ,
					wAmountHKD ,
					wType ,
					wStatus ,
					wTotSettleAmt ,
					wTotSettleAmtHKD ,
					wUpdBy ,
					wUpdDt
				)
			SELECT ROW_NUMBER() OVER (ORDER BY Adj.TmpID) AS RowID
			,Adj.wRtnPenaltyRID
			,Adj.wRtnPenaltyDtlRID
			,Adj.wRtnPenaltySettleRID
			,Dtl.wAgentCodeIn
			,Adj.wCurDateTime
			,1
			,Adj.wCurrCode
			,Adj.wFxRate
			,Adj.wRtnAmt
			,Adj.wRtnAmt * Adj.wFxRate AS wAmountHKD
			,'ADJ'
			,'C'
			,0
			,0
			,Adj.wUpdBy
			,Adj.wUpdDt
			FROM #AdjData Adj
			INNER JOIN #IOUP_AgentDtl DTL
			ON DTL.wPenaltyRID = ADJ.wRtnPenaltyRID
			AND DTL.wPenaltyDtlRID = ADJ.wRtnPenaltyDtlRID
			WHERE wRtnPenaltyDtlRID IS NOT NULL
			
			--SELECT * FROM #IOUP_AgentDtl
			
			-------------------------------------------------------------------
			DECLARE @sLoopCount INT = (SELECT COUNT(*) FROM #AdjData), 
			@sLoopStart INT = 1
			
			WHILE @sLoopStart <= @sLoopCount
			BEGIN
			
				PRINT @sLoopStart
				
				DECLARE @sPenaltyRID BIGINT  = 0,
				@sRtnAmt NUMERIC(18,4) = 0,
				@sSettleAmt NUMERIC(18,4) = 0,
				@sFxRate NUMERIC(12,6) = 1,
				@sCheck CHAR(1) = '',
				@sPenaltySettleRID BIGINT
				
				SELECT @sPenaltyRID = wRtnPenaltyRID,
				@sRtnAmt = wRtnAmt,
				@sSettleAmt = 0,
				@sFxRate = wFxRate,
				@sCheck = CASE WHEN wRtnPenaltyDtlRID IS NULL THEN 'Y' ELSE 'N' END,
				@sPenaltySettleRID = wRtnPenaltySettleRID
				FROM #AdjData WHERE TmpID = @sLoopStart
			
				-----------------------------------------------------------------------------------------------------
				IF (@sCheck = 'Y')
				BEGIN
			
					TRUNCATE TABLE #tmp_IOUP_AgentDtl
					IF (@sRtnAmt > 0) 
					BEGIN
						INSERT INTO #tmp_IOUP_AgentDtl
						SELECT ROW_NUMBER() OVER (ORDER BY Dtl.wDate desc) AS TmpID
						,Agdtl.* , 0 AS wRtnAmt
						FROM #IOUP_AgentDtl Agdtl
						INNER JOIN dbo.eIOUPenaltyDtl Dtl WITH (NOLOCK)
						ON agdtl.wPenaltyDtlRID = Dtl.RowID
						WHERE Agdtl.wPenaltyRID = @sPenaltyRID
						AND Agdtl.wStatus = 'O'
			
						--SELECT 'test1',* FROM #tmp_IOUP_AgentDtl
			
						UPDATE Dtl SET 
						@sRtnAmt = CASE WHEN @sRtnAmt - @sSettleAmt <= 0 THEN 0 ELSE @sRtnAmt - @sSettleAmt END 
						,@sSettleAmt = DTL.wAmount - DTL.wTotSettleAmt
						,wStatus = CASE WHEN @sRtnAmt >= (DTL.wAmount - DTL.wTotSettleAmt)THEN 'C' ELSE 'O' END
						,wTotSettleAmt = DTL.wTotSettleAmt + CASE WHEN  @sRtnAmt > (DTL.wAmount - DTL.wTotSettleAmt) THEN (DTL.wAmount - DTL.wTotSettleAmt) ELSE @sRtnAmt END
						,wTotSettleAmtHKD = DTL.wTotSettleAmtHKD + (CASE WHEN  @sRtnAmt > (DTL.wAmount - DTL.wTotSettleAmt) THEN (DTL.wAmount - DTL.wTotSettleAmt) ELSE @sRtnAmt END * @sFxRate)
						,Dtl.wPenaltySettleRID = @sPenaltySettleRID
						,wRtnAmt = CASE WHEN  @sRtnAmt > (DTL.wAmount - DTL.wTotSettleAmt) THEN (DTL.wAmount - DTL.wTotSettleAmt) ELSE @sRtnAmt END
						FROM #tmp_IOUP_AgentDtl Dtl
			
						--SELECT 'test2',* FROM #tmp_IOUP_AgentDtl
					END
					ELSE
					BEGIN
						INSERT INTO #tmp_IOUP_AgentDtl
						SELECT ROW_NUMBER() OVER (ORDER BY Dtl.wDate desc) AS TmpID
						,Agdtl.* , 0 AS wRtnAmt
						FROM #IOUP_AgentDtl Agdtl
						INNER JOIN dbo.eIOUPenaltyDtl Dtl WITH (NOLOCK)
						ON agdtl.wPenaltyDtlRID = Dtl.RowID
						WHERE Agdtl.wPenaltyRID = @sPenaltyRID
						AND Agdtl.wTotSettleAmt > 0
			
						UPDATE Dtl SET 
						@sRtnAmt = CASE WHEN @sRtnAmt + @sSettleAmt >= 0 THEN 0 ELSE @sRtnAmt + @sSettleAmt END
						,@sSettleAmt = DTL.wTotSettleAmt
						,wStatus = CASE WHEN (DTL.wTotSettleAmt + CASE WHEN ABS(@sRtnAmt) > DTL.wTotSettleAmt THEN DTL.wTotSettleAmt * -1 ELSE @sRtnAmt END) >= DTL.wAmount THEN 'C' ELSE 'O' END
						,wTotSettleAmt = DTL.wTotSettleAmt + CASE WHEN ABS(@sRtnAmt) > DTL.wTotSettleAmt THEN DTL.wTotSettleAmt * -1 ELSE @sRtnAmt END
						,wTotSettleAmtHKD = DTL.wTotSettleAmtHKD + (CASE WHEN ABS(@sRtnAmt) > DTL.wTotSettleAmt THEN DTL.wTotSettleAmtHKD * -1 ELSE @sRtnAmt * @sFxRate END )
						,Dtl.wPenaltySettleRID = @sPenaltySettleRID
						,wRtnAmt = CASE WHEN ABS(@sRtnAmt) > DTL.wTotSettleAmt THEN DTL.wTotSettleAmt * -1 ELSE @sRtnAmt END
						FROM #tmp_IOUP_AgentDtl Dtl
					END	
			
					INSERT INTO #InsertAdjData
						( RowID ,
							wPenaltyRID ,
							wPenaltyDtlRID ,
							wPenaltySettleRID ,
							wAgentCodeIn ,
							wCurDateTime ,
							wFreezeRate ,
							wCurrCode ,
							wFxRate ,
							wAmount ,
							wAmountHKD ,
							wType ,
							wStatus ,
							wTotSettleAmt ,
							wTotSettleAmtHKD ,
							wUpdBy ,
							wUpdDt
						)
					SELECT Adj.TmpID * 1000 + dtl.TmpID
					,Adj.wRtnPenaltyRID
					,dtl.wPenaltyDtlRID
					,Adj.wRtnPenaltySettleRID
					,dtl.wAgentCodeIn
					,Adj.wCurDateTime
					,1
					,Adj.wCurrCode
					,Adj.wFxRate
					,dtl.wRtnAmt
					,dtl.wRtnAmt * Adj.wFxRate AS wAmountHKD
					,'ADJ'
					,'C'
					,0
					,0
					,Adj.wUpdBy
					,Adj.wUpdDt
					FROM #AdjData Adj
					INNER JOIN #tmp_IOUP_AgentDtl dtl
					ON Adj.wRtnPenaltyRID = dtl.wPenaltyRID
					WHERE Adj.TmpID = @sLoopStart
					AND dtl.wRtnAmt != 0
					
					UPDATE Dtl SET
					dtl.wStatus = tmp.wStatus
					,dtl.wTotSettleAmt = tmp.wTotSettleAmt
					,dtl.wTotSettleAmtHKD = tmp.wTotSettleAmtHKD
					FROM #IOUP_AgentDtl Dtl
					INNER JOIN #tmp_IOUP_AgentDtl tmp
					ON Dtl.RowID = tmp.RowID
					
				END
			
				SET @sLoopStart = @sLoopStart + 1
			END
			
			DECLARE @sIOUPenaltyAgentDtlTranInsertXml		XML,
					@sIOUPenaltyAgentDtlTranUpdateXml		XML
			DECLARE @sErrCode		INT = 0
			DECLARE	@sErrMsg		NVARCHAR(200)
				        
			SELECT @sIOUPenaltyAgentDtlTranInsertXml = (
				SELECT 0 AS RowID, t.wPenaltyRID AS wPenaltyRID, t.wPenaltyDtlRID AS wPenaltyDtlRID, t.wPenaltySettleRID AS wPenaltySettleRID, t.wAgentCodeIn AS wAgentCodeIn
							,t.wCurDateTime AS wCurDateTime, t.wFreezeRate AS wFreezeRate, t.wCurrCode AS wCurrCode, t.wFxRate AS wFxRate, t.wAmount AS wAmount, 
							t.wAmountHKD AS wAmountHKD, t.wType AS wType, t.wStatus AS wStatus, t.wTotSettleAmt AS wTotSettleAmt, t.wTotSettleAmtHKD AS wTotSettleAmtHKD, 
							t.wUpdBy AS wUpdBy, t.wUpdDt AS wUpdDt , 0 AS wFreezeDtlRID
				FROM #InsertAdjData t
				WHERE t.wAmount > 0
				FOR XML RAW('Record'), ROOT('DataSet')
			)
			--SELECT @sIOUPenaltyAgentDtlTranInsertXml
			EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sIOUPenaltyAgentDtlTranInsertXml,'I',95,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;
			
			SELECT @sIOUPenaltyAgentDtlTranUpdateXml = (
				SELECT eia.RowID AS RowID, eia.wPenaltyRID AS wPenaltyRID, eia.wPenaltyDtlRID AS wPenaltyDtlRID, eia.wPenaltySettleRID AS wPenaltySettleRID, 
				eia.wAgentCodeIn AS wAgentCodeIn, eia.wCurDateTime AS wCurDateTime, eia.wFreezeRate AS wFreezeRate, 
				eia.wCurrCode AS wCurrCode, eia.wFxRate AS wFxRate, eia.wAmount AS wAmount, eia.wAmountHKD AS wAmountHKD,
				eia.wType AS wType, eia.wStatus AS wStatus, eia.wTotSettleAmt AS wTotSettleAmt, eia.wTotSettleAmtHKD AS wTotSettleAmtHKD, eia.wUpdBy AS wUpdBy, eia.wUpdDt AS wUpdDt
				,eia.wFreezeDtlRID AS wFreezeDtlRID
				FROM #IOUP_AgentDtl eia
				FOR XML RAW('Record'), ROOT('DataSet')
				)	
			--SELECT @sIOUPenaltyAgentDtlTranUpdateXml
			EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sIOUPenaltyAgentDtlTranUpdateXml,'U',95,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;
	
		COMMIT
	END TRY
	BEGIN CATCH			
		ROLLBACK
	END CATCH
	------Insert to eIOUPenaltyAgentDtlTran
	----INSERT INTO [test].[eIOUPenaltyAgentDtlTran_TestSettle]
	--SELECT * FROM #InsertAdjData 
	------Update to eIOUPenaltyAgentDtlTran
	----INSERT INTO [test].[eIOUPenaltyAgentDtlTran_TestSettle]
	--SELECT * FROM #IOUP_AgentDtl
	
	--SELECT 'DONE'
	
	IF object_id('tempdb..#InsertAdjData') IS NOT NULL
		DROP TABLE #InsertAdjData
	
	IF object_id('tempdb..#AdjData') IS NOT NULL
		DROP TABLE #AdjData
	
	IF object_id('tempdb..#IOUP_AgentDtl') IS NOT NULL
		DROP TABLE #IOUP_AgentDtl
	
	IF object_id('tempdb..#tmp_IOUP_AgentDtl') IS NOT NULL
		DROP TABLE #tmp_IOUP_AgentDtl
	
	IF object_id('tempdb..#OnePenalty') IS NOT NULL
		DROP TABLE #OnePenalty
END