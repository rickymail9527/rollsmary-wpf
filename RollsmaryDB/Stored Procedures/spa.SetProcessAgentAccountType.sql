SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [spa].[SetProcessAgentAccountType]
(
	/*
	 版面： 查數易->手動編輯會籍->保存

	 2019-05-27 OP#28928, 保存加case，增加可允許修改類型
	 2019-05-28 OP#28928 因為有機會轉成尊悅,需要CALL QUEUE UPDATE 積分
	 DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
	 EXEC  [spa].[SetProcessAgentAccountType] '1000050316','G03','test',1000001432,34,0,'','Y', @pErrCode OUTPUT, @pErrMsg OUTPUT
     SELECT @pErrCode, @pErrMsg

	*/
	  @pAgentCodeIn VARCHAR(14),    
	  @pAccountType VARCHAR(10),    --會員級別
	  @pRemark      NVARCHAR(500),  --備註
	  @pUpdBy       BIGINT,    
	  @pMainCompNo  INT,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'eAgentAccountTypeTranV2', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sAccountTypeOld VARCHAR(10),
			@sAgentLevel INT,
			@sAccountTypeUpLvl VARCHAR(10),
			@sLeftCodeNew VARCHAR(1),
			@sLeftCodeOld VARCHAR(1),
			@sLeftCodeUpLvl VARCHAR(1);
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = ''; 
		        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

        	DECLARE @sProcessXML  XML;

			IF ISNULL(@pAgentCodeIn,'') = '' OR  ISNULL(@pAccountType,'') = '' OR  ISNULL(@pRemark,'') = '' BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'ERR_PARAM_NULL'
				RAISERROR(@pErrMsg,16,1);
			END

			IF NOT EXISTS(SELECT 1 FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn AND wStatus = 'A')
			BEGIN
			    SET @pErrCode = 1002;
				SET @pErrMsg = N'ERR_AGENT_INVALID'
				RAISERROR(@pErrMsg,16,1);
			END

			SELECT @sAccountTypeOld = wAccountType,@sAgentLevel = wAgentLevel FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn AND wStatus = 'A'

			SET @sLeftCodeNew = LEFT(@pAccountType, 1)
			SET @sLeftCodeOld = LEFT(@sAccountTypeOld, 1)

			IF @sAgentLevel <= 3 BEGIN
			   IF @sLeftCodeNew = 'N' AND @sLeftCodeOld = 'A' BEGIN
			   SET @pErrCode = 1003;
				  SET @pErrMsg = N'LEVEL3尊盈不可以改變會籍'
				  RAISERROR(@pErrMsg,16,1);
			   END
			   ELSE IF NOT (@sLeftCodeNew = 'N' AND @sLeftCodeOld = 'G') BEGIN
			      SET @pErrCode = 1003;
				  SET @pErrMsg = N'上線會籍由身份來判斷，禁止更改'
				  RAISERROR(@pErrMsg,16,1);
			   END
			END
			ELSE BEGIN
			    DECLARE @sYearMth VARCHAR(6) = CONVERT(VARCHAR(6),YEAR(@sNow) * 100 + MONTH(@sNow));  --當前年月
				--取得上級級別
				SELECT @sAccountTypeUpLvl = wAccountType
				FROM mAgent 
				WHERE wAgentCodeIn  IN (
					SELECT TOP 1 wLvlAgentCodeIn 
					FROM dbo.mAgentLevel 
					WHERE wagentcodein = @pAgentCodeIn 
						AND wlvlagentcodein <> @pAgentCodeIn
						AND ((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) OR ISNULL(wExpireYearMth,'') = '') 
					ORDER BY wAgentLevel DESC
				) and wStatus = 'A'

               SET @sLeftCodeUpLvl = LEFT(@sAccountTypeUpLvl, 1)

			   --2019-05-27 OP#28928, 保存加case，增加可允許修改類型
			   IF NOT (@sLeftCodeNew = 'N' 
			       OR (@sLeftCodeOld = 'A' AND @sLeftCodeNew = 'A') 
				   OR (@sLeftCodeOld = 'G' AND @sLeftCodeNew = 'G') 
				   OR (@sLeftCodeOld = 'N' AND @sLeftCodeNew = 'A' AND (@sLeftCodeUpLvl = 'A' OR @sLeftCodeUpLvl = 'S')) 
				   OR (@sLeftCodeOld = 'N' AND @pAccountType = 'G01'AND @sLeftCodeUpLvl = 'G')) BEGIN
				  SET @pErrCode = 1003;
				  SET @pErrMsg = N'上線身份限制，只能更改會籍級別'
				  RAISERROR(@pErrMsg,16,1);
			   END
			END


				
            SELECT @sProcessXML =  (SELECT   RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, 
					wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, 
					wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, 
					wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo, 
					wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, 
					wRelateAgentCodeIn, wAccountType = @pAccountType, wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, 
					wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy = ISNULL(@pUpdBy,0), wUpdDt = @sNow, wTelSMS_IOU, wStoreLock, wStoreNegative, 
					wSort1, wSort2, wSort3, wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, 
					wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity, wAuthBy, 
					wInternalRemark, wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display, 
					wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName, wFirstName, wPinyin, 
					wPhoneOthers, wPhoneSameAsSms, wSmsTested, wWeibo, wQQ, wFacebook, wOtherSocialMedia, 
					wPostalCode, wStaffReferral, wSpokenLang, wSpokenOther, wWrittenLang, wContactMethod, wHasNameCard, 
					wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, wCrtby, wCanBeElite, wIsInterestedInGoft, 
					wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, 
					wHoldStoreCashChip, wOperateAppsPwd, wFailCnt, wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, 
					wIVRPwd, wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, 
					wOtherCageCredit, wOtherCage, wOtherCageType, wPost, wAuShopping, wTelSMS_Foreign, wCounty, 
					wIOUContractNo, wCashIOUContractNo, wRelation, wRelativeName, wRelativeDepartment, wAgentCreateAmt, 
					wOperateBidPwd, wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber, 
					wViewGrp, wWeChat, wIDExpireDate, wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp, wLine, 
					wExpireDatetime, wEliteMember, wOthersIDType, wTelebetCurrCode, wIsSysTelbPw, wTelbCashType, wLvl2CreditContractNo 
			FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn AND wStatus = 'A' FOR XML RAW('Record'),ROOT('DataSet'));

			EXEC [spa].[SetAgentUpdate] 
				@pSessionInfo = '' ,
				@pRowCompNo = @pMainCompNo, 
				@pAction = 'U' ,
				@pMAgent = @sProcessXML,
				@pIsSyncOthLineGrp = 1, 
				@pUsrSMSTel = NULL,
				@pUsrSMSGroupSet = NULL, 
				@pRtnCode = @pErrCode OUTPUT,
				@pErrMessage = @pErrMsg OUTPUT;

            IF ISNULL(@pErrCode,0) != 0 BEGIN
			   RAISERROR(@pErrMsg,16,1);
			END

            SELECT @sProcessXML =  (
                   SELECT RowID  = 0, wDate = @sNow, wAgentCodeIn = @pAgentCodeIn, wAccountTypeFm = @sAccountTypeOld, wAccountTypeTo = @pAccountType, wStatus = '-', 
			        wUpdBy = ISNULL(@pUpdBy,0), wUpdDt = @sNow, wNormalCount = 0, wStarCount = 0, wKingCount = 0, wRollingAmt= 0, wIsManual= 'Y',wRemark = @pRemark
			FOR XML RAW('Record'),ROOT('DataSet'));

			EXEC [spa].[SetAgentAccountTypeTranV2] @sProcessXML,'I',@pMainCompNo,'',@pErrCode OUTPUT,@pErrMsg OUTPUT

			IF ISNULL(@pErrCode,0) != 0 BEGIN
			   RAISERROR(@pErrMsg,16,1);
			END

			--2019-05-28 OP#28928 因為有機會轉成尊悅,需要CALL QUEUE UPDATE 積分
			IF @sAccountTypeOld = 'N01' AND  @pAccountType = 'G01'
			BEGIN
			--NONSHARE_TO_SHARE	
				DECLARE @sSpParam nvarchar(max);

				SET @sSpParam = '@pAgentCodeIn='''+ CONVERT(VARCHAR(14),@pAgentCodeIn) + '''' +
								',@pActionType=''' + CONVERT(VARCHAR(30),'NONSHARE_TO_SHARE') + '''' +
								',@pUpdBy=''' + CONVERT(VARCHAR(20), @pUpdBy) + '''' +
								',@pYearMth=''' + CONVERT(VARCHAR(6),ISNULL(@sYearMth,'')) +  '''' +
								', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
								', @pErrMsg=@pErrMsg OUTPUT' 	--@pErrMsg same with [spa].[ExecuteQueProcs]


			   	EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
				INSERT INTO RollsMary.dbo.eQueProcs
				(
					RowID,
					wCompNo,
					wProcsType,
					wSpName,
					wSpParam,
					wStatus,
					wCrtDt,
					wCrtBy,
					wUpdDt,
					wUpdBy,
					wResponse,
					wPriority
				)
				VALUES
				( 
					@sRowID,	--RowId bigint
					ISNULL(@pMainCompNo,0),	-- wCompNo - int
					'SETWYNNPOINTEXCHANGE',		-- wProcsType - varchar(50)
					'spa.SetWynnPointExchange',		-- wSpName - varchar(50)
					@sSpParam,		--wSpParam - nvarchar(max)
					'O',			-- wStatus - varchar(1)
					SYSDATETIME(), -- wCrtDt - datetime2(7)
					1000000000,             -- wCrtBy - bigint
					SYSDATETIME(), -- wUpdDt - datetime2(7)
					1000000000,             -- wUpdBy - bigint
					N'',           -- wResponse - nvarchar(max)
					5              -- wPriority - int
				)
			END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
					EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
                END;
            ELSE
                THROW;
	    END CATCH
END






GO
