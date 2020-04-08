SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCreditTran]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnTable		CHAR(1),		-- Y | N
	@pRtnRowID		BIGINT = 0 OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
	--2019-12-06 OP#32175, OP#34846 Fix Call spa.SetProcessAgentProfileCreditSet時CreditActionAmt ,CreditAmt為null問題
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eCreditTran', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sBaseJson				NVARCHAR(MAX),
		@sProcessJson			NVARCHAR(MAX)

	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	Create table #sAgentSet
	(
		wAgentCodeIn varchar(14)
	);

	CREATE TABLE #SetCreditTran_AgentProfileConditionSet(
		RowID BIGINT, 
		AgentCodeIn VARCHAR(14), 
		ProfileTranType VARCHAR(5), 
		IsDefaultSetting VARCHAR(1), 
		IsBeforeMarkerNotify VARCHAR(1), 
		IsHoldCredit VARCHAR(1), 
		MarkerReturnDay INT, 
		IsMappingAssistantContact VARCHAR(1), 
		IsChipIOrCashNotify VARCHAR(1), 
		IsReceiveCashCheckInSMS VARCHAR(1), 
		IsReceivePromoSMS VARCHAR(1), 
		RecStatus CHAR(1), 
		UpdBy BIGINT, 
		RecordState VARCHAR(1)
	)

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = 'OK';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCreditTran
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSet_SetCreditTran
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wAgentCodeIn varchar(14),
	                wType varchar(10),wCreditDay int,wCreditAmt numeric(18, 4),wCapitalAmt numeric(18, 4),wMthInterestAmt numeric(18, 4),
	                wPercent numeric(18, 4),wGuarantorCodeIn varchar(14),wCreateDate date,wRemark nvarchar(500),wUpdBy bigint,
	                wUpdDt datetime2(7),wCreditCapitalAmt numeric(18, 4),wStatus char(1),wURemark varchar(20),wMasterCasinoCreditAmt numeric(18, 4),
	                wCashLoanAmt numeric(18, 4),wCreditAmtYellow numeric(18, 4),wCreditAmtForeign numeric(18, 4),wCreditYellow_Type varchar(2),wCreditForeign_Type varchar(2),
	                wCreditAmtDiff numeric(18, 4),wCapitalAmtDiff numeric(18, 4),wMthInterestAmtDiff numeric(18, 4),wCreditCapitalAmtDiff numeric(18, 4),wMasterCasinoCreditAmtDiff numeric(18, 4),
	                wCashLoanAmtDiff numeric(18, 4),wCreditAmtYellowDiff numeric(18, 4),wCreditAmtForeignDiff numeric(18, 4),wURemarkDiff varchar(20),wCreditYellow_TypeDiff varchar(2),
	                wCreditForeign_TypeDiff varchar(2),wIOUContractNo nvarchar(50),wAuthBy bigint,wLocationGrp varchar(15),wCurrCode varchar(3),
	                wExpiryDateTime datetime2(7),wForeignCapitalAmt numeric(18, 4),wForeignCapitalAmtDiff numeric(18, 4),wFxRate numeric(12, 6),wShareDate DATE, wCreditExpiryDate DATE,
					wPresetRID BIGINT, wPresetEndRID BIGINT, wExtGrpCreditAmt numeric(18, 4),wExtGrpCreditAmtDiff NUMERIC(18, 4), wCentralCreditUpdBy BIGINT, wCentralCreditUpdDt datetime2(7), wCreditPresetAmt NUMERIC(18,4),
					wPokerCreditAmt numeric(18, 4), wPokerCreditAmtDiff numeric(18, 4), wPokerPropsCreditAmt numeric(18, 4),wPokerProsCreditAmtDiff numeric(18, 4),wPokerPropsUnlimit CHAR(1),
					wIsSyncAgentProfileConditionSet VARCHAR(1) --wIsSyncAgentProfileConditionSet因為eCreditTran存在多種貨幣的原因，當是不停M的時候會出現來回同步的問題，所以加這個字段
	)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		DECLARE @cRowNum bigint,@cCapitalAmt numeric(18, 4),@cAgentCodeIn varchar(14),@cCurrCode varchar(3), @lastCapitalAmt decimal  = -1, @pHasCapital bit,
				@dRowId bigint,@dCapitalAmt numeric(18, 4),@rtnRowId bigint,@sCreditTranXml	XML,@cCreditCapitalAmt NUMERIC(18,4), @cIsSyncAgentProfileConditionSet VARCHAR(1);

	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

	    DECLARE cur1 CURSOR LOCAL FOR
		SELECT wRowNum,wAgentCodeIn,wCurrCode,wCapitalAmt,wCreditCapitalAmt,wIsSyncAgentProfileConditionSet
		FROM #sDataSet_SetCreditTran
		OPEN cur1
		FETCH NEXT FROM cur1 INTO @cRowNum,@cAgentCodeIn,@cCurrCode,@cCapitalAmt,@cCreditCapitalAmt,@cIsSyncAgentProfileConditionSet
		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetCreditTran SET RowID = 0 WHERE wRowNum = @cRowNum;
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				UPDATE #sDataSet_SetCreditTran SET RowID = @sRowID WHERE wRowNum = @cRowNum

				IF (SELECT COUNT(*) FROM eCreditTran WHERE wAgentCodeIn = @cAgentCodeIn) > 0
				BEGIN
					DECLARE cur2 CURSOR LOCAL FOR
					SELECT 
						RowID,wCapitalAmt
					FROM eCreditTran
					WHERE wAgentCodeIn = @cAgentCodeIn AND wStatus != 'C' AND wCurrCode = @cCurrCode 
					ORDER BY wUpdDt;
					OPEN cur2
					FETCH NEXT FROM cur2 INTO @dRowId,@dCapitalAmt
					WHILE @@FETCH_STATUS = 0
					BEGIN
						--SELECT @sCreditTranXml = (
						--	SELECT 
						--		[RowID],[wCompNo],[wCageCodeIn],[wCurDateTime],[wAgentCodeIn],[wType],[wCreditDay],[wCreditAmt],[wCapitalAmt],[wMthInterestAmt],[wPercent],[wGuarantorCodeIn]
						--	  ,[wCreateDate],[wRemark],[wUpdBy],[wUpdDt],[wCreditCapitalAmt]
						--	  ,'C' AS wStatus
						--	  ,[wURemark],[wMasterCasinoCreditAmt],[wCashLoanAmt],[wCreditAmtYellow],[wCreditAmtForeign],[wCreditYellow_Type],[wCreditForeign_Type],[wCreditAmtDiff],[wCapitalAmtDiff]
						--	  ,[wMthInterestAmtDiff],[wCreditCapitalAmtDiff],[wMasterCasinoCreditAmtDiff],[wCashLoanAmtDiff],[wCreditAmtYellowDiff],[wCreditAmtForeignDiff],[wURemarkDiff]
						--	  ,[wCreditYellow_TypeDiff],[wCreditForeign_TypeDiff],[wIOUContractNo],[wAuthBy],[wLocationGrp],[wCurrCode],[wExpiryDateTime],[wForeignCapitalAmt],[wForeignCapitalAmtDiff],[wFxRate] 
						--	FROM eCreditTran WHERE RowID = @dRowId FOR XML RAW('Record'), ROOT('DataSet')
						--)
						UPDATE eCreditTran SET
							wStatus = 'C'
						WHERE RowID = @dRowId;

						--SP 不能同時使用#sDataSet_SetCreditTran
						--INSERT INTO @sReturnRowID
						--EXEC [spa].[SetCreditTran] @sCreditTranXml,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;

						SET @pHasCapital = CASE WHEN @dCapitalAmt > 0 THEN 1 ELSE 0 END;
						EXEC spa.UpdateAgentLevelWhenCreditCapitalChange @cAgentCodeIn,@pHasCapital

						SET @lastCapitalAmt = @dCapitalAmt 

						FETCH NEXT FROM cur2 INTO @dRowId,@dCapitalAmt
					END
					CLOSE cur2
					DEALLOCATE cur2

				END	     
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn,
						wType,wCreditDay,wCreditAmt,wCapitalAmt,wMthInterestAmt,
						wPercent,wGuarantorCodeIn,wCreateDate,wRemark,wUpdBy,
						wUpdDt,wCreditCapitalAmt,wStatus,wURemark,wMasterCasinoCreditAmt,
						wCashLoanAmt,wCreditAmtYellow,wCreditAmtForeign,wCreditYellow_Type,wCreditForeign_Type,
						wCreditAmtDiff,wCapitalAmtDiff,wMthInterestAmtDiff,wCreditCapitalAmtDiff,wMasterCasinoCreditAmtDiff,
						wCashLoanAmtDiff,wCreditAmtYellowDiff,wCreditAmtForeignDiff,wURemarkDiff,wCreditYellow_TypeDiff,
						wCreditForeign_TypeDiff,wIOUContractNo,wAuthBy,wLocationGrp,wCurrCode,
						wExpiryDateTime,wForeignCapitalAmt,wForeignCapitalAmtDiff,wFxRate,wShareDate,wCreditExpiryDate,ISNULL(wExtGrpCreditAmt, 0), ISNULL(wExtGrpCreditAmtDiff, 0),
						wCentralCreditUpdBy, wCentralCreditUpdDt, ISNULL(wCreditPresetAmt, 0),ISNULL(wPokerCreditAmt,0),ISNULL(wPokerCreditAmtDiff,0),
						ISNULL(wPokerPropsCreditAmt,0),ISNULL(wPokerProsCreditAmtDiff,0),wPokerPropsUnlimit
				FROM
					#sDataSet_SetCreditTran
				WHERE wRowNum = @cRowNum;
				-- MAIN Logic here, example here is inserting dataset to eCreditTran
				INSERT INTO 
					[dbo].[eCreditTran](RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn,
						wType,wCreditDay,wCreditAmt,wCapitalAmt,wMthInterestAmt,
						wPercent,wGuarantorCodeIn,wCreateDate,wRemark,wUpdBy,
						wUpdDt,wCreditCapitalAmt,wStatus,wURemark,wMasterCasinoCreditAmt,
						wCashLoanAmt,wCreditAmtYellow,wCreditAmtForeign,wCreditYellow_Type,wCreditForeign_Type,
						wCreditAmtDiff,wCapitalAmtDiff,wMthInterestAmtDiff,wCreditCapitalAmtDiff,wMasterCasinoCreditAmtDiff,
						wCashLoanAmtDiff,wCreditAmtYellowDiff,wCreditAmtForeignDiff,wURemarkDiff,wCreditYellow_TypeDiff,
						wCreditForeign_TypeDiff,wIOUContractNo,wAuthBy,wLocationGrp,wCurrCode,
						wExpiryDateTime,wForeignCapitalAmt,wForeignCapitalAmtDiff,wFxRate,wShareDate,wCreditExpiryDate,wExtGrpCreditAmt,wExtGrpCreditAmtDiff, wCentralCreditUpdBy, wCentralCreditUpdDt, wCreditPresetAmt,
						wPokerCreditAmt, wPokerCreditAmtDiff,wPokerPropsCreditAmt,wPokerProsCreditAmtDiff,wPokerPropsUnlimit)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn,
						wType,wCreditDay,wCreditAmt,wCapitalAmt,wMthInterestAmt,
						wPercent,wGuarantorCodeIn,wCreateDate,wRemark,wUpdBy,
						wUpdDt,wCreditCapitalAmt,wStatus,wURemark,wMasterCasinoCreditAmt,
						wCashLoanAmt,wCreditAmtYellow,wCreditAmtForeign,wCreditYellow_Type,wCreditForeign_Type,
						wCreditAmtDiff,wCapitalAmtDiff,wMthInterestAmtDiff,wCreditCapitalAmtDiff,wMasterCasinoCreditAmtDiff,
						wCashLoanAmtDiff,wCreditAmtYellowDiff,wCreditAmtForeignDiff,wURemarkDiff,wCreditYellow_TypeDiff,
						wCreditForeign_TypeDiff,wIOUContractNo,wAuthBy,wLocationGrp,wCurrCode,
						wExpiryDateTime,wForeignCapitalAmt,wForeignCapitalAmtDiff,wFxRate,wShareDate,wCreditExpiryDate,ISNULL(wExtGrpCreditAmt, 0), ISNULL(wExtGrpCreditAmtDiff, 0),
						wCentralCreditUpdBy, wCentralCreditUpdDt, ISNULL(wCreditPresetAmt, 0),ISNULL(wPokerCreditAmt,0),ISNULL(wPokerCreditAmtDiff,0),
						ISNULL(wPokerPropsCreditAmt,0),ISNULL(wPokerProsCreditAmtDiff,0),wPokerPropsUnlimit
				FROM
					#sDataSet_SetCreditTran
				WHERE wRowNum = @cRowNum;

				SET @pHasCapital = CASE WHEN @cCapitalAmt > 0 THEN 1 ELSE 0 END;
				EXEC spa.UpdateAgentLevelWhenCreditCapitalChange @cAgentCodeIn,@pHasCapital   

				-- 如果係臨時額生效時, 記低相關的RowID
				UPDATE ctp SET ctp.wCreditTranRefRID = sdssct.RowID
				FROM dbo.eCreditTranPreset ctp 
				INNER JOIN #sDataSet_SetCreditTran sdssct
					ON sdssct.wPresetRID = ctp.RowID
				WHERE 
					wRowNum = @cRowNum
					AND sdssct.wPresetRID IS NOT NULL;

				-- 如果係臨時額完結時, 記低相關的RowID
				UPDATE ctp SET ctp.wCreditPresetEndRID = sdssct.RowID
				FROM dbo.eCreditTranPreset ctp 
				INNER JOIN #sDataSet_SetCreditTran sdssct
					ON sdssct.wPresetEndRID = ctp.RowID
				WHERE 
					wRowNum = @cRowNum
					AND sdssct.wPresetEndRID IS NOT NULL;
				

				-- 如果係臨時額生效時, 有修改停M / 公U的話, 更新wURemark_Org, 等完結果時會跟返修改時的停M / 公U
				DECLARE @sPresetRowID BIGINT, @sNewPresetURemark VARCHAR(20)

				SELECT 
					@sPresetRowID = ectp.RowID, 
					@sNewPresetURemark = sdssct.wURemark 
				FROM #sDataSet_SetCreditTran sdssct
				INNER JOIN dbo.eCreditTranPreset ectp
					ON ectp.wAgentCodeIn = sdssct.wAgentCodeIn
					AND ectp.wCompNo = sdssct.wCompNo
					AND ectp.wCurrCode = sdssct.wCurrCode					
				WHERE 
					sdssct.wPresetRID IS NULL 
					AND sdssct.wPresetEndRID IS NULL
					AND ectp.wStatus = 'A'
				
				IF (ISNULL(@sPresetRowID, 0) > 0)
				BEGIN					
					UPDATE ectp SET ectp.wURemark_Org = @sNewPresetURemark
					FROM dbo.eCreditTranPreset ectp
					WHERE ectp.RowID = @sPresetRowID
				END

				-- 2018-06-14 Nick, 如果wCreditExpiryDate有更改, 同Agent其他既eCreditTran都會一齊更新
				UPDATE ect
				SET ect.wCreditExpiryDate = sdssct.wCreditExpiryDate
				FROM dbo.eCreditTran ect
				INNER JOIN #sDataSet_SetCreditTran sdssct
					ON sdssct.wAgentCodeIn = ect.wAgentCodeIn
				WHERE 
					wRowNum = @cRowNum
					AND ect.RowID <> sdssct.RowID
					AND ect.wStatus = 'O'


				/* Cancel CRM2011 Old API 20160323
				IF (@lastCapitalAmt = -1 AND @cCapitalAmt > 0) OR (@lastCapitalAmt > 0 AND @lastCapitalAmt <> @cCapitalAmt)
				BEGIN
					EXEC [spa].[WriteApiLog]
						@pCompNo = @pMainCompNo,
						@pApiName = 'updateCreditTranShare',
						@pQueryStr = '',
						@pPostData = '',
						@pTranType = 'O',
						@pSrc = 'Rollex',
						@pResponse = '',
						@pFailCnt = 0,
						@pReferRID = @sRowID,
						@pStatus = 'O',
						@pActionDt = NULL,
						@pType = ''
				END
				*/
			END
			ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
				SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditTran','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wCurDateTime = tmp.wCurDateTime,wAgentCodeIn = tmp.wAgentCodeIn,wType = tmp.wType,
						wCreditDay = tmp.wCreditDay,wCreditAmt = tmp.wCreditAmt,wCapitalAmt = tmp.wCapitalAmt,wMthInterestAmt = tmp.wMthInterestAmt,wPercent = tmp.wPercent,
						wGuarantorCodeIn = tmp.wGuarantorCodeIn,wCreateDate = tmp.wCreateDate,wRemark = tmp.wRemark,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
						wCreditCapitalAmt = tmp.wCreditCapitalAmt,wStatus = tmp.wStatus,wURemark = tmp.wURemark,wMasterCasinoCreditAmt = tmp.wMasterCasinoCreditAmt,wCashLoanAmt = tmp.wCashLoanAmt,
						wCreditAmtYellow = tmp.wCreditAmtYellow,wCreditAmtForeign = tmp.wCreditAmtForeign,wCreditYellow_Type = tmp.wCreditYellow_Type,wCreditForeign_Type = tmp.wCreditForeign_Type,wCreditAmtDiff = tmp.wCreditAmtDiff,
						wCapitalAmtDiff = tmp.wCapitalAmtDiff,wMthInterestAmtDiff = tmp.wMthInterestAmtDiff,wCreditCapitalAmtDiff = tmp.wCreditCapitalAmtDiff,wMasterCasinoCreditAmtDiff = tmp.wMasterCasinoCreditAmtDiff,wCashLoanAmtDiff = tmp.wCashLoanAmtDiff,
						wCreditAmtYellowDiff = tmp.wCreditAmtYellowDiff,wCreditAmtForeignDiff = tmp.wCreditAmtForeignDiff,wURemarkDiff = tmp.wURemarkDiff,wCreditYellow_TypeDiff = tmp.wCreditYellow_TypeDiff,wCreditForeign_TypeDiff = tmp.wCreditForeign_TypeDiff,
						wIOUContractNo = tmp.wIOUContractNo,wAuthBy = tmp.wAuthBy,wLocationGrp = tmp.wLocationGrp,wCurrCode = tmp.wCurrCode,wExpiryDateTime = tmp.wExpiryDateTime,
						wForeignCapitalAmt = tmp.wForeignCapitalAmt,wForeignCapitalAmtDiff = tmp.wForeignCapitalAmtDiff,wFxRate = tmp.wFxRate,wShareDate = tmp.wShareDate, wCreditExpiryDate = tmp.wCreditExpiryDate,
						wExtGrpCreditAmt = ISNULL(tmp.wExtGrpCreditAmt, wExtGrpCreditAmt), wExtGrpCreditAmtDiff = ISNULL(tmp.wExtGrpCreditAmtDiff, wExtGrpCreditAmtDiff), ct.wCentralCreditUpdBy = tmp.wCentralCreditUpdBy, ct.wCentralCreditUpdDt = tmp.wCentralCreditUpdDt,
						ct.wPokerCreditAmt = ISNULL(tmp.wPokerCreditAmt,0), ct.wPokerCreditAmtDiff = ISNULL(tmp.wPokerCreditAmtDiff,0),
						ct.wPokerPropsCreditAmt = ISNULL(tmp.wPokerPropsCreditAmt,0), ct.wPokerProsCreditAmtDiff = ISNULL(tmp.wPokerProsCreditAmtDiff,0),ct.wPokerPropsUnlimit = tmp.wPokerPropsUnlimit
				FROM
	            	[dbo].[eCreditTran] ct 
				INNER JOIN
	            	#sDataSet_SetCreditTran tmp ON ct.RowID = tmp.RowID
				WHERE tmp.wRowNum = @cRowNum; 

				SET @pHasCapital = CASE WHEN @cCapitalAmt > 0 THEN 1 ELSE 0 END;
				EXEC spa.UpdateAgentLevelWhenCreditCapitalChange @cAgentCodeIn,@pHasCapital 
			END
			ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eCreditTran] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetCreditTran);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				SET @pErrCode = 10015001;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
			END


			DECLARE @sUpdBy BIGINT, @sUpdDt DATETIME2(7);
			SELECT TOP 1 @sUpdBy = tmp.wUpdBy, @sUpdDt = tmp.wUpdDt FROM #sDataSet_SetCreditTran tmp

			--Update mAgentExt wStopM-------------------------------------------------------------------------------
			DECLARE @sStopM CHAR(1) = 'N'
			SELECT @sStopM = 'Y' FROM eCreditTran (NOLOCK) WHERE wAgentCodeIn = @cAgentCodeIn AND wStatus = 'O' AND wURemark like '%PAUSE%'

			IF (SELECT COUNT(1) FROM mAgentExt WHERE wAgentCodeIn = @cAgentCodeIn AND wStopM != @sStopM) > 0
			BEGIN
				DECLARE @dAuthExtDataXml XML;

				SET @dAuthExtDataXml = ( 
					SELECT wAgentCodeIn
					,wOutsideCreditRemark
					,wIntroducerCredit
					,@sStopM AS wStopM
					,wStopMRecoverCount
					,wStopSettleTran
					,wCreditBlackList
					,wLastSettleDt
					,wLastOverdueSettleDt
					,wExpCreditAmt
					,wStopExp
					,wExpAutoPay
					,wMarketLevelType
					,wAccAppFormData
					,wAccAppFormSignRID
					,wSmallAmount
					,wRollSMSUnderAgent
					,wDownloadSunCityApp
					,wSubscribeSunCity
					,wIntroSunChat
					,wDoNotDistrubList
					,wCardValidFrom
					,wFirstChoiceMessage
					,wMembershipClubRemark
					,wInternalUse
					,wPlaceOfIssue
					,wBindingSunAppTel
					,wUpdBy = @sUpdBy
					,wUpdDt = @sUpdDt
					,wIsSupremacy
					,wStoreOutPeriodLimit
					,wStoreOutPeriodLimitAmt
					,wStoreOutOneTimeLimit
					,wStoreOutOneTimeLimitAmt
					,wIsManualAgentType
					,wIsPatron
					,wIsMDCount
					,wMDAdjust
					,wIsNewsSubscripted
					,wIsIntroSunChat
					,wIsOnDontDisturbList
					,wAgentTypeRemark
					,wExtGrpProfitRate
					,wIsExtGrp
					,wLabelCashSecretPlay
					,wLabelCreditSecretPlay
					,wLabelIsFreeMargin
					,wIsFamous
					,wSunAppTransferLimit
					,wIsSpecApprovedCredit
					,wProvinceCode
					,wCityCode
					,wCountyCode
					,wStreetCode
					,wIsCompRelate
					,wAgentCodeIn_CompRelate
					FROM mAgentExt WHERE wAgentCodeIn = @cAgentCodeIn AND wStopM != @sStopM
					FOR XML RAW('Record'), ROOT('DataSet'));

				INSERT INTO #sAgentSet
				EXEC [spa].[SetAgentExt] @dAuthExtDataXml, 'U', @pMainCompNo, 'Y', '', @pErrCode OUT, @pErrMsg OUT

				IF (@pErrCode != 0)
				begin
					RAISERROR (@pErrMsg, 11, 1)
				END


				DECLARE @dAuthDataXml NVARCHAR(MAX) = '';
				-- Update Agent
				SET @dAuthDataXml = (
					SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode, ma.wAgentCodeIn, ma.wCName, ma.wEName,
							ma.wNickName, ma.wSex, ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll, ma.wIDType, ma.wIDNo,
							ma.wNationality, ma.wProvince, ma.wLang1, ma.wLang2, ma.wEmail, ma.wRemark, ma.wGroupRemark, ma.wWebPassword,
							ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wIntroducerCodeIn, ma.wIntroducerCodeIn2, ma.wIntroducerRemark,
							ma.wAllLevelAgentCodeIn, ma.wMemberCardNo, ma.wAuComm, ma.wAuStore, ma.wAuIOU, ma.wAuRoom, ma.wAuTicket,
							ma.wAuExp, ma.wAuStoreBook, ma.wAuOther, ma.wAuOtherRemark, ma.wRelateAgentCodeIn, ma.wAccountType,
							ma.wAccountType1, ma.wCreateDate, ma.wTerminateDate, ma.wLineGrp, ma.wStatus, ma.wCurAgentCodeIn,
							ma.wCurAgentCode, ma.wType, 
							wUpdBy = @sUpdBy, 
							wUpdDt = @sUpdDt, 
							ma.wTelSMS_IOU, ma.wStoreLock, ma.wStoreNegative, ma.wSort1,
							ma.wSort2, ma.wSort3, ma.wShareJoinDate, ma.wIsShareGrp, ma.wShareLevel, ma.wStoreAmt, ma.wStoreNoInt,
							ma.wTelSMS_Exp, ma.wSmsSingleRoom, ma.wTelOther, ma.wIntroducerStaff, ma.wAuthIdentity, ma.wCity, ma.wAuthBy,
							ma.wInternalRemark, ma.wGroupNo, ma.wAgentNo, ma.wAgentCode_Src, ma.wAgentCode_Old, ma.wShareGrp,
							ma.wAgentCode_Display, ma.wInternalUse, ma.wAcctType, ma.wAppliedBy, ma.wTitle, ma.wTitleOther, ma.wLastName,
							ma.wFirstName, ma.wPinyin, ma.wPhoneOthers, ma.wPhoneSameAsSms, ma.wSmsTested, ma.wWeibo, ma.wQQ, ma.wFacebook,
							ma.wOtherSocialMedia, ma.wPostalCode, ma.wStaffReferral, ma.wSpokenLang, ma.wSpokenOther, ma.wWrittenLang,
							ma.wContactMethod, ma.wHasNameCard, ma.wDtCrt, ma.wDtApproved, ma.wCountry, ma.wTempAppId, ma.wPassptExpiry,
							ma.wApprovedby, ma.wCrtby, ma.wCanBeElite, ma.wIsInterestedInGoft, ma.wIsBindingMobileSunApps,
							ma.wIsNameCardProvided, ma.wOverseasVIPExp, ma.wOverseasVIPExpDtl, ma.wAgentType, ma.wLevelType,
							ma.wHoldStoreCashChip, ma.wOperateAppsPwd, ma.wFailCnt, ma.wOperateAppsDeviceID, ma.wTelSMS_OpIntroducer,
							ma.wStoreNegativeAmt, ma.wIVRPwd, ma.wOccupation, ma.wAssetsReport, ma.wOverseasTimes, ma.wOverseasArea,
							ma.wOverseasFrequency, ma.wOtherCageCredit, ma.wOtherCage, ma.wOtherCageType, ma.wPost, ma.wAuShopping,
							ma.wTelSMS_Foreign, ma.wCounty, ma.wIOUContractNo, ma.wCashIOUContractNo, ma.wRelation, ma.wRelativeName,
							ma.wRelativeDepartment, ma.wAgentCreateAmt, ma.wOperateBidPwd, ma.wPercentAgent, ma.wPercentPlayer,
							ma.wIsDirectCreditAcc, ma.wNoIVR, ma.wImportRid, ma.wFormNumber, ma.wViewGrp, ma.wWeChat, ma.wIDExpireDate,
							ma.wExpTerminate, ma.wExpAutoTransfer, ma.wSMS_Remark, ma.wWhatsapp, ma.wLine, ma.wExpireDatetime,
							ma.wEliteMember, ma.wOthersIDType, ma.wTelebetCurrCode, ma.wIsSysTelbPw, ma.wTelbCashType,
							ma.wLvl2CreditContractNo,
							ma.wGroupID
					FROM dbo.mAgent ma
					WHERE ma.wAgentCodeIn = @cAgentCodeIn
				FOR XML RAW('Record'), ROOT('DataSet'));

				IF	(ISNULL(@dAuthDataXml,'')!='')
				BEGIN
					INSERT INTO #sAgentSet 
					EXEC spa.SetAgent @pXML = @dAuthDataXml, -- xml
						@pActionType = 'U', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @pErrCode OUT, -- int
						@pErrMsg = @pErrMsg OUT -- nvarchar(200)

					IF (@pErrCode != 0)
					begin
						RAISERROR (@pErrMsg, 11, 1)
					END
				END	 
			END

			--R#60550,OP#OP#31878,股東下線設定 RollsMary版(信貸) 更新
			--2019-12-06 OP#32175, OP#34846 Fix Call spa.SetProcessAgentProfileCreditSet時CreditActionAmt ,CreditAmt為null問題
			IF(SUNERP.dbo.fnGetAgentIsShare(@cAgentCodeIn,'Y') = 'Y' AND ISNULL(@cIsSyncAgentProfileConditionSet,'N') <> 'Y' AND NOT EXISTS(SELECT 1 FROM SUNERP.dbo.AgentProfileCreditSet apcs WHERE apcs.AgentCodeIn = @cAgentCodeIn AND apcs.CurrCode = @cCurrCode AND apcs.CreditAmt = @cCreditCapitalAmt AND apcs.RecStatus = 'A'))
			BEGIN
				DECLARE @sAgentProfileCreditSetRID BIGINT

				SELECT @sAgentProfileCreditSetRID = apcs.RowID
				FROM SUNERP.dbo.AgentProfileCreditSet apcs
				WHERE apcs.AgentCodeIn = @cAgentCodeIn AND
					  apcs.CurrCode = @cCurrCode AND
					  apcs.RecStatus  = 'A'

				SELECT @sBaseJson = (SELECT 0 AS TestMode, '' AS  NonceToken, @sUpdDt AS LastUpdDT, 'MARY_SET_CREDITTRAN' AS UpdDataSource, 'N' AS IsUpdFromAPPS FOR JSON PATH);
				SELECT @sProcessJson = (SELECT ISNULL(@sAgentProfileCreditSetRID,0) AS RowID,
												@sUpdDt AS CrtTimestamp,
												@cAgentCodeIn AS AgentCodeIn,
												@cCurrCode AS CurrCode,
												'UPDATE_CREDITAMT' AS CreditAction,
												ISNULL(@cCreditCapitalAmt,0) AS CreditActionAmt,
												'A' AS RecStatus,
												@sUpdBy AS UpdBy,
												@sUpdDt AS UpdDT,
												IIF(@sAgentProfileCreditSetRID IS NOT NULL,'U','I') AS RecordState
										FOR JSON PATH);

				EXEC SUNERP.[spa].[SetProcessAgentProfileCreditSet] @sBaseJson,@sProcessJson, 0 ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

				IF @pErrCode <> 0 BEGIN
					RAISERROR(@pErrMsg,16,1);
				END
			END

			--停M的時候需要同步信息到SUNERP.AgentProfileConditionSet
			IF(SUNERP.dbo.fnGetAgentIsShare(@cAgentCodeIn,'Y') = 'Y' AND ISNULL(@cIsSyncAgentProfileConditionSet,'N') <> 'Y' AND NOT EXISTS(SELECT 1 FROM SUNERP.dbo.AgentProfileConditionSet ap WHERE ap.AgentCodeIn = @cAgentCodeIn AND ap.RecStatus = 'A' AND ap.ProfileTranType = 'I' AND ap.IsHoldCredit = @sStopM))
			BEGIN
				TRUNCATE TABLE #SetCreditTran_AgentProfileConditionSet

				;WITH cteDownSet AS (
					SELECT ISNULL(ap.RowID,0) AS RowID,ma.wAgentCodeIn AS AgentCodeIn, 
						IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceivePromoSMS,'N'),ISNULL(ap.IsReceivePromoSMS,'N')) AS IsReceivePromoSMS, 
						ISNULL(ap.IsDefaultSetting,'Y') AS IsDefaultSetting,
						ISNULL(ap.IsBeforeMarkerNotify,'N') AS IsBeforeMarkerNotify,
						ISNULL(ap.IsHoldCredit,'N') AS IsHoldCredit, 
						IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.MarkerReturnDay,0),ISNULL(ap.MarkerReturnDay,0))  AS MarkerReturnDay, 
						IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsMappingAssistantContact,'N'),ISNULL(ap.IsMappingAssistantContact,'N')) AS IsMappingAssistantContact, 
						ISNULL(ap.IsChipIOrCashNotify,'N') AS IsChipIOrCashNotify,
						IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceiveCashCheckInSMS,'N'),ISNULL(ap.IsReceiveCashCheckInSMS,'N')) AS IsReceiveCashCheckInSMS
					FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
					LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap WITH(NOLOCK)
								ON ap.AgentCodeIn = ma.wAgentCodeIn
								AND ap.RecStatus = 'A'  
								AND ap.ProfileTranType = 'I'
					LEFT JOIN SUNERP.dbo.AgentProfileConditionSet aplvl WITH(NOLOCK)
								ON aplvl.AgentCodeIn = ma.wUpLvlAgentCodeIn
								AND aplvl.RecStatus = 'A'
								AND aplvl.ProfileTranType = 'D'
					WHERE ma.wAgentCodeIn = @cAgentCodeIn
				)
				INSERT INTO #SetCreditTran_AgentProfileConditionSet
				(
				    RowID,
				    AgentCodeIn,
				    ProfileTranType,
				    IsDefaultSetting,
				    IsBeforeMarkerNotify,
				    IsHoldCredit,
				    MarkerReturnDay,
				    IsMappingAssistantContact,
				    IsChipIOrCashNotify,
				    IsReceiveCashCheckInSMS,
				    IsReceivePromoSMS,
				    RecStatus,
				    UpdBy,
				    RecordState
				)
				SELECT  ds.RowID, 
						ds.AgentCodeIn, 
						'I', 
						'N', 
						ds.IsBeforeMarkerNotify,
						@sStopM,  
						ds.MarkerReturnDay, 
						ds.IsMappingAssistantContact, 
						ds.IsChipIOrCashNotify, 
						ds.IsReceiveCashCheckInSMS, 
						ds.IsReceivePromoSMS, 
						'A', 
						@sUpdBy,
						CASE WHEN ds.RowID = 0 THEN 'I' ELSE 'U' END
				FROM cteDownSet ds
				WHERE ds.IsHoldCredit <> @sStopM

				IF EXISTS(SELECT 1 FROM #SetCreditTran_AgentProfileConditionSet) BEGIN
					SELECT @sBaseJson = (SELECT 0 AS TestMode, '' AS  NonceToken, @sUpdDt AS LastUpdDT, 'MARY_SET_CREDITTRAN' AS UpdDataSource FOR JSON PATH);
					SELECT @sProcessJson = (SELECT * FROM #SetCreditTran_AgentProfileConditionSet FOR JSON PATH);

					EXEC SUNERP.[spa].[SetProcessAgentProfileConditionSet] @sBaseJson,@sProcessJson, 0 ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

					IF @pErrCode <> 0 BEGIN
						RAISERROR(@pErrMsg,16,1);
					END
				END
			END

			FETCH NEXT FROM cur1 INTO @cRowNum,@cAgentCodeIn,@cCurrCode,@cCapitalAmt,@cCreditCapitalAmt,@cIsSyncAgentProfileConditionSet
		END
		CLOSE cur1
		DEALLOCATE cur1

		-- Return RowID affected
		IF @pRtnTable = 'Y' BEGIN
			SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet_SetCreditTran;

			SELECT RowID FROM #sDataSet_SetCreditTran;

		END
		ELSE
		BEGIN
			SELECT @pRtnRowID = RowID FROM #sDataSet_SetCreditTran;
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

	IF OBJECT_ID('tempdb..#sAgentSet') IS NOT NULL
		DROP TABLE #sAgentSet 
	IF OBJECT_ID('tempdb..#SetCreditTran_AgentProfileConditionSet') IS NOT NULL
		DROP TABLE #SetCreditTran_AgentProfileConditionSet 
END

GO
