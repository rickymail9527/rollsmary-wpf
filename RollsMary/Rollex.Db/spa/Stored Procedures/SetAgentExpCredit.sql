/****93- eSettleItemSet ****/
CREATE PROCEDURE [spa].[SetAgentExpCredit]
(
    @pXML		    XML,
    @pMainCompNo	INT,
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sBeginTranCount		INT = 0,
        @sDocHandle				INT,
        @sNow					DATETIME2
		
    DECLARE @sReturnRowID TABLE (
    	RowID		BIGINT
    )
    
    --For VS DBML/EDMX
    --SELECT * FROM @sReturnRowID; RETURN;
    
    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '', @sNow = dbo.fnUTC8Now() 
    
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
    
    --  AgentExpCredit
    SELECT
    	wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
        *
    INTO
    	#sDataSet_SetAgentExpCredit
    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint, wAgentCodeIn VARCHAR(14), wAgentCode NVARCHAR(20), wAgentCode_Old NVARCHAR(20), wAgentCode_Display NVARCHAR(30), wExpCreditAmt numeric(18, 4), wStopExp char(1), wExpAutoPay char(1), wUpdBy BIGINT, wUpdDt DATETIME2
    )

    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...
    
    BEGIN TRY
		UPDATE #sDataSet_SetAgentExpCredit SET wUpdDt = @sNow;
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

	    -- Try to make the transaction scope as small as possible to reduce locking
        -------------------------------------------------------------------
        -- Update mAgentExt Flag
        -- 如果mAgentExt未有此戶口, 先新增
        -------------------------------------------------------------------
		DECLARE @sXMLmAgentExt NVARCHAR(MAX) = ''

		SET @sXMLmAgentExt = 
            (SELECT 
                ds.wAgentCodeIn,ds.wUpdBy,ds.wUpdDt
			FROM
				#sDataSet_SetAgentExpCredit ds
			LEFT JOIN
				mAgentExt ae ON ds.wAgentCodeIn = ae.wAgentCodeIn
			WHERE
        		ae.wAgentCodeIn IS NULL FOR XML  RAW('Record'), ROOT('DataSet')
            )
        
		IF	(ISNULL(@sXMLmAgentExt,'')!='')
		BEGIN   
			EXEC spa.SetAgentExt @sXMLmAgentExt, 'I', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT

			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE Agent Ext ERROR', 16, 1);
			END
            
		END

		----------- update mAgentExt Flag by latest contact -----------
		SET @sXMLmAgentExt = ''

		SET @sXMLmAgentExt = 
			(SELECT 
				ae.wAgentCodeIn ,
				ae.wOutsideCreditRemark ,
				ae.wIntroducerCredit ,
				lc.wUpdBy ,
				lc.wUpdDt ,
				ae.wStopM ,
				ae.wStopMRecoverCount,
				ae.wStopSettleTran ,
				ae.wCreditBlackList ,
				ae.wLastSettleDt ,
				ae.wLastOverdueSettleDt ,
				lc.wExpCreditAmt ,
				lc.wStopExp ,
				lc.wExpAutoPay ,
				ae.wMarketLevelType ,
				ae.wAccAppFormData ,
				ae.wAccAppFormSignRID ,
				ae.wSmallAmount ,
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
				ae.wLabelIsFreeMargin
			FROM
				#sDataSet_SetAgentExpCredit lc
			INNER JOIN
				mAgentExt ae ON lc.wAgentCodeIn = ae.wAgentCodeIn
		
				FOR XML  RAW('Record'), ROOT('DataSet')
			)
                       
		IF	(ISNULL(@sXMLmAgentExt,'')!='')
		BEGIN                           
			EXEC spa.SetAgentExt @sXMLmAgentExt, 'U', @pMainCompNo, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT
 
			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE SetAgent Ext ERROR', 16, 1);
			END
                
		END		

		-- Return RowID affected
		SELECT
        	RowID = RowID
        FROM
        	#sDataSet_SetAgentExpCredit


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
        
	IF OBJECT_ID('tempdb..#sDataSet_SetAgentExpCredit') IS NOT NULL
		DROP TABLE #sDataSet_SetAgentExpCredit
END