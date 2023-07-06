SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentType_ByAgentTypeRatio]
(
	/*Recal AgentType, 查數易*/
	@pAgentCodeIn varchar(14),
	@pEndMonth varchar(2) = '',
	@pEndYear varchar(4) = '',
	@pNumOfMonth int = 0,
	@pMainCompNo		INT,
	@pErrCode			INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)
	SELECT * FROM @sRtn sr RETURN
	--*/
	/*每2個月計算一次 agentType已經是AGENT的可以忽視*/

	CREATE TABLE #tmpAgentLst(
		wAgentCodeIn varchar(14)
	)

	CREATE TABLE #tmpAgentTypeResult(
		wAgentCodeIn varchar(14),
		wAgentType varchar(15),
		wIsUpdateType char(1)
	)

	CREATE TABLE #tmpAgentType(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)

	CREATE TABLE #tmpAgentDownLevelCount(
		wAgentCodeIn varchar(14),
		wAgentCount int
	)

	DECLARE @tmpPeriodList TABLE(
		wYear varchar(4),
		wMonth varchar(2)
	)

	DECLARE @sYear int, @sMonth int, @sNumOfMonth int
	DECLARE @sMonthDigits INT = 2
	DECLARE @sYearDigits INT = 4
	DECLARE @sAgentLevelCount INT = 0
	DECLARE @sCastRatio numeric(16,4) = 70;
	DECLARE @sNow datetime2 = dbo.fnUTC8Now();
	DECLARE @sSystemUsr bigint;
	DECLARE
		@sBeginTranCount		INT = 0
	SET @sYear = CONVERT(INT, @pEndYear);
	SET @sMonth = CONVERT(INT, @pEndMonth);
	SET @sNumOfMonth = @pNumOfMonth

	SELECT @sSystemUsr = cast(ISNULL(mst.wValue,'0') AS bigint) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYSTEM_USER_RID'

	WHILE(@sNumOfMonth > 0) BEGIN
		IF @sMonth < 1 BEGIN
			Set @sYear = @sYear -1
			SET @sMonth = 12
		END

		INSERT INTO @tmpPeriodList
		(
		    wYear,
		    wMonth
		)
		VALUES
		(
		    RIGHT(REPLICATE('0', @sYearDigits) + CAST(@sYear as VARCHAR), @sYearDigits), -- wYear - varchar
		    RIGHT(REPLICATE('0', @sMonthDigits) + CAST(@sMonth as VARCHAR), @sMonthDigits) -- wMonth - varchar
		)
			
		SET @sNumOfMonth = @sNumOfMonth - 1
		SET @sMonth = @sMonth -1
	END

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	INSERT INTO #tmpAgentLst
	(
		wAgentCodeIn
	)
	SELECT matr.wAgentCodeIn
	FROM dbo.mAgentTypeRatio matr
	LEFT JOIN @tmpPeriodList tpl ON matr.wYearMonth = tpl.wYear+tpl.wMonth
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = matr.wAgentCodeIn
	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE 
		matr.wType = 'P'
	AND 
		ma.wAgentType <> 'AGENT'
	AND 
		mae.wIsManualAgentType <> 'Y'
	GROUP BY matr.wAgentCodeIn
	/*
	Rules 1 : mAgentExt wIsManualAgentType = 'Y' then use mAgent.wAgentType
	Rules 2 : 有下線戶口定為 代理   >>>> ref @sAgentLevelCount
	Rules 3 : 星級身份戶口定為 玩家  >>>> mAgentExt.wMarketLevelType
	Rules 4 : 新開戶没有轉碼或沒有手動定義戶口定為 玩家 
	Rules 5 : 按系統中 代理場次比例 及 代理本金比例 同時達到(或大於)70% 定為 代理  (只計本戶)
	*/
	
	-------------SUM mAgentTypeRatio Table Data
	INSERT INTO #tmpAgentType
	(
	    wAgentCodeIn,
	    wAgentCount,
	    wGamblersCount,
	    wAgentCapital,
	    wGamblersCapital,
	    wAgentType
	)
	SELECT matr.wAgentCodeIn, SUM(matr.wAgentCount), SUM(matr.wGamblersCount), SUM(matr.wAgentCapital), SUM(matr.wGamblersCapital), ''
	FROM #tmpAgentLst tal
	LEFT JOIN mAgentTypeRatio matr ON tal.wAgentCodeIn = matr.wAgentCodeIn
	WHERE 
		matr.wType = 'P'
	GROUP BY matr.wAgentCodeIn

	-----------下線戶口 COUNT----------
	--SELECT @sAgentLevelCount = COUNT(1) FROM dbo.mAgentLevel mal WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn AND ISNULL(mal.wExpireYearMth,'') = ''

	INSERT INTO #tmpAgentDownLevelCount
	(
	    wAgentCodeIn,
	    wAgentCount
	)
	SELECT tal.wAgentCodeIn, count(1)
	FROM #tmpAgentLst tal
	INNER JOIN dbo.mAgentLevel mal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
	WHERE ma.wType = 'AGENT' AND ma.wStatus <> 'T'
	AND ISNULL(mal.wExpireYearMth,'') = ''
	GROUP BY tal.wAgentCodeIn

	-----------Cast Agent Type Ratio---------
	SELECT @sCastRatio = cast(ISNULL(mst.wValue,'70') AS numeric(16,4)) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'AGENT_TYPE_RATIO'

	INSERT INTO #tmpAgentTypeResult
	(
	    wAgentCodeIn,
	    wAgentType,
		wIsUpdateType
	)
	SELECT ma.wAgentCodeIn, /*ISNULL(tat.wAgentCount,0) AS wAgentCount, ISNULL(tat.wGamblersCount,0) AS wGamblersCount, ISNULL(tat.wAgentCapital,0) AS wAgentCapital, ISNULL(tat.wGamblersCapital,0) AS wGamblersCapital,*/
		(CASE WHEN mae.wIsManualAgentType = 'Y' THEN ma.wAgentType ELSE --Rules 1
			CASE WHEN tac.wAgentCount > 1 THEN 'AGENT' ELSE  --Rules 2
				CASE WHEN mae.wMarketLevelType = 'STAR' THEN 'GAMBLERS' ELSE --Rules 3
					CASE WHEN (ISNULL(tat.wAgentCount,0) + ISNULL(tat.wGamblersCount,0)) = 0 THEN 'GAMBLERS' ELSE --Rules 4
						CASE WHEN ((ISNULL(tat.wAgentCount,0) / (CAST(ISNULL(tat.wAgentCount,0) AS numeric(14,6)) + CAST(ISNULL(tat.wGamblersCount,0)AS numeric(14,6)))) * 100) > @sCastRatio and 
								((ISNULL(tat.wAgentCapital,0) / CASE WHEN (ISNULL(tat.wAgentCapital,0) + ISNULL(tat.wGamblersCapital,0)) = 0 THEN 1 ELSE (ISNULL(tat.wAgentCapital,0) + ISNULL(tat.wGamblersCapital,0))END)  * 100) > @sCastRatio
								THEN 'AGENT' ELSE 'GAMBLERS'  --Rules 5
						END
					END
				END
			END
		END) as wAgentType,
		'Y'
		--tat.wAgentType 
	FROM #tmpAgentLst tal
	INNER JOIN dbo.mAgent ma ON tal.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #tmpAgentType tat ON tat.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #tmpAgentDownLevelCount tac ON ma.wAgentCodeIn = tac.wAgentCodeIn
	--GROUP BY ma.wAgentCodeIn

	UPDATE tatr SET
		wIsUpdateType = 'N'
	FROM #tmpAgentTypeResult tatr
	INNER JOIN dbo.mAgent ma ON tatr.wAgentCodeIn = ma.wAgentCodeIn

	DECLARE @sAgentXml xml, @sAgentExtXml XML, @sTranLogXml XML

	BEGIN TRY
	SELECT @sAgentXml = (SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode,
								ma.wAgentCodeIn, ma.wCName, ma.wEName, ma.wNickName, ma.wSex,
								ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll,
								ma.wIDType, ma.wIDNo, ma.wNationality, ma.wProvince, ma.wLang1,
								ma.wLang2, ma.wEmail, ma.wRemark, ma.wGroupRemark, ma.wWebPassword,
								ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wIntroducerCodeIn, ma.wIntroducerCodeIn2, ma.wIntroducerRemark,
								ma.wAllLevelAgentCodeIn, ma.wMemberCardNo, ma.wAuComm, ma.wAuStore, ma.wAuIOU,
								ma.wAuRoom, ma.wAuTicket, ma.wAuExp, ma.wAuStoreBook, ma.wAuOther,
								ma.wAuOtherRemark, ma.wRelateAgentCodeIn, ma.wAccountType, ma.wAccountType1, ma.wCreateDate,
								ma.wTerminateDate, ma.wLineGrp, ma.wStatus, ma.wCurAgentCodeIn, ma.wCurAgentCode,
								ma.wType, @sSystemUsr as wUpdBy, @sNow AS wUpdDt, ma.wTelSMS_IOU, ma.wStoreLock,
								ma.wStoreNegative, ma.wSort1, ma.wSort2, ma.wSort3, ma.wShareJoinDate,
								ma.wIsShareGrp, ma.wShareLevel, ma.wStoreAmt, ma.wStoreNoInt, ma.wTelSMS_Exp,
								ma.wSmsSingleRoom, ma.wTelOther, ma.wIntroducerStaff, ma.wAuthIdentity, ma.wCity,
								ma.wAuthBy, ma.wInternalRemark, ma.wGroupNo, ma.wAgentNo, ma.wAgentCode_Src,
								ma.wAgentCode_Old, ma.wShareGrp, ma.wAgentCode_Display, ma.wInternalUse, ma.wAcctType,
								ma.wAppliedBy, ma.wTitle, ma.wTitleOther, ma.wLastName, ma.wFirstName,
								ma.wPinyin, ma.wPhoneOthers, ma.wPhoneSameAsSms, ma.wSmsTested, ma.wWeibo,
								ma.wQQ, ma.wFacebook, ma.wOtherSocialMedia, ma.wPostalCode, ma.wStaffReferral,
								ma.wSpokenLang, ma.wSpokenOther, ma.wWrittenLang, ma.wContactMethod, ma.wHasNameCard,
								ma.wDtCrt, ma.wDtApproved, ma.wCountry, ma.wTempAppId, ma.wPassptExpiry,
								ma.wApprovedby, ma.wCrtby, ma.wCanBeElite, ma.wIsInterestedInGoft, ma.wIsBindingMobileSunApps,
								ma.wIsNameCardProvided, ma.wOverseasVIPExp, ma.wOverseasVIPExpDtl, tatr.wAgentType, ma.wLevelType,
								ma.wHoldStoreCashChip, ma.wOperateAppsPwd, ma.wFailCnt, ma.wOperateAppsDeviceID, ma.wTelSMS_OpIntroducer,
								ma.wStoreNegativeAmt, ma.wIVRPwd, ma.wOccupation, ma.wAssetsReport, ma.wOverseasTimes,
								ma.wOverseasArea, ma.wOverseasFrequency, ma.wOtherCageCredit, ma.wOtherCage, ma.wOtherCageType,
								ma.wPost, ma.wAuShopping, ma.wTelSMS_Foreign, ma.wCounty, ma.wIOUContractNo,
								ma.wCashIOUContractNo, ma.wRelation, ma.wRelativeName, ma.wRelativeDepartment, ma.wAgentCreateAmt,
								ma.wOperateBidPwd, ma.wPercentAgent, ma.wPercentPlayer, ma.wIsDirectCreditAcc, ma.wNoIVR,
								ma.wImportRid, ma.wFormNumber, ma.wViewGrp, ma.wWeChat, ma.wIDExpireDate,
								ma.wExpTerminate, ma.wExpAutoTransfer, ma.wSMS_Remark, ma.wWhatsapp, ma.wLine,
								ma.wExpireDatetime, ma.wEliteMember, ma.wLvl2CreditContractNo, ma.wGroupID
						 FROM #tmpAgentTypeResult tatr
						 INNER JOIN dbo.mAgent ma ON tatr.wAgentCodeIn = ma.wAgentCodeIn
						 WHERE ma.wAgentType <> tatr.wAgentType 
								FOR XML RAW('Record'), ROOT('DataSet'));
	--SELECT tatr.wAgentType, ma.wAgentType, ma.*
	--					 FROM #tmpAgentTypeResult tatr
	--					 INNER JOIN dbo.mAgent ma ON tatr.wAgentCodeIn = ma.wAgentCodeIn
	--					 WHERE ma.wAgentType <> tatr.wAgentType
	SELECT @sAgentExtXml = (SELECT mae.wAgentCodeIn, mae.wOutsideCreditRemark, mae.wIntroducerCredit, @sSystemUsr as wUpdBy, @sNow AS wUpdDt,
								mae.wStopM, mae.wStopSettleTran, mae.wCreditBlackList, mae.wExpCreditAmt, mae.wStopExp,
								mae.wExpAutoPay, mae.wMarketLevelType, mae.wSmallAmount, mae.wRollSMSUnderAgent,
								mae.wDownloadSunCityApp, mae.wSubscribeSunCity, mae.wIntroSunChat, mae.wDoNotDistrubList,
								mae.wCardValidFrom, mae.wFirstChoiceMessage, mae.wMembershipClubRemark, mae.wInternalUse,
								mae.wPlaceOfIssue, mae.wBindingSunAppTel, mae.wIsSupremacy, mae.wStoreOutPeriodLimit,
								mae.wStoreOutPeriodLimitAmt, mae.wStoreOutOneTimeLimit, mae.wStoreOutOneTimeLimitAmt,
								mae.wIsManualAgentType, mae.wIsPatron, mae.wIsMDCount, mae.wMDAdjust, mae.wIsNewsSubscripted,
								mae.wIsIntroSunChat, mae.wIsOnDontDisturbList, (N'系統'+@pEndYear+@pEndMonth+N'計算後修改') AS wAgentTypeRemark,
								mae.wExtGrpProfitRate,mae.wIsExtGrp,mae.wLabelCashSecretPlay,mae.wLabelCreditSecretPlay,mae.wLabelIsFreeMargin,
								mae.wIsFamous, mae.wSunAppTransferLimit, mae.wIsSunAppTransfer, mae.wIsSpecApprovedCredit, mae.wProvinceCode, mae.wCityCode, mae.wCountyCode, mae.wStreetCode, mae.wIsCompRelate, mae.wAgentCodeIn_CompRelate, mae.wIsCFTransfer
							FROM #tmpAgentTypeResult tatr
							INNER JOIN dbo.mAgent ma ON tatr.wAgentCodeIn = ma.wAgentCodeIn
							INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
							WHERE ma.wAgentType <> tatr.wAgentType 
							FOR XML RAW('Record'), ROOT('DataSet'));

	--SELECT @sTranLogXml = (SELECT 0 AS RowID, @sNow AS wCurDateTime, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCodeIn, ma.RowID AS wRecRid, 'mAgent_wAgentType' as wDataCode, 
	--				(N'系統修改 戶口類型: 由 ' + (CASE WHEN ma.wAgentType = 'GAMBLERS' THEN N'玩家' ELSE N'代理' END) + N' 轉為 ' + (CASE WHEN tatr.wAgentType = 'GAMBLERS' THEN N'玩家' ELSE N'代理' END)) AS wLogDesc, 
	--				3 as wOperation, '' as wStatus, '' as wRemark, 
	--				@sSystemUsr as wUpdBy, @sNow as wUpdDt, @sSystemUsr as wAuthBy
	--				FROM #tmpAgentTypeResult tatr
	--				INNER JOIN dbo.mAgent ma ON tatr.wAgentCodeIn = ma.wAgentCodeIn
	--				WHERE ma.wAgentType <> tatr.wAgentType
	--				FOR XML RAW('Record'), ROOT('DataSet'));

	EXEC spa.SetAgent @sAgentXml,'U',@pMainCompNo,'',@pErrCode output,@pErrMsg OUTPUT

	EXEC spa.SetAgentExt @sAgentExtXml,'U',@pMainCompNo, 'Y','',NULL,@pErrCode output,@pErrMsg OUTPUT
	
	--EXEC spa.SetTranLog @sTranLogXml,'I',@pMainCompNo,'',@pErrCode output,@pErrMsg OUTPUT
	

	--SELECT tatr.wAgentType, ma.wAgentType, ma.*
	--					 FROM #tmpAgentTypeResult tatr
	--					 INNER JOIN dbo.mAgent ma ON tatr.wAgentCodeIn = ma.wAgentCodeIn
	--					 WHERE ma.wAgentType <> tatr.wAgentType
	--SELECT tatr.wAgentType, tatr.*
	--					 FROM #tmpAgentTypeResult tatr

	--SELECT @sAgentXml
	--SELECT @sAgentExtXml
	--SELECT @sTranLogXml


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

	IF OBJECT_ID('tempdb..#tmpAgentLst') IS NOT NULL
	DROP TABLE #tmpAgentLst

	IF OBJECT_ID('tempdb..#tmpAgentType') IS NOT NULL
	DROP TABLE #tmpAgentType

	IF OBJECT_ID('tempdb..#tmpAgentDownLevelCount') IS NOT NULL
	DROP TABLE #tmpAgentDownLevelCount

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#tmpAgentTypeResult') IS NOT NULL
	DROP TABLE #tmpAgentTypeResult

END
GO
