SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

/****97- eSpecialIOUTran ****/
CREATE PROCEDURE [spa].[SetSpecialIOUTran] (
	/*
		--2019-10-25 R#64212,OP#34339,如果尊皇-股東還完M 一張 >= 100天既單 也需要有一個 trigger send 多一次.
	*/
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter VARCHAR(2),
	@pNonceToken VARCHAR(64),
	@pRtnTable CHAR(1), -- Y | N
	@pRtnRowID BIGINT = 0 OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'eSpecialIOUTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sGuid VARCHAR(30),
		@sNow DATETIME2,
		@sCentroidEndPoint NVARCHAR(500),
		@dXmlRowId BIGINT,
		@dAgentLineGrp AS NVARCHAR(10),
		@dAgentCodeIn AS VARCHAR(14),
		@vXML XML,
		@sSIOUTranXmlNew XML, --TranLog
		@sSIOUTranXmlOrg XML, --TranLog
		@sRtnRemark NVARCHAR(2000)
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	DECLARE @sSpecialCreditDay int = -100

	SET @sBeginTranCount = @@trancount;
	SET @sNow = dbo.fnUTC8Now();

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	--  eSpecialIOUTran
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wCurDateTime
			),
		*
	INTO #sDataSet_SetSpecialIOUTran
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wDate DATE,
			wLoanDateTime DATETIME2(7),
			wCurDateTime DATETIME2(7),
			wInputDateTime DATETIME2(7),
			wCheckOutDateTime DATETIME2(7),
			wShift CHAR(1),
			wCounter VARCHAR(2),
			wType VARCHAR(50),
			wTranType VARCHAR(50),
			wIOUType VARCHAR(50),
			wSite NVARCHAR(15),
			wBetLocation NVARCHAR(50),
			wAgentCodeIn VARCHAR(14),
			wAgentCodeInRoll VARCHAR(14),
			wAgentCodeInFroze VARCHAR(14),
			wAgentStaff NVARCHAR(100),
			wGuarantorCodeIn VARCHAR(14),
			wCustomerRid BIGINT,
			wOrgDate DATETIME2(7),
			wRefNo VARCHAR(50),
			wCurrCode VARCHAR(3),
			wFxRate NUMERIC(12, 6),
			wAmountForeign NUMERIC(18, 4),
			wAmount NUMERIC(18, 4),
			wCreditDay INT,
			wPenaltyRate NUMERIC(18, 4),
			wRemark NVARCHAR(1500),
			wChqCodeIn VARCHAR(14),
			wStatus CHAR(1),
			wLastSettleDate DATE,
			wTotSetAmt NUMERIC(18, 4),
			wReferRID VARCHAR(50),
			wLinkRefNo VARCHAR(50),
			wPeriodCodeIn VARCHAR(14),
			wReturnType VARCHAR(10),
			wConditionType VARCHAR(10),
			wIsMthInterestIOU CHAR(1),
			wPenaltyRtnAmount NUMERIC(18, 4),
			wPenaltyRtnRid BIGINT,
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wFrozeDt DATETIME2(7),
			wAuthBy BIGINT,
			wGroupTotal NUMERIC(18, 4),
			wGroupAllTotal NUMERIC(18, 4),
			wIsVoid CHAR(1),
			wVoidRid BIGINT,
			wSettleCompNo INT,
			wBadDebt CHAR(1),
			wOperateRefNo VARCHAR(20),
			wForeignRefNo VARCHAR(20),
			wForeignTourNo VARCHAR(20),
			wSettleCurrCode VARCHAR(3),
			wFxRateHKD NUMERIC(12, 6),
			wAmountHKD NUMERIC(18, 4),
			wTotSetAmtHKD NUMERIC(18, 4),
			wToken VARCHAR(40),
			wSysRemark NVARCHAR(1500),
			wGuid VARCHAR(30),
			wRollSource VARCHAR(15),
			wRateType CHAR(1),
			wHoldStoreRate NUMERIC(12, 6),
			wMaxIOUHoldAmt NUMERIC(18, 4),
			wCreditAgentCodeIn VARCHAR(14),
			wSourceCurrCode VARCHAR(3),
			wSourceFxRate NUMERIC(12,6)
			)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @pActionType = 'I'
		BEGIN
			-- 修正Client 端 Date, Shift, Period 不正確問題
			UPDATE ds
			SET wCurDateTime = DATEADD(millisecond, ISNULL(ds.RowID, 0), @sNow),
				wPeriodCodeIn = sp.wPeriodCodeIn,
				wDate = cs.wDate,
				wShift = cs.wShift
			FROM #sDataSet_SetSpecialIOUTran ds
			INNER JOIN eCompShift cs(NOLOCK)
				ON ds.wCompNo = cs.wCompNo
					AND ds.wCageCodeIn = cs.wCageCodeIn
					AND cs.wComplete = 0
			INNER JOIN mSettlePeriod sp(NOLOCK)
				ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
					AND sp.wCompNo = ds.wCompNo
					AND sp.wCageCodeIn = ds.wCageCodeIn
			WHERE ds.wDate != cs.wDate
				OR ds.wShift != cs.wShift
				OR ds.wPeriodCodeIn != sp.wPeriodCodeIn
		END

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		IF @pActionType = 'I'
		BEGIN
			-- Check wTotSettleAmt > wAmount 
			-- 檢查還款額是否大過借額
			IF (
					(
						SELECT SUM(CASE WHEN Data.wAmount + IOU.wTotSetAmt > IOU.wAmount THEN 1 ELSE 0 END)
						FROM #sDataSet_SetSpecialIOUTran Data
						INNER JOIN eSpecialIOUTran IOU
							ON Data.wRefNo = IOU.wRefNo
								AND IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
						) > 0
					)
			BEGIN
				DECLARE @sAmount VARCHAR(30),
					@sTotSetAmt VARCHAR(30),
					@sIOUAmount VARCHAR(30),
					@sRefNo_Log VARCHAR(15)

				SELECT @sRefNo_Log = IOU.wRefNo,
					@sAmount = FORMAT(Data.wAmount, '##,##0.##'),
					@sTotSetAmt = FORMAT(IOU.wTotSetAmt, '##,##0.##'),
					@sIOUAmount = FORMAT(IOU.wAmount, '##,##0.##')
				FROM #sDataSet_SetSpecialIOUTran Data
				INNER JOIN dbo.eSpecialIOUTran IOU
					ON Data.wRefNo = IOU.wRefNo
						AND IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')

				SET @pErrCode = 10004001;
				--RAISERROR ('Settle Amount more than SPIOU Amount', 16, 1);
				SET @pErrMsg = CONCAT (
						@sRefNo_Log,
						N' 還款金額大於倘欠金額',
						N'  還款金額 = ',
						@sAmount,
						N'  已還金額 = ',
						@sTotSetAmt,
						N'  借單金額 = ',
						@sIOUAmount
						)

				RAISERROR (@pErrMsg,16,1);
			END

			-- fill back data when return marker
			-- 還單補回資料
			IF (
					SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran
					WHERE wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR')
					) > 0
			BEGIN
				UPDATE Data
				SET Data.wConditionType = IOU.wConditionType,
					Data.wGuarantorCodeIn = IOU.wGuarantorCodeIn,
					Data.wCreditDay = iou.wCreditDay,
					Data.wPenaltyRate = iou.wPenaltyRate,
					Data.wStatus = 'C',
					Data.wRateType = IOU.wRateType,
					Data.wCreditAgentCodeIn = IOU.wCreditAgentCodeIn,
					Data.wSite = IOU.wSite,
					Data.wSourceCurrCode = IOU.wSourceCurrCode,
					Data.wSourceFxRate = IOU.wSourceFxRate
				FROM #sDataSet_SetSpecialIOUTran Data
				INNER JOIN eSpecialIOUTran IOU
					ON Data.wRefNo = IOU.wRefNo
				WHERE IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')

				IF (SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran Data
					INNER JOIN dbo.eSpecialIOUTran IOU
						ON Data.wRefNo = IOU.wRefNo
							AND IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
							AND Data.wCurrCode = IOU.wCurrCode
					) = 0
				BEGIN
					SET @pErrCode = 10004002;
					SET @pErrMsg = N'還單貨幣與借貸單貨幣不符 ';

					RAISERROR (@pErrMsg,16,1);
				END;

				IF (SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran Data
					INNER JOIN dbo.eSpecialIOUTran IOU
						ON Data.wRefNo = IOU.wRefNo
							AND IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
							AND ISNULL(Data.wCheckOutDateTime, Data.wCurDateTime) < ISNULL(IOU.wCheckOutDateTime, IOU.wCurDateTime)
					) > 0
				BEGIN
					SET @pErrCode = 10004003;
					SET @pErrMsg = N'還單日期不能少於借單 ';

					RAISERROR (@pErrMsg,16,1);
				END;
			END

			-- fill refno for marker
			DECLARE @sRefNo AS VARCHAR(15),
				@sCompNo AS INT,
				@sLocationGrp AS VARCHAR(15),
				@sRefNoType AS VARCHAR(20)
			DECLARE @sOperateRefNoLastIndex VARCHAR(20)

			SET @sRefNo = ''
			SET @sCompNo = - 1
			SET @sLocationGrp = ''
			SET @sRefNoType = ''
			SET @sOperateRefNoLastIndex = ''

			IF (SELECT COUNT(*)
				FROM #sDataSet_SetSpecialIOUTran
				WHERE wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
				) > 0
			BEGIN
				SELECT @sRecCount = COUNT(*),
					@sRuningIndex = 1
				FROM #sDataSet_SetSpecialIOUTran

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					IF (SELECT COUNT(*)
						FROM #sDataSet_SetSpecialIOUTran
						WHERE wRowNum = @sRuningIndex
							AND wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
						) > 0
					BEGIN
						SELECT @sLocationGrp = mc.wLocationGrp
							--,@sCompNo = data.wCompNo
							,
							@sOperateRefNoLastIndex = CASE WHEN data.wType = 'Y' THEN SUBSTRING(data.wOperateRefNo, LEN(data.wOperateRefNo), 1) ELSE '' END,
							@sRefNoType = CASE WHEN data.wType = 'F' THEN 'F_SIOU' WHEN data.wType = 'Y' THEN 'Y_SIOU' ELSE 'C_SIOU' END
						FROM #sDataSet_SetSpecialIOUTran data
						INNER JOIN mCompany mc
							ON data.wCompNo = mc.wCompNo
						WHERE wRowNum = @sRuningIndex

						EXEC spaGetAutoGenRefNo @sCompNo,
							@sLocationGrp,
							@sRefNoType,
							@sRefNo OUTPUT

						UPDATE #sDataSet_SetSpecialIOUTran
						SET wRefNo = (@sRefNo + (CASE WHEN @sOperateRefNoLastIndex = 'R' THEN 'R' 
													  WHEN @sOperateRefNoLastIndex = 'P' THEN 'P' 
													  ELSE '' END))
						WHERE wRowNum = @sRuningIndex

						--Special handle 2017 check systable 'SPECIAL_CREDITDAY'
						--Special handle Credit Day 收到老闆通知說希望在16/1~3/2期間所簽的marker到期日統一set到28/2 2017
						IF	(SELECT wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SPECIAL_CREDITDAY') = 'Y'
						AND (SELECT ds.wCheckOutDateTime FROM #sDataSet_SetSpecialIOUTran ds) IS NOT NULL 					
						BEGIN							

							SELECT @sSpecialCreditDay = DATEDIFF(DAY,ds.wCheckOutDateTime,'2017-02-28') + 1
							FROM #sDataSet_SetSpecialIOUTran ds
							INNER JOIN dbo.mAgent ma 
							ON ds.wAgentCodeIn = ma.wAgentCodeIn
							WHERE ds.wRowNum = @sRuningIndex
							AND ds.wCheckOutDateTime <= '2017-02-03'
							AND ds.wCheckOutDateTime >= '2017-01-16'
							AND ma.wLineGrp NOT IN (SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp != '' AND wHaveCounter in (1, -2))

							UPDATE #sDataSet_SetSpecialIOUTran
							SET wCreditDay = @sSpecialCreditDay
							WHERE wRowNum = @sRuningIndex
							AND @sSpecialCreditDay > 0
							AND @sSpecialCreditDay > wCreditDay;

						END
					END

					SET @sRuningIndex = @sRuningIndex + 1;
				END
			END

			-- Return Penalty
			DECLARE @sXMLIOUPenalty NVARCHAR(2000),
				@sPenaltyRID BIGINT = 0,
				@pUpdBy BIGINT,
				@pAuthBy BIGINT,
				@pUpdDt DATETIME2

			IF (
					SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran
					WHERE wPenaltyRtnAmount > 0
					) > 0
			BEGIN
				SELECT @sRecCount = COUNT(*),
					@sRuningIndex = 1
				FROM #sDataSet_SetSpecialIOUTran

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					IF (
							SELECT COUNT(*)
							FROM #sDataSet_SetSpecialIOUTran
							WHERE wRowNum = @sRuningIndex
								AND wPenaltyRtnAmount > 0
							) > 0
					BEGIN
						--SELECT @sXMLIOUPenalty = '<DataSet><Record 
						--                 				RowID="0" wTranNo="0" 
						--			wCompNo="' + CAST(wCompNo AS VARCHAR(5)) + '" 
						--			wCageCodeIn="' + wCageCodeIn + '" 
						--			wDate="' + CONVERT(VARCHAR, wDate, 121) + '" 
						--			wShift="' + wShift + '" 
						--			wCurDateTime="' + CONVERT(VARCHAR, wCurDateTime, 21) + '" 
						--			wAgentCodeIn="' + wAgentCodeIn + '" 
						--			wCurrCode="' + wCurrCode + '" 
						--			wFxRate="' + CAST(wFxRate AS VARCHAR(22)) + '" 
						--			wOutAmt="' + CAST(wPenaltyRtnAmount AS VARCHAR(50)) + '"
						--			wOutAmtHKD="' + CAST(wPenaltyRtnAmount * wFxRate AS VARCHAR(50)) + '"
						--			wPeriodCodeIn="' + wPeriodCodeIn + '" 
						--			wUpdBy="' + CAST(wUpdBy AS VARCHAR(50)) + '"
						--			wUpdDt="' + CONVERT(VARCHAR, wUpdDt, 121) + '" 
						--			wStatus="O" wActionType="ADJ" wSystem="" wInAmt="0" wSettleTranNo="" wTotSettleAmt="0"
						--			wBFRemain="0" wDisable_Permanent="0" wDisable_Current="0"
						--			wItemType="" wMType="' + wType + '"  
						--			wRefNo="' + wRefNo + '"
						--			wSettleType="IOU"
						--		 />
						--	</DataSet>' ,
						--	@sGuid = wGuid
						--	FROM #sDataSet_SetSpecialIOUTran WHERE wRowNum = @sRuningIndex
						--			EXEC spa.eIOUPenaltyProcess @pMainCompNo, @sXMLIOUPenalty, 'A', 'Y', '', 'N', @sGuid, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sPenaltyRID OUTPUT
						SELECT @sXMLIOUPenalty = '<DataSet><Record 
						RowID="0" 
						wCompNo = "' + CAST(wCompNo AS VARCHAR(5)) + '" 
						wCageCodeIn = "' + CAST(wCageCodeIn AS VARCHAR(14)) + '" 
						wCounter = "' + CAST(wCounter AS VARCHAR(2)) + '" 
						wRefNo = "' + wRefNo + '"		
						wIOUType = "' + wType + '"
						wCurrCode = "' + wCurrCode + '"
						wFxRate = "1"
						wPenaltyRtnAmount = "' + CAST(wPenaltyRtnAmount AS VARCHAR(50)) + '"															
						wAgentCodeIn = "' + wAgentCodeIn + '"
						wCurDateTime = "' + CONVERT(VARCHAR, wCurDateTime, 21) + '"
						wDate = "' + CONVERT(VARCHAR, wDate, 21) + '"							
						wCustomerRid = "' + CONVERT(VARCHAR, wCustomerRid, 20) + '"
						wRemark = "' + ISNULL(wRemark, '') + '"
						wSysRemark = "' + ISNULL(wSysRemark, '') + '"
						wItemType = "REPAYMENT"
						/>
						</DataSet>',
							@sGuid = wGuid,
							@pUpdBy = wUpdBy,
							@pAuthBy = wAuthBy,
							@pUpdDt = wUpdDt
						FROM #sDataSet_SetSpecialIOUTran
						WHERE wRowNum = @sRuningIndex

						EXEC [spa].[SetPenaltyCentre] @sXMLIOUPenalty,
							NULL,
							'R',
							@pMainCompNo,
							@pMainCageCodeIn,
							@pMainCounter,
							'N',
							@pUpdBy,
							@pAuthBy,
							@pUpdDt,
							@sGuid,
							'Y',
							@pErrCode OUTPUT,
							@pErrMsg OUTPUT,
							@sRtnRemark OUTPUT

						IF @pErrCode != 0
						BEGIN
							RAISERROR (@pErrMsg,11,1);
						END
					END

					SET @sRuningIndex = @sRuningIndex + 1;
				END
			END

			-----------------------------------------------------------------------------------------------------
			-- Set RowID by Sequence
			UPDATE #sDataSet_SetSpecialIOUTran
			SET RowID = 0;

			SELECT @sRecCount = COUNT(*),
				@sRuningIndex = 1
			FROM #sDataSet_SetSpecialIOUTran

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowId @pMainCompNo,
					@sThisTableName,
					@sRowID OUTPUT

				UPDATE #sDataSet_SetSpecialIOUTran
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			-- MAIN Logic here, example here is inserting dataset to eSpecialIOUTran
			INSERT INTO [dbo].[eSpecialIOUTran] (
				RowID,
				wCompNo,
				wCageCodeIn,
				wDate,
				wLoanDateTime,
				wCurDateTime,
				wInputDateTime,
				wCheckOutDateTime,
				wShift,
				wCounter,
				wType,
				wTranType,
				wIOUType,
				wSite,
				wBetLocation,
				wAgentCodeIn,
				wAgentCodeInRoll,
				wAgentCodeInFroze,
				wAgentStaff,
				wGuarantorCodeIn,
				wCustomerRid,
				wOrgDate,
				wRefNo,
				wCurrCode,
				wFxRate,
				wAmountForeign,
				wAmount,
				wCreditDay,
				wPenaltyRate,
				wRemark,
				wChqCodeIn,
				wStatus,
				wLastSettleDate,
				wTotSetAmt,
				wReferRID,
				wLinkRefNo,
				wPeriodCodeIn,
				wReturnType,
				wConditionType,
				wIsMthInterestIOU,
				wPenaltyRtnAmount,
				wPenaltyRtnRid,
				wUpdBy,
				wUpdDt,
				wFrozeDt,
				wAuthBy,
				wGroupTotal,
				wGroupAllTotal,
				wIsVoid,
				wVoidRid,
				wSettleCompNo,
				wBadDebt,
				wOperateRefNo,
				wForeignRefNo,
				wForeignTourNo,
				wSettleCurrCode,
				wFxRateHKD,
				wAmountHKD,
				wTotSetAmtHKD,
				wToken,
				wSysRemark,
				wGuid,
				wRollSource,
				wRateType,
				wHoldStoreRate,
				wMaxIOUHoldAmt,
				wCreditAgentCodeIn,
				wSourceCurrCode,
				wSourceFxRate
				)
			SELECT
				-- Can use dbo.fnGetAllFieldNameInTable('eSpecialIOUTran','','N','N','N','') to get below string
				RowID,
				wCompNo,
				wCageCodeIn,
				wDate,
				wLoanDateTime,
				wCurDateTime,
				wInputDateTime,
				wCheckOutDateTime,
				wShift,
				wCounter,
				wType,
				wTranType,
				wIOUType,
				wSite,
				wBetLocation,
				wAgentCodeIn,
				wAgentCodeInRoll,
				wAgentCodeInFroze,
				wAgentStaff,
				wGuarantorCodeIn,
				wCustomerRid,
				wOrgDate,
				wRefNo,
				wCurrCode,
				wFxRate,
				wAmount AS wAmountForeign,
				wAmount,
				wCreditDay,
				wPenaltyRate,
				wRemark,
				wChqCodeIn,
				wStatus,
				wLastSettleDate,
				wTotSetAmt,
				wReferRID,
				wLinkRefNo,
				wPeriodCodeIn,
				wReturnType,
				wConditionType,
				wIsMthInterestIOU,
				wPenaltyRtnAmount,
				wPenaltyRtnRid,
				wUpdBy,
				wUpdDt,
				wFrozeDt,
				wAuthBy,
				wGroupTotal,
				wGroupAllTotal,
				wIsVoid,
				wVoidRid,
				wSettleCompNo,
				wBadDebt,
				wOperateRefNo,
				wForeignRefNo,
				wForeignTourNo,
				wCurrCode AS wSettleCurrCode,
				wFxRateHKD,
				wAmountHKD,
				wTotSetAmtHKD,
				wToken,
				wSysRemark,
				wGuid,
				wRollSource,
				ISNULL(wRateType, 'D'),
				ISNULL(wHoldStoreRate, '0'),
				ISNULL(wMaxIOUHoldAmt, '0'),
				--ISNULL(wCreditAgentCodeIn,wAgentCodeIn)
				CASE WHEN ISNULL(wCreditAgentCodeIn, '') = '' THEN wAgentCodeIn ELSE wCreditAgentCodeIn END,
				ISNULL(wSourceCurrCode,wCurrCode),
				ISNULL(wSourceFxRate,1)
			FROM #sDataSet_SetSpecialIOUTran

			-->> Set IOU Source when Return----------------------------------------------------------------------------------------------------------------------------------------
			IF (
				SELECT COUNT(*)
				FROM #sDataSet_SetSpecialIOUTran
				WHERE wTranType IN ('CIR', 'IR', 'SR')
				AND wAmount > 0
				) > 0
			BEGIN

				-- Loop and fill Amount to IOUSource....
				DECLARE @sRtnXMLStr_IOUSource XML = ''
				,@sRtnAmount_Org NUMERIC(18,4) = 0
				,@sRtnAmount NUMERIC(18,4) = 0

				CREATE TABLE #sIOUTranSource ( wRowNum INT, RowID BIGINT, wRefNo VARCHAR(15), wRefRID BIGINT, wAmount DECIMAL(18,4), wRtnAmt DECIMAL(18,4) )

				SELECT @sRecCount = COUNT(*),
					@sRuningIndex = 1
				FROM #sDataSet_SetSpecialIOUTran;

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					SET @sRtnAmount = 0
					TRUNCATE TABLE #sIOUTranSource

					SELECT @sRtnAmount = ds.wAmount, @sRtnAmount_Org = ds.wAmount FROM #sDataSet_SetSpecialIOUTran ds WHERE ds.wRowNum = @sRuningIndex

					IF @sRtnAmount > 0 
					BEGIN

						INSERT INTO #sIOUTranSource
						SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY its.RowID)
						,its.RowID
						,ds.wRefNo AS wRefNo
						,ds.RowID AS wRefRID
						,its.wAmount - its.wTotSetAmt AS wAmount
						,CONVERT(NUMERIC(18,4),0) AS wRtnAmt 
						FROM dbo.eSpecialIOUTranSource its
						INNER JOIN #sDataSet_SetSpecialIOUTran ds
						ON its.wRefNo = ds.wRefNo
						AND RIGHT(its.wTranType,1) = 'O'
						WHERE ds.wRowNum = @sRuningIndex

						UPDATE its SET 
						its.wRtnAmt = CASE WHEN (@sRtnAmount_Org - @sRtnAmount) >= its.wAmount THEN its.wAmount ELSE (@sRtnAmount_Org - @sRtnAmount) END
						, @sRtnAmount_Org = CASE WHEN @sRtnAmount_Org = @sRtnAmount THEN @sRtnAmount_Org ELSE @sRtnAmount END
						, @sRtnAmount = CASE WHEN @sRtnAmount >= its.wAmount THEN @sRtnAmount - its.wAmount ELSE 0 END
						FROM #sIOUTranSource its

					END

					SET @sRuningIndex = @sRuningIndex + 1;

				END 

				--SELECT * FROM #sDataSet_SetSpecialIOUTran sdssit
				--SELECT * FROM #sIOUTranSource

				SET @sRtnXMLStr_IOUSource = (									
				SELECT 
				0 AS RowID
				,ds.wCompNo
				,ds.wAgentCodeIn
				,ds.wCageCodeIn
				,ds.wCounter
				,ds.wOrgDate
				,ds.wDate
				,ds.wPeriodCodeIn
				,ds.wShift
				,ds.wCurDateTime 
				,ds.wCheckOutDateTime 
				,ds.wCurDateTime AS wLastSettleDate
				,REPLACE(eits.wTranType,'O','R') AS wTranType
				,eits.wIOUType
				,ds.wReturnType
				,eits.wIOUSource
				,eits.wRefNo
				,its.wRefRID
				,eits.wCurrCode
				,eits.wRateType
				,eits.wFxRate
				,its.wRtnAmt AS wAmount
				,its.wRtnAmt * eits.wFxRate AS wAmountHKD
				,0 AS wTotSetAmt
				,0 AS wTotSetAmtHKD
				,0 AS wMaxIOUHoldAmt
				,'C' AS wStatus
				,eits.wIsVoid
				,eits.wIOUContractNo
				,eits.wIOUContractNoAgentCodeIn
				,eits.wCreditAgentCodeIn
				,eits.wCashIOUContractNo
				,ds.wGuid
				,ds.wUpdBy
				,ds.wUpdDt
				,ds.wAuthBy
				FROM #sIOUTranSource its
				INNER JOIN #sDataSet_SetSpecialIOUTran ds
				ON its.wRefRID = ds.RowID
				INNER JOIN eSpecialIOUTranSource eits
				ON its.RowID = eits.RowID
				WHERE its.wRtnAmt > 0
				FOR XML RAW('Record'), ROOT('DataSet') )

				--SELECT @sRtnXMLStr_IOUSource

				EXEC spa.SetSpecialIOUTranSource @sRtnXMLStr_IOUSource,'I',@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE IOU SOURCE ERROR', 16, 1);
				END
			END
			-----------------------------------------------------------------------------------------------------------------------------------------------------------------------

			-- fill back data when return marker
			-- 還單補回資料
			IF (SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran
					WHERE wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR')
					) > 0
			BEGIN
				
				;WITH cteIOUR
				AS (
					SELECT iou.wRefNo,
						wLastSettleDate = MAX(CASE WHEN iou.wIsVoid = 'Y' THEN NULL ELSE iou.wCurDateTime END),
						wAmount = SUM(iou.wAmount),
						wAmountHKD = SUM(iou.wAmountHKD)
					FROM eSpecialIOUTran iou
					INNER JOIN #sDataSet_SetSpecialIOUTran tmp
						ON tmp.wRefNo = iou.wRefNo
					WHERE iou.wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR')
					GROUP BY iou.wRefNo
					)
				UPDATE IOU
				SET IOU.wStatus = CASE WHEN IOU.wAmount = ISNULL(r.wAmount, 0) THEN 'C' ELSE 'O' END,
					IOU.wTotSetAmt = ISNULL(r.wAmount, 0),
					IOU.wTotSetAmtHKD = ISNULL(r.wAmount, 0) * IOU.wFxRate,
					IOU.wLastSettleDate = r.wLastSettleDate
				FROM eSpecialIOUTran IOU
				INNER JOIN #sDataSet_SetSpecialIOUTran Data
					ON Data.wRefNo = IOU.wRefNo
				LEFT JOIN cteIOUR r
					ON IOU.wRefNo = r.wRefNo
				WHERE IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
			END
			--/*******************************************Cal Rove*********************************************/
			--	SELECT @sGuid = sdssct.wGuid FROM #sDataSet_SetSpecialIOUTran AS sdssct;

			--	EXEC util.CalRoveTran 
			--	    @pMainCompNo = @pMainCompNo,
			--	    @pGuid = @sGuid, -- varchar(30)
			--	    @pType = 'SIOU'; -- varchar(10)
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			IF (
					SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran
					WHERE wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
					) > 0
			BEGIN
				--Check Update IOUSource
				IF ((SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran ds
					INNER JOIN dbo.eSpecialIOUTran iou
						ON ds.RowID = iou.RowID
							AND ds.wRollSource <> iou.wRollSource
					) > 0)
				BEGIN
					IF ((SELECT COUNT(*)
						FROM #sDataSet_SetSpecialIOUTran ds
						INNER JOIN eRollTranDtl rtd
							ON ds.wRefNo = rtd.wIOURefNo
						) > 0)
					BEGIN
						SET @pErrCode = 10004004;
						SET @pErrMsg = N'借貸單已綁定轉碼,不能修改借貸來源'

						RAISERROR (@pErrMsg,16,1);
					END
				END


				--Special handle 2017 check systable 'SPECIAL_CREDITDAY'
				--Special handle Credit Day 收到老闆通知說希望在16/1~3/2期間所簽的marker到期日統一set到28/2 2017
				IF	(SELECT wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SPECIAL_CREDITDAY') = 'Y'
				AND (SELECT ds.wCheckOutDateTime FROM #sDataSet_SetSpecialIOUTran ds) IS NOT NULL 					
				BEGIN							
					
					SELECT @sSpecialCreditDay = DATEDIFF(DAY,ds.wCheckOutDateTime,'2017-02-28') + 1
					FROM #sDataSet_SetSpecialIOUTran ds
					INNER JOIN dbo.mAgent ma 
					ON ds.wAgentCodeIn = ma.wAgentCodeIn
					WHERE ds.wCheckOutDateTime <= '2017-02-03'
					AND ds.wCheckOutDateTime >= '2017-01-16'
					AND ma.wLineGrp NOT IN (SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp != '' AND wHaveCounter in (1, -2))

					UPDATE #sDataSet_SetSpecialIOUTran
					SET wCreditDay = @sSpecialCreditDay
					WHERE @sSpecialCreditDay > 0
					AND @sSpecialCreditDay > wCreditDay;
					
				END
				
			END

			IF (SELECT COUNT(*)
				FROM #sDataSet_SetSpecialIOUTran
				WHERE wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR')
				) > 0
			BEGIN
				IF (SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran Data
					INNER JOIN dbo.eSpecialIOUTran IOU
						ON Data.wRefNo = IOU.wRefNo
							AND IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
							AND ISNULL(Data.wCheckOutDateTime, Data.wCurDateTime) < ISNULL(IOU.wCheckOutDateTime, IOU.wCurDateTime)
					) > 0
				BEGIN
					SET @pErrCode = 10004005;
					SET @pErrMsg = N'還單日期不能少於借單 ';

					RAISERROR (@pErrMsg,16,1);
				END;
			END

			--Get Orig Data for TranLog
			SELECT @sSIOUTranXmlOrg = (
					SELECT c.*
					FROM [dbo].[eSpecialIOUTran] c
					INNER JOIN #sDataSet_SetSpecialIOUTran tmp
						ON c.RowID = tmp.RowID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);

			-- Comment field(s) not allow to update
			-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE ct
			SET
				-- Can use dbo.fnGetAllFieldNameInTable('eSpecialIOUTran','','N','N','Y','tmp') to get below string
				wCompNo = tmp.wCompNo,
				wCageCodeIn = tmp.wCageCodeIn,
				wDate = tmp.wDate,
				wLoanDateTime = tmp.wLoanDateTime,
				wCurDateTime = tmp.wCurDateTime,
				wInputDateTime = tmp.wInputDateTime,
				wCheckOutDateTime = tmp.wCheckOutDateTime,
				wShift = tmp.wShift,
				wCounter = tmp.wCounter,
				wType = tmp.wType,
				wTranType = CASE WHEN RIGHT(ct.wTranType, 1) = 'R' THEN ct.wTranType ELSE tmp.wTranType END,
				wIOUType = tmp.wIOUType,
				wSite = tmp.wSite,
				wBetLocation = tmp.wBetLocation,
				wAgentCodeIn = tmp.wAgentCodeIn,
				wAgentCodeInRoll = tmp.wAgentCodeInRoll,
				wAgentCodeInFroze = tmp.wAgentCodeInFroze,
				wAgentStaff = tmp.wAgentStaff,
				wGuarantorCodeIn = tmp.wGuarantorCodeIn,
				wCustomerRid = tmp.wCustomerRid,
				wOrgDate = tmp.wOrgDate,
				wRefNo = tmp.wRefNo,
				wCurrCode = tmp.wCurrCode,
				wFxRate = tmp.wFxRate,
				wAmountForeign = tmp.wAmount,
				wAmount = tmp.wAmount,
				wCreditDay = tmp.wCreditDay,
				wPenaltyRate = tmp.wPenaltyRate,
				wRemark = tmp.wRemark,
				wChqCodeIn = tmp.wChqCodeIn,
				wStatus = tmp.wStatus,
				wLastSettleDate = tmp.wLastSettleDate,
				wTotSetAmt = tmp.wTotSetAmt,
				wReferRID = tmp.wReferRID,
				wLinkRefNo = tmp.wLinkRefNo,
				wPeriodCodeIn = tmp.wPeriodCodeIn,
				wReturnType = tmp.wReturnType,
				wConditionType = tmp.wConditionType,
				wIsMthInterestIOU = tmp.wIsMthInterestIOU,
				wPenaltyRtnAmount = tmp.wPenaltyRtnAmount,
				wPenaltyRtnRid = tmp.wPenaltyRtnRid,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt,
				wFrozeDt = tmp.wFrozeDt,
				wAuthBy = tmp.wAuthBy,
				wGroupTotal = tmp.wGroupTotal,
				wGroupAllTotal = tmp.wGroupAllTotal,
				wIsVoid = tmp.wIsVoid,
				wVoidRid = tmp.wVoidRid,
				wSettleCompNo = tmp.wSettleCompNo,
				wBadDebt = tmp.wBadDebt,
				wOperateRefNo = tmp.wOperateRefNo,
				wForeignRefNo = tmp.wForeignRefNo,
				wForeignTourNo = tmp.wForeignTourNo,
				wSettleCurrCode = tmp.wCurrCode,
				wFxRateHKD = tmp.wFxRateHKD,
				wAmountHKD = tmp.wAmountHKD,
				wTotSetAmtHKD = tmp.wTotSetAmtHKD,
				wToken = tmp.wToken, --wSysRemark = tmp.wSysRemark, 
				wguid = tmp.wGuid,
				wRateType = ISNULL(tmp.wRateType, 'D'),
				wHoldStoreRate = ISNULL(tmp.wHoldStoreRate, '0'),
				wMaxIOUHoldAmt = ISNULL(tmp.wMaxIOUHoldAmt, '0'),
				wCreditAgentCodeIn = ISNULL(tmp.wCreditAgentCodeIn, tmp.wAgentCodeIn),
				wSourceCurrCode = ISNULL(tmp.wSourceCurrCode, tmp.wCurrCode),
				wSourceFxRate = ISNULL(tmp.wSourceFxRate,1)
			FROM [dbo].[eSpecialIOUTran] ct
			INNER JOIN #sDataSet_SetSpecialIOUTran tmp
				ON ct.RowID = tmp.RowID
		END

		IF @pActionType = 'D'
		BEGIN
			--DELETE [dbo].[eSpecialIOUTran] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetSpecialIOUTran);
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			--Void 單機制
			/*

			Void 還單
			原還單IsVoid = 'Y'
			多加一張 "負數" 還單	

			Void 借單
			原借單IsVoid = 'Y'
			多加一張 "正數" 還單

			*/
			-- Check 借單
			IF (SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran
					WHERE wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
					) > 0
			BEGIN
				IF ((SELECT COUNT(1)
					FROM #sDataSet_SetSpecialIOUTran ds
					INNER JOIN dbo.eSpecialIOUTran iou
						ON ds.RowID = iou.RowID
					WHERE iou.wTotSetAmt <> 0
					) > 0)
				BEGIN
					SET @pErrCode = 10004006;
					SET @pErrMsg = N'借貸單已有還款記錄,不能刪除'

					RAISERROR (@pErrMsg,16,1);
				END
			END

			-- Check IsVoid 	
			IF ((SELECT COUNT(1)
				FROM #sDataSet_SetSpecialIOUTran ds
				INNER JOIN dbo.eSpecialIOUTran iou
					ON ds.RowID = iou.RowID
				WHERE ISNULL(iou.wIsVoid, 'N') != 'N'
				) > 0)
			BEGIN
				SET @pErrCode = 10004007;
				SET @pErrMsg = N'不能重覆刪除';

				RAISERROR (@pErrMsg,16,1);
			END;

			-- fill back data when return marker----------------------------------------------------------------------------------------------------------------------------------------
			-- 還單補回資料
			-- Set RowID by Sequence
			UPDATE #sDataSet_SetSpecialIOUTran
			SET wVoidRid = RowId;

			EXEC spa.GetRowId @pMainCompNo,
				@sThisTableName,
				@sRowID OUTPUT

			IF (
					SELECT COUNT(*)
					FROM #sDataSet_SetSpecialIOUTran
					WHERE wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR')
					) > 0
			BEGIN
				INSERT INTO eSpecialIOUTran (
					RowID,
					wCompNo,
					wCageCodeIn,
					wDate,
					wLoanDateTime,
					wCurDateTime,
					wInputDateTime,
					wCheckOutDateTime,
					wShift,
					wCounter,
					wType,
					wTranType,
					wIOUType,
					wSite,
					wBetLocation,
					wAgentCodeIn,
					wAgentCodeInRoll,
					wAgentCodeInFroze,
					wAgentStaff,
					wGuarantorCodeIn,
					wCustomerRid,
					wOrgDate,
					wRefNo,
					wCurrCode,
					wFxRate,
					wAmountForeign,
					wAmount,
					wCreditDay,
					wPenaltyRate,
					wSysRemark,
					wRemark,
					wChqCodeIn,
					wStatus,
					wLastSettleDate,
					wTotSetAmt,
					wReferRID,
					wLinkRefNo,
					wPeriodCodeIn,
					wReturnType,
					wConditionType,
					wIsMthInterestIOU,
					wPenaltyRtnAmount,
					wPenaltyRtnRid,
					wUpdBy,
					wUpdDt,
					wFrozeDt,
					wAuthBy,
					wGroupTotal,
					wGroupAllTotal,
					wIsVoid,
					wVoidRid,
					wSettleCompNo,
					wBadDebt,
					wOperateRefNo,
					wForeignRefNo,
					wForeignTourNo,
					wSettleCurrCode,
					wFxRateHKD,
					wAmountHKD,
					wTotSetAmtHKD,
					wToken,
					wGuid,
					wRollSource,
					wRateType,
					wHoldStoreRate,
					wMaxIOUHoldAmt,
					wCreditAgentCodeIn,
					wSourceCurrCode,
					wSourceFxRate
					)
				SELECT @sRowID,
					wCompNo,
					wCageCodeIn,
					wDate,
					wLoanDateTime,
					wCurDateTime,
					wInputDateTime,
					wCheckOutDateTime,
					wShift,
					wCounter,
					wType,
					wTranType,
					wIOUType,
					wSite,
					wBetLocation,
					wAgentCodeIn,
					wAgentCodeInRoll,
					wAgentCodeInFroze,
					wAgentStaff,
					wGuarantorCodeIn,
					wCustomerRid,
					wOrgDate,
					wRefNo,
					wCurrCode,
					wFxRate,
					wAmount * - 1 AS wAmountForeign,
					wAmount * - 1 AS wAmount,
					wCreditDay,
					wPenaltyRate,
					wSysRemark,
					wRemark,
					wChqCodeIn,
					wStatus,
					wLastSettleDate,
					wTotSetAmt,
					wReferRID,
					wLinkRefNo,
					wPeriodCodeIn,
					wReturnType,
					wConditionType,
					wIsMthInterestIOU,
					wPenaltyRtnAmount * - 1 AS wPenaltyRtnAmount,
					wPenaltyRtnRid,
					wUpdBy,
					wUpdDt,
					wFrozeDt,
					wAuthBy,
					wGroupTotal,
					wGroupAllTotal,
					'Y' AS wIsVoid,
					RowID AS wVoidRid,
					wSettleCompNo,
					wBadDebt,
					wOperateRefNo,
					wForeignRefNo,
					wForeignTourNo,
					wCurrCode AS wSettleCurrCode,
					wFxRateHKD,
					wAmountHKD * - 1 AS wAmountHKD,
					wTotSetAmtHKD,
					wToken,
					wGuid,
					wRollSource,
					ISNULL(wRateType, 'D'),
					ISNULL(wHoldStoreRate, '0'),
					ISNULL(wMaxIOUHoldAmt, '0'),
					ISNULL(wCreditAgentCodeIn, wAgentCodeIn),
					ISNULL(wSourceCurrCode,wCurrCode),
					ISNULL(wSourceFxRate,1)
				FROM #sDataSet_SetSpecialIOUTran
			END
					-- 借單
			ELSE
			BEGIN
				INSERT INTO eSpecialIOUTran (
					RowID,
					wCompNo,
					wCageCodeIn,
					wDate,
					wLoanDateTime,
					wCurDateTime,
					wInputDateTime,
					wCheckOutDateTime,
					wShift,
					wCounter,
					wType,
					wTranType,
					wIOUType,
					wSite,
					wBetLocation,
					wAgentCodeIn,
					wAgentCodeInRoll,
					wAgentCodeInFroze,
					wAgentStaff,
					wGuarantorCodeIn,
					wCustomerRid,
					wOrgDate,
					wRefNo,
					wCurrCode,
					wFxRate,
					wAmountForeign,
					wAmount,
					wCreditDay,
					wPenaltyRate,
					wSysRemark,
					wRemark,
					wChqCodeIn,
					wStatus,
					wLastSettleDate,
					wTotSetAmt,
					wReferRID,
					wLinkRefNo,
					wPeriodCodeIn,
					wReturnType,
					wConditionType,
					wIsMthInterestIOU,
					wPenaltyRtnAmount,
					wPenaltyRtnRid,
					wUpdBy,
					wUpdDt,
					wFrozeDt,
					wAuthBy,
					wGroupTotal,
					wGroupAllTotal,
					wIsVoid,
					wVoidRid,
					wSettleCompNo,
					wBadDebt,
					wOperateRefNo,
					wForeignRefNo,
					wForeignTourNo,
					wSettleCurrCode,
					wFxRateHKD,
					wAmountHKD,
					wTotSetAmtHKD,
					wToken,
					wGuid,
					wRollSource,
					wRateType,
					wHoldStoreRate,
					wMaxIOUHoldAmt,
					wCreditAgentCodeIn,
					wSourceCurrCode,
					wSourceFxRate
					)
				SELECT @sRowID,
					wCompNo,
					wCageCodeIn,
					wDate,
					wLoanDateTime,
					wCurDateTime,
					wInputDateTime,
					wCheckOutDateTime,
					wShift,
					wCounter,
					wType,
					REPLACE(wTranType, 'O', 'R') AS wTranType,
					wIOUType,
					wSite,
					wBetLocation,
					wAgentCodeIn,
					wAgentCodeInRoll,
					wAgentCodeInFroze,
					wAgentStaff,
					wGuarantorCodeIn,
					wCustomerRid,
					wOrgDate,
					wRefNo,
					wCurrCode,
					wFxRate,
					wAmount AS wAmountForeign,
					wAmount,
					wCreditDay,
					wPenaltyRate,
					wSysRemark,
					wRemark,
					wChqCodeIn,
					wStatus,
					wLastSettleDate,
					wTotSetAmt,
					wReferRID,
					wLinkRefNo,
					wPeriodCodeIn,
					wReturnType,
					wConditionType,
					wIsMthInterestIOU,
					wPenaltyRtnAmount,
					wPenaltyRtnRid,
					wUpdBy,
					wUpdDt,
					wFrozeDt,
					wAuthBy,
					wGroupTotal,
					wGroupAllTotal,
					'Y' AS wIsVoid,
					RowID AS wVoidRid,
					wSettleCompNo,
					wBadDebt,
					wOperateRefNo,
					wForeignRefNo,
					wForeignTourNo,
					wCurrCode AS wSettleCurrCode,
					wFxRateHKD,
					wAmountHKD,
					wTotSetAmtHKD,
					wToken,
					wGuid,
					wRollSource,
					ISNULL(wRateType, 'D'),
					ISNULL(wHoldStoreRate, '0'),
					ISNULL(wMaxIOUHoldAmt, '0'),
					ISNULL(wCreditAgentCodeIn, wAgentCodeIn),
					ISNULL(wSourceCurrCode,wCurrCode),
					ISNULL(wSourceFxRate,1)
				FROM #sDataSet_SetSpecialIOUTran
			END

			UPDATE ct
			SET wStatus = 'C',
				wIsVoid = tmp.wIsVoid,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt
			FROM [dbo].[eSpecialIOUTran] ct
			INNER JOIN #sDataSet_SetSpecialIOUTran tmp
				ON ct.RowID = tmp.RowID

			--Del IOU Source ---------------------------------------------------------------------------------------------

			DECLARE @sVoidXMLStr_IOUSource XML = ''

			SET @sVoidXMLStr_IOUSource = (									
				SELECT 
				eits.RowID AS RowID
				,ds.wVoidRid AS wRefRID
				,ds.wGuid
				,ds.wUpdBy
				,ds.wUpdDt
				,ds.wAuthBy
				,ds.wPeriodCodeIn 
				,ds.wDate
				,ds.wShift 
				,ds.wIsVoid 
				,ds.wCurDateTime 
				,ds.wTranType
				,ds.wRefNo
				,eits.wIOUSource
				,eits.wCreditAgentCodeIn
				FROM #sDataSet_SetSpecialIOUTran  ds
				INNER JOIN eSpecialIOUTranSource eits
				ON eits.wRefRID = ds.wVoidRid
				FOR XML RAW('Record'), ROOT('DataSet') )
			
			--PRINT CONVERT(NVARCHAR(MAX),@sVoidXMLStr_IOUSource)

			EXEC spa.SetSpecialIOUTranSource @sVoidXMLStr_IOUSource,'D',@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg OUTPUT

			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE IOU SOURCE ERROR', 16, 1);
			END

			-----------------------------------------------------------------------------------------------


			-- fill back data when return marker
			-- 還單補回資料		
			;WITH cteIOUR
			AS (
				SELECT iou.wRefNo,
					wLastSettleDate = MAX(CASE WHEN iou.wIsVoid = 'Y' THEN NULL ELSE iou.wCurDateTime END),
					wAmount = SUM(iou.wAmount),
					wAmountHKD = SUM(iou.wAmountHKD)
				FROM eSpecialIOUTran iou
				INNER JOIN #sDataSet_SetSpecialIOUTran tmp
					ON tmp.wRefNo = iou.wRefNo
				WHERE iou.wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR')
				GROUP BY iou.wRefNo
				)
			UPDATE IOU
			SET IOU.wStatus = CASE WHEN IOU.wAmount = ISNULL(r.wAmount, 0) THEN 'C' ELSE 'O' END,
				IOU.wTotSetAmt = ISNULL(r.wAmount, 0),
				IOU.wTotSetAmtHKD = ISNULL(r.wAmount, 0) * IOU.wFxRate,
				IOU.wLastSettleDate = r.wLastSettleDate
			FROM eSpecialIOUTran IOU
			INNER JOIN #sDataSet_SetSpecialIOUTran Data
				ON Data.wRefNo = IOU.wRefNo
			LEFT JOIN cteIOUR r
				ON IOU.wRefNo = r.wRefNo
			WHERE IOU.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO')
				--SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
		END

		--R#42350,OP#15488, IOU Running balance table，即是要記錄wAgentCodeIn在借單和還單的時候最高的累計借貸額 2018-01-11
		--因為暫時@pActionType = 'U'的時候不會改變金額，所以update部分不做處理
		IF @pActionType IN ('I','D')
		BEGIN
			DECLARE @sVoidXMLStr_IOUTranBal XML = '',
					@sTotIOUAmtHKD NUMERIC(18,4) = 0,
					@sAmountHKD NUMERIC(18,4) = 0,
					@sAgentCodeIn VARCHAR(14),
					@sCurDateTime DATETIME2(7)

			SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetSpecialIOUTran;
			SET @sRuningIndex = 1

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				SELECT @sAgentCodeIn = ds.wAgentCodeIn, @sCurDateTime = ds.wCurDateTime, 
					   @sAmountHKD = IIF(ds.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO'),ISNULL(ds.wAmountHKD,0),IIF(ds.wTranType IN ('CIR', 'IR', 'SR', 'CWR', 'TSR'),ISNULL(ds.wAmountHKD,0) * (-1),0))
				FROM #sDataSet_SetSpecialIOUTran ds
				WHERE ds.wRowNum = @sRuningIndex

				SELECT TOP 1 @sTotIOUAmtHKD = itb.wTotIOUAmtHKD
				FROM dbo.eIOUTranBal itb
				WHERE itb.wAgentCodeIn = @sAgentCodeIn AND
					  itb.wCurDateTime <= @sCurDateTime
				ORDER BY itb.wCurDateTime DESC

				SET @sTotIOUAmtHKD = ISNULL(@sTotIOUAmtHKD,0) + ISNULL(@sAmountHKD,0)

				SELECT @sVoidXMLStr_IOUTranBal = (									
				SELECT 
				0 AS RowID
				,ds.wCurDateTime
				,ds.wDate
				,ds.wShift
				,(msp.wYear + msp.wMonth) AS wYearMth
				,ds.wAgentCodeIn
				,IIF(ds.wType IN ('Y','F'),ds.wType,'IOU') AS wIOUType 
				,ds.RowID AS wReferRid
				,ds.wTranType 
				,ds.wCurrCode 
				,ds.wAmount 
				,ds.wFxRate
				,@sTotIOUAmtHKD AS wTotIOUAmtHKD
				FROM #sDataSet_SetSpecialIOUTran ds
				INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ds.wPeriodCodeIn
				WHERE ds.wRowNum = @sRuningIndex
				FOR XML RAW('Record'), ROOT('DataSet') )

				EXEC spa.SetIOUTranBal @sVoidXMLStr_IOUTranBal,'I',@pMainCompNo,@pNonceToken,@pErrCode output,@pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
					RAISERROR ('INSERT IOUTRANBAL ERROR', 16, 1);
				END

				SET @sRuningIndex = @sRuningIndex + 1
			END
        END

		IF @pActionType IN ('I', 'U', 'D')
		BEGIN
			--Tran Log
			SELECT @sSIOUTranXmlNew = (
					SELECT c.*
					FROM #sDataSet_SetSpecialIOUTran AS c
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);

			EXEC [spa].[ProcessTranLog] 'eSpecialIOUTran',
				NULL,
				@pActionType,
				@sSIOUTranXmlNew,
				@sSIOUTranXmlOrg,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT;

			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet_SetSpecialIOUTran

			SET @sRuningIndex = 1;

			DECLARE @dSyncUrl AS NVARCHAR(3000);

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				SET @dSyncUrl = NULL;

				SELECT @dAgentCodeIn = wAgentCodeIn,
					@dXmlRowId = RowID
				FROM #sDataSet_SetSpecialIOUTran
				WHERE wRowNum = @sRuningIndex;

				SELECT TOP 1 @dAgentLineGrp = wLineGrp
				FROM dbo.mAgent
				WHERE wAgentCodeIn = @dAgentCodeIn;

				SET @dAgentLineGrp = ISNULL(@dAgentLineGrp, '');

				SELECT TOP 1 @dSyncUrl = wValue
				FROM dbo.mSysTable
				WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;

				IF @dSyncUrl IS NOT NULL
				BEGIN
					SELECT @vXML = (
							SELECT @pMainCompNo AS pCompMainNo,
								'eSpecialIOUTran' AS pTableName,
								@dXmlRowId AS pRowId,
								@pActionType AS pActionType,
								@dAgentLineGrp AS pAgentLineGrp,
								'DEFAULT' AS pSyncType,
								0 AS pIsPostNow
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					EXEC [spa].[SetQueProcs] 'SYOTHGRP',
						@vXML,
						@pErrCode OUTPUT,
						@pErrMsg OUTPUT
				END

				SET @sRuningIndex = @sRuningIndex + 1;
			END

			IF @pErrCode <> 0
				RAISERROR (
						@pErrMsg,
						16,
						1
						);

			IF @pActionType IN ('I', 'D')
			BEGIN
				-->> Sync to Centroid                   			
				SELECT @sCentroidEndPoint = wValue
				FROM mSysTable
				WHERE wItemCode = 'CENTROID_WEBAPI_ENDPOINT'
					AND wType = 'SYS';

				IF ISNULL(@sCentroidEndPoint, '') <> ''
				BEGIN
					DECLARE @sRunningIndexCentroid INT = 1,
						@sIOUTranRowID VARCHAR(30),
						@sApiName VARCHAR(100)

					-- wAmount = 0 就唔洗 sync 喇, 例如只係還息
					WHILE EXISTS (
							SELECT 1
							FROM #sDataSet_SetSpecialIOUTran
							WHERE wAmount != 0
								AND wTranType IN ('SO', 'CIO', 'IO', 'SR', 'IR', 'CIR')
								AND wRowNum = @sRunningIndexCentroid
							)
					BEGIN
						SELECT @sIOUTranRowID = RowID,
							@sApiName = CASE WHEN wTranType LIKE '%O' THEN 'V1/issue_marker' ELSE 'V1/settle_marker' END
						FROM #sDataSet_SetSpecialIOUTran
						WHERE wRowNum = @sRunningIndexCentroid

						--EXEC [spa].[WriteApiLog] @pCompNo = 0,
						--	@pApiName = @sApiName,
						--	@pQueryStr = @sCentroidEndPoint,
						--	@pPostData = 'SIOU',
						--	@pTranType = 'O',
						--	@pSrc = 'MARY',
						--	@pResponse = '',
						--	@pFailCnt = 0,
						--	@pReferRID = @sIOUTranRowID,
						--	@pStatus = 'O',
						--	@pActionDt = @sNow,
						--	@pType = 'SYNC',
						--	@pRtnCode = @pErrCode OUTPUT,
						--	@pErrMsg = @pErrMsg OUTPUT;

						SET @sRunningIndexCentroid = @sRunningIndexCentroid + 1;
					END
				END
			END
		END

		--2019-10-25 R#64212,OP#34339,如果尊皇-股東還完M 一張 >= 100天既單 也需要有一個 trigger send 多一次. 
		--因為尊皇-股東的欠M大於等於100天是有可能包直接授信的，所以直接授信的戶口回M都要觸發一次
		--因為暫時@pActionType = 'U'的時候不會改變金額，所以update部分不做處理
		IF @pActionType IN ('I','D')
		BEGIN
			DECLARE @sSpParam NVARCHAR(MAX),
					@sQueProcsRowID BIGINT,
					@sShareAgentCodeIn VARCHAR(14),
					@sCurDT DATETIME2(7) = dbo.fnUTC8Now()

			--過期100天的戶口
			CREATE TABLE #sIOUOverdue100DaysAgentList(
				wAgentCodeIn VARCHAR(14)
			)

			--過期100天戶口對應的尊皇-股東
			CREATE TABLE #sIOUOverdue100Days_S01_AgentList(
				wRowNum BIGINT,
				wAgentCodeIn VARCHAR(14)
			)

			--參考sp:RecalAgentIOU
			;WITH cteSpecialIOUTran AS(
				SELECT siou.wRefNo, siou.wAgentCodeIn, wOutstanding = (siou.wAmount - siou.wTotSetAmt)
				FROM #sDataSet_SetSpecialIOUTran tmp
				INNER JOIN RollsMary.dbo.eSpecialIOUTran siou WITH (NOLOCK) ON siou.wRefNo = tmp.wRefNo
				WHERE siou.wTranType IN ('CIO', 'IO', 'SO', 'CWO', 'TSO') AND
					  (DATEDIFF(DAY, ISNULL(siou.wCheckOutDateTime, siou.wCurDateTime), @sCurDT) - ISNULL(siou.wCreditDay, 0) + 1) >= 100 --過期100天
			),cteAllCapitalTranFreezeDtl AS (
				SELECT wIOURefNo, wFreezeAmt, wSettleAmt, wFreezeAmtHKD, wSettleAmtHKD, wIOUAgentCodeIn FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (NOLOCK) 
				UNION ALL
				SELECT wIOURefNo, wFreezeAmt, wSettleAmt, wFreezeAmtHKD, wSettleAmtHKD, wIOUAgentCodeIn FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (NOLOCK) 
			),cteIOUFreeze AS (
				SELECT ctf.wIOURefNo, wFreezeAmt = SUM(ctf.wFreezeAmt - ctf.wSettleAmt)
				FROM cteAllCapitalTranFreezeDtl ctf 
				INNER JOIN cteSpecialIOUTran siou ON ctf.wIOUAgentCodeIn = siou.wAgentCodeIn
				WHERE ctf.wFreezeAmt != ctf.wSettleAmt 
				GROUP BY ctf.wIOURefNo
			)
			INSERT INTO #sIOUOverdue100DaysAgentList
			(
			    wAgentCodeIn
			)
			SELECT siou.wAgentCodeIn
			FROM cteSpecialIOUTran siou
			LEFT JOIN cteIOUFreeze cif ON cif.wIOURefNo = siou.wRefNo
			WHERE siou.wOutstanding - ISNULL(cif.wFreezeAmt,0) > 0 --欠M
			GROUP BY siou.wAgentCodeIn

			IF EXISTS(SELECT 1 FROM #sIOUOverdue100DaysAgentList)
			BEGIN
				;WITH cteDirectCreditAccLst AS(
					SELECT mauplvl.wAgentCodeIn
					FROM #sIOUOverdue100DaysAgentList al
					INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = al.wAgentCodeIn
					INNER JOIN dbo.mAgent mauplvl ON mauplvl.wAgentCodeIn = mal.wLvlAgentCodeIn
					WHERE ISNULL(mal.wExpireYearMth,'') = '' AND
						  mauplvl.wIsDirectCreditAcc = 'Y' AND
						  mauplvl.wAccountType = 'S01'
				),cteBadDebtLst AS (
					SELECT mae.wAgentCodeIn
					FROM dbo.mAgentExt AS mae
					INNER JOIN cteDirectCreditAccLst cdca ON mae.wAgentCodeIn =  cdca.wAgentCodeIn
					WHERE ISNULL(mae.wCreditBlackList, '') = 'Y'
				)
				INSERT INTO #sIOUOverdue100Days_S01_AgentList(wRowNum,wAgentCodeIn)
				SELECT ROW_NUMBER() OVER(ORDER BY cdca.wAgentCodeIn) AS wRowNum,
					   cdca.wAgentCodeIn 
				FROM cteDirectCreditAccLst AS cdca
				LEFT JOIN cteBadDebtLst cbd ON cdca.wAgentCodeIn = cbd.wAgentCodeIn
				WHERE cbd.wAgentCodeIn IS NULL  --尊皇-股東-- 除了信貸黑名單的股東
				GROUP BY cdca.wAgentCodeIn

				SELECT @sRecCount = COUNT(*),
					   @sRuningIndex = 1
				FROM #sIOUOverdue100Days_S01_AgentList;

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					SELECT @sShareAgentCodeIn = wAgentCodeIn FROM #sIOUOverdue100Days_S01_AgentList WHERE wRowNum = @sRuningIndex

					SET @sSpParam = '@pCompMainNo=''' + CONVERT(VARCHAR(4), 10) + '''' +
									', @pActionName=''' + 'AGENT' + '''' +
									', @pSyncRefRowID=''' + @sShareAgentCodeIn + '''' +
									', @pSyncData=NULL' +
									', @pActionType=''' + 'U' + '''' +
									', @pErrCode=@pErrCode OUTPUT' +
									', @pErrMsg=@pErrMsg OUTPUT';

					EXEC spa.GetRowID 10, 'eQueProcs', @sQueProcsRowID OUTPUT;

					INSERT INTO RollsMary.dbo.eQueProcs
					(   RowID ,
						wCompNo ,
						wProcsType ,
						wSpName ,
						wSpParam ,
						wStatus ,
						wCrtBy ,
						wCrtDt ,
						wUpdBy ,
						wUpdDt 
					)
					VALUES  
					(
						@sQueProcsRowID ,
						@pMainCompNo ,
						'SYN_RECTO_OTHER_PARTIES' ,
						'spa.SynRecToOtherParties' ,
						@sSpParam ,
						'O' ,
						1000000000 ,
						@sCurDT ,
						1000000000 ,
						@sCurDT
					);

					SET @sRuningIndex = @sRuningIndex + 1;
				END;
			END

			-- 還MARKER時落QUEUE call SUNERP.[spa].[CheckCreditControlSolutionStatus]
			DECLARE 
			@sQueRefNo VARCHAR(15) = '',
			@sNowDate  DATE = CAST(dbo.fnUTC8Now() AS DATE),
			@sBaseJson NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}';
			SELECT @sRecCount = COUNT(*),
					   @sRuningIndex = 1
			FROM #sDataSet_SetSpecialIOUTran;
			

			WHILE @sRuningIndex <= @sRecCount
			BEGIN

				-- check if trantype ~ R
				IF (SELECT RIGHT(esit.wTranType, 1)  FROM #sDataSet_SetSpecialIOUTran esit WHERE wRowNum = @sRuningIndex ) = 'R'
				BEGIN

					SELECT @sQueRefNo = wRefNo FROM #sDataSet_SetSpecialIOUTran WHERE wRowNum = @sRuningIndex

					-- insert eQueProcs only when the @sQueRefNo is related to a current solution and the current solution is not expired yet 
					IF (SELECT COUNT(*) FROM SUNERP.dbo.CreditControlSolutionRefIOU ccri
						INNER JOIN SUNERP.dbo.CreditControlSolution ccs
							ON ccs.RowID = ccri.SolutionRID
						WHERE ccri.IOURefNo = @sQueRefNo AND ccs.SolutionExpDate >= @sNowDate AND ccs.RecStatus = 'A') > 0 
					BEGIN 
						EXEC spa.GetRowID @pMainCompNo, 'eQueProcs', @sQueProcsRowID OUTPUT;

						SET @sSpParam =	'@pIOURefNo=''' + @sQueRefNo + '''' +
										', @pBaseJson= N''' + @sBaseJson + '''' +
										', @pUpdBy=' + CONVERT(VARCHAR(14), 1000000000) +
										', @pUpdDT=''' + CONVERT(VARCHAR(40), @sCurDT) + '''' +
										', @pMainCompNo=' + CONVERT(VARCHAR(4), @pMainCompNo) +
										', @pIsReturnRID=''' + 'N' + '''' +
										', @pErrCode=@pErrCode OUTPUT' +
										', @pErrMsg=@pErrMsg OUTPUT';
				
						INSERT INTO RollsMary.dbo.eQueProcs
						(   RowID ,
							wCompNo ,
							wProcsType ,
							wSpName ,
							wSpParam ,
							wStatus ,
							wCrtBy ,
							wCrtDt ,
							wUpdBy ,
							wUpdDt 
						)
						VALUES  
						(
							@sQueProcsRowID,
							@pMainCompNo,
							'CHECK_CREDIT_CONTROL_SOLUTION_STATUS',
							'SUNERP.spa.CheckCreditControlSolutionStatus',
							@sSpParam,
							'O' ,
							1000000000,
							@sCurDT,
							1000000000,
							@sCurDT
						);
					END
	
				END
				SET @sRuningIndex = @sRuningIndex + 1;
			END



		END

		-- Return RowID affected
		IF @pRtnTable = 'Y'
		BEGIN
			SELECT @pRtnRowID = RowID
			FROM #sDataSet_SetSpecialIOUTran

			SELECT RowID = RowID
			FROM #sDataSet_SetSpecialIOUTran
		END
		ELSE
		BEGIN
			SELECT @pRtnRowID = RowID
			FROM #sDataSet_SetSpecialIOUTran
		END

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	IF object_id('tempdb..#sDataSet_SetSpecialIOUTran') IS NOT NULL
		DROP TABLE #sDataSet_SetSpecialIOUTran
	IF OBJECT_ID('tempdb..#sIOUTranSource') IS NOT NULL
		DROP TABLE #sIOUTranSource
	IF OBJECT_ID('tempdb..#sIOUOverdue100DaysAgentList') IS NOT NULL
	     DROP TABLE #sIOUOverdue100DaysAgentList
	IF OBJECT_ID('tempdb..#sIOUOverdue100Days_S01_AgentList') IS NOT NULL
	     DROP TABLE #sIOUOverdue100Days_S01_AgentList
END



GO
