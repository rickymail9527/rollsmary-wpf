SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****1- mAgentBal(
        RowID bigint IDENTITY(1,1) NOT NULL, ****/
CREATE PROCEDURE [spa].[SetAgentExt]
	(
	  @pXML XML,
	  @pActionType CHAR(1), -- I/U/D
	  @pMainCompNo INT,
	  @pNonceToken VARCHAR(64),
	  @pErrCode INT = 0 OUTPUT,
	  @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
			@sThisTableName VARCHAR(50) = 'mAgentExt', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@sDocHandle INT,
			@sAgentExtNewXML XML,  --TranLog
			@sAgentExtOrgXML XML;
	        
		DECLARE	@sReturnRowID TABLE
			(
			  wAgentCodeIn VARCHAR(14)
			);
	        
		CREATE TABLE #sTmpSettleItemSetLevel (
			wAgentCodeIn VARCHAR(14),
			wLvlAgentCodeIn VARCHAR(14),
			wAgentLevel INT,
			wEffectYearMth VARCHAR(6),
			wExpireYearMth VARCHAR(6),
			wType VARCHAR(6),
			wIsShareGrp CHAR(1),
			wShareLevel INT
		)

		--For VS DBML/EDMX
		--SELECT * FROM @sReturnRowID; RETURN;

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';
	    
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  mAgentExt
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY wAgentCodeIn ),
			*
		INTO
			#sDataSet_SetAgentExt
		FROM
			OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wAgentCodeIn VARCHAR(14), wOutsideCreditRemark NVARCHAR(100), wIntroducerCredit NVARCHAR(20), wUpdBy BIGINT, wUpdDt DATETIME2, 
            wStopM CHAR(1), wStopSettleTran CHAR(1),wCreditBlackList CHAR(1), wExpCreditAmt NUMERIC(18, 4), wStopExp CHAR(1), wExpAutoPay CHAR(1), wMarketLevelType VARCHAR(20), wSmallAmount CHAR(1),
			wRollSMSUnderAgent CHAR(1), wDownloadSunCityApp CHAR(1), wSubscribeSunCity CHAR(1), wIntroSunChat CHAR(1), wDoNotDistrubList CHAR(1), wCardValidFrom DATETIME2, 
			wFirstChoiceMessage VARCHAR(36), wMembershipClubRemark NVARCHAR(300), wInternalUse CHAR(1), wPlaceOfIssue VARCHAR(14), wBindingSunAppTel NVARCHAR(300), wIsSupremacy CHAR(1),
            wStoreOutPeriodLimit CHAR(1), wStoreOutPeriodLimitAmt NUMERIC(18, 4), wStoreOutOneTimeLimit CHAR(1), wStoreOutOneTimeLimitAmt NUMERIC(18, 4), wIsManualAgentType CHAR(1), wIsPatron CHAR(1),
			wIsMDCount CHAR(1), wMDAdjust NUMERIC(12,6), wIsNewsSubscripted char(1), wIsIntroSunChat char(1), wIsOnDontDisturbList char(1), wAgentTypeRemark nvarchar(500),
			wExtGrpProfitRate NUMERIC(12,6), wIsExtGrp CHAR(1), wLabelCashSecretPlay CHAR(1), wLabelCreditSecretPlay CHAR(1),wLabelIsFreeMargin CHAR(1), wIsFamous CHAR(1), wSunAppTransferLimit NUMERIC(18, 4), wIsSpecApprovedCredit CHAR(1)
			,wAgentType varchar(15), wMDBossAgentCodeIn VARCHAR(14), wMDBossCName NVARCHAR(30), wMDBossNickName NVARCHAR(30), wMDBossSex char(1), wProvinceCode varchar(14), wCityCode varchar(14), wCountyCode varchar(14), wStreetCode varchar(14), wIsCompRelate CHAR(1), wAgentCodeIn_CompRelate VARCHAR(14),
			wNationality varchar(3)
	    );
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
		DECLARE @sUpdToManualAgentType char(1), @sUpdAgentTypeRemark char(1)
		DECLARE @sCreateYearMth VARCHAR(6), @sCreateCompNo INT, @sCreateCageCodeIn VARCHAR(14)
		BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			IF (SELECT TOP 1 sdssae.wSunAppTransferLimit FROM #sDataSet_SetAgentExt sdssae ORDER BY sdssae.wSunAppTransferLimit ASC) > 1000000 BEGIN
				SET @pErrCode = 1;
				RAISERROR (N'每日轉賬上限為100萬', 16, 1);
			END 

			IF(SELECT TOP 1 (CASE WHEN (ISNULL(sdssae.wNationality ,ma.wNationality) = 'CHN' AND ISNULL(mae.wProvinceCode,'') <> '' AND ISNULL(sdssae.wProvinceCode,'') = '') THEN 'N' ELSE 'Y' END) FROM #sDataSet_SetAgentExt sdssae 
				INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sdssae.wAgentCodeIn
				INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
				) = 'N' BEGIN
				SET @pErrCode = 1;
				RAISERROR (N'省份不正確', 16, 1);
			END

			IF @pActionType = 'I'
				BEGIN

				-- MAIN Logic here, example here is inserting dataset to mAgentExt
					INSERT INTO [dbo].[mAgentExt]
							( wAgentCodeIn,
							  wOutsideCreditRemark,
							  wIntroducerCredit,
							  wUpdBy,
							  wUpdDt,
							  wStopM,
							  wStopSettleTran,
							  wCreditBlackList,
							  wExpCreditAmt,
							  wStopExp,
							  wExpAutoPay,
							  wMarketLevelType,
							  wSmallAmount,
							  wRollSMSUnderAgent,
							  wDownloadSunCityApp,
							  wSubscribeSunCity,
							  wIntroSunChat,
							  wDoNotDistrubList,
							  wCardValidFrom,
							  wFirstChoiceMessage,
							  wMembershipClubRemark,
							  wInternalUse,
							  wPlaceOfIssue,
							  wBindingSunAppTel,
							  wIsSupremacy,
                              wStoreOutPeriodLimit,
							  wStoreOutPeriodLimitAmt,
                              wStoreOutOneTimeLimit,
							  wStoreOutOneTimeLimitAmt,
							  wIsManualAgentType,
							  wIsPatron,
							  wIsMDCount,
							  wMDAdjust,
							  wIsNewsSubscripted,
							  wIsIntroSunChat,
							  wIsOnDontDisturbList,
							  wAgentTypeRemark,
							  wExtGrpProfitRate,
							  wIsExtGrp,
							  wLabelCashSecretPlay,
							  wLabelCreditSecretPlay,
							  wLabelIsFreeMargin,
							  wIsFamous,
							  wSunAppTransferLimit,
							  wIsSpecApprovedCredit,
							  wProvinceCode,
							  wCityCode,
							  wCountyCode,
							  wStreetCode,
							  wIsCompRelate,
							  wAgentCodeIn_CompRelate)
					SELECT
	            		-- Can use dbo.fnGetAllFieldNameInTable('mAgentBal','','N','N','N','') to get below string
						ds.wAgentCodeIn,
						ds.wOutsideCreditRemark,
						ds.wIntroducerCredit,
						ds.wUpdBy,
						ds.wUpdDt,
						ISNULL(ds.wStopM, 'N'),
						ISNULL(ds.wStopSettleTran, 'N'),
						ISNULL(ds.wCreditBlackList, 'N'),
						ISNULL(ds.wExpCreditAmt, 0),
						ISNULL(ds.wStopExp, 'N'),
						ISNULL(ds.wExpAutoPay, 'N'),
						ISNULL(ds.wMarketLevelType, 'EMPTY'),
						ISNULL(ds.wSmallAmount, 'N'),
						ISNULL(ds.wRollSMSUnderAgent, 'N'),
						ISNULL(ds.wDownloadSunCityApp, 'N'),
						ISNULL(ds.wSubscribeSunCity, 'N'),
						ISNULL(ds.wIntroSunChat, 'N'),
						ISNULL(ds.wDoNotDistrubList, 'N'),
						ds.wCardValidFrom,
						ISNULL(ds.wFirstChoiceMessage, ''),
						ISNULL(ds.wMembershipClubRemark, ''),
						ISNULL(ds.wInternalUse, 'N'),
						ISNULL(ds.wPlaceOfIssue, ''),
						ISNULL(ds.wBindingSunAppTel, ''),
						ISNULL(ds.wIsSupremacy, 'N'),
                        ISNULL(ds.wStoreOutPeriodLimit, 'N'),
						ISNULL(ds.wStoreOutPeriodLimitAmt, 0),
                        ISNULL(ds.wStoreOutOneTimeLimit, 'N'),
						ISNULL(ds.wStoreOutOneTimeLimitAmt, 0),
						ISNULL(ds.wIsManualAgentType,''),
						ISNULL(ds.wIsPatron,''),
						ISNULL(ds.wIsMDCount, 'Y'),
						ISNULL(ds.wMDAdjust, 100),
						ISNULL(ds.wIsNewsSubscripted,'N'),
						ISNULL(ds.wIsIntroSunChat, 'N'),
						ISNULL(ds.wIsOnDontDisturbList, 'N'),
						ISNULL(ds.wAgentTypeRemark, ''),
						ISNULL(ds.wExtGrpProfitRate, 0),
						ISNULL(ds.wIsExtGrp, 'N'),
						ISNULL(ds.wLabelCashSecretPlay, 'N'),
						ISNULL(ds.wLabelCreditSecretPlay, 'N'),
						ISNULL(ds.wLabelIsFreeMargin, 'N'),
						ISNULL(ds.wIsFamous, 'N'),
						ISNULL(ds.wSunAppTransferLimit, 0),
						ISNULL(ds.wIsSpecApprovedCredit, 'N'),
						ISNULL(ds.wProvinceCode,''),
						ISNULL(ds.wCityCode,''),
						ISNULL(ds.wCountyCode,''),
						ISNULL(ds.wStreetCode,''),
						--'' AS wIsCompRelate,
						--'' AS wAgentCodeIn_CompRelate
						CASE WHEN ma.wType != 'AGENT' THEN '' ELSE 
							--CASE WHEN ma.wAgentLevel = 3 THEN
								CASE WHEN dbo.fnGetCompRelateAgentCodeIn(ma.wCompNo, ma.wShareGrp) = '' THEN 
									'N'
								ELSE 
									'Y'
								END
							--ELSE 
							--	ISNULL(upLvlExt.wIsCompRelate, 'N')
							--END
						END AS wIsCompRelate,
						CASE WHEN ma.wType != 'AGENT' THEN '' ELSE 
							--CASE WHEN ma.wAgentLevel = 3 THEN
								CASE WHEN dbo.fnGetCompRelateAgentCodeIn(ma.wCompNo, ma.wShareGrp) = '' THEN 
									dbo.fnGetCompRelateAgentCodeIn(0, ma.wShareGrp)
								ELSE 
									dbo.fnGetCompRelateAgentCodeIn(ma.wCompNo, ma.wShareGrp)
								END
							--ELSE 
							--	ISNULL(upLvlExt.wAgentCodeIn_CompRelate, '')
							--END
						END AS wAgentCodeIn_CompRelate
					FROM
						#sDataSet_SetAgentExt ds
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = ds.wAgentCodeIn
					LEFT JOIN dbo.mAgentExt upLvlExt
						ON upLvlExt.wAgentCodeIn = ma.wUpLvlAgentCodeIn

					-- Insert CompRelate
					SELECT @sCreateCompNo = wCompNo, @sCreateCageCodeIn = wCageCodeIn
					FROM dbo.mAgent
					WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sDataSet_SetAgentExt) 
					
					--
					SET @sCreateYearMth = ISNULL((SELECT
														Top 1
														p.wYear + p.wMonth
													FROM
														(SELECT TOP 1
																wCompNo,
																wCageCodeIn,
																wDate,
																wShift
															FROM eCompShift
															WHERE wCompNo = @sCreateCompNo
																AND wCageCodeIn = @sCreateCageCodeIn
															ORDER BY
																	wDate DESC, wShift DESC
														) e
													LEFT JOIN mSettlePeriod p ON p.wCompNo = e.wCompNo AND p.wCageCodeIn = e.wCageCodeIn AND e.wDate BETWEEN p.wStartDate AND p.wEndDate
													ORDER BY wUpdDt
												), '')
					--
					INSERT INTO #sTmpSettleItemSetLevel	( wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wEffectYearMth, wExpireYearMth, wType, wIsShareGrp, wShareLevel )
					SELECT 
						mae.wAgentCodeIn,
						mae.wAgentCodeIn_CompRelate,
						99 AS wAgentLevel,
						@sCreateYearMth AS wEffectYearMth,
						--CONVERT(varchar(6), FORMAT(mae.wUpdDt, 'yyyyMM')) AS wEffectYearMth,
						'' AS wExpireYearMth,
						'INTRO2' AS wType,
						'' AS wIsShareGrp,
						1 AS wShareLevel
					FROM dbo.mAgentExt mae
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = mae.wAgentCodeIn
					INNER JOIN #sDataSet_SetAgentExt ds
						ON ds.wAgentCodeIn = mae.wAgentCodeIn
					WHERE
						mae.wAgentCodeIn_CompRelate != ''
						AND ma.wType = 'AGENT'


					DECLARE @sSetLevelCount INT,
							@sSetLevelRowID BIGINT
					
					SELECT @sSetLevelCount = COUNT(*) FROM #sTmpSettleItemSetLevel;

					EXEC dbo.spaGetRowID @pMainCompNo, 'eSettleItemSetLevel', @sSetLevelCount, @sSetLevelRowID OUTPUT
					SET @sSetLevelRowID -= @sSetLevelCount - 1

					INSERT INTO dbo.eSettleItemSetLevel ( RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wEffectYearMth, wExpireYearMth, wType, wIsShareGrp, wShareLevel )
					SELECT 
						ROW_NUMBER() OVER (ORDER BY wAgentLevel) + @sSetLevelRowID - 1,
						stsisl.wAgentCodeIn, 
						stsisl.wLvlAgentCodeIn, 
						stsisl.wAgentLevel, 
						stsisl.wEffectYearMth, 
						stsisl.wExpireYearMth,
						stsisl.wType, 
						stsisl.wIsShareGrp, 
						stsisl.wShareLevel 
					FROM #sTmpSettleItemSetLevel stsisl

				END;
			ELSE
				IF @pActionType = 'U'
					BEGIN
						SELECT
							@sAgentExtOrgXML = (
												 SELECT
													a.*
												 FROM
													[dbo].[mAgentExt] a
													INNER JOIN #sDataSet_SetAgentExt tmp
													ON a.wAgentCodeIn = tmp.wAgentCodeIn
											   FOR
												 XML RAW('Record'),
													 ROOT('DataSet')
											   );
						--write log when update
							DECLARE @sTranLogXml XML

							SELECT @sTranLogXml = (SELECT 0 AS RowID, tmp.wUpdDt AS wCurDateTime, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCodeIn, ma.RowID AS wRecRid, 'mAgent_wAgentType' as wDataCode, 
							(CASE WHEN tmp.wIsManualAgentType = 'Y' THEN N'手動修改 ' ELSE N'系統修改 ' END) + 
							N'戶口類型: 由' + (CASE WHEN tmp.wAgentType = 'GAMBLERS' THEN N'玩家' ELSE N'代理' END) + N' 轉至 '
							+ (CASE WHEN ma.wAgentType = 'GAMBLERS' THEN N'玩家' ELSE N'代理' END) + N' 備註 :' + ISNULL(tmp.wAgentTypeRemark,'') AS wLogDesc, 
							3 as wOperation, '' as wStatus, '' as wRemark, 
							tmp.wUpdBy as wUpdBy, tmp.wUpdDt as wUpdDt, tmp.wUpdBy as wAuthBy
							FROM #sDataSet_SetAgentExt tmp
							INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = tmp.wAgentCodeIn
							INNER JOIN dbo.mAgent ma ON mae.wAgentCodeIn = ma.wAgentCodeIn
							WHERE ISNULL(tmp.wIsManualAgentType,'N') <> isnull(mae.wIsManualAgentType,'N') OR ISNULL(tmp.wAgentTypeRemark,'') <> ISNULL(mae.wAgentTypeRemark,'') OR ISNULL(tmp.wAgentType,'') <> ISNULL(ma.wAgentType,'')
							FOR XML RAW('Record'), ROOT('DataSet'));

							EXEC spa.SetTranLog @sTranLogXml,'I',@pMainCompNo,'',@pErrCode output,@pErrMsg OUTPUT

				--Update wStopMRecoverCount
						UPDATE
							a
						SET	
							wStopMRecoverCount = wStopMRecoverCount + 1
						FROM
							[dbo].[mAgentExt] a
							INNER JOIN #sDataSet_SetAgentExt tmp
							ON a.wAgentCodeIn = tmp.wAgentCodeIn
						WHERE
							tmp.wStopM != a.wStopM
							AND tmp.wStopM = 'N';

	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
						UPDATE
							t
						SET	-- Can use dbo.fnGetAllFieldNameInTable('mAgentBal','','N','N','Y','tmp') to get below string
					-- No need update wAccAppFormData, wAccAppFormSignRID, wQuestionnaireData
							wOutsideCreditRemark = tmp.wOutsideCreditRemark,
							wIntroducerCredit = tmp.wIntroducerCredit,
							wUpdBy = tmp.wUpdBy,
							wUpdDt = tmp.wUpdDt,
							wStopM = tmp.wStopM,
							wStopSettleTran = tmp.wStopSettleTran,
							wCreditBlackList = tmp.wCreditBlackList,
							wExpCreditAmt = ISNULL(tmp.wExpCreditAmt, t.wExpCreditAmt),
							wStopExp = ISNULL(tmp.wStopExp, t.wStopExp),
							wExpAutoPay = ISNULL(tmp.wExpAutoPay, t.wExpAutoPay),
							wMarketLevelType = ISNULL(tmp.wMarketLevelType, t.wMarketLevelType),
							wSmallAmount = ISNULL(tmp.wSmallAmount, 'N'),
							wRollSMSUnderAgent = ISNULL(tmp.wRollSMSUnderAgent, 'N'),
							wDownloadSunCityApp = ISNULL(tmp.wDownloadSunCityApp, 'N'),
							wSubscribeSunCity = ISNULL(tmp.wSubscribeSunCity, 'N'),
							wIntroSunChat = ISNULL(tmp.wIntroSunChat, 'N'),
							wDoNotDistrubList = ISNULL(tmp.wDoNotDistrubList, 'N'),
							wCardValidFrom = tmp.wCardValidFrom,
							wFirstChoiceMessage = ISNULL(tmp.wFirstChoiceMessage, ''),
							wMembershipClubRemark = ISNULL(tmp.wMembershipClubRemark, ''),
							wInternalUse = ISNULL(tmp.wInternalUse, ''),
							wPlaceOfIssue = ISNULL(tmp.wPlaceOfIssue, ''),
							wBindingSunAppTel = ISNULL(tmp.wBindingSunAppTel, ''),
							wIsSupremacy = ISNULL(tmp.wIsSupremacy, 'N'),
                            wStoreOutPeriodLimit = ISNULL(tmp.wStoreOutPeriodLimit, 'N'),
                            wStoreOutPeriodLimitAmt = ISNULL(tmp.wStoreOutPeriodLimitAmt, 0),
                            wStoreOutOneTimeLimit = ISNULL(tmp.wStoreOutOneTimeLimit, 'N'),
							wStoreOutOneTimeLimitAmt = ISNULL(tmp.wStoreOutOneTimeLimitAmt, 0),
							wIsManualAgentType = ISNULL(tmp.wIsManualAgentType,''),
							wIsPatron = ISNULL(tmp.wIsPatron,''),
							wIsMDCount = ISNULL(tmp.wIsMDCount, 'Y'),
							wMDAdjust = ISNULL(tmp.wMDAdjust, 100),
							wIsNewsSubscripted = ISNULL(tmp.wIsNewsSubscripted,'N'),
							wIsIntroSunChat = ISNULL(tmp.wIsIntroSunChat, 'N'),
							wIsOnDontDisturbList = ISNULL(tmp.wIsOnDontDisturbList, 'N'),
							wAgentTypeRemark = ISNULL(tmp.wAgentTypeRemark, ''),
							wExtGrpProfitRate = ISNULL(tmp.wExtGrpProfitRate, 0),
							wIsExtGrp = ISNULL(tmp.wIsExtGrp, 'N'),
							wLabelCashSecretPlay = ISNULL(tmp.wLabelCashSecretPlay, 'N'),
							wLabelCreditSecretPlay = ISNULL(tmp.wLabelCreditSecretPlay, 'N'),
							wLabelIsFreeMargin = ISNULL(tmp.wLabelIsFreeMargin, 'N'),
							wIsFamous = ISNULL(tmp.wIsFamous, 'N'),
							wSunAppTransferLimit = ISNULL(tmp.wSunAppTransferLimit, 0),
							wIsSpecApprovedCredit = ISNULL(tmp.wIsSpecApprovedCredit, 'N'),
							wProvinceCode = ISNULL(tmp.wProvinceCode,''),
							wCityCode = ISNULL(tmp.wCityCode,''),
							wCountyCode = ISNULL(tmp.wCountyCode,''),
							wStreetCode = ISNULL(tmp.wStreetCode,''),
							wIsCompRelate = t.wIsCompRelate,
							wAgentCodeIn_CompRelate = t.wAgentCodeIn_CompRelate
						FROM
							[dbo].[mAgentExt] t
						INNER JOIN #sDataSet_SetAgentExt tmp
							ON t.wAgentCodeIn = tmp.wAgentCodeIn

						--Agent MD Boss Insert / Update
						DECLARE @sIsPatron char(1), @sMDBossAgentCodeIn varchar(14), @sMDBossCName nvarchar(30), @sMDBossNickName nvarchar(30), @sMDBossSex char(1)
						SELECT TOP 1 @sIsPatron = tmp.wIsPatron, @sMDBossAgentCodeIn = tmp.wMDBossAgentCodeIn, @sMDBossCName = tmp.wMDBossCName,@sMDBossNickName = tmp.wMDBossNickName, @sMDBossSex = tmp.wMDBossSex  FROM #sDataSet_SetAgentExt tmp

						IF @sIsPatron = 'Y' AND ISNULL(@sMDBossCName,'') <> '' AND ISNULL(@sMDBossAgentCodeIn,'') = '' BEGIN
							DECLARE @sMDBossAgentXML XML, @sDefaltMainCageCodeIn varchar(14), @sTelXml xml
							Select @sDefaltMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @pMainCompNo And wCageCode='001'

							SELECT TOP 1 @sMDBossAgentXML = (SELECT 0 AS RowID, @pMainCompNo AS wCompNo, @sDefaltMainCageCodeIn AS wCageCodeIn, 'AUTH' as wType, ma.wGroupNo AS wGroupNo,
								ma.wAgentNo AS wAgentNo, ma.wAgentCode AS wAgentCode, '0' AS wAgentCodeIn, ma.wAgentCode_Src AS wAgentCode_Src, ma.wAgentCode_Old AS wAgentCode_Old, ma.wAgentCode_Display AS wAgentCode_Display,
								ma.wAgentCodeIn as wUpLvlAgentCodeIn, ma.wAgentLevel AS wAgentLevel, 'N' AS wStoreLock, 'N' AS wStoreNegative, @sMDBossCName AS wCName, wMDBossNickName AS wNickName, wMDBossSex AS wSex,  tmp.wUpdDt AS wCreateDate, 
								'A' AS wStatus, 'N' AS wStoreNoInt, 'MDBOSS' AS wAuthIdentity, tmp.wUpdBy AS wUpdBy, tmp.wUpdDt AS wUpdDt, ma.wShareGrp AS wShareGrp
							FROM #sDataSet_SetAgentExt tmp
							INNER JOIN dbo.mAgent ma ON tmp.wAgentCodeIn = ma.wAgentCodeIn
							FOR XML RAW('Record'), ROOT('DataSet'));

							--SELECT @sMDBossAgentXML

							EXEC spa.SetAgentInsert '',@pErrCode output,@pErrMsg output,@pMainCompNo, @sMDBossAgentXML,'0',@sTelXml,@sTelXml
							--AgentDtlResult.wType = "AUTH";
							--AgentDtlResult.wGroupNo = UpLvAgent.wGroupNo;
							--AgentDtlResult.wAgentNo = UpLvAgent.wAgentNo;
							--AgentDtlResult.wAgentCode = UpLvAgent.wAgentCode;
							--AgentDtlResult.wAgentCode_Src = UpLvAgent.wAgentCode_Src;
							--AgentDtlResult.wAgentCode_Old = UpLvAgent.wAgentCode_Old;
							--AgentDtlResult.wAgentCode_Display = UpLvAgent.wAgentCode_Display;
							--AgentDtlResult.wUpLvlAgentCodeIn = UpLvAgent.wAgentCodeIn;
							--AgentDtlResult.wAgentLevel = UpLvAgent.wAgentLevel;
							--AgentDtlResult.wStoreLock = 'N';
							--AgentDtlResult.wStoreNegative = 'N';

						END
						ELSE IF @sIsPatron = 'Y' AND ISNULL(@sMDBossCName,'') <> '' AND ISNULL(@sMDBossAgentCodeIn,'') <> '' BEGIN
							UPDATE ma SET
								wCName = @sMDBossCName,
								wSex = @sMDBossSex,
								wNickName = @sMDBossNickName,
								ma.wUpdDt = tmp.wUpdDt,
								ma.wUpdBy = tmp.wUpdBy
							FROM #sDataSet_SetAgentExt tmp
							inner JOIN dbo.mAgent ma ON tmp.wMDBossAgentCodeIn = ma.wAgentCodeIn
							WHERE 
								ma.wAgentCodeIn = @sMDBossAgentCodeIn
						END
						ELSE IF @sIsPatron = 'N' AND ISNULL(@sMDBossAgentCodeIn,'') <> '' BEGIN
							UPDATE ma SET
								ma.wStatus = 'T',
								ma.wUpdDt = tmp.wUpdDt,
								ma.wUpdBy = tmp.wUpdBy
							FROM #sDataSet_SetAgentExt tmp
							inner JOIN dbo.mAgent ma ON tmp.wMDBossAgentCodeIn = ma.wAgentCodeIn
							WHERE 
								ma.wAgentCodeIn = @sMDBossAgentCodeIn
						END

					   -- Update Rove Data (use temptable get rowid and update using rowilock (marco try 20180320)
					   -- Off by Jacky Confirm by Luis 2018-03-20
					 --  SELECT eri.RowID AS wRoveRID,
						--	sds.wPlaceOfIssue AS wPlaceOfIssue,
						--	ISNULL(pc.wCName + pc.wCSuffix, '') AS wProvince,
						--	ISNULL(cc.wCName + cc.wCSuffix, '') AS wCity,
						--	ISNULL(sc.wCName + sc.wCSuffix, '') AS wStreet, 
						--	sds.wUpdDt AS wUpdDt,
						--	sds.wUpdBy AS wUpdBy
					 --  INTO #sSetAgentExt_RoveIdentity
					 --  FROM dbo.eRoveIdentity AS eri WITH (NOLOCK)
					 --  INNER JOIN #sDataSet_SetAgentExt AS sds ON sds.wAgentCodeIn = eri.wAgentCodeIn
					 --  LEFT JOIN dbo.mCountryDtl AS pc WITH (NOLOCK) ON pc.RowID = sds.wProvinceCode
					 --  LEFT JOIN dbo.mCountryDtl AS cc WITH (NOLOCK) ON cc.RowID = sds.wCityCode
					 --  LEFT JOIN dbo.mCountryDtl AS sc WITH (NOLOCK) ON sc.RowID = sds.wCountyCode
					 --  WHERE eri.wStatus = 'A' AND 
						--(eri.wIDIssuePlace != sds.wPlaceOfIssue or
						--  eri.wProvince != ISNULL(pc.wCName + pc.wCSuffix, '') or
						--  eri.wCity != ISNULL(cc.wCName + cc.wCSuffix, '') or
						--  eri.wStreet != ISNULL(sc.wCName + sc.wCSuffix, ''))


					 --  UPDATE eri
					 --  SET
						--  eri.wIDIssuePlace = rov.wPlaceOfIssue,
						--  eri.wProvince = rov.wProvince,
						--  eri.wCity = rov.wCity,
						--  eri.wStreet = rov.wStreet,
						--  eri.wUpdDt = rov.wUpdDt,
						--  eri.wUpdBy = rov.wUpdBy
					 --  FROM dbo.eRoveIdentity AS eri WITH (ROWLOCK)
					 --  INNER JOIN #sSetAgentExt_RoveIdentity rov ON eri.RowID = rov.wRoveRID

					END;
				ELSE
					IF @pActionType = 'D'
						BEGIN
	        	--DELETE [dbo].[mAgentBal] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetAgentExt);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
							SET @pErrCode = 1;
							RAISERROR ('Deleted operation is not allowed', 16, 1);
						END;

			IF ( @pActionType IN ( 'I', 'U' ) )
				BEGIN
				--TranLog
					SELECT
						@sAgentExtNewXML = (
											 SELECT
												*
											 FROM
												#sDataSet_SetAgentExt
										   FOR
											 XML RAW('Record'),
												 ROOT('DataSet')
										   );

					EXEC [spa].[ProcessTranLog] 'mAgentExt', NULL, @pActionType, @sAgentExtNewXML, @sAgentExtOrgXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				END;
	
			-- Return RowID affected
			SELECT
				wAgentCodeIn = wAgentCodeIn
			FROM
				#sDataSet_SetAgentExt;
	
			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;
			
		END TRY
		BEGIN CATCH
			DECLARE
				@sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000);
	        
			SELECT
				@sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID);
			
			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
				-- transaction created within this sp
					ROLLBACK;
				END;
	        
	        -- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;
	
		EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sTmpSettleItemSetLevel') IS NOT NULL
			DROP TABLE #sTmpSettleItemSetLevel 
		IF OBJECT_ID('tempdb..#sSetAgentExt_RoveIdentity') IS NOT NULL
			DROP TABLE #sSetAgentExt_RoveIdentity 
	END;

GO
