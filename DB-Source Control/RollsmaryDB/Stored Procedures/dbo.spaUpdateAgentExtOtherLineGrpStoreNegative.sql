SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaUpdateAgentExtOtherLineGrpStoreNegative] 
(
/*
 版面: Rollex舊版->戶口Dtl
2018-11-08  存卡可負數(只可負自己館)
外線要獨立Set返可負數(mAgentExt加新column, 外線存卡睇新column, 唔影響RollMary)
*/
	@pAgentCodeIn VARCHAR(14),--AgentCodeIn
	@pOtherLineGrpStoreNegative CHAR(1),
	@pOtherLineGrpStoreNegativeAmt NUMERIC(18,4),
	@pUpdBy BIGINT,
	@pRtnCode 				INT = -1 OUTPUT,
	@pErrMessage			NVARCHAR(MAX) = '' OUTPUT

)
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @dExtDataXml XML,
			@sRowCompNo int;


	SELECT @sRowCompNo = wCompNo FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn;

	IF EXISTS(SELECT 1 FROM dbo.mAgentExt WHERE wAgentCodeIn = @pAgentCodeIn)
	BEGIN
		SET @dExtDataXml = ( 
			SELECT @pAgentCodeIn AS wAgentCodeIn,
			   @pOtherLineGrpStoreNegative AS wOtherLineGrpStoreNegative,
			   @pOtherLineGrpStoreNegativeAmt AS wOtherLineGrpStoreNegativeAmt,
			   ISNULL(@pUpdBy, ae.wUpdBy) AS wUpdBy, 
			   dbo.fnUTC8Now() AS wUpdDt,
               ae.wOutsideCreditRemark,
               ae.wIntroducerCredit,
               ae.wStopM,
               ae.wStopMRecoverCount,
               ae.wStopSettleTran,
               ae.wCreditBlackList,
               ae.wLastSettleDt,
               ae.wLastOverdueSettleDt,
               ae.wExpCreditAmt,
               ae.wStopExp,
               ae.wExpAutoPay,
               ae.wMarketLevelType,
               ae.wAccAppFormData,
               ae.wAccAppFormSignRID,
               ae.wSmallAmount,
               ae.wRollSMSUnderAgent,
               ae.wDownloadSunCityApp,
               ae.wSubscribeSunCity,
               ae.wIntroSunChat,
               ae.wDoNotDistrubList,
               ae.wCardValidFrom,
               ae.wFirstChoiceMessage,
               ae.wMembershipClubRemark,
               ae.wInternalUse,
               ae.wPlaceOfIssue,
               ae.wBindingSunAppTel,
               ae.wIsSupremacy,
               ae.wStoreOutPeriodLimit,
               ae.wStoreOutPeriodLimitAmt,
               ae.wStoreOutOneTimeLimit,
               ae.wStoreOutOneTimeLimitAmt,
               ae.wIsManualAgentType,
               ae.wIsPatron,
               ae.wIsMDCount,
               ae.wMDAdjust,
               ae.wIsNewsSubscripted,
               ae.wIsIntroSunChat,
               ae.wIsOnDontDisturbList,
               ae.wAgentTypeRemark,
               ae.wExtGrpProfitRate,
               ae.wIsExtGrp,
               ae.wLabelCashSecretPlay,
               ae.wLabelCreditSecretPlay,
               ae.wLabelIsFreeMargin,
               ae.wIsFamous,
               ae.wSunAppTransferLimit,
               ae.wIsSpecApprovedCredit,
               ae.wProvinceCode,
               ae.wCityCode,
               ae.wCountyCode,
               ae.wStreetCode,
               ae.wIsCompRelate,
               ae.wAgentCodeIn_CompRelate,
               ae.wStatusRecoverCount,
               ae.wFollowByUsrID,
               ae.wAuRemark,
               ae.wAuRemarkValue,
               ae.wIsSpecialCreateAcct,
               ae.wSpecialCreateDept,
               ae.wSpecialCreateContent,
			   ae.wIsAgentNameChanged
			  FROM  dbo.mAgentExt AS ae
			  WHERE ae.wAgentCodeIn = @pAgentCodeIn
			  FOR XML RAW('Record'), ROOT('DataSet'));

			
			EXEC [spa].[SetAgentExt] @dExtDataXml, 'U', @sRowCompNo, 'Y', '',NULL, @pRtnCode, @pErrMessage;
	END
	ELSE
	BEGIN
		SELECT @dExtDataXml = ( 
			SELECT @pAgentCodeIn AS wAgentCodeIn,
			   @pOtherLineGrpStoreNegative AS wOtherLineGrpStoreNegative,
			   @pOtherLineGrpStoreNegativeAmt AS wOtherLineGrpStoreNegativeAmt,
			   @pUpdBy AS wUpdBy, 
			   dbo.fnUTC8Now() AS wUpdDt
			   FOR XML RAW('Record'), ROOT('DataSet'));
		EXEC [spa].[SetAgentExt] @dExtDataXml, 'I', @sRowCompNo, 'Y', '',NULL, @pRtnCode, @pErrMessage

	END
  
END
GO
