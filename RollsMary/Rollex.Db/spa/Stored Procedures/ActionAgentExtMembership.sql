
CREATE PROCEDURE [spa].[ActionAgentExtMembership] (
      @pXML XML,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64),
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
)
AS
/* Test 
DECLARE @vErrCode INT, @vErrMsg NVARCHAR(200)
EXEC [spa].[ActionAgentExtMembership]
	N'<DataSet><Record wAgentCodeIn="1000010180" wIsNewsSubscripted="Y" wIsIntroSunChat="Y" wIsOnDontDisturbList="Y" wUpdDt="2017-02-20T00:00:00" wUpdBy="1"/></DataSet>',
	'U', 99, '', @vErrCode, @vErrMsg
SELECT @vErrCode, @vErrMsg
*/
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		@vBeginTranCount INT = 0,
		@vNow DATETIME2,
		@vDocHandle INT,
		@vXMLAgentExt NVARCHAR(MAX);

	SET @vBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0, @pErrMsg = '';
	SET @vNow = dbo.fnUTC8Now();

	 BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pXML;
	    
	    --  
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wAgentCodeIn ) ,
                *
        INTO    #sDataSet_AgentExtMembership
        FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
		WITH (
			wAgentCodeIn VARCHAR(14), 
			wIsNewsSubscripted CHAR(1), wIsIntroSunChat CHAR(1), wIsOnDontDisturbList CHAR(1),
			wUpdDt DATETIME2, wUpdBy BIGINT
		);

		 --better don't put everything within try, for example
	     --getting mSysTable value
	     --getting currency, period, mCompany ...

		IF @vBeginTranCount = 0 BEGIN
			BEGIN TRAN;
		END;

		-- UPDATE AgentExt
		-- PRINT [dbo].[fnGetAllFieldNameInTable]('mAgentExt', 'ae', 'N', '', '', '')
		SET @vXMLAgentExt = (
		SELECT
			ae.wAgentCodeIn, ae.wOutsideCreditRemark, ae.wIntroducerCredit, ae.wStopM, ae.wStopMRecoverCount, ae.wStopSettleTran, ae.wCreditBlackList, ae.wLastSettleDt, ae.wLastOverdueSettleDt, ae.wExpCreditAmt, ae.wStopExp, ae.wExpAutoPay, ae.wMarketLevelType, ae.wAccAppFormData, ae.wAccAppFormSignRID, ae.wSmallAmount, ae.wRollSMSUnderAgent, ae.wDownloadSunCityApp, ae.wSubscribeSunCity, ae.wIntroSunChat, ae.wDoNotDistrubList, ae.wCardValidFrom, ae.wFirstChoiceMessage, ae.wMembershipClubRemark, ae.wInternalUse, ae.wPlaceOfIssue, ae.wBindingSunAppTel, ae.wUpdBy, ae.wUpdDt, ae.wIsSupremacy, ae.wStoreOutPeriodLimit, ae.wStoreOutPeriodLimitAmt, ae.wStoreOutOneTimeLimit, ae.wStoreOutOneTimeLimitAmt, ae.wIsManualAgentType, ae.wIsPatron, ae.wIsMDCount, ae.wMDAdjust, 
			wIsNewsSubscripted = tmp.wIsNewsSubscripted, wIsIntroSunChat = tmp.wIsIntroSunChat, wIsOnDontDisturbList = tmp.wIsOnDontDisturbList, 
			ae.wAgentTypeRemark, ae.wExtGrpProfitRate, ae.wIsExtGrp, ae.wLabelCashSecretPlay, ae.wLabelCreditSecretPlay, ae.wLabelIsFreeMargin
		FROM
			dbo.mAgentExt ae
		INNER JOIN
			#sDataSet_AgentExtMembership tmp ON ae.wAgentCodeIn = tmp.wAgentCodeIn
		FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC spa.SetAgentExt @pXML = @vXMLAgentExt, -- xml
		    @pActionType = 'U', -- char(1)
		    @pMainCompNo = @pMainCompNo, -- int
		    @pNonceToken = @pNonceToken, -- varchar(64)
		    @pErrCode = @pErrCode OUTPUT, -- int
		    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)		

	END TRY
	BEGIN CATCH
		DECLARE @vErrorNum INT ,
			@vCatchErrorMessage NVARCHAR(4000) ,
			@xstate INT ,
			@vProcedureName VARCHAR(100) ,
			@vRtnCodeLog INT ,
			@vErrMessageLog NVARCHAR(4000);
		
		SET  @vErrorNum = ERROR_NUMBER();
		SET  @vCatchErrorMessage = ERROR_MESSAGE();
		SET  @xstate = XACT_STATE();
		SET  @vProcedureName = OBJECT_NAME(@@PROCID);
		
		IF ISNULL(@pErrCode, 0) = 0
			BEGIN
				SET @pErrCode = 999;
			END;
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @vErrorNum, ') ',
							  @vCatchErrorMessage);
		
		IF @vBeginTranCount = 0 BEGIN
			IF @xstate != 0
				ROLLBACK;
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
		END
		ELSE
			THROW;
	END CATCH
	
	EXEC sp_xml_removedocument @vDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_AgentExtMembership') IS NOT NULL
		DROP TABLE #sDataSet_AgentExtMembership
END