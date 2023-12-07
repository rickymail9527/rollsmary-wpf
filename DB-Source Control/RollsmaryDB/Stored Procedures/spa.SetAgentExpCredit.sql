SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
        --------------------------------------------,-----------------------
		DECLARE @sXMLmAgentExt NVARCHAR(MAX) = '',
				@sXMLmAgent NVARCHAR(MAX) = '';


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
			EXEC spa.SetAgentExt @sXMLmAgentExt, 'I', @pMainCompNo, 'Y', @pNonceToken,NULL, @pErrCode OUTPUT, @pErrMsg OUTPUT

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
				ae.wLabelIsFreeMargin,
				ae.wIsFamous,
				ae.wSunAppTransferLimit,
				ae.wIsSunAppTransfer,
				ae.wIsSpecApprovedCredit,
				ae.wProvinceCode,
				ae.wCityCode,
				ae.wCountyCode,
				ae.wStreetCode,
				ae.wIsCompRelate,
				ae.wAgentCodeIn_CompRelate,
				ae.wIsAgentNameChanged,
				ae.wIsCFTransfer
			FROM
				#sDataSet_SetAgentExpCredit lc
			INNER JOIN
				mAgentExt ae ON lc.wAgentCodeIn = ae.wAgentCodeIn
		
				FOR XML  RAW('Record'), ROOT('DataSet')
			)
                       
		IF	(ISNULL(@sXMLmAgentExt,'')!='')
		BEGIN                           
			EXEC spa.SetAgentExt @sXMLmAgentExt, 'U', @pMainCompNo, 'Y', @pNonceToken,NULL, @pErrCode OUTPUT, @pErrMsg OUTPUT
 
			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE SetAgent Ext ERROR', 16, 1);
			END
                
		END	


		SET @sXMLmAgent = (
			SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode, ma.wAgentCodeIn, ma.wCName, ma.wEName,
					ma.wNickName, ma.wSex, ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll, ma.wIDType, ma.wIDNo,
					ma.wNationality, ma.wProvince, ma.wLang1, ma.wLang2, ma.wEmail, ma.wRemark, ma.wGroupRemark, ma.wWebPassword,
					ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wIntroducerCodeIn, ma.wIntroducerCodeIn2, ma.wIntroducerRemark,
					ma.wAllLevelAgentCodeIn, ma.wMemberCardNo, ma.wAuComm, ma.wAuStore, ma.wAuIOU, ma.wAuRoom, ma.wAuTicket,
					ma.wAuExp, ma.wAuStoreBook, ma.wAuOther, ma.wAuOtherRemark, ma.wRelateAgentCodeIn, ma.wAccountType,
					ma.wAccountType1, ma.wCreateDate, ma.wTerminateDate, ma.wLineGrp, ma.wStatus, ma.wCurAgentCodeIn,
					ma.wCurAgentCode, ma.wType, 
					wUpdBy = lc.wUpdBy, 
					wUpdDt = lc.wUpdDt, 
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
					ma.wLvl2CreditContractNo ,
					ma.wGroupID
			FROM dbo.mAgent ma
			INNER JOIN #sDataSet_SetAgentExpCredit lc
				ON lc.wAgentCodeIn = ma.wAgentCodeIn
		FOR XML RAW('Record'), ROOT('DataSet'));

		IF	(ISNULL(@sXMLmAgent,'')!='')
		BEGIN 
			EXEC spa.SetAgent @pXML = @sXMLmAgent, -- xml
				@pActionType = 'U', -- char(1)
				@pMainCompNo = @pMainCompNo, -- int
				@pNonceToken = @pNonceToken, -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE SetAgent ERROR', 16, 1);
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
GO
