SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****1- mAgentBal(
        RowID bigint IDENTITY(1,1) NOT NULL, ****/
CREATE PROCEDURE [spa].[SetAgentExt]
	(
	/*
	  --2019-06-21 如果接收下線SMS設定和個人化set定不同，同時更新個人化設定
	  --2019-06-26 Fix Call [spa].[SetProcessAgentProfileConditionSet] 傳Param有Error,拋異常
	  --2019-07-12 Fix 同步SMS設定bug
	  --2019-07-15 fix bug,同步SMS設定
	  2019-07-26 10:45:49 OP#31878  批額修改爲多貨幣,用AgentProfileCreditSet DB, 去掉AgentProfileConditionSet的批額信息
	  2019-08-14 16:22:09 AUTH不用Sync Data到  Call [spa].[SetProcessAgentProfileConditionSet  ****s**
	  2019-08-26 16:20 個人化設定和Mary的接收下線訊息（轉碼數和上下數）意義已經不同，不可以同步
	 */
	  @pXML XML,
	  @pActionType CHAR(1), -- I/U/D
	  @pMainCompNo INT,
	  @pRtnTable		CHAR(1),		-- Y | N
	  @pNonceToken VARCHAR(64),
	  @pLogDetail		XML = NULL,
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
			@sAgentExtOrgXML XML,
	        @sBindingTelXML XML;
		DECLARE	@sReturnRowID TABLE
			(
			  wAgentCodeIn VARCHAR(14)
			);
		--SELECT * FROM @sReturnRowID srri RETURN
	        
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

		
		DECLARE @sBindingTel TABLE (
			wAgentCodeIn VARCHAR(14),
			wBindingSunAppTel NVARCHAR(300)
		)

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
			wExtGrpProfitRate NUMERIC(12,6), wIsExtGrp CHAR(1), wLabelCashSecretPlay CHAR(1), wLabelCreditSecretPlay CHAR(1),wLabelIsFreeMargin CHAR(1), wIsFamous CHAR(1), wSunAppTransferLimit NUMERIC(18, 4), wIsSunAppTransfer VARCHAR(1), wIsSpecApprovedCredit CHAR(1)
			,wAgentType varchar(15), wMDBossAgentCodeIn VARCHAR(14), wMDBossCName NVARCHAR(30), wMDBossNickName NVARCHAR(30), wMDBossSex char(1), wProvinceCode varchar(14), wCityCode varchar(14), wCountyCode varchar(14), wStreetCode varchar(14), wIsCompRelate CHAR(1), wAgentCodeIn_CompRelate VARCHAR(14),
			wNationality varchar(3), wFollowByUsrID varchar(15), wAuRemark CHAR(1), wAuRemarkValue NVARCHAR(100), wIsSpecialCreateAcct VARCHAR(1), wSpecialCreateDept VARCHAR(15), wSpecialCreateContent VARCHAR(15), wIsSpecialCreateQualified VARCHAR(1),
			wMDBossBirthDate DATETIME2,wMDBossProvinceCode varchar(14), wMDBossCityCode varchar(14), wMDBossCountyCode varchar(14), wMDBossStreetCode varchar(14),wMDBossNationality varchar(3),
			wOtherLineGrpStoreNegative CHAR(1), wOtherLineGrpStoreNegativeAmt NUMERIC(18,4), wFreeHandlingFee CHAR(1), wIsAgentNameChanged CHAR(1), 
			wProfessionCode VARCHAR(30), wProfessionRemark NVARCHAR(1000), wProfessionPosition NVARCHAR(100), wSourceOfFundCode VARCHAR(30), wSourceOfFundRemark NVARCHAR(1000), wReferrerProfileRID BIGINT, -- added on 30/09/2020 (OP 40782)
			wExcludeSMSNotice CHAR(1)
	    );

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	
		DECLARE @pokerShareGrp nvarchar(10)=(SELECT wValue FROM dbo.mSysTable WHERE wItemCode='POKER_SHARE_GRP')

		                                                                                                                                                                                                    
	    
	    
		DECLARE @sUpdToManualAgentType char(1), @sUpdAgentTypeRemark char(1)
		DECLARE @sCreateYearMth VARCHAR(6), @sCreateCompNo INT, @sCreateCageCodeIn VARCHAR(14)
		BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
				
				DECLARE @curRow INT=1,@wBindingSunAppTel NVARCHAR(300)='',@wAgentCodeIn VARCHAR(14)='',@ROWCOUNT int =0;

				WHILE @curRow <= (SELECT MAX(wRowNum) FROM #sDataSet_SetAgentExt)
				BEGIN  
				            



					SELECT @wBindingSunAppTel=sdssae.wBindingSunAppTel,@wAgentCodeIn=sdssae.wAgentCodeIn FROM #sDataSet_SetAgentExt sdssae WHERE wRowNum=@curRow
		
						INSERT INTO @sBindingTel
						SELECT @wAgentCodeIn,item FROM dbo.fnSplit(@wBindingSunAppTel,',')

						SET @curRow=@curRow+1;
				END
				
			  SET @sBindingTelXML= (SELECT * FROM @sBindingTel FOR XML PATH('Record'),ROOT('DataSet'))
		

			IF (SELECT TOP 1 sdssae.wSunAppTransferLimit FROM #sDataSet_SetAgentExt sdssae ORDER BY sdssae.wSunAppTransferLimit ASC) > 5000000 BEGIN
				SET @pErrCode = 1;
				RAISERROR (N'每日轉賬上限為500萬', 16, 1);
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
							  wIsSunAppTransfer,
							  wIsSpecApprovedCredit,
							  wProvinceCode,
							  wCityCode,
							  wCountyCode,
							  wStreetCode,
							  wIsCompRelate,
							  wAgentCodeIn_CompRelate,
							  wFollowByUsrID,
							  wAuRemark,
							  wAuRemarkValue,
							  wIsSpecialCreateAcct,
							  wSpecialCreateDept,
							  wSpecialCreateContent,
							  wIsSpecialCreateQualified,
							  wOtherLineGrpStoreNegative,
							  wOtherLineGrpStoreNegativeAmt,
							  wFreeHandlingFee,
							  wIsAgentNameChanged,
							  wProfessionCode,
							  wProfessionRemark,
						      wProfessionPosition,
							  wSourceOfFundCode,
							  wSourceOfFundRemark,
							  wReferrerProfileRID,
							  wExcludeSMSNotice
							)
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
						ISNULL(ds.wIsSunAppTransfer,'Y'),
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
						END AS wAgentCodeIn_CompRelate,
						ISNULL(ds.wFollowByUsrID,''),
						ISNULL(ds.wAuRemark,'N'),
						ISNULL(ds.wAuRemarkValue,''),
						ISNULL(ds.wIsSpecialCreateAcct,'N'),
						ISNULL(ds.wSpecialCreateDept,''),
						ISNULL(ds.wSpecialCreateContent,''),
						ISNULL(ds.wIsSpecialCreateQualified,'I'),
						ISNULL(ds.wOtherLineGrpStoreNegative,'N'),
						ISNULL(ds.wOtherLineGrpStoreNegativeAmt,0),
						ISNULL(ds.wFreeHandlingFee, 'N'),
						ISNULL(ds.wIsAgentNameChanged, 'N'),
						ISNULL(ds.wProfessionCode, ''),
						ISNULL(ds.wProfessionRemark, N''),
						ISNULL(ds.wProfessionPosition, N''),
						ISNULL(ds.wSourceOfFundCode, ''),
						ISNULL(ds.wSourceOfFundRemark, N''),
						ISNULL(ds.wReferrerProfileRID, 0),
						ISNULL(ds.wExcludeSMSNotice,'N')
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
							wIsNewsSubscripted = ISNULL(tmp.wIsNewsSubscripted, tmp.wIsNewsSubscripted),
							wIsIntroSunChat = ISNULL(tmp.wIsIntroSunChat, tmp.wIsIntroSunChat),
							wIsOnDontDisturbList = ISNULL(tmp.wIsOnDontDisturbList, 'N'),
							wAgentTypeRemark = ISNULL(tmp.wAgentTypeRemark, ''),
							wExtGrpProfitRate = ISNULL(tmp.wExtGrpProfitRate, 0),
							wIsExtGrp = ISNULL(tmp.wIsExtGrp, 'N'),
							wLabelCashSecretPlay = ISNULL(tmp.wLabelCashSecretPlay, 'N'),
							wLabelCreditSecretPlay = ISNULL(tmp.wLabelCreditSecretPlay, 'N'),
							wLabelIsFreeMargin = ISNULL(tmp.wLabelIsFreeMargin, 'N'),
							wIsFamous = ISNULL(tmp.wIsFamous, 'N'),
							wSunAppTransferLimit = ISNULL(tmp.wSunAppTransferLimit, 0),
							wIsSunAppTransfer = ISNULL(tmp.wIsSunAppTransfer,'Y'),
							wIsSpecApprovedCredit = ISNULL(tmp.wIsSpecApprovedCredit, 'N'),
							wProvinceCode = ISNULL(tmp.wProvinceCode,''),
							wCityCode = ISNULL(tmp.wCityCode,''),
							wCountyCode = ISNULL(tmp.wCountyCode,''),
							wStreetCode = ISNULL(tmp.wStreetCode,''),
							wIsCompRelate = t.wIsCompRelate,
							wAgentCodeIn_CompRelate = t.wAgentCodeIn_CompRelate,
							wFollowByUsrID = ISNULL(tmp.wFollowByUsrID,''),
							t.wAuRemark = ISNULL(tmp.wAuRemark,'N'),
							t.wAuRemarkValue = ISNULL(tmp.wAuRemarkValue,''),
							t.wIsSpecialCreateAcct = ISNULL(tmp.wIsSpecialCreateAcct,'N'),
							t.wSpecialCreateDept = ISNULL(tmp.wSpecialCreateDept,''),
							t.wSpecialCreateContent = ISNULL(tmp.wSpecialCreateContent,''),
							t.wIsSpecialCreateQualified = ISNULL(tmp.wIsSpecialCreateQualified,'I'),
							t.wOtherLineGrpStoreNegative = ISNULL(tmp.wOtherLineGrpStoreNegative,'N'),
							t.wOtherLineGrpStoreNegativeAmt =ISNULL(tmp.wOtherLineGrpStoreNegativeAmt,0),	
							t.wFreeHandlingFee = ISNULL(tmp.wFreeHandlingFee,'N'),
							t.wIsAgentNameChanged = ISNULL(tmp.wIsAgentNameChanged, t.wIsAgentNameChanged),
							t.wProfessionCode = ISNULL(tmp.wProfessionCode, t.wProfessionCode),
							t.wProfessionRemark = ISNULL(tmp.wProfessionRemark, t.wProfessionRemark),
							t.wProfessionPosition = ISNULL(tmp.wProfessionPosition, t.wProfessionPosition),
							t.wSourceOfFundCode = ISNULL(tmp.wSourceOfFundCode, t.wSourceOfFundCode),
							t.wSourceOfFundRemark  = ISNULL(tmp.wSourceOfFundRemark , t.wSourceOfFundRemark),
							t.wReferrerProfileRID = ISNULL(tmp.wReferrerProfileRID, t.wReferrerProfileRID),
							t.wExcludeSMSNotice = ISNULL(tmp.wExcludeSMSNotice, t.wExcludeSMSNotice)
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
								'A' AS wStatus, 'N' AS wStoreNoInt, 'MDBOSS' AS wAuthIdentity, tmp.wUpdBy AS wUpdBy, tmp.wUpdDt AS wUpdDt, ma.wShareGrp AS wShareGrp,
								tmp.wMDBossBirthDate AS wBirthDate,tmp.wMDBossNationality AS wNationality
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
							UPDATE mae SET
								mae.wProvinceCode=tmp.wMDBossProvinceCode,
								mae.wCityCode=tmp.wMDBossCityCode,
								mae.wCountyCode=tmp.wMDBossCountyCode,
								mae.wStreetCode=tmp.wMDBossStreetCode
							FROM #sDataSet_SetAgentExt tmp
							INNER JOIN dbo.mAgentExt mae ON tmp.wMDBossAgentCodeIn = mae.wAgentCodeIn
							WHERE 
								mae.wAgentCodeIn = @sMDBossAgentCodeIn

						END
						ELSE IF @sIsPatron = 'Y' AND ISNULL(@sMDBossCName,'') <> '' AND ISNULL(@sMDBossAgentCodeIn,'') <> '' BEGIN
							UPDATE ma SET
								wCName = @sMDBossCName,
								wSex = @sMDBossSex,
								wNickName = @sMDBossNickName,
								ma.wUpdDt = tmp.wUpdDt,
								ma.wUpdBy = tmp.wUpdBy,
								ma.wBirthDate=tmp.wMDBossBirthDate,
								ma.wNationality=tmp.wMDBossNationality
							FROM #sDataSet_SetAgentExt tmp
							inner JOIN dbo.mAgent ma ON tmp.wMDBossAgentCodeIn = ma.wAgentCodeIn							
							WHERE 
								ma.wAgentCodeIn = @sMDBossAgentCodeIn;

							UPDATE mae SET
								mae.wProvinceCode=tmp.wMDBossProvinceCode,
								mae.wCityCode=tmp.wMDBossCityCode,
								mae.wCountyCode=tmp.wMDBossCountyCode,
								mae.wStreetCode=tmp.wMDBossStreetCode
							FROM #sDataSet_SetAgentExt tmp
							INNER JOIN dbo.mAgentExt mae ON tmp.wMDBossAgentCodeIn = mae.wAgentCodeIn
							WHERE 
								mae.wAgentCodeIn = @sMDBossAgentCodeIn;
															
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
			
			--2019-08-26 16:20 個人化設定和Mary的接收下線訊息（轉碼數和上下數）意義已經不同，不可以同步
			----2019-07-12 同步推廣信息設定到app個人化設定
			--IF (SUNERP.[dbo].[fnGetAgentIsShare](@wAgentCodeIn,'Y') = 'Y') OR  (SUNERP.[dbo].[fnGetAgentIsShare](@wAgentCodeIn,'N') = 'Y' )  BEGIN
			--	;WITH cteDownSet AS (
			--		SELECT ISNULL(ap.RowID,0) AS RowID,ma.wAgentCodeIn AS AgentCodeIn, 
			--			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceivePromoSMS,'N'),ISNULL(ap.IsReceivePromoSMS,'N')) AS IsReceivePromoSMS, 
			--			ISNULL(ap.IsDefaultSetting,'Y') AS IsDefaultSetting,
			--			ISNULL(ap.IsBeforeMarkerNotify,'N') AS IsBeforeMarkerNotify,
			--			--ISNULL(ap.CreditAmt,0) AS CreditAmt, ISNULL(ap.CreditAmtTemp,0) AS CreditAmtTemp, 
			--			--ISNULL(ap.CreditStatus,'O') AS CreditStatus, ISNULL(ap.CurrCode,'HKD') AS CurrCode, 
			--			ISNULL(ap.IsHoldCredit,'N') AS IsHoldCredit, 
			--			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.MarkerReturnDay,0),ISNULL(ap.MarkerReturnDay,0))  AS MarkerReturnDay, 
			--			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsMappingAssistantContact,'N'),ISNULL(ap.IsMappingAssistantContact,'N')) AS IsMappingAssistantContact, 
			--			ISNULL(ap.IsChipIOrCashNotify,'N') AS IsChipIOrCashNotify,
			--			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceiveCashCheckInSMS,'N'),ISNULL(ap.IsReceiveCashCheckInSMS,'N')) AS IsReceiveCashCheckInSMS
			--		FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
			--		LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap WITH(NOLOCK)
			--					ON ap.AgentCodeIn = ma.wAgentCodeIn
			--					AND ap.RecStatus = 'A'  
			--					AND ap.ProfileTranType = 'I'
			--		LEFT JOIN SUNERP.dbo.AgentProfileConditionSet aplvl WITH(NOLOCK)
			--					ON aplvl.AgentCodeIn = ma.wUpLvlAgentCodeIn
			--					AND aplvl.RecStatus = 'A'
			--					AND aplvl.ProfileTranType = 'D'
			--		WHERE ma.wAgentCodeIn = @wAgentCodeIn AND ma.wType = 'AGENT'
			--	)
			--	SELECT  ds.RowID, ds.AgentCodeIn, ProfileTranType = 'I', IsDefaultSetting = 'N', 
			--			ds.IsBeforeMarkerNotify, --ds.CreditAmt, ds.CreditAmtTemp, 
			--			--ds.CreditStatus,ds.CurrCode,
			--			ds.IsHoldCredit,  
			--			ds.MarkerReturnDay, 
			--			ds.IsMappingAssistantContact, 
			--			ds.IsChipIOrCashNotify, 
			--			IsReceiveCashCheckInSMS = ISNULL(ae.wRollSMSUnderAgent,'N'), 
			--			ds.IsReceivePromoSMS, 
			--			RecStatus = 'A', UpdBy = ae.wUpdBy,RecordState = CASE WHEN ds.RowID = 0 THEN 'I' ELSE 'U' END
			--	INTO #SetAgentExt_AgentProfileConditionSetTemp
			--	FROM cteDownSet ds
			--	INNER JOIN [dbo].[mAgentExt] ae ON ae.wAgentCodeIn  = ds.AgentCodeIn
			--	WHERE ds.IsReceiveCashCheckInSMS <> ISNULL(ae.wRollSMSUnderAgent,'N')

			--	IF EXISTS(SELECT 1 FROM #SetAgentExt_AgentProfileConditionSetTemp) BEGIN
			--		DECLARE @sProcessJson NVARCHAR(MAX),
			--				@sBaseJson NVARCHAR(MAX) = N'{
			--									"TestMode": "0",
			--									"NonceToken": "",
			--									"LastUpdDT": ""
			--									}';
			--		SELECT @sProcessJson = (SELECT *,CreditAction = 'SYNC' FROM #SetAgentExt_AgentProfileConditionSetTemp FOR JSON PATH);

			--		EXEC SUNERP.[spa].[SetProcessAgentProfileConditionSet] @sBaseJson,@sProcessJson, 0 ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

			--		IF @pErrCode <> 0 BEGIN
			--			RAISERROR(@pErrMsg,16,1);
			--		END
			--	END
			--END	
			
					 --- Insert wBindingSunAppTel to eUsrSMSTel
				IF @pActionType = 'I' BEGIN
					EXEC spq.SetUsrSMSTelbyBindingTel @pXML = @sBindingTelXML,      -- xml
					                                  @pActionType = 'I',           -- char(1)
					                                  @pMainCompNo = @pMainCompNo,             -- int
					                                  @pUpdBy = 0,                  -- bigint
					                                  @pErrCode = @pErrCode OUTPUT, -- int
					                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				END
				 --- UPDATE eUsrSMSTel wSunBinding
				--EXEC spq.SetUsrSMSTelbyBindingTel @pXML = @sBindingTelXML,      -- xml
				--                                  @pActionType = 'U',           -- char(1)
				--                                  @pMainCompNo = @pMainCompNo,             -- int
				--                                  @pUpdBy = 0,                  -- bigint
				--                                  @pErrCode = @pErrCode OUTPUT, -- int
				--                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)				
             

				--TranLog
					SELECT
						@sAgentExtNewXML = (
											 SELECT
												*,
												@pLogDetail AS LogDetail
											 FROM
												#sDataSet_SetAgentExt
										   FOR
											 XML RAW('Record'),
												 ROOT('DataSet')
										   );

					EXEC [spa].[ProcessTranLog] 'mAgentExt', NULL, @pActionType, @sAgentExtNewXML, @sAgentExtOrgXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
			END;
			--add record status to AgentLabelIdentityHist
			DECLARE @sLabelIdentityHistStopMXml XML
			DECLARE @sLabelIdentityHistBlackListXml XML

			SELECT @sLabelIdentityHistStopMXml = (SELECT 
				mae.wAgentCodeIn AS wAgentCodeIn, 
				'SYSTEM' AS wDepartmentCD,
				dbo.fnGetNowPeriodYearMonth(95) AS wYearMth,
				'STOPM' AS wType,
				mae.wStopM AS wValue,
				mae.wUpdBy AS wUpdBy,
				mae.wUpdDt AS wUpdDt--,
				--'I' AS RecordState
			FROM #sDataSet_SetAgentExt tmp
				INNER JOIN dbo.mAgentExt mae ON tmp.wAgentCodeIn = mae.wAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [spa].[SetAgentLabelIdentityHist] @sLabelIdentityHistStopMXml,@pMainCompNo,'',@pErrCode output,@pErrMsg OUTPUT;

			IF (@pErrCode <> 0) BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			SELECT @sLabelIdentityHistBlackListXml = (SELECT 
				mae.wAgentCodeIn AS wAgentCodeIn, 
				'CENTRALCREDIT' AS wDepartmentCD,
				dbo.fnGetNowPeriodYearMonth(95) AS wYearMth,
				'BLACKLIST' AS wType,
				mae.wCreditBlackList AS wValue,
				mae.wUpdBy AS wUpdBy,
				mae.wUpdDt AS wUpdDt--,
				--'I' AS RecordState
			FROM #sDataSet_SetAgentExt tmp
				INNER JOIN dbo.mAgentExt mae ON tmp.wAgentCodeIn = mae.wAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [spa].[SetAgentLabelIdentityHist] @sLabelIdentityHistBlackListXml,@pMainCompNo,'',@pErrCode output,@pErrMsg OUTPUT;

			IF (@pErrCode <> 0) BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
					wAgentCodeIn = wAgentCodeIn
				FROM
					#sDataSet_SetAgentExt;
			END
	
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
		IF OBJECT_ID('tempdb..#SetAgentExt_AgentProfileConditionSetTemp') IS NOT NULL
			DROP TABLE #SetAgentExt_AgentProfileConditionSetTemp 					
	END;













GO
				wAgentCodeIn = wAgentCodeIn
				FROM
					#sDataSet_SetAgentExt;
			END
	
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
		IF OBJECT_ID('tempdb..#SetAgentExt_AgentProfileConditionSetTemp') IS NOT NULL
			DROP TABLE #SetAgentExt_AgentProfileConditionSetTemp 					
	END;













GO
