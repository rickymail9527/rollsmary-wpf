SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessExpTran]
(
	   /*
	    版面：消費-卡消費管理-記錄保存
	    2019-08-16 OP#29647,wShopName字段長度由NVARCHAR(30)改為NVARCHAR(100)
		2020-08-10 OP#39220, 新會籍SunPos消費
	   */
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
	        @sThisTableName			VARCHAR(50) = 'vwExpTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		DECLARE @tempRowID TABLE (
	    	RowID		BIGINT
	    )

		DECLARE @tempPeriodCodeIn TABLE (
	    	wPeriodCodeIn		VARCHAR(14)
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eExpTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSetProcess
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompLocation varchar(50),wCompLocationGrp varchar(15),wCompNo int,wCageCodeIn varchar(14),
	                    wTranNo varchar(14),wDate date,wCurDateTime datetime2(7),wShift char(1),wAgentCodeIn varchar(14), wAgentCodeIn_Auth varchar(14),
	                    wCardCodeIn varchar(14),wCustName nvarchar(200),wShopName nvarchar(100),wExpTypeCode varchar(30),wCName nvarchar(30),
	                    wExpTargetCode varchar(30),wExpCode varchar(30),wExpSubCode1 varchar(30),wCurCode varchar(3),wRoomNo nvarchar(200),
	                    wRoomCfmCode nvarchar(20),wRoomBookDt datetime2(7),wForeignTranRefNo varchar(20),wRoomCheckInDt datetime2(7),wRoomDeptDt datetime2(7),
	                    wNight int,wUnit int,wPrice numeric(18, 4),wRoomExpAmt numeric(18, 4),wAmount numeric(18, 4),
	                    wInAmt numeric(18, 4),wOutAmt numeric(20, 4),wExpLocation varchar(2),wVoucherNo nvarchar(400),wVoucherDt datetime2(7),
	                    wRemark nvarchar(500),wPeriodCodeIn varchar(14),wExpType varchar(2),wExpGroup varchar(10),wDeductType varchar(2),
	                    wPrtPage int,wPrtRow int,wUpdBy bigint,wUpdDt datetime2(7),wFmDateTime datetime2(7),
	                    wToDateTime datetime2(7),wFmDate date,wToDate date,wTotSetAmt numeric(18, 4),wOutstandAmt numeric(19, 4),
	                    wExpSite varchar(10),wIsAdj char(1),wMemberCardNo varchar(50),wCompCName nvarchar(30),wCompEName nvarchar(40),
	                    wCompSeq int,wUpdCName nvarchar(30),wUpdEName nvarchar(40),wAgentCode nvarchar(20),wAgentCode_Old nvarchar(20),
	                    wAgentCode_Src nvarchar(20),wAgentCode_SrcStr nvarchar(43),wAgentCName nvarchar(30),wAgentEName nvarchar(40),wUpLvlAgentCodeIn varchar(14),
	                    wAllLevelAgentCodeIn varchar(200),wLineGrp varchar(10),wViewGrp varchar(50),wExpTargetCName nvarchar(30),wExpTargetEName nvarchar(30),
	                    wExpCName nvarchar(30),wExpEName nvarchar(30),wExpSubCName nvarchar(30),wExpSubEName nvarchar(30),wPrtGrp varchar(5),
	                    wExpDesc nvarchar(96),wYearMth varchar(6),wUpdExpItem int,wAgentCode_Display nvarchar(30),wFxRateHKD numeric(12, 6),
	                    wFxRateRMB numeric(12, 6), wProductCategory NVARCHAR(40), wProductDetail NVARCHAR(200),
						wBookingRid BIGINT, wBookingActionRid BIGINT, wIsDepositExposed CHAR(1), wBookingStatus VARCHAR(30)
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

		DECLARE @cRowNum bigint,@cExpGroup varchar(10),@cCompNo INT,@cCageCodeIn VARCHAR(14),@cDate datetime,@cExpTypeCode varchar(30),@cRoomCheckInDt datetime2(7),@cRoomDeptDt datetime2(7),@cAgentCodeIn varchar(14),
		@currDate datetime2(7),@endDate datetime2(7),@refRid bigint,
		@autoCreate_HotelExp varchar(10),@pPeriodCodeIn varchar(14),@pProcessXML XML,@cDateNow datetime = DATEADD(HOUR, 8,GETUTCDATE()),@cExpenseRowId bigint,@cActionType CHAR(1) = @pActionType;
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
			
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
			IF @pActionType = 'D'
			BEGIN
				INSERT INTO @sReturnRowID
				EXEC [spa].[SetExpTran] @pXML,@pActionType,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;	-- delete action only need RowID
			END
			ELSE -- I/U
			BEGIN
				DECLARE cur1 CURSOR LOCAL FOR
				SELECT wRowNum,wExpGroup,wCompNo,wCageCodeIn,wDate,wExpTypeCode,wRoomCheckInDt,wRoomDeptDt,wAgentCodeIn
				FROM #sDataSetProcess
				OPEN cur1
				FETCH NEXT FROM cur1 INTO @cRowNum,@cExpGroup,@cCompNo,@cCageCodeIn,@cDate,@cExpTypeCode,@cRoomCheckInDt,@cRoomDeptDt,@cAgentCodeIn
				WHILE @@FETCH_STATUS = 0
				BEGIN	
					SET @refRid = NULL;
					DELETE FROM @tempRowID
					IF @cExpGroup IN ('UO','SUNPOS') --  Card Expense Or SunPos Expense
					BEGIN
						IF @pActionType = 'I'
						BEGIN
							UPDATE d SET
								wCurDateTime = ISNULL(d.wCurDateTime,@cDateNow),
								wPeriodCodeIn = ISNULL(msp.wPeriodCodeIn, CONVERT(VARCHAR(10), d.wCompNo) + '_' + d.wYearMth + '_00'),
								wShopName = ISNULL(d.wShopName,''),
								wTotSetAmt = 0,
								--wRefRid = null,
								wExpSite = '',
								wProductCategory = '',
								wProductDetail = '',
								wBookingRid = -1,
								wBookingActionRid = -1,
								wIsDepositExposed = 'N'
							FROM #sDataSetProcess d
							LEFT JOIN dbo.mSettlePeriod msp
								ON msp.wCompNo = d.wCompNo
								AND msp.wCageCodeIn = d.wCageCodeIn
								AND msp.wYear + msp.wMonth = d.wYearMth
							WHERE wRowNum = @cRowNum
						END
						UPDATE #sDataSetProcess SET
							wExpTypeCode = null,
							wExpTargetCode = null,
							wExpCode = null,
							wExpSubCode1 = null,
							wPrtPage = 0,
							wPrtRow = 0,
							wUpdDt = @cDateNow,
							wRoomNo = '',
							wRoomCfmCode = '',
							wRoomExpAmt = 0,
							wRoomBookDt = null,
							wRoomDeptDt = NULL 
						WHERE wRowNum = @cRowNum

						SELECT @pProcessXML = 
								(SELECT * 
									FROM #sDataSetProcess WHERE wRowNum = @cRowNum
									FOR XML RAW('Record'), ROOT('DataSet'))

						INSERT INTO @sReturnRowID
						EXEC [spa].[SetExpTran] @pProcessXML,@pActionType,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
					END
					ELSE -- Normal Expense
					BEGIN
						IF ISNULL(@cAgentCodeIn,'') = ''
						BEGIN
							FETCH NEXT FROM cur1 INTO @cRowNum,@cExpGroup,@cCompNo,@cCageCodeIn,@cDate,@cExpTypeCode,@cRoomCheckInDt,@cRoomDeptDt,@cAgentCodeIn
							CONTINUE;
						END

						--Add Exp Item & Exp Tran Setting ------------------------------------------------
						IF ISNULL(@cExpTypeCode,'') <> ''
						BEGIN
							SET @cExpenseRowId = 0;
							SELECT TOP 1 @cExpenseRowId = q.RowID FROM mExpense q, #sDataSetProcess pRec
							WHERE q.wExpTypeCode = pRec.wExpTypeCode AND q.wExpTargetCode = pRec.wExpTargetCode AND
								  q.wExpCode = pRec.wExpCode AND q.wExpSubCode1 = pRec.wExpSubCode1 AND pRec.wRowNum = @cRowNum
							IF @cExpenseRowId = 0
							BEGIN
								SET @cActionType = 'I';
							END
							ELSE
							BEGIN
								SET @cActionType = 'U';
							END

							SELECT @pProcessXML = 
								(SELECT 
									RowID = @cExpenseRowId,
									wCompNo = pRec.wCompNo,
									wCageCodeIn = pRec.wCageCodeIn,
									wCurrCode = pRec.wCurCode,
									wExpTypeCode = pRec.wExpTypeCode,
									wL1_ExpCode = pRec.wExpTargetCode,
									wL1_CName = pRec.wExpTargetCName,
									wL1_EName = pRec.wExpTargetEName,
									wL2_ExpCode = pRec.wExpCode,
									wL2_CName = pRec.wExpCName,
									wL2_EName = pRec.wExpEName,
									wL3_ExpCode = pRec.wExpSubCode1,
									wL3_CName = pRec.wExpSubCName,
									wL3_EName = pRec.wExpSubEName,
									wPrice = pRec.wPrice,
									wDeductType = 'DC',
									wStatus = 'A',
									wPrtGrp = '',

									wUpdBy = pRec.wUpdBy,
									wUpdDt = pRec.wUpdDt
								FROM #sDataSetProcess pRec WHERE wRowNum = @cRowNum
								FOR XML RAW('Record'), ROOT('DataSet'))

							EXEC [spa].[SetProcessExpense] @pProcessXML,@cActionType, 0, 1, @pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

							UPDATE #sDataSetProcess SET
								wExpCode = (SELECT TOP 1 wExpCode FROM mExpense WHERE wCName = ISNULL(wExpCName,'') AND wEName = ISNULL(wExpEName,'') AND wLevel = 2 AND wType = 'EXPITEM' AND wStatus = 'A' AND wExpTypeCode = #sDataSetProcess.wExpTypeCode AND wCompNo = #sDataSetProcess.wCompNo  ORDER BY wUpdDt DESC),
								wExpSubCode1 = (SELECT TOP 1 wExpCode FROM mExpense WHERE wCName = ISNULL(wExpSubCName,'') AND wEName = ISNULL(wExpSubEName,'') AND wLevel = 3 AND wType = 'EXPITEM' AND wStatus = 'A' AND wExpTypeCode = #sDataSetProcess.wExpTypeCode  AND wCompNo = #sDataSetProcess.wCompNo ORDER BY wUpdDt DESC)
							WHERE wRowNum = @cRowNum
						END
						--Add Agent Exp Tran -------------------------------------------------------------
						IF @pActionType = 'I'
						BEGIN
							SET @pPeriodCodeIn = '';
							DELETE FROM @tempPeriodCodeIn;
							SELECT TOP 1 @pPeriodCodeIn = wPeriodCodeIn FROM mSettlePeriod WHERE wCompNo = @cCompNo AND wCageCodeIn = @cCageCodeIn AND @cDate >= wStartDate AND @cDate <= wEndDate
							IF @pPeriodCodeIn IS NULL
							BEGIN
								INSERT INTO @tempPeriodCodeIn
								EXEC spq.GetCompPeriod @pMainCompNo, @cCompNo, @cCageCodeIn, @cDate, 'Y', 'Y'
								IF (SELECT COUNT(*) FROM @tempPeriodCodeIn) > 0
								BEGIN
									SELECT TOP 1 @pPeriodCodeIn = wPeriodCodeIn FROM @tempPeriodCodeIn
								END
							END

							UPDATE #sDataSetProcess SET
								wCurDateTime = ISNULL(#sDataSetProcess.wCurDateTime, @cDateNow),  
								wPeriodCodeIn = @pPeriodCodeIn,
								wCardCodeIn = '',
								wShopName = '',
								wExpType = 'I',
								wTotSetAmt = 0,
								wProductCategory = '',
								wProductDetail = ''
								--wRefRid = null
							WHERE wRowNum = @cRowNum
						END

						IF ISNULL(@cExpTypeCode,'') <> 'HOTEL'
						BEGIN
							UPDATE #sDataSetProcess SET
								wRoomNo = '',
								wRoomCfmCode = '',
								wRoomExpAmt = 0,
								wRoomBookDt = null,
								wRoomDeptDt = null
							WHERE wRowNum = @cRowNum
						END

						SELECT @pProcessXML = 
								(SELECT * 
									FROM #sDataSetProcess WHERE wRowNum = @cRowNum
									FOR XML RAW('Record'), ROOT('DataSet'))
					


						INSERT INTO @tempRowID
						EXEC [spa].[SetExpTran] @pProcessXML,@pActionType,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

						SELECT TOP 1 @refRid = RowId FROM @tempRowID

						INSERT INTO @sReturnRowID
						SELECT RowId FROM @tempRowID

						--ObjectContext.mSysTable.Where(q => q.wType == "SYS" && q.wItemCode == "HOTELEXP_AUTO").FirstOrDefault().wValue;
						IF (SELECT wValue FROM mSysTable WHERE wType = 'SYS' AND wItemCode = 'HOTELEXP_AUTO') = 'Y' AND @pActionType = 'I' AND
									@cExpTypeCode = 'HOTEL' AND @cRoomCheckInDt IS NOT NULL AND @cRoomDeptDt IS NOT NULL
						BEGIN
							SET @currDate = NULL;
							SET @endDate = NULL;
							IF @cDate = @cRoomCheckInDt
							BEGIN
								SET @currDate = DATEADD(DAY,1,@cRoomCheckInDt);
							END
							SET @endDate = @cRoomDeptDt;

							WHILE @endDate > @currDate
							BEGIN
								SET @pPeriodCodeIn = '';
								DELETE FROM @tempPeriodCodeIn;
								SELECT TOP 1 @pPeriodCodeIn = wPeriodCodeIn FROM mSettlePeriod WHERE wCompNo = @cCompNo AND wCageCodeIn = @cCageCodeIn AND @currDate >= wStartDate AND @currDate <= wEndDate
								IF @pPeriodCodeIn IS NULL
								BEGIN
									INSERT INTO @tempPeriodCodeIn
									EXEC spq.GetCompPeriod @pMainCompNo, @cCompNo, @cCageCodeIn, @currDate, 'Y', 'Y'
									IF (SELECT COUNT(*) FROM @tempPeriodCodeIn) > 0
									BEGIN
										SELECT TOP 1 @pPeriodCodeIn = wPeriodCodeIn FROM @tempPeriodCodeIn
									END
								END

								SELECT @pProcessXML = 
									(SELECT 
										--RowID = _rid,
										wCompNo = pRec.wCompNo,
										wCageCodeIn = pRec.wCageCodeIn,
										--wTranNo = _rid.ToString(),
										wDate = @currDate,
										wShift = pRec.wShift,
										wCurDateTime = pRec.wCurDateTime,
										wPeriodCodeIn = @pPeriodCodeIn,--GetPeriodCodeIn(pRec.wCompNo, _currDate, null),
										wAgentCodeIn = pRec.wAgentCodeIn,
										wCardCodeIn = pRec.wCardCodeIn,
										wShopName = pRec.wShopName,
										wExpType = pRec.wExpType,
										wExpGroup = pRec.wExpGroup,
										wDeductType = pRec.wDeductType,
										wTotSetAmt = pRec.wTotSetAmt,
										wCustName = pRec.wCustName,
										wExpTypeCode = pRec.wExpTypeCode,
										wExpTargetCode = pRec.wExpTargetCode,
										wExpCode = pRec.wExpCode,
										wExpSubCode1 = pRec.wExpSubCode1,
										wCurCode = pRec.wCurCode,
										wNight = pRec.wNight,
										wUnit = pRec.wUnit,
										wPrice = pRec.wPrice,
										wAmount = pRec.wAmount,
										wExpLocation = pRec.wExpLocation,
										wVoucherNo = pRec.wVoucherNo,
										wVoucherDt = pRec.wVoucherDt,
										wRemark = pRec.wRemark,
										wPrtPage = pRec.wPrtPage,
										wPrtRow = pRec.wPrtRow,
										wUpdBy = pRec.wUpdBy,
										wUpdDt = pRec.wUpdDt,
										wFxRateHKD = pRec.wFxRateHKD,
										wFxRateRMB = pRec.wFxRateRMB,
										wRoomNo = pRec.wRoomNo,
										wRoomCfmCode = pRec.wRoomCfmCode,
										wRoomExpAmt = pRec.wRoomExpAmt,
										wRoomBookDt = pRec.wRoomBookDt,
										wRoomCheckInDt = pRec.wRoomCheckInDt,
										wRoomDeptDt = pRec.wRoomDeptDt,
										wProductCategory = pRec.wProductCategory,
										wProductDetail = pRec.wProductDetail,
										wRefRid = @refRid,
										wReferId = CONVERT(VARCHAR(40),@refRid),
										wBookingRid = pRec.wBookingRid,
										wBookingActionRid = pRec.wBookingActionRid, 
										wIsDepositExposed = pRec.wIsDepositExposed,
                                        wBookingStatus = pRec.wBookingStatus
									FROM #sDataSetProcess pRec WHERE wRowNum = @cRowNum
									FOR XML RAW('Record'), ROOT('DataSet'))

									INSERT INTO @sReturnRowID
									EXEC [spa].[SetExpTran] @pProcessXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
									--// Add 1 Date 
									SET @currDate = DATEADD(DAY,1,@currDate);
							END
						END
					
					END
					FETCH NEXT FROM cur1 INTO @cRowNum,@cExpGroup,@cCompNo,@cCageCodeIn,@cDate,@cExpTypeCode,@cRoomCheckInDt,@cRoomDeptDt,@cAgentCodeIn
				END
				CLOSE cur1
				DEALLOCATE cur1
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
	
	    EXEC sp_xml_removedocument @sDocHandle
	END


GO
