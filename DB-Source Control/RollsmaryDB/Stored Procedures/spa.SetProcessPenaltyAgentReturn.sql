SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****7- eIOUPenaltyDtl ****/
CREATE PROCEDURE [spa].[SetProcessPenaltyAgentReturn]
(
    @pXML		    XML,
    @pMainCompNo	INT,
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sThisTableName			VARCHAR(50) = 'eIOUPenaltyAgentDtlTran', -- For RowID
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
	   	#sDataSet_SetIOUPenaltySettle
	   FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint
	   )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			DECLARE @sIOUPenaltyAgentDtlTranInsertXml		XML,
					@sIOUPenaltyAgentDtlTranUpdateXml		XML,
					@sNow datetime2(7) = GetDate()

			--SELECT * FROM #sDataSet sds
			--SELECT * FROM #tmpAgentFreezeRate

			CREATE TABLE #tmpIOUPenaltySettle(
				wRowNum INT,
				RowID BIGINT,
				wPenaltyRID BIGINT,
				wReturnAmount numeric(18, 4),
				wReturnAmountHKD numeric(18, 4),
				wUpdBy bigint ,
				wUpdDt datetime2(7)
			)

			INSERT INTO #tmpIOUPenaltySettle
			(
			    wRowNum,
			    RowID,
			    wPenaltyRID,
			    wReturnAmount,
			    wReturnAmountHKD,
				wUpdBy ,
				wUpdDt
			)
			SELECT sdssips.wRowNum, eips.RowID, eips.wPenaltyRID, eips.wAmount, eips.wAmountHKD, eips.wUpdBy, eips.wUpdDt
			FROM #sDataSet_SetIOUPenaltySettle AS sdssips
			INNER JOIN dbo.eIOUPenaltySettle AS eips ON sdssips.RowID = eips.RowID

			DECLARE @sLoopCount INT,@sLoopStart INT, @sTmpRtnPenalty_Org NUMERIC(18,4), @sTmpRtnPenalty NUMERIC(18,4), @sXMLStr XML
			SELECT *, CONVERT(BIGINT,0) AS wAdjRowID INTO #sIOUPenaltyAgentDtlTran FROM dbo.eIOUPenaltyAgentDtlTran WHERE 1 = 0

			CREATE TABLE #sIOUPenaltyAgentDtlTranReturn ( 
			wSeq INT, RowID bigint, wPenaltyRID bigint, wPenaltyDtlRID bigint, wPenaltySettleRID bigint, wAgentCodeIn varchar(14), wDate DATE,
			wFreezeRate decimal(12,6), wCurrCode varchar(3), wFxRate decimal(12,6), wAmount decimal(18,4), wAmountHKD decimal(18,4),
			wRtnPenalty decimal(18,4),wFreezeDtlRID BIGINT,wUpdBy bigint, wUpdDt datetime2(7))

			SELECT @sLoopCount =  COUNT(*) FROM #tmpIOUPenaltySettle
			SET @sLoopStart = 1  
			
			WHILE @sLoopStart <= @sLoopCount
			BEGIN
				
				TRUNCATE TABLE #sIOUPenaltyAgentDtlTranReturn
				
				SET @sTmpRtnPenalty_Org = 0
				SET @sTmpRtnPenalty = 0
				SELECT @sTmpRtnPenalty_Org = wReturnAmount, @sTmpRtnPenalty = wReturnAmount FROM #tmpIOUPenaltySettle WHERE wRowNum = @sLoopStart
				
				IF (@sTmpRtnPenalty > 0) BEGIN									

					INSERT INTO #sIOUPenaltyAgentDtlTranReturn (
					wSeq
					,RowID
					,wPenaltyRID
					,wPenaltyDtlRID
					,wPenaltySettleRID
					,wAgentCodeIn
					,wDate
					,wFreezeRate
					,wCurrCode
					,wFxRate
					,wAmount
					,wAmountHKD
					,wRtnPenalty
					,wFreezeDtlRID
					,wUpdBy
					,wUpdDt)
					SELECT
						ROW_NUMBER() OVER (ORDER BY eipadt.wAgentCodeIn,eipd.wDate,eipadt.wFreezeRate DESC)
						,eipadt.RowID
						,eipadt.wPenaltyRID
						,eipadt.wPenaltyDtlRID
						,sdssips.RowID AS wPenaltySettleRID
						,eipadt.wAgentCodeIn
						,eipd.wDate
						,eipadt.wFreezeRate
						,eipadt.wCurrCode
						,eipadt.wFxRate
						,eipadt.wAmount - eipadt.wTotSettleAmt
						,eipadt.wAmountHKD - eipadt.wTotSettleAmtHKD
						,0
						,eipadt.wFreezeDtlRID
						,sdssips.wUpdBy
						,sdssips.wUpdDt
					FROM #tmpIOUPenaltySettle AS sdssips
					INNER JOIN dbo.eIOUPenaltySettle AS eips ON sdssips.RowID = eips.RowID
					INNER JOIN dbo.eIOUPenaltyAgentDtlTran AS eipadt ON eips.wPenaltyRID = eipadt.wPenaltyRID AND eipadt.wType <> 'ADJ' 
						AND eipadt.wStatus = 'O' AND eipadt.wAmount > eipadt.wTotSettleAmt
					INNER JOIN dbo.eIOUPenaltyDtl AS eipd ON eipd.RowID = eipadt.wPenaltyDtlRID
					ORDER BY eipd.wDate
					--FROM dbo.eIOUPenaltyAgentDtlTran ioupad
					--INNER JOIN dbo.eIOUPenaltyDtl ioupd
					--ON ioupd.RowID = ioupad.wPenaltyDtlRID
					--INNER JOIN #sXMLIOUPenalty ioup
					--ON ioup.RowID = ioupad.wPenaltyRID
					--LEFT JOIN #sDataSet_RtnData rds
					--ON rds.TmpID = ioup.TmpID
					--WHERE ioup.TmpID = @sLoopStart
					--AND ioupad.wType != 'ADJ'
					--AND ioupad.wStatus = 'O'
					--AND ioupad.wAmount > ioupad.wTotSettleAmt				

					UPDATE #sIOUPenaltyAgentDtlTranReturn
					SET 
					wRtnPenalty = CASE WHEN wAmount >= @sTmpRtnPenalty_Org - @sTmpRtnPenalty THEN @sTmpRtnPenalty_Org - @sTmpRtnPenalty ELSE wAmount END
					,@sTmpRtnPenalty_Org = CASE WHEN  @sTmpRtnPenalty_Org = @sTmpRtnPenalty THEN @sTmpRtnPenalty_Org ELSE @sTmpRtnPenalty END 
					,@sTmpRtnPenalty = CASE WHEN wAmount >= @sTmpRtnPenalty THEN 0 ELSE @sTmpRtnPenalty - wAmount END

					--SELECT * FROM #sIOUPenaltyAgentDtlTranReturn
					--ORDER BY wDate,wFreezeRate DESC					
                    
					INSERT INTO #sIOUPenaltyAgentDtlTran(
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
					,wFreezeDtlRID
					,wAdjRowID					
					)
					SELECT 
					0 AS RowID
					,wPenaltyRID
					,wPenaltyDtlRID
					,wPenaltySettleRID
					,wAgentCodeIn
					,dbo.fnUTC8Now() AS wCurDateTime
					,wFreezeRate
					,wCurrCode
					,wFxRate
					,wRtnPenalty AS wAmount
					,wRtnPenalty * wFxRate AS wAmountHKD
					,'ADJ' AS wType
					,'C' AS  wStatus
					,0 AS wTotSettleAmt
					,0 AS wTotSettleAmtHKD
					,wUpdBy
					,wUpdDt
					,wFreezeDtlRID
					,RowID AS wAdjRowID					
					FROM #sIOUPenaltyAgentDtlTranReturn
					WHERE wRtnPenalty > 0
										
				END

				SET @sLoopStart = @sLoopStart + 1
			END

			--SELECT * FROM #sIOUPenaltyAgentDtlTran

			SET @sXMLStr = ''
			SET @sXMLStr = (
			SELECT * FROM #sIOUPenaltyAgentDtlTran
			FOR XML RAW('Record'), ROOT('DataSet') )

			EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sXMLStr, 'I', @pMainCompNo, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
	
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
