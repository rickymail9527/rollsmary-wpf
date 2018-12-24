SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessSettleTran]
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 

	@Lang_txtfrmSettle NVARCHAR(100),
	@Lang_txtIsSettle NVARCHAR(100),
	@Lang_wCommissionCutoff NVARCHAR(100),
	@Lang_tenk NVARCHAR(100),
	@Lang_btnTransfer NVARCHAR(100), 
	@Lang_txtTo NVARCHAR(100),
	@Lang_btnCancel NVARCHAR(100),

	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
	BEGIN
		SET NOCOUNT ON;
		SET @pErrMsg = '';
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'vwSettleTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
	        @pRtnRowID		BIGINT = 0
	      
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    DECLARE @CommDtlLst TABLE(
			RowID BIGINT,
			wLocationGrp VARCHAR(15),
			wSettleTranNo VARCHAR(15),
			wAgentCodeIn VARCHAR(14),
			wTranType VARCHAR(10),
			wSettleCompNo INT,
			wCurrCode VARCHAR(3),
			wRolling NUMERIC(18,4),
			wComm NUMERIC(18,4),
			wRemark NVARCHAR(20),
			wPoint NUMERIC(18,4)
	    )
	    DECLARE @CompShiftPeriodLst TABLE
	    (
			wDate DATETIME, 
			wShift NVARCHAR(1), 
			wPeriodCodeIn VARCHAR(14)
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  vwSettleTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSetProcessSettleTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wSettleTranNo varchar(14),wYearMth varchar(6),
	                    wDate date,wCurDateTime datetime2(7),wShift char(1),wSettleType varchar(1),wAgentCodeIn varchar(14),
	                    wCurrCode varchar(3),wC_Roll numeric(18, 4),wC_Comm numeric(18, 4),wC_Drink numeric(18, 4),wS_Roll numeric(18, 4),
	                    wS_Comm numeric(18, 4),wS_Drink numeric(18, 4),wI_Roll numeric(18, 4),wI_Comm numeric(18, 4),wI_Drink numeric(18, 4),
	                    wCI_Roll numeric(18, 4),wCI_Comm numeric(18, 4),wCI_Drink numeric(18, 4),wBFDrink numeric(18, 4),wBFDrinkDeduct numeric(18, 4),
	                    wBFExp numeric(18, 4),wBFExpDeduct numeric(18, 4),wPenalty numeric(18, 4),wPenaltyDeduct numeric(18, 4),wCurTotComm numeric(18, 4),
	                    wCurTotDrink numeric(18, 4),wCurTotExp numeric(18, 4),wCurTotExp_Card numeric(18, 4),wDrinkToNextMonth numeric(18, 4),wDrinkToCash numeric(18, 4),
	                    wDrinkRemain numeric(18, 4),wExpRemain numeric(18, 4),wExpRemainFinal_Normal numeric(18, 4),wExpRemainFinal_Card numeric(18, 4),wCommission numeric(18, 4),
	                    wCommissionCutoff numeric(18, 4),wStatus char(1),wPaidCompNo int,wPaidDate date,wPaidShift varchar(1),
	                    wPaidBy bigint,wPaidDt datetime2(7),wUpdBy bigint,wUpdDt datetime2(7),wSettleLineGrp nvarchar(10),
	                    wCurTotDrinkRemain numeric(18, 4),wPaidByCName nvarchar(30),wPaidByEName nvarchar(40),wPaidCompCName nvarchar(30),wPaidCompEName nvarchar(40),
	                    wAgentCode nvarchar(20),wAgentCName nvarchar(30),wAgentEName nvarchar(40),wLineGrp nvarchar(10),wViewGrp varchar(50),
	                    wIOUAmt numeric(38, 4),wAgentCode_Display nvarchar(30),wRecByCName nvarchar(30),wRemark nvarchar(500),wRemarkCancel nvarchar(500),
	                    wDrinkToCashRate numeric(12,6),wCurTotExp_Org numeric(18, 4),wCurTotExp_CardOrg numeric(18, 4),wCurTotExpFxRate numeric(12,6),wGlobalPoint_InHKD numeric(18, 4),
	                    wGlobalPointUse_InHKD numeric(18, 4),wGlobalPointUse_InForeignCurr numeric(18, 4),wGlobalPointFxRateToLocal numeric(12,6),wCommissionCutoffHKD numeric(18, 4),wRealCommissionCutoffHKD numeric(31, 10),
	                    wLocationGrp varchar(15),wLocationName nvarchar(50),wLocationEName nvarchar(30),wCentralUpdBy bigint,wCentralUpdbyCName nvarchar(30),
	                    wAuthBy bigint,wAuthByCName nvarchar(30),wIVRAuthBy varchar(14),wIVRAuthByCName nvarchar(30),wIVRAuthDt datetime2(7),
	                    wCustomerRid bigint,wBFExpAmt numeric(38, 4),
						wRecBy nvarchar(20) -- for eSettleTran
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

			
	    DECLARE @pProcessXML XML,
				@dLineGrp VARCHAR(15),
				@dCommissionCutoff NUMERIC(18,4),
				@dPaidCompNo INT,
				@dYearMth VARCHAR(6),
				@dLocationGrp VARCHAR(15),
				@dCommissionCutoffHKD NUMERIC(18,4),
				@dCompNo INT,
				@dNow DATETIME= DATEADD(HOUR,8,GETUTCDATE()),
				@dSettleTranNo VARCHAR(15),
				@dAgentCodeIn VARCHAR(14),
				@dSettleLineGrp NVARCHAR(10),
				@dPaidDate DATE,
				@dRowID BIGINT,
				@dPaidCompCName NVARCHAR(30),
				@dAgentCode NVARCHAR(20),
				@dAgentCName NVARCHAR(30),
				@dUpdBy BIGINT,
				@dStatus VARCHAR(1),
				@dPaidShift VARCHAR(1),
				@dRecByCName NVARCHAR(30),
				@dRemark NVARCHAR(500),
				@dRemarkCancel NVARCHAR(500),
				@dCentralUpdBy BIGINT,
				@dCustomerRid BIGINT,
				@dAuthBy BIGINT
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
		
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        --IF @pActionType = 'I' BEGIN
				
	        --END
	        IF @pActionType = 'U' BEGIN
				SELECT 
					TOP 1 t.*
				INTO 
					#tempOData
	        	FROM
	            	[dbo].[eSettleTran] t 
	            INNER JOIN
	            	#sDataSetProcessSettleTran tmp ON t.RowID = tmp.RowID


				--IF (SELECT COUNT(*) FROM #tempOData t INNER JOIN #sDataSetProcessSettleTran tmp ON t.RowID = tmp.RowID AND t.wStatus = tmp.wStatus) > 0
				--BEGIN
				--	RAISERROR('Same Status',16,1);
				--END 

				SELECT TOP 1
					@dLineGrp = wLineGrp, @dCommissionCutoff = wCommissionCutoff ,@dPaidCompNo = ISNULL(wPaidCompNo,-1),
					@dYearMth= wYearMth, @dLocationGrp=wLocationGrp,@dCommissionCutoffHKD=wCommissionCutoffHKD,@dCompNo=wCompNo,
					@dSettleTranNo=wSettleTranNo,@dAgentCodeIn=wAgentCodeIn,@dSettleLineGrp=wSettleLineGrp,@dPaidDate=wPaidDate,
					@dRowID=RowID,@dPaidCompCName=wPaidCompCName,@dAgentCode=wAgentCode,@dAgentCName=wAgentCName,@dUpdBy=wUpdBy,
					@dStatus=wStatus,@dPaidShift=wPaidShift,@dRecByCName=wRecByCName,@dRemark=wRemark,@dCentralUpdBy=wCentralUpdBy,
					@dCustomerRid = wCustomerRid,@dAuthBy = wAuthBy,@dRemarkCancel=wRemarkCancel
				FROM #sDataSetProcessSettleTran 
				----- Suncity Main Line only ---------------------------
				IF (SELECT TOP 1 wValue FROM mSysTable WHERE wItemCode = 'COMPANY_GROUP_ID') = 'SUNCITY' AND @dLineGrp = '' AND @dCommissionCutoff > 0
				BEGIN
					DECLARE @paidLocationGrp VARCHAR(50),
							@paidMainCompNo INT
					SELECT TOP 1 
						@paidLocationGrp = wLocationGrp
					FROM mCompany WHERE wCompNo = @dPaidCompNo

					IF @paidLocationGrp IS NULL
					BEGIN
						SET @paidLocationGrp = 'mac01'
					END
					
					--// 由邊個館出糧, 就去番同一個地區既主要場館拎錢
					EXEC  [spq].[GetMainCompNo] NULL,@paidLocationGrp,@paidMainCompNo OUTPUT

					DECLARE @commissionCardCode VARCHAR(10) = SUBSTRING(@dYearMth, 3, 2) + '-' + SUBSTRING(@dYearMth, 5, 2);
					DECLARE @commissionAmt NUMERIC(18,4) = ISNULL(@dCommissionCutoff, 0);
					DECLARE @crossLocationGrpRemark VARCHAR(200) = '';

					--// 跨地區出糧 => 只可以澳門出外地糧, 份糧的錢一樣係放響澳門主場, 星際. 所以要拎港幣既金額
					IF (@paidLocationGrp != @dLocationGrp) BEGIN
						SET @commissionAmt = ISNULL(@dCommissionCutoffHKD, 0);
						SET @crossLocationGrpRemark = ' (' + @Lang_txtfrmSettle + ' ' + (SELECT TOP 1 wCName FROM mCompany WHERE wCompNo = @dCompNo) + ' ' + @Lang_txtIsSettle + ')';
					END

					SELECT * INTO #mAgentLst
					FROM mAgent
					WHERE wStatus = 'A' 
						AND (((wCompNo = @paidMainCompNo OR wCompNo = @dPaidCompNo) AND wType = 'STOREC')
							OR (wAgentCode = @commissionCardCode OR wAgentCode_Old = @commissionCardCode OR wAgentCode_Src = @commissionCardCode))
							
					SELECT TOP 1 * INTO #commissionCard
					FROM #mAgentLst WHERE wType <> 'STOREC'
					
					SELECT TOP 1 * INTO #mainCompCard
					FROM #mAgentLst WHERE wType = 'STOREC' AND wCompNo = @paidMainCompNo
					
					SELECT TOP 1 * INTO #paidCompCard
					FROM #mAgentLst WHERE wType = 'STOREC' AND wCompNo = @dPaidCompNo
					
					IF (SELECT COUNT(*) FROM #commissionCard) = 0 OR (SELECT COUNT(*) FROM #mainCompCard) = 0 OR (SELECT COUNT(*) FROM #paidCompCard) = 0
					BEGIN
						RAISERROR('There should be 3 card return, 1. Main Comp Company Card, 2. Comission Paid Company Card, 3. Commission Card', 16, 1)
					END
					
					SELECT TOP 1 * INTO #period	
					FROM mSettlePeriod 
					WHERE wCompNo = @dPaidCompNo AND wStartDateTime < @dNow AND @dNow <= wEndDateTime
					ORDER BY wStartDateTime
					
					SELECT TOP 1 * INTO #shift	
					FROM eCompShift 
					WHERE wCompNo = @dPaidCompNo AND wComplete = 0
					ORDER BY wStartDateTime
					
					IF (SELECT COUNT(*) FROM #period) = 0 OR (SELECT COUNT(*) FROM #shift) = 0
					BEGIN
						RAISERROR('Shift or Period not exists', 16, 1)
					END
					DELETE FROM @CommDtlLst;
					INSERT INTO @CommDtlLst
					EXEC spq.GetSettleTranDtlSum '', @dSettleTranNo, @dAgentCodeIn, @dLocationGrp, @dSettleLineGrp, '', 'H_Paid'
					
					DECLARE @cRowID BIGINT,
							@cLocationGrp VARCHAR(15),
							@cSettleTranNo VARCHAR(15),
							@cAgentCodeIn VARCHAR(14),
							@cTranType VARCHAR(10),
							@cSettleCompNo INT,
							@cCurrCode VARCHAR(3),
							@cRolling NUMERIC(18,4),
							@cComm NUMERIC(18,4),
							@cRemark NVARCHAR(20),
							@cPoint NUMERIC(18,4),
							@cCompNo INT,-- not for fetch
							@cCageCodeIn VARCHAR(14)-- not for fetch

					DECLARE cur1 CURSOR LOCAL FOR
					SELECT RowID,wLocationGrp,wSettleTranNo,wAgentCodeIn,wTranType,wSettleCompNo,wCurrCode,wRolling,wComm,wRemark,wPoint FROM @CommDtlLst
					OPEN cur1
					FETCH NEXT FROM cur1 INTO @cRowID,@cLocationGrp,@cSettleTranNo,@cAgentCodeIn,@cTranType,@cSettleCompNo,@cCurrCode,@cRolling,@cComm,@cRemark,@cPoint
					WHILE @@FETCH_STATUS = 0
					BEGIN
						IF OBJECT_ID('tempdb..#tempCommissionCT') IS NOT NULL
							DROP TABLE #tempCommissionCT
							
						IF OBJECT_ID('tempdb..#tempMainCompCT') IS NOT NULL
							DROP TABLE #tempMainCompCT
							
						IF OBJECT_ID('tempdb..#tempPaidCompCT') IS NOT NULL
							DROP TABLE #tempPaidCompCT
							
						SELECT
							RowID = 1,
							wAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #commissionCard),
							wCompNo = (SELECT TOP 1 wCompNo FROM #mainCompCard),
							wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM #mainCompCard),
							wCurrCode = @cCurrCode,
							wFxRate = ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = @cCurrCode AND wToCurrCode = 'HKD' ORDER BY wYearMth DESC),0),
							wCashChip = ISNULL(@cComm, 0),
							wNNChip = 0,
							wChipCode = 'HKD',
							wCounter = '1',
							wCurDateTime = @dNow,
							wDate = ISNULL(@dPaidDate,CONVERT(DATE, @dNow)),
							wDepositor = (SELECT TOP 1 wCName FROM #commissionCard),
							wGuid = CONVERT(VARCHAR,@dRowID),
							wInterestYearMth = '',
							wOrgDate = ISNULL(@dPaidDate,CONVERT(DATE, @dNow)),
							wPeriodCodeIn = (SELECT TOP 1 wPeriodCodeIn FROM #period),
							wRemark = @dPaidCompCName + ' - ' + @dAgentCode + ' ' + @dAgentCName + ' ' + @Lang_wCommissionCutoff + ': ' +
											CONVERT(VARCHAR, CAST((ISNULL(@cComm, 0) / 10000.0) AS money), 1) + @Lang_tenk + @crossLocationGrpRemark,
							wPrtPage = 0,
							wPrtRow = 0,
							wShift = (SELECT TOP 1 wShift FROM #shift),
							wType = 'B',
							wStoreType = 'STORE_C',
							wTranType = 'CR',
							wStatus = 'O',
							wIsTransfer = 'N',
							wIsInternal = 'N',
							wIsInterest = 'N',
							wUpdBy = @dUpdBy,
							wUpdDt = @dNow
						INTO
							#tempCommissionCT
							
							
						SELECT * INTO #tempMainCompCT
						FROM #tempCommissionCT
							
						SELECT * INTO #tempPaidCompCT
						FROM #tempCommissionCT
						
						--//Main Comp StoreC Card
						UPDATE #tempMainCompCT SET
							RowID = 1,
							wAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #mainCompCard),
							wDepositor = (SELECT TOP 1 wCName FROM #mainCompCard),
							wCompNo = (SELECT TOP 1 wCompNo FROM #paidCompCard),
							wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM #paidCompCard),
							wTranType = 'CR',
							wRemark = (@Lang_btnTransfer + @Lang_txtTo + @dPaidCompCName + ', ' + wRemark);
						--//Paid Comp StoreC Card
						UPDATE #tempPaidCompCT SET
							RowID = 2,
							wAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #mainCompCard),
							wDepositor = (SELECT TOP 1 wCName FROM #mainCompCard),
							wCompNo = (SELECT TOP 1 wCompNo FROM #paidCompCard),
							wCageCodeIn = (SELECT TOP 1 wCageCodeIn FROM #paidCompCard),
							wTranType = 'CS'
						
						--//Cancel comission
						IF @dStatus = 'X'
						BEGIN
							DELETE FROM @CompShiftPeriodLst;
							SELECT TOP 1 @cCompNo = wCompNo FROM #tempCommissionCT
							SELECT TOP 1 @cCageCodeIn = wCageCodeIn FROM #tempCommissionCT

							INSERT INTO @CompShiftPeriodLst
							EXEC [spq].[GetCurrentCompShiftPeriod] @cCompNo, @cCageCodeIn, @dLineGrp
							
							IF (SELECT COUNT(*) FROM @CompShiftPeriodLst) > 0
							BEGIN
								UPDATE #tempCommissionCT SET
									wDate = ISNULL((SELECT TOP 1 wDate FROM @CompShiftPeriodLst),CONVERT(DATE, @dNow)),
									wShift = (SELECT TOP 1 wShift FROM @CompShiftPeriodLst),
									wPeriodCodeIn = (SELECT TOP 1 wPeriodCodeIn FROM @CompShiftPeriodLst)
								
							END
							UPDATE #tempCommissionCT SET
									wTranType = 'CS',
									wRemark = ('[' + @Lang_btnCancel + ']' + wRemark);
							UPDATE #tempMainCompCT SET
									wTranType = 'CS',
									wRemark = ('[' + @Lang_btnCancel + ']' + wRemark);
							UPDATE #tempPaidCompCT SET
									wTranType = 'CR',
									wRemark = ('[' + @Lang_btnCancel + ']' + wRemark);
						END
						
						IF (@dStatus IN ('C', 'X'))
						BEGIN
							SELECT @pProcessXML = 
								(SELECT * 
									FROM #tempCommissionCT
									FOR XML RAW('Record'), ROOT('DataSet'))
									
							EXEC [spa].[SetChipTran] @pProcessXML,'I',@pMainCompNo,@pNonceToken,'N',@pRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
							
							IF ISNULL(@dPaidCompNo,-1) <> @paidMainCompNo
							BEGIN
								SELECT @pProcessXML = 
								(SELECT * 
									FROM #tempMainCompCT
									FOR XML RAW('Record'), ROOT('DataSet'))
									
								EXEC [spa].[SetChipTran] @pProcessXML,'I',@pMainCompNo,@pNonceToken,'N',@pRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
								
								SELECT @pProcessXML = 
								(SELECT * 
									FROM #tempPaidCompCT
									FOR XML RAW('Record'), ROOT('DataSet'))
									
								EXEC [spa].[SetChipTran] @pProcessXML,'I',@pMainCompNo,@pNonceToken,'N',@pRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
							END
						END
						
						FETCH NEXT FROM cur1 INTO @cRowID,@cLocationGrp,@cSettleTranNo,@cAgentCodeIn,@cTranType,@cSettleCompNo,@cCurrCode,@cRolling,@cComm,@cRemark,@cPoint
					END
					CLOSE cur1
					DEALLOCATE cur1
				END--//--- END Suncity Main Line only ---------------------------
				
				UPDATE p SET 
					wUpdDt = @dNow,
					wPaidByCName =  q.wCName,
					wPaidByEName = q.wName
				FROM #sDataSetProcessSettleTran p INNER JOIN mUsr q ON p.wUpdBy = q.RowID
				
				IF @dStatus = 'C'
				BEGIN
					UPDATE #tempOData SET
						wStatus = 'C',
						wPaidBy = @dUpdBy,
						wUpdBy = @dUpdBy,
						wPaidDt = @dNow,
						wUpdDt = @dNow,
						wPaidDate = @dPaidDate,
						wPaidShift = @dPaidShift,
						wPaidCompNo = @dPaidCompNo,
						wRecBy = @dRecByCName,
						wRemark = @dRemark,
						wCentralUpdBy = @dCentralUpdBy,
						wCustomerRid = @dCustomerRid,
						wAuthBy = @dAuthBy
						
					SELECT @pProcessXML = 
						(SELECT * 
							FROM #tempOData
							FOR XML RAW('Record'), ROOT('DataSet'))
									
					EXEC [spa].[SetSettleTran] @pProcessXML,'U',@pMainCompNo,@pNonceToken,'N',@pRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
				END
				ELSE IF @dStatus = 'X'
				BEGIN
					UPDATE #tempOData SET
						wStatus = 'X',
						wUpdBy = @dUpdBy,
						wUpdDt = @dNow,
						wRemarkCancel = @dRemarkCancel,
						wCentralUpdBy = @dCentralUpdBy,
						wAuthBy = @dAuthBy
					
					SELECT @pProcessXML = 
						(SELECT * 
							FROM #tempOData
							FOR XML RAW('Record'), ROOT('DataSet'))
									
					EXEC [spa].[SetSettleTran] @pProcessXML,'U',@pMainCompNo,@pNonceToken,'N',@pRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
					
					SELECT  * INTO #data
					FROM #sDataSetProcessSettleTran
					
					UPDATE #data SET
						RowID = 0,
						wStatus = 'O',
						wPaidBy = null,
						wPaidDt = null,
						wPaidDate = null,
						wPaidShift = null,
						wPaidCompNo = null,
						wRecBy = '',
						wRemark = '',
						wRemarkCancel = '',
						wUpdBy = @dUpdBy,
						wUpdDt = @dNow,
						wCentralUpdBy = @dCentralUpdBy,
						wAuthBy = @dAuthBy
						
					IF (SELECT COUNT(*) FROM vwSettleTran v INNER JOIN #data d 
							ON v.wAgentCodeIn = d.wAgentCodeIn AND v.wYearMth = d.wYearMth AND v.wLocationGrp = d.wLocationGrp WHERE v.wStatus = 'O') = 0
					BEGIN
						SELECT @pProcessXML = 
						(SELECT * 
							FROM #data
							FOR XML RAW('Record'), ROOT('DataSet'))
									
						EXEC [spa].[SetSettleTran] @pProcessXML,'I',@pMainCompNo,@pNonceToken,'N',@pRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
					END
				END
				
	        END-- END UPDATE
			
	
			------ Return RowID affected
			----SELECT
	  ----      	RowID = RowID
	  ----      FROM
	  ----      	#sDataSet
	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			IF @pErrMsg = ''
				SET @pErrMsg = 'OK'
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
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, '_' , CONVERT(VARCHAR, ERROR_LINE()));
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
	END
GO
