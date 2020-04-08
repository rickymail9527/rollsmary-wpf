SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	--exec [apiSet].[SUN_SetBindingSunAppTel] '1000010856','','',''
	/****Set Binding Sun App Tel****/
	 CREATE PROCEDURE [apiSet].[SUN_SetBindingSunAppTel_offline]
	(
	    @pAgentCodeIn		varchar(14),	    	    
	    @pBindingSunAppTel	NVARCHAR(300), 
	    @pErrCode			INT = 0 OUTPUT,
	    @pErrMsg			NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN

	--declare @result table(
	--	wAgentCodeIn		varchar(14)
	--)

	--select * from @result return


		SET NOCOUNT ON;
		DECLARE  @sXMLStr nvarchar(MAX);

		SET @sXMLStr = ''
				SET @sXMLStr = (SELECT 			
					wAgentCodeIn
					,wOutsideCreditRemark
					,wIntroducerCredit
					,wStopM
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
					,wBindingSunAppTel = @pBindingSunAppTel
					,wUpdBy
					,wUpdDt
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
					,wStatusRecoverCount
				FROM [dbo].[mAgentExt] rt
				WHERE wAgentCodeIn = @pAgentCodeIn
				FOR XML RAW('Record'), ROOT('DataSet'))

				--------------------EXEC UPDATE mAgentExt --------------------------
				IF	ISNULL(@sXMLStr,'') != ''
				BEGIN               
					EXEC spa.SetAgentExt @sXMLStr,'U', 10, 'Y', '', @pErrCode output,@pErrMsg output;
					
					IF @pErrCode > 0 BEGIN
					RAISERROR ('UPDATE mAgentExt ERROR', 16, 1);
					END
				END
				----------------------------------------------------------
				
	END
GO
