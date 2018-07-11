SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****129- eIOUTran ****/
	 CREATE PROCEDURE [test].[SetIOUTran_LMF]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1),		-- Y | N
	    @pRtnRowID		BIGINT = 0 OUTPUT,
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eIOUTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sGuid					VARCHAR(30) = '',

			@dXmlRowId BIGINT,
			@dAgentLineGrp AS varchar(10),
			@dAgentCodeIn AS varchar(14),
			@vXML XML,
			@syncLineGrp char(1),
			@sIOUTranXmlNew			XML, --TranLog
			@sIOUTranXmlOrg			XML --TranLog

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		DECLARE @sCheckRowID TABLE (
	    	wRowNum		BIGINT,
			wNeedUpdate char(1)
	    )

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
		
		UPDATE [test].[LMF] SET wA = '2' WHERE wRowID = 2

	    --  eIOUTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wDate date,wCurDateTime datetime2(7),
	                    wShift char(1),wCounter char(1),wTranType varchar(5),wIOUType varchar(10),wAgentCodeIn varchar(14),
	                    wAgentCodeInRoll varchar(14),wAgentStaff nvarchar(100),wBorrower nvarchar(100),wOrgDate datetime2(7),wRefNo varchar(15),
	                    wCurrCode varchar(3),wAmount numeric(18, 4),wAmount_ToNew numeric(18, 4),wCreditDay int,wPenaltyRate numeric(18, 4),
	                    wRemark nvarchar(1500),wGuarantorCodeIn varchar(14),wChqCodeIn varchar(14),wStatus char(1),wLastSettleDate date,
	                    wTotSetAmt numeric(18, 4),wReferRID varchar(15),wLinkRefNo varchar(15),wPeriodCodeIn varchar(14),wUpdBy bigint,
	                    wUpdDt datetime2(7),wReturnType varchar(10),wAuthBy bigint,wConditionType varchar(10),wIsMthInterestIOU varchar(1),
	                    wAgentCodeInFroze varchar(14),wFrozeDt datetime2(7),wPenaltyRtnAmount numeric(18, 4),wPenaltyRtnRid bigint,wCustomerRid bigint,
	                    wVoidRid bigint,wIsVoid char(1),wCageTotal numeric(18, 4),wGroupTotal numeric(18, 4),wGroupAllTotal numeric(18, 4),
	                    wEliteCodeIn varchar(14),wSettleCompNo int,wSPIOURefNo varchar(15),wBadDebt varchar(1),wFxRate numeric(12, 6),
	                    wAmountHKD numeric(18, 4),wAmount_ToNewHKD numeric(18, 4),wTotSetAmtHKD numeric(18, 4),wPenaltyRtnAmountHKD numeric(18, 4),wToken varchar(40),
	                    wIOUContractNo nvarchar(50),wIOUContractNoAgentCodeIn varchar(14),wCashIOUContractNo varchar(50),wSettleInstantTranNo varchar(14),wCheckOutDateTime datetime2(7),
	                    wBPlayRefNo varchar(20),wFBPlayRefNo varchar(20),wSysRemark nvarchar(1500),wGuid varchar(30),wTelbSessionID varchar(35),wIOUSource varchar(8)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @pActionType = 'I' BEGIN
				-- 修正Client 端 Date, Shift, Period 不正確問題
				UPDATE
                	ds
                SET
                	wCurDateTime = DATEADD(millisecond, ISNULL(ds.RowID,0), dbo.fnUTC8Now()),
                	wPeriodCodeIn = sp.wPeriodCodeIn,
                    wDate = cs.wDate,
                    wShift = cs.wShift
       			FROM
                	#sDataSet ds
                INNER JOIN
                	eCompShift cs (NOLOCK) ON ds.wCompNo = cs.wCompNo AND cs.wComplete = 0
                INNER JOIN
                	mSettlePeriod sp (NOLOCK) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate AND sp.wCompNo = ds.wCompNo
                WHERE
                	ds.wDate != cs.wDate OR ds.wShift != cs.wShift OR ds.wPeriodCodeIn != sp.wPeriodCodeIn

            END
            

	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

	        IF @pActionType = 'I' BEGIN

				-- Check wTotSettleAmt > wAmount 
				-- 檢查還款額是否大過借額
				IF((SELECT SUM(CASE WHEN Data.wAmount + IOU.wTotSetAmt > IOU.wAmount THEN 1 ELSE 0 END) FROM #sDataSet Data
				INNER JOIN eIOUTran IOU 
				ON Data.wRefNo = IOU.wRefNo
				AND IOU.wTranType IN ('CIO','IO','SO')) > 0)
				BEGIN
					DECLARE @sAmount NUMERIC(18,6)
					,@sTotSetAmt NUMERIC(18,6)
					,@sIOUAmount NUMERIC(18,6)
					
					SELECT @sAmount = Data.wAmount, @sTotSetAmt = IOU.wTotSetAmt, @sIOUAmount = IOU.wAmount FROM #sDataSet Data
					INNER JOIN eIOUTran IOU 
					ON Data.wRefNo = IOU.wRefNo
					AND IOU.wTranType IN ('CIO','IO','SO')					 
                
					SET @pErrCode = 998;
					--SET @pErrMsg = CONCAT('Settle Amount more than IOU Amount','  wAmount = ',@sAmount,'  TotSetAmt = ',@sTotSetAmt,'  IOUAmount = ',@sIOUAmount)
					SET @pErrMsg = CONCAT(N'還款金額大於倘欠金額','  wAmount = ',@sAmount,'  TotSetAmt = ',@sTotSetAmt,'  IOUAmount = ',@sIOUAmount)
					RAISERROR (@pErrMsg, 16, 1);
				END

				-- fill back data when return marker
				-- 還單補回資料
				IF (SELECT COUNT(*) FROM #sDataSet WHERE wTranType IN ('CIR','IR','SR')) > 0 BEGIN
					UPDATE Data SET
					Data.wConditionType = IOU.wConditionType 
					,Data.wGuarantorCodeIn = IOU.wGuarantorCodeIn
					,Data.wCreditDay = iou.wCreditDay
					,Data.wPenaltyRate = iou.wPenaltyRate
					,Data.wStatus = 'C'
					FROM #sDataSet Data 
					INNER JOIN eIOUTran IOU 
					ON Data.wRefNo = IOU.wRefNo 
					WHERE IOU.wTranType IN ('CIO','IO','SO')
				END 

				
				UPDATE [test].[LMF] SET wA = '1' WHERE wRowID = 2
				WAITFOR DELAY '00:00:20'


				-- fill refno for marker
				Declare @sRefNo AS VARCHAR(15) , @sCompNo AS INT, @sLocationGrp AS VARCHAR(15), @sConditionType AS varchar(10),
						@sCurrCode AS VARCHAR(3)
				SET @sRefNo = ''
				SET @sCompNo = -1
				SET @sLocationGrp = ''
				SET @sConditionType = ''


				IF (SELECT COUNT(*) FROM #sDataSet WHERE wTranType IN ('CIO','IO','SO')) > 0
				BEGIN

					SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet
					WHILE @sRuningIndex <= @sRecCount BEGIN

						IF (SELECT COUNT(*) FROM #sDataSet WHERE wRowNum = @sRuningIndex AND wTranType IN ('CIO','IO','SO')) > 0
						BEGIN

							SELECT @sLocationGrp = mc.wLocationGrp, @sCompNo = data.wCompNo, @sConditionType = data.wConditionType, @sCurrCode = data.wCurrCode
							FROM #sDataSet data
							INNER JOIN mCompany mc
							ON data.wCompNo = mc.wCompNo
							WHERE wRowNum = @sRuningIndex

							exec spaGetAutoGenRefNo @sCompNo,@sLocationGrp,'IOU',@sRefNo output

							if (@sRefNo is null or @sRefNo = '') begin
								SET @pErrCode = 7;
								SET @pErrMsg = 'Ref No cannot null or empty'
								RAISERROR ('Ref No cannot null or empty', 16, 1);
							end

							UPDATE #sDataSet SET wRefNo = @sRefNo +(CASE WHEN @sCurrCode = 'CNY' THEN 'R' ELSE '' END) + (CASE WHEN @sConditionType = '30DAY' THEN 'Z' ELSE '' END) 
							WHERE wRowNum = @sRuningIndex

						END

						SET @sRuningIndex = @sRuningIndex + 1;
					END

					SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet
					WHILE @sRuningIndex <= @sRecCount BEGIN
						if (select COUNT(*) from #sDataSet where wBPlayRefNo != '' and wRowNum = @sRuningIndex) > 0 
						BEGIN
							if (select COUNT(*) from #sDataSet Data 
								inner join eBPlayTran b 
									on Data.wBPlayRefNo = b.wRefNo and Data.wCurrCode = b.wCurrCode
								WHERE Data.wRowNum = @sRuningIndex) = 0 
							BEGIN
								select @sRefNo = wBPlayRefNo from #sDataSet data WHERE Data.wRowNum = @sRuningIndex

								SET @pErrCode = 7;
								--SET @pErrMsg = 'IOU CurrCode not match with BPlay ' + @sRefNo
								SET @pErrMsg = N'B數單貨幣與借貸單貨幣不符 ' + @sRefNo
								RAISERROR (@pErrMsg, 16, 1);
					
							END
						END

						SET @sRuningIndex = @sRuningIndex + 1;
					END
				END

				-- Return Penalty
				DECLARE 
                	@sXMLIOUPenalty				NVARCHAR(2000)
			    	,@sPenaltyRID				BIGINT = 0

				IF EXISTS(SELECT 1 FROM #sDataSet WHERE wPenaltyRtnAmount > 0) BEGIN
					SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet

					WHILE @sRuningIndex <= @sRecCount BEGIN
						IF EXISTS(SELECT 1 FROM #sDataSet WHERE wRowNum = @sRuningIndex AND wPenaltyRtnAmount > 0) BEGIN

							SELECT @sXMLIOUPenalty = '<DataSet><Record 
                        				RowID="0" wTranNo="0" 
										wCompNo="' + CAST(wCompNo AS VARCHAR(5)) + '" 
										wCageCodeIn="' + wCageCodeIn + '" 
										wDate="' + CONVERT(VARCHAR, wDate, 121) + '" 
										wShift="' + wShift + '" 
										wCurDateTime="' + CONVERT(VARCHAR, wCurDateTime, 21) + '" 
										wAgentCodeIn="' + wAgentCodeIn + '" 
										wCurrCode="' + wCurrCode + '" 
										wFxRate="' + CAST(wFxRate AS VARCHAR(22)) + '" 
										wOutAmt="' + CAST(wPenaltyRtnAmount AS VARCHAR(50)) + '"
										wOutAmtHKD="' + CAST(wPenaltyRtnAmountHKD AS VARCHAR(50)) + '"
										wPeriodCodeIn="' + wPeriodCodeIn + '" 
										wUpdBy="' + CAST(wUpdBy AS VARCHAR(50)) + '"
										wUpdDt="' + CONVERT(VARCHAR, wUpdDt, 121) + '" 
										wStatus="O" wActionType="ADJ" wSystem="" wInAmt="0" wSettleTranNo="" wTotSettleAmt="0"
										wBFRemain="0" wDisable_Permanent="0" wDisable_Current="0"
										wItemType="" wMType="' + wIOUType + '"  
										wRefNo="' + wRefNo + '"
										wSettleType="IOU"
									 />
								</DataSet>' ,
								@sGuid = wGuid
								FROM #sDataSet WHERE wRowNum = @sRuningIndex

							
		   					EXEC spa.eIOUPenaltyProcess @pMainCompNo, @sXMLIOUPenalty, 'A', 'Y', '','N',@sGuid, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sPenaltyRID OUTPUT

        					IF @pErrCode != 0 BEGIN
		    					SET @pErrCode = 7;
    	    					RAISERROR (@pErrCode, 11, 1);
	    					END
						END
						SET @sRuningIndex = @sRuningIndex + 1;
					END
				END

				-----------------------------------------------------------------------------------------------------

				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet
				SET @sRuningIndex = 1;
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END   
				
				UPDATE [test].[LMF] SET wA = '2' WHERE wRowID = 2

				-- MAIN Logic here, example here is inserting dataset to eIOUTran
				INSERT INTO 
					[dbo].[eIOUTran](RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
	                    wShift,wCounter,wTranType,wIOUType,wAgentCodeIn,
	                    wAgentCodeInRoll,wAgentStaff,wBorrower,wOrgDate,wRefNo,
	                    wCurrCode,wAmount,wAmount_ToNew,wCreditDay,wPenaltyRate,
	                    wRemark,wGuarantorCodeIn,wChqCodeIn,wStatus,wLastSettleDate,
	                    wTotSetAmt,wReferRID,wLinkRefNo,wPeriodCodeIn,wUpdBy,
	                    wUpdDt,wReturnType,wAuthBy,wConditionType,wIsMthInterestIOU,
	                    wAgentCodeInFroze,wFrozeDt,wPenaltyRtnAmount,wPenaltyRtnRid,wCustomerRid,
	                    wVoidRid,wIsVoid,wCageTotal,wGroupTotal,wGroupAllTotal,
	                    wEliteCodeIn,wSettleCompNo,wSPIOURefNo,wBadDebt,wFxRate,
	                    wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wPenaltyRtnAmountHKD,wToken,
	                    wIOUContractNo,wIOUContractNoAgentCodeIn,wCashIOUContractNo,wSettleInstantTranNo,wCheckOutDateTime,
	                    wBPlayRefNo,wFBPlayRefNo,wSysRemark,wGuid,wTelbSessionID,wIOUSource)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
	                    wShift,wCounter,wTranType,wIOUType,wAgentCodeIn,
	                    wAgentCodeInRoll,wAgentStaff,wBorrower,wOrgDate,wRefNo,
	                    wCurrCode,wAmount,wAmount_ToNew,wCreditDay,wPenaltyRate,
	                    wRemark,wGuarantorCodeIn,wChqCodeIn,wStatus,wLastSettleDate,
	                    wTotSetAmt,wReferRID,wLinkRefNo,wPeriodCodeIn,wUpdBy,
	                    wUpdDt,wReturnType,wAuthBy,wConditionType,wIsMthInterestIOU,
	                    wAgentCodeInFroze,wFrozeDt,wPenaltyRtnAmount,wPenaltyRtnRid,wCustomerRid,
	                    wVoidRid,wIsVoid,wCageTotal,wGroupTotal,wGroupAllTotal,
	                    wEliteCodeIn,wSettleCompNo,wSPIOURefNo,wBadDebt,wFxRate,
	                    wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wPenaltyRtnAmountHKD,wToken,
	                    wIOUContractNo,wIOUContractNoAgentCodeIn,wCashIOUContractNo,wSettleInstantTranNo,wCheckOutDateTime,
	                    wBPlayRefNo,wFBPlayRefNo,wSysRemark,wGuid,wTelbSessionID,wIOUSource
				FROM
					#sDataSet
                    
				-- fill back data when return marker
				-- 還單更新 借單
				IF EXISTS(SELECT 1 FROM #sDataSet WHERE wTranType IN ('CIR','IR','SR')) BEGIN					
                    ;WITH cteIOUR AS (
                    	SELECT 
                        	iou.wRefNo, 
                            wLastSettleDate = MAX(CASE WHEN iou.wIsVoid = 'Y' THEN NULL ELSE iou.wCurDateTime END), 
                            wAmount = SUM(iou.wAmount), 
                            wAmountHKD = SUM(iou.wAmountHKD)
                        FROM 
                        	eIOUTran iou (NOLOCK) 
                        INNER JOIN
                        	#sDataSet tmp ON tmp.wRefNo = iou.wRefNo 
                        WHERE 
                        	iou.wTranType IN ('CIR','IR','SR')
                        GROUP BY 
                        	iou.wRefNo
                    )
                    
					UPDATE IOU SET
					IOU.wStatus = CASE WHEN IOU.wAmount = ISNULL(r.wAmount, 0) THEN 'C' ELSE 'O' END
					,IOU.wTotSetAmt = ISNULL(r.wAmount, 0)
					,IOU.wTotSetAmtHKD = ISNULL(r.wAmountHKD, 0)
                    ,IOU.wLastSettleDate = r.wLastSettleDate
					FROM eIOUTran IOU 
					INNER JOIN #sDataSet Data ON Data.wRefNo = IOU.wRefNo 
                    LEFT JOIN
                    	cteIOUR r ON iou.wRefNo = r.wRefNo
					WHERE IOU.wTranType IN ('CIO','IO','SO')
				END  
	        END
	        ELSE IF @pActionType = 'U' BEGIN

				IF (SELECT COUNT(*) FROM #sDataSet WHERE wTranType IN ('CIO','IO','SO')) > 0
				BEGIN
					SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet
					WHILE @sRuningIndex <= @sRecCount BEGIN
						if (select COUNT(*) from #sDataSet where wBPlayRefNo != '' and wRowNum = @sRuningIndex) > 0 
						BEGIN
							if (select COUNT(*) from #sDataSet Data 
								inner join eBPlayTran b 
									on Data.wBPlayRefNo = b.wRefNo and Data.wCurrCode = b.wCurrCode
								WHERE Data.wRowNum = @sRuningIndex) = 0 
							BEGIN
								select @sRefNo = wBPlayRefNo from #sDataSet data WHERE Data.wRowNum = @sRuningIndex

								SET @pErrCode = 7;
								SET @pErrMsg = 'IOU CurrCode not match with BPlay ' + @sRefNo
								RAISERROR (@pErrMsg, 16, 1);
					
							END
						END

						SET @sRuningIndex = @sRuningIndex + 1;
					END
				END

				insert into @sCheckRowID
				select 
					tmp.RowID as wRowNum,
					case when wLineGrp = 'V' and ct.wAmount = tmp.wAmount and ct.wTranType = tmp.wTranType then 'N' else 'Y' end as wNeedUpdate
				from [dbo].[eIOUTran] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
				inner join mAgent ma
					on ma.wAgentCodeIn = ct.wAgentCodeIn

				--Get Orig Data for TranLog
				SELECT @sIOUTranXmlOrg = 
				 (SELECT c.*
					FROM [dbo].[eIOUTran] c   INNER JOIN
	            		#sDataSet tmp ON c.RowID = tmp.RowID
						FOR XML RAW('Record'), ROOT('DataSet'));

	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUTran','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wDate = tmp.wDate,wCurDateTime = tmp.wCurDateTime,wShift = tmp.wShift,
	                    wCounter = tmp.wCounter,wTranType = tmp.wTranType,wIOUType = tmp.wIOUType,wAgentCodeIn = tmp.wAgentCodeIn,wAgentCodeInRoll = tmp.wAgentCodeInRoll,
	                    wAgentStaff = tmp.wAgentStaff,wBorrower = tmp.wBorrower,wOrgDate = tmp.wOrgDate,wRefNo = tmp.wRefNo,wCurrCode = tmp.wCurrCode,
	                    wAmount = tmp.wAmount,wAmount_ToNew = tmp.wAmount_ToNew,wCreditDay = tmp.wCreditDay,wPenaltyRate = tmp.wPenaltyRate,wRemark = tmp.wRemark,
	                    wGuarantorCodeIn = tmp.wGuarantorCodeIn,wChqCodeIn = tmp.wChqCodeIn,wStatus = tmp.wStatus,wLastSettleDate = tmp.wLastSettleDate,wTotSetAmt = tmp.wTotSetAmt,
	                    wReferRID = tmp.wReferRID,wLinkRefNo = tmp.wLinkRefNo,wPeriodCodeIn = tmp.wPeriodCodeIn,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
	                    wReturnType = tmp.wReturnType,wAuthBy = tmp.wAuthBy,wConditionType = tmp.wConditionType,wIsMthInterestIOU = tmp.wIsMthInterestIOU,wAgentCodeInFroze = tmp.wAgentCodeInFroze,
	                    wFrozeDt = tmp.wFrozeDt,wPenaltyRtnAmount = tmp.wPenaltyRtnAmount,wPenaltyRtnRid = tmp.wPenaltyRtnRid,wCustomerRid = tmp.wCustomerRid,wVoidRid = tmp.wVoidRid,
	                    wIsVoid = tmp.wIsVoid,wCageTotal = tmp.wCageTotal,wGroupTotal = tmp.wGroupTotal,wGroupAllTotal = tmp.wGroupAllTotal,wEliteCodeIn = tmp.wEliteCodeIn,
	                    wSettleCompNo = tmp.wSettleCompNo,wSPIOURefNo = tmp.wSPIOURefNo,wBadDebt = tmp.wBadDebt,wFxRate = tmp.wFxRate,wAmountHKD = tmp.wAmountHKD,
	                    wAmount_ToNewHKD = tmp.wAmount_ToNewHKD,wTotSetAmtHKD = tmp.wTotSetAmtHKD,wPenaltyRtnAmountHKD = tmp.wPenaltyRtnAmountHKD,wToken = tmp.wToken,wIOUContractNo = tmp.wIOUContractNo,
	                    wIOUContractNoAgentCodeIn = tmp.wIOUContractNoAgentCodeIn,wCashIOUContractNo = tmp.wCashIOUContractNo,wSettleInstantTranNo = tmp.wSettleInstantTranNo,wCheckOutDateTime = tmp.wCheckOutDateTime,wBPlayRefNo = tmp.wBPlayRefNo,
	                    wFBPlayRefNo = tmp.wFBPlayRefNo, wSysRemark = tmp.wSysRemark, wGuid = tmp.wGuid, wTelbSessionID = tmp.wTelbSessionID
	            FROM
	            	[dbo].[eIOUTran] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END

			IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eIOUTran] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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


				-- fill back data when return marker
				-- 還單補回資料

				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				-- 還單
				IF (SELECT COUNT(*) FROM #sDataSet WHERE wTranType IN ('CIR','IR','SR')) > 0
				BEGIN
					UPDATE IOU SET
					IOU.wStatus = CASE WHEN IOU.wTotSetAmt - Data.wAmount = IOU.wAmount THEN 'C' ELSE 'O' END
					,IOU.wTotSetAmt = IOU.wTotSetAmt - Data.wAmount 
					,IOU.wTotSetAmtHKD = IOU.wTotSetAmtHKD - Data.wAmountHKD 
					FROM eIOUTran IOU 
					INNER JOIN #sDataSet Data 
					ON Data.wRefNo = IOU.wRefNo 
					WHERE IOU.wTranType IN ('CIO','IO','SO')

					INSERT INTO eIOUTran
						(RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wCounter,wTranType,wIOUType,wAgentCodeIn,wAgentCodeInRoll,wAgentStaff
						,wBorrower,wOrgDate,wRefNo,wCurrCode, wAmount,wAmount_ToNew,wCreditDay,wPenaltyRate,wRemark,wGuarantorCodeIn
						,wChqCodeIn,wStatus,wLastSettleDate,wTotSetAmt,wReferRID,wLinkRefNo,wPeriodCodeIn,wUpdBy,wUpdDt
						,wReturnType,wAuthBy,wConditionType,wIsMthInterestIOU,wAgentCodeInFroze,wFrozeDt, wPenaltyRtnAmount,wPenaltyRtnRid
						,wCustomerRid,wVoidRid,wIsVoid,wCageTotal,wGroupTotal,wGroupAllTotal,wEliteCodeIn,wSettleCompNo,wSPIOURefNo,wBadDebt
						,wFxRate, wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD, wPenaltyRtnAmountHKD,wToken,wIOUContractNo,wIOUContractNoAgentCodeIn
						,wCashIOUContractNo,wSettleInstantTranNo,wCheckOutDateTime,wBPlayRefNo,wFBPlayRefNo,wTelbSessionID,wSysRemark,wGuid,wIOUSource)
					SELECT @sRowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wCounter,wTranType,wIOUType,wAgentCodeIn,wAgentCodeInRoll,wAgentStaff
						,wBorrower,wOrgDate,wRefNo,wCurrCode,wAmount * -1 AS wAmount,wAmount_ToNew,wCreditDay,wPenaltyRate,wRemark,wGuarantorCodeIn
						,wChqCodeIn,wStatus,wLastSettleDate,wTotSetAmt,wReferRID,wLinkRefNo,wPeriodCodeIn,wUpdBy,wUpdDt
						,wReturnType,wAuthBy,wConditionType,wIsMthInterestIOU,wAgentCodeInFroze,wFrozeDt,wPenaltyRtnAmount * -1 AS wPenaltyRtnAmount,wPenaltyRtnRid
						,wCustomerRid,RowID AS wVoidRid,'Y' AS wIsVoid,wCageTotal,wGroupTotal,wGroupAllTotal,wEliteCodeIn,wSettleCompNo,wSPIOURefNo,wBadDebt
						,wFxRate,wAmountHKD * -1 AS wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wPenaltyRtnAmountHKD * -1 AS wPenaltyRtnAmountHKD,wToken,wIOUContractNo,wIOUContractNoAgentCodeIn
						,wCashIOUContractNo,wSettleInstantTranNo,wCheckOutDateTime,wBPlayRefNo,wFBPlayRefNo,wTelbSessionID,wSysRemark,wGuid,wIOUSource 
						FROM #sDataSet 

				END 
				-- 借單
				ELSE
				BEGIN

					INSERT INTO eIOUTran
						(RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wCounter,wTranType,wIOUType,wAgentCodeIn,wAgentCodeInRoll,wAgentStaff
						,wBorrower,wOrgDate,wRefNo,wCurrCode, wAmount,wAmount_ToNew,wCreditDay,wPenaltyRate,wRemark,wGuarantorCodeIn
						,wChqCodeIn,wStatus,wLastSettleDate,wTotSetAmt,wReferRID,wLinkRefNo,wPeriodCodeIn,wUpdBy,wUpdDt
						,wReturnType,wAuthBy,wConditionType,wIsMthInterestIOU,wAgentCodeInFroze,wFrozeDt, wPenaltyRtnAmount,wPenaltyRtnRid
						,wCustomerRid,wVoidRid,wIsVoid,wCageTotal,wGroupTotal,wGroupAllTotal,wEliteCodeIn,wSettleCompNo,wSPIOURefNo,wBadDebt
						,wFxRate, wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD, wPenaltyRtnAmountHKD,wToken,wIOUContractNo,wIOUContractNoAgentCodeIn
						,wCashIOUContractNo,wSettleInstantTranNo,wCheckOutDateTime,wBPlayRefNo,wFBPlayRefNo,wTelbSessionID,wSysRemark,wGuid,wIOUSource)
					SELECT @sRowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wCounter,wTranType,wIOUType,wAgentCodeIn,wAgentCodeInRoll,wAgentStaff
						,wBorrower,wOrgDate,wRefNo,wCurrCode,wAmount,wAmount_ToNew,wCreditDay,wPenaltyRate,wRemark,wGuarantorCodeIn
						,wChqCodeIn,wStatus,wLastSettleDate,wTotSetAmt,wReferRID,wLinkRefNo,wPeriodCodeIn,wUpdBy,wUpdDt
						,wReturnType,wAuthBy,wConditionType,wIsMthInterestIOU,wAgentCodeInFroze,wFrozeDt,wPenaltyRtnAmount,wPenaltyRtnRid
						,wCustomerRid,RowID AS wVoidRid,'Y' AS wIsVoid,wCageTotal,wGroupTotal,wGroupAllTotal,wEliteCodeIn,wSettleCompNo,wSPIOURefNo,wBadDebt
						,wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wPenaltyRtnAmountHKD,wToken,wIOUContractNo,wIOUContractNoAgentCodeIn
						,wCashIOUContractNo,wSettleInstantTranNo,wCheckOutDateTime,wBPlayRefNo,wFBPlayRefNo,wTelbSessionID,wSysRemark,wGuid,wIOUSource 
						FROM #sDataSet

				END


				UPDATE 
					ct
	            SET
	                wStatus = 'C', wIsVoid = tmp.wIsVoid, wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt
	            FROM
	            	[dbo].[eIOUTran] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID


				--SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END

			IF @pActionType IN('I','U','D') BEGIN			
				--Tran Log
				SELECT @sIOUTranXmlNew =
					(SELECT c.*
						FROM #sDataSet AS c 						
						FOR XML RAW('Record'), ROOT('DataSet'));

				--EXEC [spa].[ProcessTranLog] 'eIOUTran', NULL, @pActionType, @sIOUTranXmlNew, @sIOUTranXmlOrg, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				
				-- QueProcs
				
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);
				WHILE @sRuningIndex <= @sRecCount BEGIN
				    SET @dSyncUrl = NULL;
					
					SELECT @dAgentCodeIn = wAgentCodeIn,@dXmlRowId=RowID FROM #sDataSet WHERE wRowNum=@sRuningIndex;
					SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
					SET @dAgentLineGrp  = ISNULL(@dAgentLineGrp, '');
					Select @syncLineGrp = wNeedUpdate From @sCheckRowID where wRowNum=@dXmlRowId;

					if (@syncLineGrp = 'Y' or @pActionType != 'U')
					begin
						SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
						IF @dSyncUrl IS NOT NULL
						BEGIN
							SELECT @vXML=
									(SELECT @pMainCompNo		AS pCompMainNo,
											'eIOUTran'			AS pTableName,
											@dXmlRowId			AS pRowId,
                                            -- Void 單 Sync俾人都係insert
											(CASE WHEN @pActionType = 'D' THEN 'I' ELSE @pActionType END) AS pActionType,
											@dAgentLineGrp		AS pAgentLineGrp,
											'DEFAULT'			AS pSyncType,
											0					AS pIsPostNow
									FOR XML RAW('Record'), ROOT('DataSet'))

							EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
						END
					end

					SET @sRuningIndex = @sRuningIndex + 1;
				END
				IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			END

			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet

				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet
			END
			ELSE
			BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet
			END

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
