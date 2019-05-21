SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetGenGroupMarkerSettle]
	(
	    @pYearMth		VARCHAR(6),
	    @pMainCompNo	INT,
		@pLocationGrp	VARCHAR(15),
		@pAgentCodeIn	VARCHAR(14),
		@pUpdBy			BIGINT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	    	@sBeginTranCount		INT = 0,
	        @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sXMLStr NVARCHAR(max)
	        
		DECLARE @sDelRowID TABLE (
			RunID		BIGINT,
	    	RowID		BIGINT
	    )
	    DECLARE @sReturnRowID TABLE (
			RunID		BIGINT,
	    	RowID		BIGINT
	    )
		DECLARE @sReturnRowID_DTL TABLE (
	    	RowID		BIGINT
	    )
		--select * from @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
			    
	    BEGIN TRY
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

				BEGIN--terminate 'O' Record----------------------------------------------
					SET @sXMLStr = ''

					SET @sXMLStr = (
					SELECT RowID
						,wCurDateTime
						,wYearMth
						,wLocationGrp
						,wAgentCodeIn
						,wCurrCode
						,wRolling
						,wWinLoss
						,wTips
						,wSettleAmount
						,wCompSettleAmt
						,wGrpSettleAmt
						,'T' AS wStatus
						,wGuid
						,wRollBackGuid
						,wUpdBy
						,wUpdDt
						,wAuthBy
						,'U' AS RecordState
					FROM dbo.eGroupMarkerSettle egms WHERE egms.wYearMth = @pYearMth AND egms.wStatus = 'O' 
					AND (ISNULL(@pAgentCodeIn,'') = '' OR egms.wAgentCodeIn = @pAgentCodeIn)
					AND (ISNULL(@pLocationGrp,'') = '' OR egms.wLocationGrp = @pLocationGrp)
					FOR XML RAW('Record'), ROOT('DataSet')
					)   

					--SELECT @sXMLStr

					INSERT INTO @sDelRowID
					EXEC [spa].[SetGroupMarkerSettle] 
							@pXML = @sXMLStr		    ,
							@pMainCompNo = @pMainCompNo,
							@pRtnTable = 'Y',
							@pNonceToken = @pNonceToken, 
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT

					IF	@pErrCode !=0 
					BEGIN
						RAISERROR (@pErrMsg, 16, 1); 
					END 
				END
				---------------------------------------------------------------------
				        
				;WITH ctePeriod
				AS (
					SELECT msp.wCompNo,
						msp.wCageCodeIn,
						msp.wYear,
						msp.wMonth,
						msp.wStartDateTime,
						msp.wEndDateTime
					FROM dbo.mSettlePeriod msp
					WHERE msp.wYear + msp.wMonth = @pYearMth
					),
				cteRollTran
				AS (
					SELECT ert.wCompNo,
						ert.wCageCodeIn,
						ert.wTranNo,
						ert.wAgentCodeIn,
						ert.wCurrCode,
						ert.wWinLoss - ert.wTips AS wWinLoss,
						ert.wTips
					FROM ctePeriod cp
					INNER JOIN dbo.eRollTran ert
						ON cp.wCompNo = ert.wCompNo
							AND ert.wCageCodeIn = cp.wCageCodeIn
							AND (
								ert.wOutDateTime >= cp.wStartDateTime
								AND ert.wOutDateTime < cp.wEndDateTime
								)
					INNER JOIN dbo.mCompany mc
					ON ert.wCompNo = mc.wCompNo
					WHERE ert.wShowType = 'BG'
					AND (ISNULL(@pAgentCodeIn,'') = '' OR ert.wAgentCodeIn = @pAgentCodeIn)
					AND (ISNULL(@pLocationGrp,'') = '' OR mc.wLocationGrp = @pLocationGrp)
					),
				ctrRollTranDtl
				AS (
					SELECT rt.wCompNo,
						rt.wCageCodeIn,
						rt.wTranNo,
						rt.wAgentCodeIn,
						rt.wCurrCode,
						rt.wWinLoss,
						rt.wTips,
						SUM(rtd.wRolling) AS wRolling
					FROM cteRollTran rt
					INNER JOIN dbo.eRollTranDtl rtd
						ON rt.wTranNo = rtd.wTranNo
					GROUP BY rt.wCompNo,
						rt.wCageCodeIn,
						rt.wTranNo,
						rt.wAgentCodeIn,
						rt.wCurrCode,
						rt.wWinLoss,
						rt.wTips
					),
				cteRollSum AS 
				(
					SELECT 
						mc.wLocationGrp,
						rtd.wCompNo,
						rtd.wCageCodeIn,
						rtd.wAgentCodeIn,
						rtd.wCurrCode,
						SUM(rtd.wWinLoss) AS wWinLoss,
						SUM(rtd.wTips) AS wTips,
						SUM(rtd.wRolling) AS wRolling
					FROM ctrRollTranDtl rtd
					INNER JOIN dbo.mCompany mc
					ON rtd.wCompNo = mc.wCompNo
					GROUP BY mc.wLocationGrp,
						rtd.wCompNo,
						rtd.wCageCodeIn,
						rtd.wAgentCodeIn,
						rtd.wCurrCode
				)

				SELECT 
				rs.wLocationGrp 
				,rs.wCompNo 
				,rs.wCageCodeIn
				,@sNow AS wCurDateTime
				,@pYearMth AS wYearMth
				,rs.wAgentCodeIn
				,rs.wCurrCode
				,rs.wRolling
				,rs.wWinLoss
				,rs.wTips
				,(rs.wWinLoss + rs.wTips) AS wSettleAmount
				,(rs.wWinLoss + rs.wTips) * (100 - ISNULL(ISNULL(ISNULL(mgms.wProfitRate,mgms_Curr.wProfitRate),mgms_ALL.wProfitRate),0)) / 100 AS wCompSettleAmt
				,(rs.wWinLoss + rs.wTips) * ISNULL(ISNULL(ISNULL(mgms.wProfitRate,mgms_Curr.wProfitRate),mgms_ALL.wProfitRate),0) / 100 AS wGrpSettleAmt
				,ISNULL(ISNULL(ISNULL(mgms.wProfitRate,mgms_Curr.wProfitRate),mgms_ALL.wProfitRate),0) AS wExtGrpProfitRate
				INTO #Result
				FROM cteRollSum rs
				LEFT JOIN dbo.mGroupMarkerSet mgms
				ON rs.wAgentCodeIn = mgms.wAgentCodeIn
				AND rs.wCompNo = mgms.wCompNo
				AND rs.wCageCodeIn = mgms.wCageCodeIn
				AND rs.wCurrCode = mgms.wCurrCode
				AND mgms.wStatus = 'A'
				LEFT JOIN dbo.mGroupMarkerSet mgms_Curr
				ON rs.wAgentCodeIn = mgms_Curr.wAgentCodeIn
				AND mgms_Curr.wCompNo = 0
				--AND mgms_Curr.wCageCodeIn = ''
				AND rs.wCurrCode = mgms_Curr.wCurrCode
				AND mgms_Curr.wStatus = 'A'
				LEFT JOIN dbo.mGroupMarkerSet mgms_ALL
				ON rs.wAgentCodeIn = mgms_ALL.wAgentCodeIn
				AND mgms_ALL.wCompNo = 0
				--AND mgms.wCageCodeIn = ''
				AND mgms_ALL.wCurrCode = ''
				AND mgms_ALL.wStatus = 'A'
				WHERE (rs.wWinLoss + rs.wTips) != 0

				--SELECT * FROM #Result

				BEGIN --eGroupMarkerSettle

					SELECT ROW_NUMBER() OVER (ORDER BY wAgentCodeIn,wLocationGrp,wCurrCode) AS RunID
					,CONVERT(BIGINT ,0) AS RowID
					,@sNow AS wCurDateTime
					,wYearMth
					,wLocationGrp
					,wAgentCodeIn
					,wCurrCode
					,SUM(wRolling) AS wRolling
					,SUM(wWinLoss) AS wWinLoss
					,SUM(wTips) AS wTips
					,SUM(wSettleAmount) AS wSettleAmount
					,SUM(wCompSettleAmt) AS wCompSettleAmt
					,SUM(wGrpSettleAmt) AS wGrpSettleAmt				
					,'O' AS wStatus
					,'' AS wGuid
					,'' AS wRollBackGuid
					,@pUpdBy AS wUpdBy
					,@sNow AS wUpdDt
					,NULL AS wAuthBy
					,'I' AS RecordState
					INTO #Result_HD
					FROM #Result
					GROUP BY wYearMth,wLocationGrp,wAgentCodeIn,wCurrCode

					--Del Record when it already Gen
					DELETE rs FROM #Result_HD rs
					INNER JOIN eGroupMarkerSettle gms
					ON rs.wLocationGrp = gms.wLocationGrp
					AND rs.wYearMth = gms.wYearMth
					AND rs.wAgentCodeIn = gms.wAgentCodeIn
					AND rs.wCurrCode = gms.wCurrCode
					AND gms.wStatus <> 'T'

					SET @sXMLStr = ''

					SET @sXMLStr = (
					SELECT * FROM #Result_HD
					FOR XML RAW('Record'), ROOT('DataSet')
					)   

					--SELECT @sXMLStr

					INSERT INTO @sReturnRowID
					EXEC [spa].[SetGroupMarkerSettle] 
							@pXML = @sXMLStr		    ,
							@pMainCompNo = @pMainCompNo,
							@pRtnTable = 'Y',
							@pNonceToken = @pNonceToken, 
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT

					IF	@pErrCode !=0 
					BEGIN
						RAISERROR (@pErrMsg, 16, 1); 
					END 

					UPDATE rh SET 
					rh.RowID = rr.RowID
					FROM #Result_HD rh
					INNER JOIN @sReturnRowID rr
					ON rh.RunID = rr.RunID

					--SELECT * FROM #Result_HD

				END

				BEGIN --eGroupMarkerSettleDtl
					SELECT 0 AS RowID
					,rh.RowID AS wRefRID
					,rs.wCompNo
					,rs.wCageCodeIn
					,rs.wCurrCode
					,rs.wRolling
					,rs.wWinLoss
					,rs.wTips
					,rs.wSettleAmount
					,rs.wCompSettleAmt
					,rs.wGrpSettleAmt
					,rs.wExtGrpProfitRate
					,'I' AS RecordState
					INTO #Result_DTL					
					FROM #Result_HD rh
					INNER JOIN #Result rs
					ON rs.wLocationGrp = rh.wLocationGrp
					AND rs.wYearMth = rh.wYearMth
					AND rs.wAgentCodeIn = rh.wAgentCodeIn
					AND rs.wCurrCode = rh.wCurrCode
					ORDER BY rh.RowID

					SET @sXMLStr = ''

					SET @sXMLStr = (
					SELECT * FROM #Result_DTL
					FOR XML RAW('Record'), ROOT('DataSet')
					)   

					--SELECT @sXMLStr

					INSERT INTO @sReturnRowID_DTL
					EXEC [spa].[SetGroupMarkerSettleDTL] 
							@pXML = @sXMLStr		    ,
							@pMainCompNo = @pMainCompNo,
							@pNonceToken = @pNonceToken, 
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT

					IF	@pErrCode !=0 
					BEGIN
						RAISERROR (@pErrMsg, 16, 1); 
					END 

					--SELECT * FROM #Result_DTL
				END

			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	@sReturnRowID
	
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
	
	   	IF object_id('tempdb..#Result') IS NOT NULL
		DROP TABLE #Result
	END
GO
