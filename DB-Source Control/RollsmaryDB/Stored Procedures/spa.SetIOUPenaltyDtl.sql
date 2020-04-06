SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****7- eIOUPenaltyDtl ****/
	 CREATE PROCEDURE [spa].[SetIOUPenaltyDtl]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eIOUPenaltyDtl', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		DECLARE @sErrCode		INT = 0, @sRtnRowID		BIGINT = 0
				DECLARE	@sErrMsg		NVARCHAR(200)
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eIOUPenaltyDtl
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetIOUPenaltyDtl
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wPenaltyRID bigint,wYearMth varchar(6),wDate date,wIOURid bigint,
	                    wBFRemain numeric(18, 4),wRtnAmt numeric(18, 4),wRtnDate date,wPenaltyDays int,wPenaltyRate numeric(18, 4),
	                    wCurPenalty numeric(18, 4),wRemainAmt numeric(18, 4),wStatus char(1),wUpdBy bigint,wUpdDt datetime2(7),
	                    wType varchar(5),wMType varchar(10),wCurrCode varchar(3),wFxRate numeric(12, 6),wBFRemainHKD numeric(18, 4),
	                    wRtnAmtHKD numeric(18, 4),wCurPenaltyHKD numeric(18, 4),wRemainAmtHKD numeric(18, 4)
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetIOUPenaltyDtl SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetIOUPenaltyDtl
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetIOUPenaltyDtl SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenaltyDtl
				INSERT INTO 
					[dbo].[eIOUPenaltyDtl](wPenaltyRID,wYearMth,wDate,wIOURid,
	                    wBFRemain,wRtnAmt,wRtnDate,wPenaltyDays,wPenaltyRate,
	                    wCurPenalty,wRemainAmt,wStatus,wUpdBy,wUpdDt,
	                    wType,wMType,wCurrCode,wFxRate,wBFRemainHKD,
	                    wRtnAmtHKD,wCurPenaltyHKD,wRemainAmtHKD)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenaltyDtl','','N','N','N','') to get below string
					wPenaltyRID,wYearMth,wDate,wIOURid,
	                    wBFRemain,wRtnAmt,wRtnDate,wPenaltyDays,wPenaltyRate,
	                    wCurPenalty,wRemainAmt,wStatus,wUpdBy,wUpdDt,
	                    wType,wMType,wCurrCode,wFxRate,wBFRemainHKD,
	                    wRtnAmtHKD, wCurPenalty * wFxRate,wRemainAmtHKD
				FROM
					#sDataSet_SetIOUPenaltyDtl
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenaltyDtl','','N','N','Y','tmp') to get below string
	wPenaltyRID = tmp.wPenaltyRID,wYearMth = tmp.wYearMth,wDate = tmp.wDate,wIOURid = tmp.wIOURid,wBFRemain = tmp.wBFRemain,
	                    wRtnAmt = tmp.wRtnAmt,wRtnDate = tmp.wRtnDate,wPenaltyDays = tmp.wPenaltyDays,wPenaltyRate = tmp.wPenaltyRate,wCurPenalty = tmp.wCurPenalty,
	                    wRemainAmt = tmp.wRemainAmt,wStatus = tmp.wStatus,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wType = tmp.wType,
	                    wMType = tmp.wMType,wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate,wBFRemainHKD = tmp.wBFRemainHKD,wRtnAmtHKD = tmp.wRtnAmtHKD,
	                    wCurPenaltyHKD = tmp.wCurPenalty * tmp.wFxRate ,wRemainAmtHKD = tmp.wRemainAmtHKD
	            FROM
	            	[dbo].[eIOUPenaltyDtl] ct 
	            INNER JOIN
	            	#sDataSet_SetIOUPenaltyDtl tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[eIOUPenaltyDtl] WHERE RowID IN (SELECT RowID FROM #sDataSet);
				DECLARE @sIOUPenaltyAgentDtlTranDeleteXml		XML
				SELECT @sIOUPenaltyAgentDtlTranDeleteXml = (
									SELECT eiadt.RowID AS RowID
									FROM dbo.eIOUPenaltyAgentDtlTran eiadt
									INNER JOIN #sDataSet_SetIOUPenaltyDtl sds ON sds.wPenaltyRID = eiadt.wPenaltyRID AND sds.RowID = eiadt.wPenaltyDtlRID
									FOR XML RAW('Record'), ROOT('DataSet')
								)
					EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sIOUPenaltyAgentDtlTranDeleteXml,'D',@pMainCompNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;

				--DELETE eiadt
				--FROM dbo.eIOUPenaltyAgentDtlTran eiadt
				--INNER JOIN #sDataSet_SetIOUPenaltyDtl sds ON sds.wPenaltyRID = eiadt.wPenaltyRID AND sds.RowID = eiadt.wPenaltyDtlRID

				DELETE eid
				FROM dbo.eIOUPenaltyDtl eid
				INNER JOIN #sDataSet_SetIOUPenaltyDtl ds ON ds.RowID = eid.RowID
				WHERE ds.RowID = eid.RowID
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
			--/*
			IF(@pActionType = 'I' OR @pActionType = 'U')
			BEGIN
				--計算凍結agent 的凍結rate
				CREATE TABLE #tmpAgentFreezeRate(
					wAgentCodeIn varchar(14),
					wRowNum int,
					wPenaltyRID BIGINT,
					wPenaltyDtlRID BIGINT,
					wDate DATETIME,
					wFreezeRate numeric(12,6),
					wFreezeDtlRID BIGINT,
					wFreezeAmt NUMERIC(18,4),
					wRemainAmt NUMERIC(18,4)
				)

				INSERT INTO #tmpAgentFreezeRate
				SELECT ectfd.wAgentCodeIn, wRowNum, tmp.wPenaltyRID, tmp.RowID, tmp.wDate, ROUND((ISNULL(ectfd.wFreezeAmt,0) / (ISNULL(tmp.wRemainAmt,1))),6,1), ectfd.RowID, ectfd.wFreezeAmt, tmp.wRemainAmt
				FROM #sDataSet_SetIOUPenaltyDtl tmp
				INNER JOIN dbo.eCapitalTranFreezeDtl ectfd ON ectfd.wIOURid = tmp.wIOURid AND ectfd.wIOUType = tmp.wMType
				WHERE (tmp.wDate >= wStartDate AND ((tmp.wDate < ISNULL(ectfd.wEndDate,'2099-12-31') AND ISNULL(ectfd.wEndDate,'2099-12-31') <> ectfd.wStartDate) OR ectfd.wEndDate IS NULL)) AND tmp.wStatus = 'A' AND tmp.wPenaltyDays > 0  AND tmp.wCurPenalty > 0 AND tmp.wRemainAmt > 0

				--agent 凍結 後的餘數, 歸公司
				INSERT INTO #tmpAgentFreezeRate
				SELECT '1000000000',wRowNum, tmp.wPenaltyRID,tmp.RowID, tmp.wDate, 1 - ISNULL((SELECT SUM(tafr.wFreezeRate) FROM #tmpAgentFreezeRate tafr WHERE tafr.wPenaltyRID = tmp.wPenaltyRID AND tafr.wDate = tmp.wDate AND tmp.wCurPenalty > 0),0),0,0,0
				FROM #sDataSet_SetIOUPenaltyDtl tmp
				WHERE 
					tmp.wStatus = 'A' AND tmp.wPenaltyDays > 0  AND tmp.wCurPenalty > 0 

				DECLARE @sIOUPenaltyAgentDtlTranInsertXml		XML,
						@sIOUPenaltyAgentDtlTranUpdateXml		XML,
						@sNow datetime2(7) = GetDate()

				--SELECT * FROM #sDataSet sds
				--SELECT * FROM #tmpAgentFreezeRate

				CREATE TABLE #tmpIOUPenaltyAgentDtlTran(
					RowNum bigint,
					RowID bigint,
					wPenaltyRID bigint,
					wPenaltyDtlRID bigint,
					wPenaltySettleRID bigint,
					wAgentCodeIn varchar(14) ,
					wCurDateTime datetime2(7) ,
					wFreezeRate numeric(12, 6) ,
					wCurrCode varchar(3) ,
					wFxRate numeric(12, 6) ,
					wAmount numeric(18, 4) ,
					wAmountHKD numeric(18, 4) ,
					wType varchar(3) ,
					wStatus char(1),
					wTotSettleAmt numeric(18, 4),
					wTotSettleAmtHKD numeric(18, 4) ,
					wUpdBy bigint ,
					wUpdDt datetime2(7),
					wFreezeDtlRID bigint
				)

				IF @pActionType = 'I' BEGIN
					INSERT INTO #tmpIOUPenaltyAgentDtlTran
					( RowNum, RowID,wPenaltyRID,wPenaltyDtlRID,wPenaltySettleRID,wAgentCodeIn,wCurDateTime,wFreezeRate,wCurrCode,wFxRate,wAmount,
					    wAmountHKD,wType,wStatus,wTotSettleAmt,wTotSettleAmtHKD,wUpdBy,wUpdDt, wFreezeDtlRID)
					SELECT ROW_NUMBER() OVER (ORDER BY wPenaltyDtlRID,wAgentCodeIn), -1, eid.wPenaltyRID, eid2.RowID, NULL,af.wAgentCodeIn 
									,@sNow,af.wFreezeRate ,eid.wCurrCode ,eid.wFxRate , ROUND(eid.wCurPenalty * af.wFreezeRate,0,1) , 
									(eid.wCurPenaltyHKD * af.wFreezeRate) , '' , 'O' , 0 , 0 , eid.wUpdBy , eid.wUpdDt , af.wFreezeDtlRID
									FROM #tmpAgentFreezeRate af 
									INNER JOIN #sDataSet_SetIOUPenaltyDtl eid
										ON eid.wPenaltyRID = af.wPenaltyRID AND eid.wDate = af.wDate AND af.wRowNum = eid.wRowNum
									INNER JOIN dbo.eIOUPenaltyDtl eid2 
										ON eid2.wPenaltyRID = af.wPenaltyRID AND eid2.wDate = af.wDate AND eid2.wCurPenalty = eid.wCurPenalty AND eid2.wRemainAmt = eid.wRemainAmt
									WHERE eid.wStatus = 'A' AND eid.wPenaltyDays > 0  AND eid.wCurPenalty > 0

					CREATE TABLE #tmpTotAgentFreezePen(
						wPenaltyDtlRID BIGINT,
						wTotAgentCodeIn VARCHAR(14)
					)

					CREATE TABLE #tmpReCalCompPen(
						wPenaltyDtlRID bigint,
						wTotAmount numeric(18,4),
						wCurPenalty numeric(18,4),
						wAgentTotAmt numeric(18,4),
						wCompAmt numeric(18,4),
						wAgentTotAmtHKD numeric(18,4),
						wCompAmtHKD numeric(18,4)
					)

					INSERT INTO #tmpTotAgentFreezePen
					(
					    wPenaltyDtlRID,
					    wTotAgentCodeIn
					)
					SELECT afr.wPenaltyDtlRID, afr.wAgentCodeIn
					FROM #tmpAgentFreezeRate afr
					INNER JOIN dbo.eIOUPenaltyDtl eid ON eid.RowID = afr.wPenaltyDtlRID
					GROUP BY afr.wPenaltyDtlRID,afr.wAgentCodeIn,afr.wRemainAmt
					HAVING SUM(afr.wFreezeAmt) = afr.wRemainAmt

					;WITH cteMinAgentRowID AS (
						SELECT MIN(padt.RowNum) AS RowNum, (eipd.wCurPenalty - SUM(padt.wAmount)) AS wMissingAmount, eipd.wCurPenaltyHKD - SUM(padt.wAmountHKD) as wMissingAmountHKD, 1 - SUM(padt.wFreezeRate) AS wMissingFreezeRate
						FROM #tmpTotAgentFreezePen af
						INNER JOIN #tmpIOUPenaltyAgentDtlTran padt ON af.wPenaltyDtlRID = padt.wPenaltyDtlRID AND padt.wAgentCodeIn = af.wTotAgentCodeIn
						INNER JOIN dbo.eIOUPenaltyDtl AS eipd ON eipd.RowID = af.wPenaltyDtlRID
						GROUP BY padt.wPenaltyDtlRID, padt.wAgentCodeIn, eipd.wCurPenalty, eipd.wCurPenaltyHKD
					)
					UPDATE eiadt SET
						eiadt.wAmount = wAmount + ma.wMissingAmount,
						eiadt.wAmountHKD = wAmountHKD + ma.wMissingAmountHKD,
						eiadt.wFreezeRate = wFreezeRate + ma.wMissingFreezeRate
					FROM cteMinAgentRowID ma
					INNER JOIN #tmpIOUPenaltyAgentDtlTran eiadt ON eiadt.RowNum = ma.RowNum

					UPDATE eiadt SET
						eiadt.wAmount = 0,
						eiadt.wAmountHKD = 0,
						eiadt.wFreezeRate = 0
					FROM #tmpTotAgentFreezePen AS ttafp
					INNER JOIN #tmpIOUPenaltyAgentDtlTran eiadt ON eiadt.wPenaltyDtlRID = ttafp.wPenaltyDtlRID AND wAgentCodeIn = '1000000000'
					
					INSERT INTO #tmpReCalCompPen
					SELECT wPenaltyDtlRID, SUM(ea.wAmount),eid.wCurPenalty, SUM(CASE WHEN ea.wAgentCodeIn = '1000000000' THEN 0 ELSE ea.wAmount END), 
						eid.wCurPenalty - SUM(CASE WHEN ea.wAgentCodeIn = '1000000000' THEN 0 ELSE ea.wAmount END),
						SUM(CASE WHEN ea.wAgentCodeIn = '1000000000' THEN 0 ELSE ea.wAmountHKD END), 
						eid.wCurPenaltyHKD - SUM(CASE WHEN ea.wAgentCodeIn = '1000000000' THEN 0 ELSE ea.wAmountHKD END)
					FROM #tmpIOUPenaltyAgentDtlTran ea 
					INNER JOIN dbo.eIOUPenaltyDtl eid ON eid.RowID = ea.wPenaltyDtlRID
					WHERE 
					--ea.wPenaltyRID = '10000000049045' AND 
					ea.wType != 'ADJ'
					GROUP BY ea.wPenaltyDtlRID,wCurPenalty,wCurPenaltyHKD 
					HAVING SUM(ea.wAmount) <> eid.wCurPenalty

					UPDATE eiadt SET eiadt.wAmount = t.wCompAmt, eiadt.wAmountHKD = t.wCompAmtHKD
					FROM #tmpIOUPenaltyAgentDtlTran eiadt
					INNER JOIN #tmpReCalCompPen t ON eiadt.wPenaltyDtlRID = t.wPenaltyDtlRID
					WHERE eiadt.wAgentCodeIn = '1000000000' AND eiadt.wType != 'ADJ'
					
					--SELECT @sIOUPenaltyAgentDtlTranInsertXml = (
					--				SELECT -1 AS RowID, eid.wPenaltyRID AS wPenaltyRID, eid2.RowID AS wPenaltyDtlRID, NULL AS wPenaltySettleRID,af.wAgentCodeIn AS wAgentCodeIn
					--				,@sNow AS wCurDateTime,af.wFreezeRate AS wFreezeRate,eid.wCurrCode AS wCurrCode,eid.wFxRate AS wFxRate,eid.wCurPenalty * af.wFreezeRate AS wAmount, 
					--				eid.wCurPenaltyHKD * af.wFreezeRate AS wAmountHKD, '' AS wType, 'O' AS wStatus, 0 AS wTotSettleAmt, 0 AS wTotSettleAmtHKD, eid.wUpdBy AS wUpdBy, eid.wUpdDt AS wUpdDt
					--				FROM #tmpAgentFreezeRate af 
					--				INNER JOIN #sDataSet_SetIOUPenaltyDtl eid
					--				ON eid.wPenaltyRID = af.wPenaltyRID AND eid.wDate = af.wDate AND af.wRowNum = eid.wRowNum
					--				INNER JOIN dbo.eIOUPenaltyDtl eid2 
					--				ON eid2.wPenaltyRID = af.wPenaltyRID AND eid2.wDate = af.wDate AND eid2.wCurPenalty = eid.wCurPenalty AND eid2.wRemainAmt = eid.wRemainAmt
					--				WHERE af.wFreezeRate > 0 AND eid.wStatus = 'A' AND eid.wPenaltyDays > 0  AND eid.wCurPenalty > 0
					--				FOR XML RAW('Record'), ROOT('DataSet')
					--			)
					SELECT @sIOUPenaltyAgentDtlTranInsertXml = (
						SELECT t.RowID AS RowID, t.wPenaltyRID AS wPenaltyRID, t.wPenaltyDtlRID AS wPenaltyDtlRID, t.wPenaltySettleRID AS wPenaltySettleRID, t.wAgentCodeIn AS wAgentCodeIn
									,t.wCurDateTime AS wCurDateTime, t.wFreezeRate AS wFreezeRate, t.wCurrCode AS wCurrCode, t.wFxRate AS wFxRate, t.wAmount AS wAmount, 
									t.wAmountHKD AS wAmountHKD, t.wType AS wType, t.wStatus AS wStatus, t.wTotSettleAmt AS wTotSettleAmt, t.wTotSettleAmtHKD AS wTotSettleAmtHKD, 
									t.wUpdBy AS wUpdBy, t.wUpdDt AS wUpdDt , t.wFreezeDtlRID AS wFreezeDtlRID
						FROM #tmpIOUPenaltyAgentDtlTran t
						WHERE t.wAmount > 0
						FOR XML RAW('Record'), ROOT('DataSet')
					)
						
					EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sIOUPenaltyAgentDtlTranInsertXml,'I',@pMainCompNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;
					--SELECT @sIOUPenaltyAgentDtlTranInsertXml
				END
				ELSE BEGIN
					SELECT @sIOUPenaltyAgentDtlTranUpdateXml = (
									SELECT eia.RowID AS RowID, eia.wPenaltyRID AS wPenaltyRID, eia.wPenaltyDtlRID AS wPenaltyDtlRID, eia.wPenaltySettleRID AS wPenaltySettleRID, 
									eia.wAgentCodeIn AS wAgentCodeIn, eia.wCurDateTime AS wCurDateTime, eia.wFreezeRate AS wFreezeRate, 
									eid.wCurrCode AS wCurrCode, eia.wFxRate AS wFxRate, eid.wCurPenalty * eia.wFreezeRate AS wAmount, eid.wCurPenaltyHKD * eia.wFreezeRate AS wAmountHKD,
									eia.wType AS wType, eia.wStatus AS wStatus, eia.wTotSettleAmt AS wTotSettleAmt, eia.wTotSettleAmtHKD AS wTotSettleAmtHKD, eid.wUpdBy AS wUpdBy, eid.wUpdDt AS wUpdDt
									,eia.wFreezeDtlRID AS wFreezeDtlRID
									FROM eIOUPenaltyAgentDtlTran eia
									INNER JOIN dbo.eIOUPenaltyDtl eid ON eid.RowID = eia.wPenaltyDtlRID
									INNER JOIN #tmpAgentFreezeRate tar ON tar.wPenaltyRID = eid.wPenaltyRID AND tar.wDate = eid.wDate AND eia.wAgentCodeIn = tar.wAgentCodeIn
									FOR XML RAW('Record'), ROOT('DataSet')
									)	
					EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sIOUPenaltyAgentDtlTranUpdateXml,'U',@pMainCompNo,'',@sErrCode OUTPUT,@sErrMsg OUTPUT;
				END
			END
	--*/
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet
	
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
			
	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		
		IF OBJECT_ID('tempdb..#sDataSet_SetIOUPenaltyDtl') IS NOT NULL
		DROP TABLE #sDataSet_SetIOUPenaltyDtl

		IF OBJECT_ID('tempdb..#tmpAgentFreezeRate') IS NOT NULL
		DROP TABLE #tmpAgentFreezeRate

		IF OBJECT_ID('tempdb..#tmpIOUPenaltyAgentDtlTran') IS NOT NULL
		DROP TABLE #tmpIOUPenaltyAgentDtlTran

		IF OBJECT_ID('tempdb..#tmpReCalCompPen') IS NOT NULL
		DROP TABLE #tmpReCalCompPen
	END
GO
