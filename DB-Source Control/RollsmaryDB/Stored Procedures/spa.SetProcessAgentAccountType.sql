SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAgentAccountType]
(
	/*
	 版面： 查數易->手動編輯會籍->保存

	 2019-05-27 OP#28928, 保存加case，增加可允許修改類型
	 2019-05-28 OP#28928 因為有機會轉成尊悅,需要CALL QUEUE UPDATE 積分
	 2019-09-10 OP#33491, LEVEL3的尊悅戶口可以更改到任何級別（尊悅標準，尊悅星級，尊悅王者），尊華會可以改到尊悅層級 
	 2019-09-27,OP#32175,新增字段wNewStarCount，wPopStarCount，刪除字段wNormalCount 
	 2019-10-09,OP#32175,新增字段wPrePopStarCount,wPreStarCount
	 2019-10-16,OP#33693,1.再沒有任何升降級的限制，任何level都可以隨時更改會籍 2.身份限制還是存在，上線是代理，下線必是尊盈，上線是玩家，下線必定是尊悅，如果上線是股東，下線只能是尊盈
     2019-10-24,OP#32175,保存記錄改為調用[spa].[SetAgentAccountTypeTranV4]
	 2019-10-25,OP#33693, fix 身份限制check
	 2019-10-30,手動都要Call AgentAccTypeSnapshot
	 2019-11-14_12:19:24  [spa].[SetAgentUpdate] 更新參數, 僅來自手動更新籍/重新計算會籍(wAccountType)的Update, 才需要更新wAccountType,要傳pIsNeedUpdateAccountType='Y',  pUpdDataSource額外的信息
	 2019-12-04_18:40:59  OP#32175, OP#34846 調用 ManualChangeAgentAccountTypeUpDownV4更新手動更改

	 DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
	 EXEC  [spa].[SetProcessAgentAccountType] '1000050316','G03','test',1000001432,34,0,'','Y', @pErrCode OUTPUT, @pErrMsg OUTPUT
     SELECT @pErrCode, @pErrMsg

	*/
	  @pAgentCodeIn VARCHAR(14),    
	  @pAccountType VARCHAR(10),    --會員級別 (級別說明:LEFT(@pAccountType,1) N 尊華,G 尊悅, A 尊盈,S 尊皇)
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
			@sAgentType VARCHAR(15),
			@sIsShareAgent CHAR(1) = 'N',
			@sLeftCodeNew VARCHAR(1),
			@sLeftCodeOld VARCHAR(1),
			@sLeftCodeUpLvl VARCHAR(1),
			@sIsShareAgentUpLvl  CHAR(1) = 'N',
			@sAccountTypeUpLvl VARCHAR(10),
			@sAgentTypeUpLvl VARCHAR(15),
			@sAgentCodeInUpLvl VARCHAR(14);
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = ''; 
		        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

        	DECLARE @sProcessXML  XML,
			        @sProcessBaseJson NVARCHAR(MAX),
			        @sProcessJson NVARCHAR(MAX);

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

			SELECT @sAccountTypeOld = wAccountType,@sAgentLevel = wAgentLevel,@sAgentType = wAgentType FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn AND wStatus IN ('A', 'I')

			SET @sLeftCodeNew = LEFT(@pAccountType, 1)
			SET @sLeftCodeOld = LEFT(@sAccountTypeOld, 1)
			--N 尊華,G 尊悅, A 尊盈,S 尊皇
			--IF @sAgentLevel < 3 BEGIN
			--   IF @sLeftCodeNew = 'N' AND @sLeftCodeOld = 'A' BEGIN --A尊盈 --> N尊華 不允許
			--   SET @pErrCode = 1003;
			--	  SET @pErrMsg = CONCAT(N'LEVEL',@sAgentLevel,N'尊盈不可以改變會籍(尊盈-->尊華)')
			--	  RAISERROR(@pErrMsg,16,1);
			--   END
			--   ELSE IF NOT (@sLeftCodeNew = 'N' AND @sLeftCodeOld = 'G') BEGIN
			--      SET @pErrCode = 1003;
			--	  SET @pErrMsg = CONCAT(N'上線會籍由身份來判斷，禁止更改','(LEVEL',@sAgentLevel,')');
			--	  RAISERROR(@pErrMsg,16,1);
			--   END
			--END
			-- 2019-09-10 OP#33491, LEVEL3的尊悅戶口可以更改到任何級別（尊悅標準，尊悅星級，尊悅王者），尊華會可以改到尊悅層級
			--ELSE IF(@sAgentLevel = 3) BEGIN
			--  IF @sLeftCodeNew = 'N' AND @sLeftCodeOld = 'A' BEGIN
			--      SET @pErrCode = 1003;
			--	  SET @pErrMsg = N'LEVEL3尊盈不可以改變會籍(尊盈-->尊華)'
			--	  RAISERROR(@pErrMsg,16,1);
			--   END
			--   ELSE IF NOT ((@sLeftCodeOld = 'G' AND @sLeftCodeNew = 'N') OR (@sLeftCodeOld = 'G' AND @sLeftCodeNew = 'G') OR (@sLeftCodeOld = 'N' AND @sLeftCodeNew = 'G')) BEGIN
			--      SET @pErrCode = 1003;
			--	  SET @pErrMsg = N'上線會籍由身份來判斷，禁止更改'
			--	  RAISERROR(@pErrMsg,16,1);
			--  END
			--END
			--ELSE BEGIN
			   
			--	--取得上級級別
			--	SELECT @sAccountTypeUpLvl = wAccountType
			--	FROM mAgent 
			--	WHERE wAgentCodeIn  IN (
			--		SELECT TOP 1 wLvlAgentCodeIn 
			--		FROM dbo.mAgentLevel 
			--		WHERE wagentcodein = @pAgentCodeIn 
			--			AND wlvlagentcodein <> @pAgentCodeIn
			--			AND ((wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ) OR ISNULL(wExpireYearMth,'') = '') 
			--		ORDER BY wAgentLevel DESC
			--	) and wStatus = 'A'

   --            SET @sLeftCodeUpLvl = LEFT(@sAccountTypeUpLvl, 1)

			--   --2019-05-27 OP#28928, 保存加case，增加可允許修改類型
			--   IF NOT (@sLeftCodeNew = 'N' 
			--       OR (@sLeftCodeOld = 'A' AND @sLeftCodeNew = 'A') 
			--	   OR (@sLeftCodeOld = 'G' AND @sLeftCodeNew = 'G') 
			--	   OR (@sLeftCodeOld = 'N' AND @sLeftCodeNew = 'A' AND (@sLeftCodeUpLvl = 'A' OR @sLeftCodeUpLvl = 'S')) 
			--	   OR (@sLeftCodeOld = 'N' AND @pAccountType = 'G01'AND @sLeftCodeUpLvl = 'G')) BEGIN
			--	  SET @pErrCode = 1003;
			--	  SET @pErrMsg = N'上線身份限制，只能更改會籍級別'
			--	  RAISERROR(@pErrMsg,16,1);
			--   END
			--END

		    --2019-10-16,OP#33693,1.再沒有任何升降級的限制，任何level都可以隨時更改會籍   2.身份限制還是存在，上線是代理，下線必是尊盈，上線是玩家，下線必定是尊悅，如果上線是股東，下線只能是尊盈
            --獲取上線身份( wAgentLevel =3 ) 

            IF EXISTS(SELECT 1 FROM dbo.mAgentBal mab  INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mab.wAgentCodeIn
                      WHERE  (ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0
					  AND ma.wStatus IN ('A', 'I') AND mab.wAgentCodeIn = @pAgentCodeIn) BEGIN
                    SET @sIsShareAgent = 'Y';
			END

			DECLARE @sYearMth VARCHAR(6) = CONVERT(VARCHAR(6),@sNow,112);  --當前年月
			IF @sAgentLevel <= 3 BEGIN
			    SET @sAgentTypeUpLvl = @sAgentType;
				SET @sIsShareAgentUpLvl = @sIsShareAgent;
			END 
			ELSE BEGIN
				SELECT  @sAgentTypeUpLvl = ma.wAgentType ,@sAgentCodeInUpLvl= ma.wAgentCodeIn
				FROM dbo.mAgentLevel mal
				INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
				WHERE mal.wagentcodein = @pAgentCodeIn 
					AND ((mal.wExpireYearMth >= @sYearMth and mal.wEffectYearMth <= @sYearMth ) OR ISNULL(mal.wExpireYearMth,'') = '') 
					AND mal.wAgentLevel = 3

				IF EXISTS(SELECT 1 FROM dbo.mAgentBal mab  INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mab.wAgentCodeIn
                    WHERE  (ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0
					AND ma.wStatus IN ('A', 'I') AND mab.wAgentCodeIn = @sAgentCodeInUpLvl) BEGIN
                SET @sIsShareAgentUpLvl = 'Y';
			    END
			END

			--上線是代理，下線必是尊盈，上線是玩家，下線必定是尊悅，如果上線是股東，下線只能是尊盈,股東必是尊皇
			IF @sIsShareAgent = 'Y' BEGIN
			   IF @sLeftCodeNew <> 'S'  BEGIN
					SET @pErrCode = 1003;
					SET @pErrMsg = N'身份限制，只能是尊皇'
					RAISERROR(@pErrMsg,16,1);
			   END
			END
			ELSE IF ISNULL(@sAgentTypeUpLvl,'') = 'AGENT' OR @sIsShareAgentUpLvl = 'Y' BEGIN
			  IF @sLeftCodeNew NOT IN ('N','A') BEGIN
				IF @sAgentLevel <= 3 BEGIN
				   SET @pErrMsg = N'身份限制，只能是尊盈'
				END ELSE BEGIN
				   SET @pErrMsg = N'上線身份限制，下線只能是尊盈'
				END
				SET @pErrCode = 1003;
                RAISERROR(@pErrMsg,16,1);
			  END
			END
			ELSE BEGIN
			  IF @sLeftCodeNew NOT IN ('N','G') BEGIN
			    IF @sAgentLevel <= 3 BEGIN
				   SET @pErrMsg = N'身份限制，只能是尊悅'
				END ELSE BEGIN
				   SET @pErrMsg = N'上線身份限制，下線只能是尊悅'
				END
				SET @pErrCode = 1003;
                RAISERROR(@pErrMsg,16,1);
			   END
			END

			--2019-12-02_09:58:03  OP#32175, OP#34846 調用 ManualChangeAgentAccountTypeUpDownV4更新手動更改
			DECLARE @sUpdDataTableRid BIGINT = 0;
			SELECT @sUpdDataTableRid = ma.RowID FROM Rollsmary.dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
			SET @sProcessBaseJson = ''
			SET @sProcessJson = ''
			SELECT @sProcessBaseJson = (
						SELECT pDate = @sNow, TestModel = 0, UpdDataSource = 'spa.SetProcessAgentAccountType',
								UpdDataAction = 'MANUAL_CHG_ACCT_TYPE', UpdDataTableName = 'mAgent', UpdDataTableRid = @sUpdDataTableRid,
								Remark = @pRemark, SysRemark = CONCAT(N'#RF108手動編輯會籍 AgentCodeIn=',  @pAgentCodeIn,
									' From=',@sAccountTypeOld,' To=', @pAccountType,
									',UpdBy=', @pUpdBy) ,UpdBy = ISNULL(@pUpdBy,0),
								ReturnResultSet = 'Y'
								FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
					);

			SELECT @sProcessJson = (
				SELECT wAgentCodeIn =  @pAgentCodeIn,
						wDate = @sNow, 
						wAccountTypeFm = @sAccountTypeOld,
						wAccountTypeTo = @pAccountType,
						wIsResetMemberLevelDt = 'Y'
					FOR JSON PATH				
			);

			exec [spa].[ManualChangeAgentAccountTypeUpDownV4] @pBaseJson = @sProcessBaseJson,
				@pJson = @sProcessJson,
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT

			IF ISNULL(@pErrCode,0) != 0 BEGIN
			   RAISERROR(@pErrMsg,16,1);
			END
			--2019-11-1加完記錄再update mAgent，這樣同步給一熊等才不會有問題
			--SELECT @sProcessXML =  (
            --       SELECT RowID  = 0, wDate = @sNow, wAgentCodeIn = @pAgentCodeIn, wAccountTypeFm = @sAccountTypeOld, wAccountTypeTo = @pAccountType, wStatus = '-', 
			--        wUpdBy = ISNULL(@pUpdBy,0), wUpdDt = @sNow, wNewStarCount = 0, wPrePopStarCount = 0,wPopStarCount = 0,wPreStarCount = 0, wStarCount = 0, wKingCount = 0, wRollingAmt= 0, wIsManual= 'Y',wRemark = @pRemark
			--FOR XML RAW('Record'),ROOT('DataSet'));

			--EXEC [spa].[SetAgentAccountTypeTranV2] @sProcessXML,'I',@pMainCompNo,'',@pErrCode OUTPUT,@pErrMsg OUTPUT
            /*
			SELECT @sProcessBaseJson = ( SELECT 0 AS TestMode, '' AS NonceToken ,@sNow AS LastUpdDT FOR JSON PATH);
			SELECT @sProcessJson =  (
                   SELECT RowID  = 0, wDate = @sNow, wAgentCodeIn = @pAgentCodeIn, wAccountTypeFm = @sAccountTypeOld, wAccountTypeTo = @pAccountType, wStatus = '-', 
			        wUpdBy = ISNULL(@pUpdBy,0), wUpdDt = @sNow, wNewStarCount = 0, wPrePopStarCount = 0,wPopStarCount = 0,wPreStarCount = 0, wStarCount = 0, wKingCount = 0, wRollingAmt= 0, wIsManual= 'Y',wRemark = @pRemark
			FOR JSON PATH);
			EXEC [spa].[SetAgentAccountTypeTranV4] @sProcessBaseJson, @sProcessJson,'I',@pMainCompNo,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT

			IF ISNULL(@pErrCode,0) != 0 BEGIN
			   RAISERROR(@pErrMsg,16,1);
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
					wExpireDatetime, wEliteMember, wOthersIDType, wTelebetCurrCode, wIsSysTelbPw, wTelbCashType, wLvl2CreditContractNo,
					pIsNeedUpdateAccountType = 'Y',
					pUpdDataSource = 'spa.SetProcessAgentAccountType'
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

			--2019-10-30  Update AgentAccTypeSnapshot
			SELECT @sProcessXML = (
				SELECT r.AgentCodeIn,r.YearMth,r.AccountType,r.UpdDT,
					  CASE WHEN aats.AgentCodeIn IS NOT NULL THEN 'U' ELSE 'I' END AS RecordState 
				FROM (
					SELECT @pAgentCodeIn AS AgentCodeIn,
						CONVERT(VARCHAR(6),@sNow,112) AS YearMth,
						@pAccountType AS AccountType,
						@sNow AS UpdDT
				) r
				LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot aats
					ON r.AgentCodeIn = aats.AgentCodeIn
					AND aats.YearMth = r.YearMth
				WHERE (@sAccountTypeOld = 'N01' AND @pAccountType <> 'N01')
					AND (aats.AgentCodeIn IS NULL OR aats.AccountType = 'N01')
				FOR XML RAW('Record'),ROOT('DataSet')
			);

			EXEC SUNERP.spa.SetAgentAccTypeSnapshot @pXML = @sProcessXML,                 -- xml
												 @pMainCompNo = @pMainCompNo,             -- int
												 @pTestMode = @pTestMode,               -- int
												 @pNonceToken = NULL,            -- varchar(64)
												 @pErrCode = @pErrCode OUTPUT, -- int
												 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode <> 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);	
			END	
			*/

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
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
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
