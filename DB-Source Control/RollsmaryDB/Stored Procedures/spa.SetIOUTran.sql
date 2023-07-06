SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****129- eIOUTran ****/
CREATE PROCEDURE [spa].[SetIOUTran] (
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

	DECLARE @sThisTableName VARCHAR(50) = 'eIOUTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sGuid VARCHAR(30) = '',
		@dXmlRowId BIGINT,
		@dAgentLineGrp AS VARCHAR(10),
		@dAgentCodeIn AS VARCHAR(14),
		@vXML XML,
		@syncLineGrp CHAR(1),
		@sIOUTranXmlNew XML, --TranLog
		@sIOUTranXmlOrg XML, --TranLog
		@sRtnRemark NVARCHAR(2000),
		@sPostData NVARCHAR(500),
		@sCentroidEndPoint NVARCHAR(500),
		@sRunningIndexCentroid INT = 1,
		@sIOUTranRowID VARCHAR(30),
		@sApiName VARCHAR(100),
		@sNow DATETIME2;
	DECLARE @sReturnRowID TABLE (RowID BIGINT);
	DECLARE @sCheckRowID TABLE (
		wRowNum BIGINT,
		wNeedUpdate CHAR(1)
		);

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	SET @sNow = DATEADD(HOUR, 8, GETUTCDATE());

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML;

	--  eIOUTran
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wCurDateTime
			),
		*
	INTO #sDataSet_SetIOUTran
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wDate DATE,
			wCurDateTime DATETIME2(7),
			wShift CHAR(1),
			wCounter VARCHAR(2),
			wTranType VARCHAR(5),
			wIOUType VARCHAR(10),
			wAgentCodeIn VARCHAR(14),
			wAgentCodeInRoll VARCHAR(14),
			wAgentStaff NVARCHAR(100),
			wBorrower NVARCHAR(100),
			wOrgDate DATETIME2(7),
			wRefNo VARCHAR(15),
			wCurrCode VARCHAR(3),
			wAmount NUMERIC(18, 4),
			wAmount_ToNew NUMERIC(18, 4),
			wCreditDay INT,
			wPenaltyRate NUMERIC(18, 4),
			wRemark NVARCHAR(1500),
			wGuarantorCodeIn VARCHAR(14),
			wChqCodeIn VARCHAR(14),
			wStatus CHAR(1),
			wLastSettleDate DATE,
			wTotSetAmt NUMERIC(18, 4),
			wReferRID VARCHAR(15),
			wLinkRefNo VARCHAR(15),
			wPeriodCodeIn VARCHAR(14),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wReturnType VARCHAR(10),
			wAuthBy BIGINT,
			wConditionType VARCHAR(10),
			wIsMthInterestIOU VARCHAR(1),
			wAgentCodeInFroze VARCHAR(14),
			wFrozeDt DATETIME2(7),
			wPenaltyRtnAmount NUMERIC(18, 4),
			wPenaltyRtnRid BIGINT,
			wCustomerRid BIGINT,
			wVoidRid BIGINT,
			wIsVoid CHAR(1),
			wCageTotal NUMERIC(18, 4),
			wGroupTotal NUMERIC(18, 4),
			wGroupAllTotal NUMERIC(18, 4),
			wEliteCodeIn VARCHAR(14),
			wSettleCompNo INT,
			wSPIOURefNo VARCHAR(15),
			wBadDebt VARCHAR(1),
			wFxRate NUMERIC(12, 6),
			wAmountHKD NUMERIC(18, 4),
			wAmount_ToNewHKD NUMERIC(18, 4),
			wTotSetAmtHKD NUMERIC(18, 4),
			wPenaltyRtnAmountHKD NUMERIC(18, 4),
			wToken VARCHAR(40),
			wIOUContractNo NVARCHAR(50),
			wIOUContractNoAgentCodeIn VARCHAR(14),
			wCashIOUContractNo VARCHAR(50),
			wSettleInstantTranNo VARCHAR(14),
			wCheckOutDateTime DATETIME2(7),
			wBPlayRefNo VARCHAR(20),
			wFBPlayRefNo VARCHAR(20),
			wSysRemark NVARCHAR(1500),
			wGuid VARCHAR(30),
			wTelbSessionID VARCHAR(35),
			wTelebetRid BIGINT,
			wTelebetSessionID BIGINT,
			wRollSource VARCHAR(15),
			wRateType CHAR(1),
			wHoldStoreRate NUMERIC(12, 6),
			wMaxIOUHoldAmt NUMERIC(18, 4),
			wCreditAgentCodeIn VARCHAR(14),
			wSourceCurrCode VARCHAR(3),
			wSourceFxRate NUMERIC(12,6),
			wHoldYearMth VARCHAR(6)
			);

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @pActionType = 'I'
		BEGIN
			-- 修正Client 端 Date, Shift, Period 不正確問題
			UPDATE ds
			SET wCurDateTime = DATEADD(MILLISECOND, ISNULL(ds.RowID, 0), dbo.fnUTC8Now()),
				wPeriodCodeIn = sp.wPeriodCodeIn,
				wDate = cs.wDate,
				wShift = cs.wShift
			FROM #sDataSet_SetIOUTran ds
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
				OR ds.wPeriodCodeIn != sp.wPeriodCodeIn;
		END;

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		/*
			DECLARE @msg AS NVARCHAR(MAX)
            SET @msg = (SELECT * FROM #sDataSet_SetIOUTran FOR XML AUTO)
			exec spa.WriteErrorLog 99, 99, JAYTEST, @msg, 0, ''
			*/
		IF @pActionType = 'I'
		BEGIN
			-- Check wTotSettleAmt > wAmount 
			-- 檢查還款額是否大過借額----------------------------------------------------------------------------------------------------------------------------------------
			IF (
					(
						SELECT SUM(CASE WHEN Data.wAmount + IOU.wTotSetAmt > IOU.wAmount THEN 1 ELSE 0 END)
						FROM #sDataSet_SetIOUTran Data
						INNER JOIN eIOUTran IOU
							ON Data.wRefNo = IOU.wRefNo
								AND IOU.wTranType IN ('CIO', 'IO', 'SO','PO')
						) > 0
					)
			BEGIN
				DECLARE @sAmount VARCHAR(30),
					@sTotSetAmt VARCHAR(30),
					@sIOUAmount VARCHAR(30),
					@sRefNo_Log VARCHAR(15);

				SELECT @sRefNo_Log = IOU.wRefNo,
					@sAmount = FORMAT(Data.wAmount, '##,##0.##'),
					@sTotSetAmt = FORMAT(IOU.wTotSetAmt, '##,##0.##'),
					@sIOUAmount = FORMAT(IOU.wAmount, '##,##0.##')
				FROM #sDataSet_SetIOUTran Data
				INNER JOIN eIOUTran IOU
					ON Data.wRefNo = IOU.wRefNo
						AND IOU.wTranType IN ('CIO', 'IO', 'SO','PO');

				SET @pErrCode = 10003001;
				--SET @pErrMsg = CONCAT('Settle Amount more than IOU Amount','  wAmount = ',@sAmount,'  TotSetAmt = ',@sTotSetAmt,'  IOUAmount = ',@sIOUAmount)
				SET @pErrMsg = CONCAT (
						@sRefNo_Log,
						N' 還款金額大於倘欠金額',
						N'  還款金額 = ',
						@sAmount,
						N'  已還金額 = ',
						@sTotSetAmt,
						N'  借單金額 = ',
						@sIOUAmount
						);

				RAISERROR (
						@pErrMsg,
						16,
						1
						);
			END;

			-- fill back data when return marker----------------------------------------------------------------------------------------------------------------------------------------
			-- 還單補回資料
			-- Check for return diff currcode
			IF (
					SELECT COUNT(*)
					FROM #sDataSet_SetIOUTran
					WHERE wTranType IN ('CIR', 'IR', 'SR','PR')
					) > 0
			BEGIN
				UPDATE Data
				SET Data.wConditionType = IOU.wConditionType,
					Data.wGuarantorCodeIn = IOU.wGuarantorCodeIn,
					Data.wCreditDay = IOU.wCreditDay,
					Data.wPenaltyRate = IOU.wPenaltyRate,
					Data.wStatus = 'C',
					Data.wRateType = IOU.wRateType,
					Data.wAgentCodeInRoll = IOU.wAgentCodeInRoll,
					Data.wCreditAgentCodeIn = IOU.wCreditAgentCodeIn,
					Data.wSourceCurrCode = IOU.wSourceCurrCode,
					Data.wSourceFxRate = IOU.wSourceFxRate
				FROM #sDataSet_SetIOUTran Data
				INNER JOIN eIOUTran IOU
					ON Data.wRefNo = IOU.wRefNo
				WHERE IOU.wTranType IN ('CIO', 'IO', 'SO','PO');

				IF (
						SELECT COUNT(*)
						FROM #sDataSet_SetIOUTran Data
						INNER JOIN eIOUTran IOU
							ON Data.wRefNo = IOU.wRefNo
								AND IOU.wTranType IN ('CIO', 'IO', 'SO','PO')
								AND Data.wCurrCode = IOU.wCurrCode
						) = 0
				BEGIN
					SET @pErrCode = 10003002;
					SET @pErrMsg = N'還單貨幣與借貸單貨幣不符 ';

					RAISERROR (
							@pErrMsg,
							16,
							1
							);
				END;
			END;
			
			-- fill refno for marker----------------------------------------------------------------------------------------------------------------------------------------
			DECLARE @sRefNo AS VARCHAR(15),
				@sCompNo AS INT,
				@sLocationGrp AS VARCHAR(15),
				@sConditionType AS VARCHAR(10),
				@sCurrCode AS VARCHAR(3);

			SET @sRefNo = '';
			SET @sCompNo = - 1;
			SET @sLocationGrp = '';
			SET @sConditionType = '';

			IF (
					SELECT COUNT(*)
					FROM #sDataSet_SetIOUTran
					WHERE wTranType IN ('CIO', 'IO', 'SO','PO')
					) > 0
			BEGIN
				SELECT @sRecCount = COUNT(*),
					@sRuningIndex = 1
				FROM #sDataSet_SetIOUTran;

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					IF (
							SELECT COUNT(*)
							FROM #sDataSet_SetIOUTran
							WHERE wRowNum = @sRuningIndex
								AND wTranType IN ('CIO', 'IO', 'SO','PO')
							) > 0
					BEGIN
						SELECT @sLocationGrp = mc.wLocationGrp,
							@sCompNo = data.wCompNo,
							@sConditionType = data.wConditionType,
							@sCurrCode = data.wCurrCode
						FROM #sDataSet_SetIOUTran data
						INNER JOIN mCompany mc
							ON data.wCompNo = mc.wCompNo
						WHERE wRowNum = @sRuningIndex;

						EXEC spaGetAutoGenRefNo @sCompNo,
							@sLocationGrp,
							'IOU',
							@sRefNo OUTPUT;

						IF (
								@sRefNo IS NULL
								OR @sRefNo = ''
								)
						BEGIN
							SET @pErrCode = 10003003;
							SET @pErrMsg = 'Ref No cannot null or empty';

							RAISERROR (
									'Ref No cannot null or empty',
									16,
									1
									);
						END;

						UPDATE #sDataSet_SetIOUTran
						SET wRefNo = @sRefNo + (CASE WHEN @sCurrCode = 'CNY' THEN 'R' ELSE '' END) + (CASE WHEN @sConditionType = '30DAY' THEN 'Z' ELSE '' END)
						WHERE wRowNum = @sRuningIndex;

						--Special handle 2017 check systable 'SPECIAL_CREDITDAY'
						--Special handle Credit Day 收到老闆通知說希望在16/1~3/2期間所簽的marker到期日統一set到28/2 2017
						IF	(SELECT wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SPECIAL_CREDITDAY') = 'Y'						
						BEGIN							
							
							DECLARE @sSpecialCreditDay int = -100

							SELECT @sSpecialCreditDay = DATEDIFF(DAY,ds.wCheckOutDateTime,'2017-02-28') + 1
							FROM #sDataSet_SetIOUTran ds
							INNER JOIN dbo.mAgent ma 
							ON ds.wAgentCodeIn = ma.wAgentCodeIn
							WHERE ds.wRowNum = @sRuningIndex
							AND ds.wCheckOutDateTime <= '2017-02-03'
							AND ma.wLineGrp NOT IN (SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp != '' AND wHaveCounter in (1, -2))

							UPDATE #sDataSet_SetIOUTran
							SET wCreditDay = @sSpecialCreditDay
							WHERE wRowNum = @sRuningIndex
							AND @sSpecialCreditDay > 0
							AND @sSpecialCreditDay > wCreditDay;

						END

					END;

					SET @sRuningIndex = @sRuningIndex + 1;
				END;

				SELECT @sRecCount = COUNT(*),
					@sRuningIndex = 1
				FROM #sDataSet_SetIOUTran;

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					IF (
							SELECT COUNT(*)
							FROM #sDataSet_SetIOUTran
							WHERE wBPlayRefNo != ''
								AND wRowNum = @sRuningIndex
							) > 0
					BEGIN
						IF (
								SELECT COUNT(*)
								FROM #sDataSet_SetIOUTran Data
								INNER JOIN eBPlayTran b
									ON Data.wBPlayRefNo = b.wRefNo
								INNER JOIN dbo.eBPlayTranDtl dtl
									ON b.RowID = dtl.wBPlayTranRID
										AND dtl.wSeqNo = 1
								WHERE Data.wRowNum = @sRuningIndex
									AND (
										Data.wCurrCode = b.wCurrCode
										OR Data.wCurrCode = dtl.wCapitalCurrCode
										)
								) = 0
						BEGIN
							SELECT @sRefNo = wBPlayRefNo
							FROM #sDataSet_SetIOUTran data
							WHERE data.wRowNum = @sRuningIndex;

							SET @pErrCode = 10003004;
							--SET @pErrMsg = 'IOU CurrCode not match with BPlay ' + @sRefNo
							SET @pErrMsg = N'B數單貨幣與借貸單貨幣不符 ' + @sRefNo;

							RAISERROR (
									@pErrMsg,
									16,
									1
									);
						END;
					END;

					SET @sRuningIndex = @sRuningIndex + 1;
				END;
			END;

			-- Return Penalty----------------------------------------------------------------------------------------------------------------------------------------
			DECLARE @sXMLIOUPenalty NVARCHAR(2000),
				@sPenaltyRID BIGINT = 0,
				@pUpdBy BIGINT,
				@pAuthBy BIGINT,
				@pUpdDt DATETIME2;

			IF EXISTS (
					SELECT 1
					FROM #sDataSet_SetIOUTran
					WHERE wPenaltyRtnAmount > 0
					)
			BEGIN
				SELECT @sRecCount = COUNT(*),
					@sRuningIndex = 1
				FROM #sDataSet_SetIOUTran;

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					IF EXISTS (
							SELECT 1
							FROM #sDataSet_SetIOUTran
							WHERE wRowNum = @sRuningIndex
								AND wPenaltyRtnAmount > 0
							)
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
						--			wOutAmtHKD="' + CAST(wPenaltyRtnAmountHKD AS VARCHAR(50)) + '"
						--			wPeriodCodeIn="' + wPeriodCodeIn + '" 
						--			wUpdBy="' + CAST(wUpdBy AS VARCHAR(50)) + '"
						--			wUpdDt="' + CONVERT(VARCHAR, wUpdDt, 121) + '" 
						--			wStatus="O" wActionType="ADJ" wSystem="" wInAmt="0" wSettleTranNo="" wTotSettleAmt="0"
						--			wBFRemain="0" wDisable_Permanent="0" wDisable_Current="0"
						--			wItemType="" 
						--			wMType="' + wIOUType + '"  
						--			wRefNo="' + wRefNo + '"
						--			wSettleType="IOU"
						--		 />
						--	</DataSet>' ,
						--	@sGuid = wGuid
						--	FROM #sDataSet_SetIOUTran WHERE wRowNum = @sRuningIndex
						--			EXEC spa.eIOUPenaltyProcess @pMainCompNo, @sXMLIOUPenalty, 'A', 'Y', '','N',@sGuid, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sPenaltyRID OUTPUT
						SELECT @sXMLIOUPenalty = '<DataSet><Record 
							RowID="0" 
							wCompNo = "' + CAST(wCompNo AS VARCHAR(5)) + '"
							wCageCodeIn = "' + CAST(wCageCodeIn AS VARCHAR(14)) + '"
							wCounter = "' + CAST(wCounter AS VARCHAR(2)) + '" 
							wRefNo = "' + wRefNo + '"		
							wIOUType = "' + wIOUType + '"
							wCurrCode = "' + wCurrCode + '"
							wFxRate = "1"
							wPenaltyRtnAmount = "' + CAST(wPenaltyRtnAmount AS VARCHAR(50)) + '"															
							wAgentCodeIn = "' + wAgentCodeIn + '"
							wCurDateTime = "' + CONVERT(VARCHAR, wCurDateTime, 21) + '"
							wDate ="' + CONVERT(VARCHAR, wDate, 21) + '"
							wDepositor = "' + wBorrower + '"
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
						FROM #sDataSet_SetIOUTran
						WHERE wRowNum = @sRuningIndex;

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
							@sRtnRemark OUTPUT;

						IF @pErrCode != 0
						BEGIN
							RAISERROR (@pErrMsg,11,1);
						END;
					END;

					SET @sRuningIndex = @sRuningIndex + 1;
				END;
			END;

			-- Set RowID by Sequence----------------------------------------------------------------------------------------------------------------------------------------
			UPDATE #sDataSet_SetIOUTran
			SET RowID = 0;

			SELECT @sRecCount = COUNT(*),
				@sRuningIndex = 1
			FROM #sDataSet_SetIOUTran;

			SET @sRuningIndex = 1;

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowID @pMainCompNo,
					@sThisTableName,
					@sRowID OUTPUT;

				UPDATE #sDataSet_SetIOUTran
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex;

				SET @sRuningIndex = @sRuningIndex + 1;
			END;

			-- MAIN Logic here, example here is inserting dataset to eIOUTran
			INSERT INTO [dbo].[eIOUTran] (
				RowID,
				wCompNo,
				wCageCodeIn,
				wDate,
				wCurDateTime,
				wShift,
				wCounter,
				wTranType,
				wIOUType,
				wAgentCodeIn,
				wAgentCodeInRoll,
				wAgentStaff,
				wBorrower,
				wOrgDate,
				wRefNo,
				wCurrCode,
				wAmount,
				wAmount_ToNew,
				wCreditDay,
				wPenaltyRate,
				wRemark,
				wGuarantorCodeIn,
				wChqCodeIn,
				wStatus,
				wLastSettleDate,
				wTotSetAmt,
				wReferRID,
				wLinkRefNo,
				wPeriodCodeIn,
				wUpdBy,
				wUpdDt,
				wReturnType,
				wAuthBy,
				wConditionType,
				wIsMthInterestIOU,
				wAgentCodeInFroze,
				wFrozeDt,
				wPenaltyRtnAmount,
				wPenaltyRtnRid,
				wCustomerRid,
				wVoidRid,
				wIsVoid,
				wCageTotal,
				wGroupTotal,
				wGroupAllTotal,
				wEliteCodeIn,
				wSettleCompNo,
				wSPIOURefNo,
				wBadDebt,
				wFxRate,
				wAmountHKD,
				wAmount_ToNewHKD,
				wTotSetAmtHKD,
				wPenaltyRtnAmountHKD,
				wToken,
				wIOUContractNo,
				wIOUContractNoAgentCodeIn,
				wCashIOUContractNo,
				wSettleInstantTranNo,
				wCheckOutDateTime,
				wBPlayRefNo,
				wFBPlayRefNo,
				wSysRemark,
				wGuid,
				wTelbSessionID,
				wTelebetRid,
				wTelebetSessionID,
				wRollSource,
				wRateType,
				wHoldStoreRate,
				wMaxIOUHoldAmt,
				wCreditAgentCodeIn,
				wRoveRefNo,
				wSourceCurrCode,
				wSourceFxRate,
				wHoldYearMth
				)
			SELECT
				-- Can use dbo.fnGetAllFieldNameInTable('eIOUTran','','N','N','N','') to get below string
				ds.RowID,
				ds.wCompNo,
				ds.wCageCodeIn,
				ds.wDate,
				ds.wCurDateTime,
				ds.wShift,
				ds.wCounter,
				ds.wTranType,
				ds.wIOUType,
				ds.wAgentCodeIn,
				ds.wAgentCodeInRoll,
				ds.wAgentStaff,
				ds.wBorrower,
				ds.wOrgDate,
				ds.wRefNo,
				ds.wCurrCode,
				ds.wAmount,
				ds.wAmount_ToNew,
				ds.wCreditDay,
				ds.wPenaltyRate,
				ds.wRemark,
				ds.wGuarantorCodeIn,
				ds.wChqCodeIn,
				ds.wStatus,
				ds.wLastSettleDate,
				ds.wTotSetAmt,
				ds.wReferRID,
				ds.wLinkRefNo,
				ds.wPeriodCodeIn,
				ds.wUpdBy,
				ds.wUpdDt,
				ds.wReturnType,
				ds.wAuthBy,
				ds.wConditionType,
				ds.wIsMthInterestIOU,
				ds.wAgentCodeInFroze,
				ds.wFrozeDt,
				ds.wPenaltyRtnAmount,
				ds.wPenaltyRtnRid,
				ds.wCustomerRid,
				ds.wVoidRid,
				ds.wIsVoid,
				ds.wCageTotal,
				ds.wGroupTotal,
				ds.wGroupAllTotal,
				ds.wEliteCodeIn,
				ds.wSettleCompNo,
				ds.wSPIOURefNo,
				ds.wBadDebt,
				ds.wFxRate,
				ds.wAmountHKD,
				ds.wAmount_ToNewHKD,
				ds.wTotSetAmtHKD,
				ds.wPenaltyRtnAmountHKD,
				ds.wToken,
				ds.wIOUContractNo,
				ds.wIOUContractNoAgentCodeIn,
				ds.wCashIOUContractNo,
				ds.wSettleInstantTranNo,
				ds.wCheckOutDateTime,
				ds.wBPlayRefNo,
				ds.wFBPlayRefNo,
				ds.wSysRemark,
				ds.wGuid,
				ds.wTelbSessionID,
				ds.wTelebetRid,
				ds.wTelebetSessionID,
				ds.wRollSource,
				ISNULL(ds.wRateType, 'D'),
				ISNULL(ds.wHoldStoreRate, '0'),
				ISNULL(ds.wMaxIOUHoldAmt, '0'),
				--ISNULL(wCreditAgentCodeIn,wAgentCodeIn)
				CASE WHEN ISNULL(ds.wIOUContractNo,'') = '' AND ISNULL(ds.wCashIOUContractNo,'') = '' AND ISNULL(wCreditAgentCodeIn,'') = '' THEN ds.wAgentCodeIn
					WHEN (
					SELECT COUNT(1)
					FROM dbo.mAgent ag
					WHERE (ag.wIOUContractNo = ds.wIOUContractNo
						OR ag.wCashIOUContractNo = ds.wCashIOUContractNo)
						AND ISNULL(wCreditAgentCodeIn,'') = ''						
					) > 0 THEN (
						SELECT TOP 1 wAgentCodeIn
						FROM dbo.mAgent ag
						WHERE ag.wIOUContractNo = ds.wIOUContractNo
							OR ag.wCashIOUContractNo = ds.wCashIOUContractNo
						) 
					WHEN ISNULL(ds.wCreditAgentCodeIn, '') = '' THEN ds.wAgentCodeIn ELSE ds.wCreditAgentCodeIn END,
				ISNULL(msn.wPrefix,'') + '-' AS wRoveRefNo,
				ds.wSourceCurrCode,
				ds.wSourceFxRate,
				ISNULL(wHoldYearMth,'')
			FROM #sDataSet_SetIOUTran ds
			INNER JOIN mSeqNo msn ON msn.wCompNo = ds.wCompNo AND msn.wTableCode = 'IOUREFNO';

			-->> Set IOU Source when Return----------------------------------------------------------------------------------------------------------------------------------------
			IF (
				SELECT COUNT(*)
				FROM #sDataSet_SetIOUTran
				WHERE wTranType IN ('CIR', 'IR', 'SR','PR')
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
				FROM #sDataSet_SetIOUTran;

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					SET @sRtnAmount = 0
					TRUNCATE TABLE #sIOUTranSource

					SELECT @sRtnAmount = ds.wAmount, @sRtnAmount_Org = ds.wAmount FROM #sDataSet_SetIOUTran ds WHERE ds.wRowNum = @sRuningIndex

					IF @sRtnAmount > 0 
					BEGIN

						INSERT INTO #sIOUTranSource
						SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY its.RowID)
						,its.RowID
						,ds.wRefNo AS wRefNo
						,ds.RowID AS wRefRID
						,its.wAmount - its.wTotSetAmt AS wAmount
						,CONVERT(NUMERIC(18,4),0) AS wRtnAmt 
						FROM dbo.eIOUTranSource its
						INNER JOIN #sDataSet_SetIOUTran ds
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

				--SELECT * FROM #sDataSet_SetIOUTran sdssit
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
				INNER JOIN #sDataSet_SetIOUTran ds
				ON its.wRefRID = ds.RowID
				INNER JOIN eIOUTranSource eits
				ON its.RowID = eits.RowID
				WHERE its.wRtnAmt > 0
				FOR XML RAW('Record'), ROOT('DataSet') )

				--SELECT @sRtnXMLStr_IOUSource

				EXEC spa.SetIOUTranSource @sRtnXMLStr_IOUSource,'I',@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE IOU SOURCE ERROR', 16, 1);
				END
			END
			-----------------------------------------------------------------------------------------------------------------------------------------------------------------------


			-->> Sync to Centroid----------------------------------------------------------------------------------------------------------------------------------------                   			
			SELECT @sCentroidEndPoint = wValue
			FROM mSysTable
			WHERE wItemCode = 'CENTROID_WEBAPI_ENDPOINT'
				AND wType = 'SYS';

			IF ISNULL(@sCentroidEndPoint, '') <> ''
			BEGIN
				-- wAmount = 0 就唔洗 sync 喇, 例如只係還息
				WHILE EXISTS (
						SELECT 1
						FROM #sDataSet_SetIOUTran
						WHERE wAmount != 0
							AND wRowNum = @sRunningIndexCentroid
						)
				BEGIN
					SELECT @sIOUTranRowID = RowID,
						@sApiName = CASE WHEN wTranType LIKE '%O' THEN 'V1/issue_marker' ELSE 'V1/settle_marker' END
					FROM #sDataSet_SetIOUTran
					WHERE wRowNum = @sRunningIndexCentroid

					--EXEC [spa].[WriteApiLog] @pCompNo = 0,
					--	@pApiName = @sApiName,
					--	@pQueryStr = @sCentroidEndPoint,
					--	@pPostData = 'IOU',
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

			--<< Sync to Centroid----------------------------------------------------------------------------------------------------------------------------------------

			-- fill back data when return marker----------------------------------------------------------------------------------------------------------------------------------------
			-- 還單更新 借單
			IF EXISTS (
					SELECT 1
					FROM #sDataSet_SetIOUTran
					WHERE wTranType IN ('CIR', 'IR', 'SR','PR')
					)
			BEGIN
					
				;WITH cteIOUR
				AS (
					SELECT iou.wRefNo,
						wLastSettleDate = MAX(CASE WHEN iou.wIsVoid = 'Y' THEN NULL ELSE iou.wCurDateTime END),
						wAmount = SUM(iou.wAmount),
						wAmountHKD = SUM(iou.wAmountHKD)
					FROM eIOUTran iou(NOLOCK)
					INNER JOIN #sDataSet_SetIOUTran tmp
						ON tmp.wRefNo = iou.wRefNo
					WHERE iou.wTranType IN ('CIR', 'IR', 'SR','PR')
					GROUP BY iou.wRefNo
					)
				UPDATE IOU
				SET IOU.wStatus = CASE WHEN IOU.wAmount = ISNULL(r.wAmount, 0) THEN 'C' ELSE 'O' END,
					IOU.wTotSetAmt = ISNULL(r.wAmount, 0),
					IOU.wTotSetAmtHKD = r.wAmount * IOU.wFxRate --ISNULL(r.wAmountHKD, 0)
					,
					IOU.wLastSettleDate = r.wLastSettleDate
				FROM eIOUTran IOU
				INNER JOIN #sDataSet_SetIOUTran Data
					ON Data.wRefNo = IOU.wRefNo
				LEFT JOIN cteIOUR r
					ON IOU.wRefNo = r.wRefNo
				WHERE IOU.wTranType IN ('CIO', 'IO', 'SO','PO');
			END

			--TIMLY IOU SMS---------------------------------------------------------------------------------------------------------------------------------------------------------------------
			--IF EXISTS (SELECT 1 FROM #sDataSet_SetIOUTran WHERE wRollSource = 'TIMELY' AND wTranType = 'SO' AND wStatus = 'O')
			--BEGIN
			--	DECLARE @sJsonSMSQueRequest NVARCHAR(MAX),
			--	@sXML_SMSQue        XML

			--	SET @sJsonSMSQueRequest =
			--	(
			--		SELECT 'QUICK_IOU_INUSE'             AS pSMSType,
			--				eit.wAgentCodeIn             AS pAgentCodeIn,
			--				eit.RowID					 AS pRowID,
			--				''                           AS pUUID,
			--				mclg.wLineGrpCompCName		 AS pCageCName,
			--				mclg.wLineGrpCompEName       AS pCageEName,
			--				eit.wCompNo                  AS pCompNo,
			--				eit.wUpdBy                   AS pUpdBy,
			--				eit.wCurrCode				 AS pCurrCode,
			--				eit.wAmount					 AS pAmount,
			--				eit.wRefNo					 AS pRefNo,
			--				eit.wBorrower				 AS pBorrower,
			--				ISNULL(eit.wRemark,'')		 AS pRemark
			--				FROM #sDataSet_SetIOUTran eit
			--				INNER JOIN RollsMary.dbo.mCompanyLineGrp mclg
			--				ON mclg.wExpireYearMth = ''
			--				AND mclg.wCompNo = eit.wCompNo					   
			--				AND mclg.wCageCodeIn = eit.wCageCodeIn
			--				AND mclg.wLineGrp = ''
			--				WHERE eit.wRollSource = 'TIMELY'
			--		FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
			--	);

			--	SET @sXML_SMSQue =
			--	(
			--		SELECT TOP 1 
			--				0                             AS RowID,
			--				99                            AS CompNo,
			--				'QUICK_IOU_INUSE'             AS SMSType,
			--				eit.RowID					  AS ReferRID,
			--				''                            AS UUID,
			--				@sJsonSMSQueRequest           AS JsonRequest,
			--				''                            AS JsonContent,
			--				'O'                           AS RecStatus,
			--				@sNow                         AS CrtDT,
			--				1000000000                    AS CrtBy,
			--				@sNow                         AS UpdDT,
			--				1000000000                    AS UpdBy,
			--				''                            AS Response,
			--				5                             AS Priority,
			--				@sNow                         AS ActionDT
			--				FROM #sDataSet_SetIOUTran eit
			--		FOR XML RAW('Record'), ROOT('DataSet')
			--	);

			--	EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
			--							@pActionType = 'I',
			--							@pMainCompNo = 99,
			--							@pTestMode = 0,
			--							@pIsReturnRID = 'N',
			--							@pNonceToken = '',
			--							@pErrCode = @pErrCode OUTPUT,
			--							@pErrMsg = @pErrMsg OUTPUT;

			--	IF (@pErrCode > 0)
			--	BEGIN
			--		RAISERROR(@pErrMsg, 16, 1);
			--	END;
			--END

			--/*******************************************Cal Rove*********************************************/
			--	SELECT @sGuid = sdssct.wGuid FROM #sDataSet_SetIOUTran AS sdssct;

			--	EXEC util.CalRoveTran 
			--	    @pMainCompNo = @pMainCompNo,
			--	    @pGuid = @sGuid, -- varchar(30)
			--	    @pType = 'IOU'; -- varchar(10)
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			IF (
					SELECT COUNT(*)
					FROM #sDataSet_SetIOUTran
					WHERE wTranType IN ('CIO', 'IO', 'SO','PO')
					) > 0
			BEGIN
				--Check Update IOUSource----------------------------------------------------------------------------------------------------------------------------------------
				IF (
						(
							SELECT COUNT(*)
							FROM #sDataSet_SetIOUTran ds
							INNER JOIN dbo.eIOUTran iou
								ON ds.RowID = iou.RowID
									AND ds.wRollSource <> iou.wRollSource
							) > 0
						)
				BEGIN
					IF (
							(
								SELECT COUNT(*)
								FROM #sDataSet_SetIOUTran ds
								INNER JOIN dbo.eRollTranDtl rtd
									ON ds.wRefNo = rtd.wIOURefNo
								) > 0
							)
					BEGIN
						SET @pErrCode = 10003005;
						SET @pErrMsg = N'借貸單已綁定轉碼,不能修改借貸來源';

						RAISERROR (
								@pErrMsg,
								16,
								1
								);
					END;
				END;

				SELECT @sRecCount = COUNT(*),
					@sRuningIndex = 1
				FROM #sDataSet_SetIOUTran;

				WHILE @sRuningIndex <= @sRecCount
				BEGIN
					IF (
							SELECT COUNT(*)
							FROM #sDataSet_SetIOUTran
							WHERE wBPlayRefNo != ''
								AND wRowNum = @sRuningIndex
							) > 0
					BEGIN
						IF (
								SELECT COUNT(*)
								FROM #sDataSet_SetIOUTran Data
								INNER JOIN eBPlayTran b
									ON Data.wBPlayRefNo = b.wRefNo
										AND Data.wCurrCode = b.wCurrCode
								WHERE Data.wRowNum = @sRuningIndex
								) = 0
						BEGIN
							SELECT @sRefNo = wBPlayRefNo
							FROM #sDataSet_SetIOUTran data
							WHERE data.wRowNum = @sRuningIndex;

							SET @pErrCode = 10003006;
							SET @pErrMsg = 'IOU CurrCode not match with BPlay ' + @sRefNo;

							RAISERROR (
									@pErrMsg,
									16,
									1
									);
						END;
					END;

					SET @sRuningIndex = @sRuningIndex + 1;
				END;
			END;

			INSERT INTO @sCheckRowID
			SELECT tmp.RowID AS wRowNum,
				CASE WHEN wLineGrp = 'V'
						AND ct.wAmount = tmp.wAmount
						AND ct.wTranType = tmp.wTranType THEN 'N' ELSE 'Y' END AS wNeedUpdate
			FROM [dbo].[eIOUTran] ct
			INNER JOIN #sDataSet_SetIOUTran tmp
				ON ct.RowID = tmp.RowID
			INNER JOIN mAgent ma
				ON ma.wAgentCodeIn = ct.wAgentCodeIn;

			--Get Orig Data for TranLog
			SELECT @sIOUTranXmlOrg = (
					SELECT c.*
					FROM [dbo].[eIOUTran] c
					INNER JOIN #sDataSet_SetIOUTran tmp
						ON c.RowID = tmp.RowID
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);

			-- Comment field(s) not allow to update
			-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE ct
			SET -- Can use dbo.fnGetAllFieldNameInTable('eIOUTran','','N','N','Y','tmp') to get below string
				wCompNo = tmp.wCompNo,
				wCageCodeIn = tmp.wCageCodeIn,
				wDate = tmp.wDate,
				wCurDateTime = tmp.wCurDateTime,
				wShift = tmp.wShift,
				wCounter = tmp.wCounter,
				wTranType = CASE WHEN RIGHT(ct.wTranType, 1) = 'R' THEN ct.wTranType ELSE tmp.wTranType END,
				wIOUType = tmp.wIOUType,
				wAgentCodeIn = tmp.wAgentCodeIn,
				wAgentCodeInRoll = tmp.wAgentCodeInRoll,
				wAgentStaff = tmp.wAgentStaff,
				wBorrower = tmp.wBorrower,
				wOrgDate = tmp.wOrgDate,
				wRefNo = tmp.wRefNo,
				wCurrCode = tmp.wCurrCode,
				wAmount = tmp.wAmount,
				wAmount_ToNew = tmp.wAmount_ToNew,
				wCreditDay = tmp.wCreditDay,
				wPenaltyRate = tmp.wPenaltyRate,
				wRemark = tmp.wRemark,
				wGuarantorCodeIn = tmp.wGuarantorCodeIn,
				wChqCodeIn = tmp.wChqCodeIn,
				wStatus = tmp.wStatus,
				wLastSettleDate = tmp.wLastSettleDate,
				wTotSetAmt = tmp.wTotSetAmt,
				wReferRID = tmp.wReferRID,
				wLinkRefNo = tmp.wLinkRefNo,
				wPeriodCodeIn = tmp.wPeriodCodeIn,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt,
				wReturnType = tmp.wReturnType,
				wAuthBy = tmp.wAuthBy,
				wConditionType = tmp.wConditionType,
				wIsMthInterestIOU = tmp.wIsMthInterestIOU,
				wAgentCodeInFroze = tmp.wAgentCodeInFroze,
				wFrozeDt = tmp.wFrozeDt,
				wPenaltyRtnAmount = tmp.wPenaltyRtnAmount,
				wPenaltyRtnRid = tmp.wPenaltyRtnRid,
				wCustomerRid = tmp.wCustomerRid,
				wVoidRid = tmp.wVoidRid,
				wIsVoid = tmp.wIsVoid,
				wCageTotal = tmp.wCageTotal,
				wGroupTotal = tmp.wGroupTotal,
				wGroupAllTotal = tmp.wGroupAllTotal,
				wEliteCodeIn = tmp.wEliteCodeIn,
				wSettleCompNo = tmp.wSettleCompNo,
				wSPIOURefNo = tmp.wSPIOURefNo,
				wBadDebt = tmp.wBadDebt,
				wFxRate = tmp.wFxRate,
				wAmountHKD = tmp.wAmountHKD,
				wAmount_ToNewHKD = tmp.wAmount_ToNewHKD,
				wTotSetAmtHKD = tmp.wTotSetAmtHKD,
				wPenaltyRtnAmountHKD = tmp.wPenaltyRtnAmountHKD,
				wToken = tmp.wToken,
				wIOUContractNo = tmp.wIOUContractNo,
				wIOUContractNoAgentCodeIn = tmp.wIOUContractNoAgentCodeIn,
				wCashIOUContractNo = tmp.wCashIOUContractNo,
				wSettleInstantTranNo = tmp.wSettleInstantTranNo,
				wCheckOutDateTime = tmp.wCheckOutDateTime,
				wBPlayRefNo = tmp.wBPlayRefNo,
				wFBPlayRefNo = tmp.wFBPlayRefNo,
				--wSysRemark = tmp.wSysRemark ,
				wGuid = tmp.wGuid,
				wTelbSessionID = tmp.wTelbSessionID,
				wTelebetRid = tmp.wTelebetRid,
				wTelebetSessionID = tmp.wTelebetSessionID,
				wRollSource = tmp.wRollSource,
				wRateType = ISNULL(tmp.wRateType, 'D'),
				wHoldStoreRate = ISNULL(tmp.wHoldStoreRate, '0'),
				wMaxIOUHoldAmt = ISNULL(tmp.wMaxIOUHoldAmt, '0'),
				wCreditAgentCodeIn = ISNULL(tmp.wCreditAgentCodeIn, tmp.wAgentCodeIn),
				wSourceCurrCode = ISNULL(tmp.wSourceCurrCode, tmp.wCurrCode),
				wSourceFxRate = ISNULL(tmp.wSourceFxRate,1),
				wHoldYearMth = ISNULL(tmp.wHoldYearMth,'')
			FROM [dbo].[eIOUTran] ct
			INNER JOIN #sDataSet_SetIOUTran tmp
				ON ct.RowID = tmp.RowID;
		END;

		IF @pActionType = 'D'
		BEGIN
			--DELETE [dbo].[eIOUTran] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetIOUTran);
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
			-- Check 借單----------------------------------------------------------------------------------------------------------------------------------------
			IF (
					SELECT COUNT(*)
					FROM #sDataSet_SetIOUTran
					WHERE wTranType IN ('CIO', 'IO', 'SO','PO')
					) > 0
			BEGIN
				IF ((SELECT COUNT(1)
						FROM #sDataSet_SetIOUTran ds
						INNER JOIN dbo.eIOUTran iou
							ON ds.RowID = iou.RowID
						WHERE iou.wTotSetAmt <> 0
						) > 0)
				BEGIN
					SET @pErrCode = 10003007;
					SET @pErrMsg = N'借貸單已有還款記錄,不能刪除';

					RAISERROR (@pErrMsg,16,1);
				END;
			END;

			-- Check IsVoid---------------------------------------------------------------------------------------------------------------------------------------- 	
			IF ((SELECT COUNT(1)
				FROM #sDataSet_SetIOUTran ds
				INNER JOIN dbo.eIOUTran iou
					ON ds.RowID = iou.RowID
				WHERE ISNULL(iou.wIsVoid, 'N') != 'N'
				) > 0)
			BEGIN
				SET @pErrCode = 10003008;
				SET @pErrMsg = N'不能重覆刪除';

				RAISERROR (@pErrMsg,16,1);
			END;

			UPDATE ct
			SET wStatus = 'C',
				wIsVoid = tmp.wIsVoid,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = tmp.wUpdDt
			FROM [dbo].[eIOUTran] ct
			INNER JOIN #sDataSet_SetIOUTran tmp
				ON ct.RowID = tmp.RowID						

			-- fill back data when return marker----------------------------------------------------------------------------------------------------------------------------------------
			-- 還單補回資料
			-- Set RowID by Sequence
			UPDATE #sDataSet_SetIOUTran
			SET wVoidRid = RowId;

			SELECT @sRecCount = COUNT(*),
				@sRuningIndex = 1
			FROM #sDataSet_SetIOUTran;

			SET @sRuningIndex = 1;

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				EXEC spa.GetRowID @pMainCompNo,
					@sThisTableName,
					@sRowID OUTPUT;

				UPDATE #sDataSet_SetIOUTran
				SET RowID = @sRowID
				WHERE wRowNum = @sRuningIndex;

				SET @sRuningIndex = @sRuningIndex + 1;
			END;

			-- 還單------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
			IF (SELECT COUNT(*) FROM #sDataSet_SetIOUTran WHERE wTranType IN ('CIR', 'IR', 'SR','PR')) > 0
			BEGIN
				INSERT INTO eIOUTran (
					RowID,
					wCompNo,
					wCageCodeIn,
					wDate,
					wCurDateTime,
					wShift,
					wCounter,
					wTranType,
					wIOUType,
					wAgentCodeIn,
					wAgentCodeInRoll,
					wAgentStaff,
					wBorrower,
					wOrgDate,
					wRefNo,
					wCurrCode,
					wAmount,
					wAmount_ToNew,
					wCreditDay,
					wPenaltyRate,
					wRemark,
					wGuarantorCodeIn,
					wChqCodeIn,
					wStatus,
					wLastSettleDate,
					wTotSetAmt,
					wReferRID,
					wLinkRefNo,
					wPeriodCodeIn,
					wUpdBy,
					wUpdDt,
					wReturnType,
					wAuthBy,
					wConditionType,
					wIsMthInterestIOU,
					wAgentCodeInFroze,
					wFrozeDt,
					wPenaltyRtnAmount,
					wPenaltyRtnRid,
					wCustomerRid,
					wVoidRid,
					wIsVoid,
					wCageTotal,
					wGroupTotal,
					wGroupAllTotal,
					wEliteCodeIn,
					wSettleCompNo,
					wSPIOURefNo,
					wBadDebt,
					wFxRate,
					wAmountHKD,
					wAmount_ToNewHKD,
					wTotSetAmtHKD,
					wPenaltyRtnAmountHKD,
					wToken,
					wIOUContractNo,
					wIOUContractNoAgentCodeIn,
					wCashIOUContractNo,
					wSettleInstantTranNo,
					wCheckOutDateTime,
					wBPlayRefNo,
					wFBPlayRefNo,
					wTelbSessionID,
					wTelebetRid,
					wTelebetSessionID,
					wSysRemark,
					wGuid,
					wRollSource,
					wRateType,
					wHoldStoreRate,
					wMaxIOUHoldAmt,
					wCreditAgentCodeIn,
					wSourceCurrCode,
					wSourceFxRate,
					wHoldYearMth
					)
				SELECT RowID,
					wCompNo,
					wCageCodeIn,
					wDate,
					wCurDateTime,
					wShift,
					wCounter,
					wTranType,
					wIOUType,
					wAgentCodeIn,
					wAgentCodeInRoll,
					wAgentStaff,
					wBorrower,
					wOrgDate,
					wRefNo,
					wCurrCode,
					wAmount * - 1 AS wAmount,
					wAmount_ToNew,
					wCreditDay,
					wPenaltyRate,
					wRemark,
					wGuarantorCodeIn,
					wChqCodeIn,
					'C',
					wLastSettleDate,
					wTotSetAmt,
					wReferRID,
					wLinkRefNo,
					wPeriodCodeIn,
					wUpdBy,
					wUpdDt,
					wReturnType,
					wAuthBy,
					wConditionType,
					wIsMthInterestIOU,
					wAgentCodeInFroze,
					wFrozeDt,
					wPenaltyRtnAmount * - 1 AS wPenaltyRtnAmount,
					wPenaltyRtnRid,
					wCustomerRid,
					wVoidRid,
					'Y' AS wIsVoid,
					wCageTotal,
					wGroupTotal,
					wGroupAllTotal,
					wEliteCodeIn,
					wSettleCompNo,
					wSPIOURefNo,
					wBadDebt,
					wFxRate,
					wAmountHKD * - 1 AS wAmountHKD,
					wAmount_ToNewHKD,
					wTotSetAmtHKD,
					wPenaltyRtnAmountHKD * - 1 AS wPenaltyRtnAmountHKD,
					wToken,
					wIOUContractNo,
					wIOUContractNoAgentCodeIn,
					wCashIOUContractNo,
					wSettleInstantTranNo,
					wCurDateTime AS wCheckOutDateTime,
					wBPlayRefNo,
					wFBPlayRefNo,
					wTelbSessionID,
					wTelebetRid,
					wTelebetSessionID,
					wSysRemark,
					wGuid,
					wRollSource,
					ISNULL(wRateType, 'D'),
					ISNULL(wHoldStoreRate, '0'),
					ISNULL(wMaxIOUHoldAmt, '0'),
					ISNULL(wCreditAgentCodeIn, wAgentCodeIn),
					ISNULL(wSourceCurrCode,wCurrCode),
					ISNULL(wSourceFxRate, 1),
					ISNULL(wHoldYearMth,'')
				FROM #sDataSet_SetIOUTran;

				-->> Sync to Centroid                   			
				SELECT @sCentroidEndPoint = wValue
				FROM mSysTable
				WHERE wItemCode = 'CENTROID_WEBAPI_ENDPOINT'
					AND wType = 'SYS';

				IF ISNULL(@sCentroidEndPoint, '') <> ''
				BEGIN
					-- wAmount = 0 就唔洗 sync 喇, 例如只係還息----------------------------------------------------------------------------------------------------------------------------------------
					WHILE EXISTS (
							SELECT 1
							FROM #sDataSet_SetIOUTran
							WHERE wAmount != 0
								AND wRowNum = @sRunningIndexCentroid
							)
					BEGIN
						SELECT @sIOUTranRowID = RowID,
							@sApiName = CASE WHEN wTranType LIKE '%O' THEN 'V1/issue_marker' ELSE 'V1/settle_marker' END
						FROM #sDataSet_SetIOUTran
						WHERE wRowNum = @sRunningIndexCentroid

						--EXEC [spa].[WriteApiLog] @pCompNo = 0,
						--	@pApiName = @sApiName,
						--	@pQueryStr = @sCentroidEndPoint,
						--	@pPostData = 'IOU',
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
						--<< Sync to Centroid----------------------------------------------------------------------------------------------------------------------------------------
			END
			ELSE
			-- 借單----------------------------------------------------------------------------------------------------------------------------------------
			BEGIN

				INSERT INTO eIOUTran (
					RowID,
					wCompNo,
					wCageCodeIn,
					wDate,
					wCurDateTime,
					wShift,
					wCounter,
					wTranType,
					wIOUType,
					wAgentCodeIn,
					wAgentCodeInRoll,
					wAgentStaff,
					wBorrower,
					wOrgDate,
					wRefNo,
					wCurrCode,
					wAmount,
					wAmount_ToNew,
					wCreditDay,
					wPenaltyRate,
					wRemark,
					wGuarantorCodeIn,
					wChqCodeIn,
					wStatus,
					wLastSettleDate,
					wTotSetAmt,
					wReferRID,
					wLinkRefNo,
					wPeriodCodeIn,
					wUpdBy,
					wUpdDt,
					wReturnType,
					wAuthBy,
					wConditionType,
					wIsMthInterestIOU,
					wAgentCodeInFroze,
					wFrozeDt,
					wPenaltyRtnAmount,
					wPenaltyRtnRid,
					wCustomerRid,
					wVoidRid,
					wIsVoid,
					wCageTotal,
					wGroupTotal,
					wGroupAllTotal,
					wEliteCodeIn,
					wSettleCompNo,
					wSPIOURefNo,
					wBadDebt,
					wFxRate,
					wAmountHKD,
					wAmount_ToNewHKD,
					wTotSetAmtHKD,
					wPenaltyRtnAmountHKD,
					wToken,
					wIOUContractNo,
					wIOUContractNoAgentCodeIn,
					wCashIOUContractNo,
					wSettleInstantTranNo,
					wCheckOutDateTime,
					wBPlayRefNo,
					wFBPlayRefNo,
					wTelbSessionID,
					wTelebetRid,
					wTelebetSessionID,
					wSysRemark,
					wGuid,
					wRollSource,
					wRateType,
					wHoldStoreRate,
					wMaxIOUHoldAmt,
					wCreditAgentCodeIn,
					wSourceCurrCode,
					wSourceFxRate,
					wHoldYearMth
					)
				SELECT RowID,
					wCompNo,
					wCageCodeIn,
					wDate,
					wCurDateTime,
					wShift,
					wCounter,
					REPLACE(wTranType,'O','R') AS wTranType,
					wIOUType,
					wAgentCodeIn,
					wAgentCodeInRoll,
					wAgentStaff,
					wBorrower,
					wOrgDate,
					wRefNo,
					wCurrCode,
					wAmount,
					wAmount_ToNew,
					wCreditDay,
					wPenaltyRate,
					wRemark,
					wGuarantorCodeIn,
					wChqCodeIn,
					'C',
					wLastSettleDate,
					wTotSetAmt,
					wReferRID,
					wLinkRefNo,
					wPeriodCodeIn,
					wUpdBy,
					wUpdDt,
					wReturnType,
					wAuthBy,
					wConditionType,
					wIsMthInterestIOU,
					wAgentCodeInFroze,
					wFrozeDt,
					wPenaltyRtnAmount,
					wPenaltyRtnRid,
					wCustomerRid,
					wVoidRid,
					'Y' AS wIsVoid,
					wCageTotal,
					wGroupTotal,
					wGroupAllTotal,
					wEliteCodeIn,
					wSettleCompNo,
					wSPIOURefNo,
					wBadDebt,
					wFxRate,
					wAmountHKD,
					wAmount_ToNewHKD,
					wTotSetAmtHKD,
					wPenaltyRtnAmountHKD,
					wToken,
					wIOUContractNo,
					wIOUContractNoAgentCodeIn,
					wCashIOUContractNo,
					wSettleInstantTranNo,
					wCurDateTime AS wCheckOutDateTime,
					wBPlayRefNo,
					wFBPlayRefNo,
					wTelbSessionID,
					wTelebetRid,
					wTelebetSessionID,
					wSysRemark,
					wGuid,
					wRollSource,
					ISNULL(wRateType, 'D'),
					ISNULL(wHoldStoreRate, '0'),
					ISNULL(wMaxIOUHoldAmt, '0'),
					ISNULL(wCreditAgentCodeIn, wAgentCodeIn),
					ISNULL(wSourceCurrCode,wCurrCode),
					ISNULL(wSourceFxRate,1),
					ISNULL(wHoldYearMth,'')
				FROM #sDataSet_SetIOUTran;

				-->> Sync to Centroid----------------------------------------------------------------------------------------------------------------------------------------                   			
				SET @sPostData = ''

				SELECT @sPostData = COALESCE(CASE WHEN @sPostData = '' THEN CAST(RowID AS VARCHAR(15)) ELSE @sPostData + ',' + CAST(RowID AS VARCHAR(15)) END, '')
				FROM #sDataSet_SetIOUTran;

				SELECT @sCentroidEndPoint = wValue
				FROM mSysTable
				WHERE wItemCode = 'ENDPOINT_CENTROID'
					AND wType = 'WEB_API';

				IF ISNULL(@sCentroidEndPoint, '') <> ''
				BEGIN
					EXEC [spa].[WriteApiLog] @pCompNo = 0,
						@pApiName = 'V1/issue_marker',
						@pQueryStr = @sCentroidEndPoint,
						@pPostData = @sPostData,
						@pTranType = 'O',
						@pSrc = 'MARY',
						@pResponse = '',
						@pFailCnt = 0,
						@pReferRID = @sIOUTranRowID,
						@pStatus = 'O',
						@pActionDt = @sNow,
						@pType = 'SYNC',
						@pRtnCode = @pErrCode OUTPUT,
						@pErrMsg = @pErrMsg OUTPUT;
				END
				--<< Sync to Centroid----------------------------------------------------------------------------------------------------------------------------------------
			END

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
				FROM #sDataSet_SetIOUTran  ds
				INNER JOIN eIOUTranSource eits
				ON eits.wRefRID = ds.wVoidRid
				FOR XML RAW('Record'), ROOT('DataSet') )
			
			--PRINT CONVERT(NVARCHAR(MAX),@sVoidXMLStr_IOUSource)

			EXEC spa.SetIOUTranSource @sVoidXMLStr_IOUSource,'D',@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg OUTPUT

			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE IOU SOURCE ERROR', 16, 1);
			END

			-----------------------------------------------------------------------------------------------

			--Recal Settle--------------------------------------------------------------------------------------------------
			;WITH cteIOUR
			AS (
				SELECT iou.wRefNo,
					wLastSettleDate = MAX(CASE WHEN iou.wIsVoid = 'Y' THEN NULL ELSE iou.wCurDateTime END),
					wAmount = SUM(iou.wAmount),
					wAmountHKD = SUM(iou.wAmountHKD)
				FROM eIOUTran iou(NOLOCK)
				INNER JOIN #sDataSet_SetIOUTran tmp
					ON tmp.wRefNo = iou.wRefNo
				WHERE iou.wTranType IN ('CIR', 'IR', 'SR','PR')
				GROUP BY iou.wRefNo
				)
			UPDATE IOU
			SET IOU.wStatus = CASE WHEN IOU.wAmount = ISNULL(r.wAmount, 0) THEN 'C' ELSE 'O' END,
				IOU.wTotSetAmt = ISNULL(r.wAmount, 0),
				IOU.wTotSetAmtHKD = r.wAmount * IOU.wFxRate,
				IOU.wLastSettleDate = r.wLastSettleDate
			FROM eIOUTran IOU
			INNER JOIN #sDataSet_SetIOUTran Data
				ON Data.wRefNo = IOU.wRefNo
			LEFT JOIN cteIOUR r
				ON IOU.wRefNo = r.wRefNo
			WHERE IOU.wTranType IN ('CIO', 'IO', 'SO','PO');
				
			--------------------------------------------------------------------------------------------------
		END;

		--R#42350,OP#15488, IOU Running balance table，即是要記錄wAgentCodeIn在借單和還單的時候最高的累計借貸額 2018-01-11
		--因為暫時@pActionType = 'U'的時候不會改變金額，所以update部分不做處理
		IF @pActionType IN ('I','D')
		BEGIN
			DECLARE @sVoidXMLStr_IOUTranBal XML = '',
					@sTotIOUAmtHKD NUMERIC(18,4) = 0,
					@sAmountHKD NUMERIC(18,4) = 0,
					@sAgentCodeIn VARCHAR(14),
					@sCurDateTime DATETIME2(7)

			SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetIOUTran;
			SET @sRuningIndex = 1

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				SELECT @sAgentCodeIn = ds.wAgentCodeIn, @sCurDateTime = ds.wCurDateTime, 
					   @sAmountHKD = IIF(ds.wTranType IN ('CIO', 'IO', 'SO', 'PO'),ISNULL(ds.wAmountHKD,0),IIF(ds.wTranType IN ('CIR', 'IR', 'SR','PR'),ISNULL(ds.wAmountHKD,0) * (-1),0))
				FROM #sDataSet_SetIOUTran ds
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
				,'IOU' AS wIOUType 
				,ds.RowID AS wReferRid
				,ds.wTranType 
				,ds.wCurrCode 
				,ds.wAmount 
				,ds.wFxRate
				,@sTotIOUAmtHKD AS wTotIOUAmtHKD
				FROM #sDataSet_SetIOUTran ds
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
			--Tran Log----------------------------------------------------------------------------------------------------------------------------------------
			SELECT @sIOUTranXmlNew = (
					SELECT c.*
					FROM #sDataSet_SetIOUTran AS c
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);

			EXEC [spa].[ProcessTranLog] 'eIOUTran',
				NULL,
				@pActionType,
				@sIOUTranXmlNew,
				@sIOUTranXmlOrg,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT;

			-- QueProcs
			SELECT @sRecCount = COUNT(*)
			FROM #sDataSet_SetIOUTran;

			SET @sRuningIndex = 1;

			DECLARE @dSyncUrl AS NVARCHAR(3000);

			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				SET @dSyncUrl = NULL;

				SELECT @dAgentCodeIn = wAgentCodeIn,
					@dXmlRowId = RowID
				FROM #sDataSet_SetIOUTran
				WHERE wRowNum = @sRuningIndex;

				SELECT TOP 1 @dAgentLineGrp = wLineGrp
				FROM dbo.mAgent
				WHERE wAgentCodeIn = @dAgentCodeIn;

				SET @dAgentLineGrp = ISNULL(@dAgentLineGrp, '');

				SELECT @syncLineGrp = wNeedUpdate
				FROM @sCheckRowID
				WHERE wRowNum = @dXmlRowId;

				IF (
						@syncLineGrp = 'Y'
						OR @pActionType != 'U'
						)
				BEGIN
					SELECT TOP 1 @dSyncUrl = wValue
					FROM dbo.mSysTable
					WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;

					IF @dSyncUrl IS NOT NULL
					BEGIN
						SELECT @vXML = (
								SELECT @pMainCompNo AS pCompMainNo,
									'eIOUTran' AS pTableName,
									@dXmlRowId AS pRowId,
									-- Void 單 Sync俾人都係insert
									(CASE WHEN @pActionType = 'D' THEN 'I' ELSE @pActionType END) AS pActionType,
									@dAgentLineGrp AS pAgentLineGrp,
									'DEFAULT' AS pSyncType,
									0 AS pIsPostNow
								FOR XML RAW('Record'),
									ROOT('DataSet')
								);

						EXEC [spa].[SetQueProcs] 'SYOTHGRP',
							@vXML,
							@pErrCode OUTPUT,
							@pErrMsg OUTPUT;
					END;
				END;

				SET @sRuningIndex = @sRuningIndex + 1;
			END;

			IF @pErrCode <> 0
				RAISERROR (
						@pErrMsg,
						16,
						1
						);
		END;

		--Start Offline OA 20180316
		IF @pActionType = 'I' AND ((SELECT COUNT(1) FROM mIIS) > 0)
		BEGIN
		  DECLARE @sIsCompOnline CHAR(1),
				@sOARefNo VARCHAR(15),
				@sIOUTranOAXML XML;

		  SELECT @sRecCount = COUNT(*),
		  @sRuningIndex = 1
		  FROM #sDataSet_SetIOUTran;

		  CREATE TABLE #sIOUTranOA (
			 RowID BIGINT
			,wCompNo INT
			,wCurDateTime DATETIME2(7) 
			,wIOURID BIGINT
			,wIOURefNo VARCHAR(15) 
			,wOARefNo VARCHAR(15)
			,RecordState VARCHAR(1));

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 SET @sIsCompOnline = '';

			 SELECT @sIsCompOnline = wIsOnline,
			 @sCompNo = ds.wCompNo,
			 @sLocationGrp = mc.wLocationGrp
			 FROM dbo.mIIS mi
			 INNER JOIN dbo.mIISComp mic ON mi.RowID = mic.wRefRID
			 INNER JOIN #sDataSet_SetIOUTran ds ON mic.wCompNo = ds.wCompNo
			 INNER JOIN dbo.mCompany mc ON ds.wCompNo = mc.wCompNo
			 WHERE ds.wRowNum = @sRuningIndex;
			 
			 IF @sIsCompOnline = 'N'
			 BEGIN				
				EXEC spaGetAutoGenRefNo @sCompNo,
				    @sLocationGrp,
				    'OA',
				    @sOARefNo OUTPUT;
				
                    IF ( @sOARefNo IS NULL 
				     OR @sOARefNo = '' )
                        BEGIN
                            SET @pErrCode = 10003003;
                            SET @pErrMsg = 'OA Ref No cannot null or empty';

                            RAISERROR ('OA Ref No cannot null or empty', 16, 1);
                        END;

				INSERT INTO #sIOUTranOA
				        ( RowID ,
				          wCompNo ,
				          wCurDateTime ,
				          wIOURID ,
				          wIOURefNo ,
				          wOARefNo ,
				          RecordState
				        )
				SELECT 0,
					  ds.wCompNo,
					  ds.wUpdDt,
					  ds.RowID,
					  ds.wRefNo,
					  @sOARefNo,
					  'I'
				FROM #sDataSet_SetIOUTran ds
				WHERE ds.wRowNum = @sRuningIndex;
			 END;		

			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  SET @sIOUTranOAXML = (SELECT RowID ,
                                         wCompNo ,
                                         wCurDateTime ,
                                         wIOURID ,
                                         wIOURefNo ,
                                         wOARefNo ,
                                         RecordState 
							 FROM #sIOUTranOA
							 FOR XML RAW('Record'), ROOT('DataSet'));

		  EXEC spa.SetIOUTranOA @sIOUTranOAXML, @pMainCompNo, 0, @pErrCode OUTPUT, @pErrMsg OUTPUT;

		  IF @pErrCode <> 0
		  BEGIN
			 RAISERROR(@pErrMsg, @pErrCode, 1);
		  END;
		END;
		--End Offline OA 20180316
		;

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

			;WITH cteIOUTran AS(
				SELECT iou.wRefNo, iou.wAgentCodeIn, wOutstanding = (iou.wAmount - iou.wTotSetAmt)
				FROM #sDataSet_SetIOUTran tmp
				INNER JOIN RollsMary.dbo.eIOUTran iou WITH (NOLOCK) ON iou.wRefNo = tmp.wRefNo
				WHERE iou.wTranType IN ('CIO', 'IO', 'SO','PO') AND
					  (DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sCurDT) - ISNULL(iou.wCreditDay, 0) + 1) >= 100 --過期100天
			),cteAllCapitalTranFreezeDtl AS (
				SELECT wIOURefNo, wFreezeAmt, wSettleAmt, wFreezeAmtHKD, wSettleAmtHKD, wIOUAgentCodeIn FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (NOLOCK) 
				UNION ALL
				SELECT wIOURefNo, wFreezeAmt, wSettleAmt, wFreezeAmtHKD, wSettleAmtHKD, wIOUAgentCodeIn FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (NOLOCK) 
			),cteIOUFreeze AS (
				SELECT ctf.wIOURefNo, wFreezeAmt = SUM(ctf.wFreezeAmt - ctf.wSettleAmt)
				FROM cteAllCapitalTranFreezeDtl ctf 
				INNER JOIN cteIOUTran iou ON ctf.wIOUAgentCodeIn = iou.wAgentCodeIn
				WHERE ctf.wFreezeAmt != ctf.wSettleAmt 
				GROUP BY ctf.wIOURefNo
			)
			INSERT INTO #sIOUOverdue100DaysAgentList
			(
			    wAgentCodeIn
			)
			SELECT iou.wAgentCodeIn
			FROM cteIOUTran iou
			LEFT JOIN cteIOUFreeze cif ON cif.wIOURefNo = iou.wRefNo
			WHERE iou.wOutstanding - ISNULL(cif.wFreezeAmt,0) > 0 --欠M
			GROUP BY iou.wAgentCodeIn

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
						10 ,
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
			@sBaseJson NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
			@sIOUType VARCHAR(10) = '';
			SELECT @sRecCount = COUNT(*),
					   @sRuningIndex = 1
			FROM #sDataSet_SetIOUTran;

			

			WHILE @sRuningIndex <= @sRecCount
			BEGIN

				-- check if trantype ~ R
				IF (SELECT RIGHT(eit.wTranType, 1)  FROM #sDataSet_SetIOUTran eit WHERE wRowNum = @sRuningIndex ) = 'R'
				BEGIN

					SELECT @sQueRefNo = wRefNo,
					@sIOUType = wIOUType 
					FROM #sDataSet_SetIOUTran WHERE wRowNum = @sRuningIndex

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

					--SUNERP.spa.CheckCashLoanSolutionStatus 
					-- update CashLoanSolution
					-- insert eQueProcs only when the @sQueRefNo is related to a current solution and the current solution is not expired yet 
					IF (SELECT COUNT(*) FROM SUNERP.dbo.CashLoanSolution AS cls 
						WHERE cls.RefNo = @sQueRefNo AND cls.SolutionExpDate >= @sNowDate AND cls.RecStatus = 'A') > 0 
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
							'CHECK_CASH_LOAN_SOLUTION_STATUS',
							'SUNERP.spa.CheckCashLoanSolutionStatus',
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
			FROM #sDataSet_SetIOUTran;

			SELECT RowID = RowID
			FROM #sDataSet_SetIOUTran;
		END;
		ELSE
		BEGIN
			SELECT @pRtnRowID = RowID
			FROM #sDataSet_SetIOUTran;
		END;

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT;
		END;
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000);

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID);

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END;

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
		END;

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT;
	END CATCH;

	EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_SetIOUTran') IS NOT NULL
		DROP TABLE #sDataSet_SetIOUTran;
	IF OBJECT_ID('tempdb..#sIOUTranSource') IS NOT NULL
		DROP TABLE #sIOUTranSource
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
     IF OBJECT_ID('tempdb..#sIOUTranOA') IS NOT NULL
	     DROP TABLE #sIOUTranOA
	IF OBJECT_ID('tempdb..#sIOUOverdue100DaysAgentList') IS NOT NULL
	     DROP TABLE #sIOUOverdue100DaysAgentList
	IF OBJECT_ID('tempdb..#sIOUOverdue100Days_S01_AgentList') IS NOT NULL
	     DROP TABLE #sIOUOverdue100Days_S01_AgentList
END;







GO
