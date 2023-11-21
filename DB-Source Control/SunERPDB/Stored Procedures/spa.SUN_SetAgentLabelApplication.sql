SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SUN_SetAgentLabelApplication]
(   
	  @pRowID BIGINT,
	  @pRecStatus CHAR(1),
	  @pActionType CHAR(1), -- I/U/C
	  @pIsExamined BIT,
	  @pMainCompNo INT,
	  @pDtlJson NVARCHAR(MAX),
	  @pExecutedBy BIGINT,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) ,
	  @pUpdatedRowID BIGINT OUTPUT,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

        ----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentLabelApplication', -- For RowID
			@sThisDtlTableName	VARCHAR(50) = 'AgentLabelApplicationDtl',
			@sRowID BIGINT,
			@sDtlRowID BIGINT,
			@sMainType VARCHAR(30),
			@sAppliedAmt NUMERIC(18, 4),
			@sCurrCode VARCHAR(3),
			@sDtlRecordState CHAR(1),
			@sLoopStart INT = 1,
            @sBeginTranCount	INT = 0,
			@sTotalPendingUpdatedRecords INT,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sAgAAgentCodeIn VARCHAR(14);
		
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

		--DECLARE @sReturnRowID TABLE (
	 --   	RowID		BIGINT
	 --   )

		--SELECT RowID from @sReturnRowID
		--RETURN
		DECLARE @sDtlTable TABLE(
			RowNum INT,
			RowID BIGINT,
			MainType VARCHAR(30),
			RecordState CHAR(1)
		)
		INSERT INTO
			@sDtlTable
		SELECT 
			RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
			RowID,
			MainType,
			RecordState
		FROM OPENJSON(@pDtlJson) WITH (
		RowID BIGINT '$.RowID', 
		MainType VARCHAR(30) '$.MainType',
		RecordState CHAR(1) '$.RecordState')
	SELECT @sTotalPendingUpdatedRecords = COUNT(1) FROM @sDtlTable
    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
		IF @pActionType = 'I'
		BEGIN
			EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
			INSERT INTO [dbo].[AgentLabelApplication]
			(
				RowID
			)
			VALUES(
				@sRowID)

			WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
				BEGIN
					SELECT
						@sMainType = MainType
					FROM
						@sDtlTable 
					WHERE 
						RowNum = @sLoopStart
					EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
					INSERT INTO 
						dbo.AgentLabelApplicationDtl
					(
						RowID,
						RefRID,
						MainType,
						RecStatus,
						CrtTimestamp,
						CreatedBy,
						UpdDt,
						UpdBy
					)
					SELECT
						@sDtlRowID, 
						@sRowID,
						@sMainType,
						'A',
						@sNow,
						@pExecutedBy,
						@sNow,
						@pExecutedBy		
					Set @sLoopStart = @sLoopStart + 1
				END
        END
		ELSE 
		BEGIN
			SET @sRowID = @pRowID
			IF @pActionType = 'U'
			BEGIN
				DECLARE @sRecStatus CHAR(1)
				SELECT @sRecStatus = RecStatus, @sAgAAgentCodeIn = AgentCodeIn FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'AGLABEL_APP'
				IF @pRecStatus IN ('W', 'P', 'A') AND @sRecStatus IN ('W', 'P', 'A', 'R', 'T')
				BEGIN
					WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
					BEGIN
						SELECT
							@sDtlRowID = RowID,
							@sMainType = MainType,
							@sDtlRecordState = RecordState
						FROM
							@sDtlTable 
						WHERE 
							RowNum = @sLoopStart

						IF @sDtlRecordState = 'I' BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
							INSERT INTO 
								dbo.AgentLabelApplicationDtl
							(
								RowID,
								RefRID,
								MainType,
								RecStatus,
								CrtTimestamp,
								CreatedBy,
								UpdDt,
								UpdBy
							)
							SELECT
								@sDtlRowID, 
								@sRowID,
								@sMainType,
								'A',
								@sNow,
								@pExecutedBy,
								@sNow,
								@pExecutedBy	
						END
						ELSE IF @sDtlRecordState = 'U' BEGIN			
							UPDATE 
								pad
							SET
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.AgentLabelApplicationDtl pad
							WHERE 
								pad.RowID = @sDtlRowID
						END
						ELSE IF @sDtlRecordState = 'D' BEGIN			
							UPDATE 
								pad
							SET
								RecStatus = 'T',
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.AgentLabelApplicationDtl pad
							WHERE 
								pad.RowID = @sDtlRowID
						END
						Set @sLoopStart = @sLoopStart + 1
					END

					-- OP#42114, 當審批人APPROVE申請時, 標籤根據申請類型自動轉成"合資不達標" 或 移除標籤
					IF (@pIsExamined = 1 AND @pRecStatus = 'A' AND @sRecStatus = 'P')
					BEGIN
						DECLARE @sAgentIdentityXML XML;

						SET @sAgentIdentityXML =
						(
							SELECT result.RowID,
								   result.wAgentCodeIn,
								   result.wDeptRid,
								   result.wType,
								   result.wValue,
								   result.wCurDateTime,
								   result.wUpdBy,
								   result.wUpdDt,
								   result.wRemark,
								   result.wAuthBy,
								   result.RecordState
							FROM
							(
								SELECT DISTINCT
									   mai.RowID,
									   mai.wAgentCodeIn,
									   mai.wDeptRid,
									   mai.wType,
									   'N'          AS wValue,
									   mai.wCurDateTime,
									   @pExecutedBy AS wUpdBy,
									   @sNow        AS wUpdDt,
									   mai.wRemark,
									   @pExecutedBy AS wAuthBy,
									   'U'          AS RecordState
								FROM RollsMary.dbo.mAgentIdentity AS mai,
									 dbo.AgentLabelApplicationDtl AS alad
								WHERE (
										  (
											  mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' )
											  AND alad.MainType = 'REMOVE_LABEL'
										  )
										  OR
										  (
											  (mai.wType = 'CF_INACTIVE')
											  AND alad.MainType = 'TO_CF_NON_STANDARD'
										  )
									  )
									  AND mai.wAgentCodeIn = @sAgAAgentCodeIn
									  AND alad.RefRID = @pRowID
								UNION
								SELECT DISTINCT
									   ISNULL(mai.RowID, 0)                    AS RowID,
									   ma.wAgentCodeIn,
									   ISNULL(mai.wDeptRid, md.RowID)          AS wDeptRid,
									   ISNULL(mai.wType, 'CF_NON_STANDARD')    AS wType,
									   'Y'                                     AS wValue,
									   ISNULL(mai.wCurDateTime, @sNow)         AS wCurDateTime,
									   @pExecutedBy							   AS wUpdBy,
									   ISNULL(mai.wUpdDt, @sNow)               AS wUpdDt,
									   ISNULL(mai.wRemark, '')                 AS wRemark,
									   @pExecutedBy                            AS wAuthBy,
									   IIF(ISNULL(mai.RowID, 0) = 0, 'I', 'U') AS RecordState
								FROM RollsMary.dbo.mAgent              AS ma
								LEFT JOIN RollsMary.dbo.mAgentIdentity AS mai
									ON mai.wAgentCodeIn = ma.wAgentCodeIn
									   AND mai.wType IN ( 'CF_NON_STANDARD' )
								LEFT JOIN RollsMary.dbo.mDepartment    AS md
									ON md.wCode = 'CAGE'
									   AND md.wUserLineGrp = ''
								LEFT JOIN dbo.AgentLabelApplicationDtl AS alad
									ON 1 = 1
								WHERE ma.wAgentCodeIn = @sAgAAgentCodeIn
									  AND alad.RefRID = @pRowID
									  AND alad.MainType = 'TO_CF_NON_STANDARD'
							) AS result
							FOR XML RAW('Record'), ROOT('DataSet')
						);

						EXEC RollsMary.spa.SetAgentIdentity @pXML = @sAgentIdentityXML,
															@pMainCompNo = @pMainCompNo,
															@pIsReturnRowID = 'N',
															@pNonceToken = '',
															@pErrCode = @pErrCode OUTPUT,
															@pErrMsg = @pErrMsg OUTPUT;

						IF @pErrCode > 0
						BEGIN
							RAISERROR(@pErrMsg, 16, 1);
						END;

						-- 由合資不活躍＞合資不達標, 系統自動status = I > A
						DECLARE @sRtn TABLE
						(
							RowID BIGINT
						);
						DECLARE @sAgentXML XML;

						SET @sAgentXML = 
						(
							SELECT DISTINCT
								   ma.RowID,
                                   ma.wCompNo,
                                   ma.wCageCodeIn,
                                   ma.wAgentCode,
                                   ma.wSubCode,
                                   ma.wAgentCodeIn,
                                   ma.wCName,
                                   ma.wEName,
                                   ma.wNickName,
                                   ma.wSex,
                                   ma.wBirthDate,
                                   ma.wAddress,
                                   ma.wTel,
                                   ma.wTelSMS,
                                   ma.wTelSMS_Roll,
                                   ma.wIDType,
                                   ma.wIDNo,
                                   ma.wNationality,
                                   ma.wProvince,
                                   ma.wLang1,
                                   ma.wLang2,
                                   ma.wEmail,
                                   ma.wRemark,
                                   ma.wGroupRemark,
                                   ma.wWebPassword,
                                   ma.wAgentLevel,
                                   ma.wUpLvlAgentCodeIn,
                                   ma.wIntroducerCodeIn,
                                   ma.wIntroducerCodeIn2,
                                   ma.wIntroducerRemark,
                                   ma.wAllLevelAgentCodeIn,
                                   ma.wMemberCardNo,
                                   ma.wAuComm,
                                   ma.wAuStore,
                                   ma.wAuIOU,
                                   ma.wAuRoom,
                                   ma.wAuTicket,
                                   ma.wAuExp,
                                   ma.wAuStoreBook,
                                   ma.wAuOther,
                                   ma.wAuOtherRemark,
                                   ma.wRelateAgentCodeIn,
                                   ma.wAccountType,
                                   ma.wAccountType1,
                                   ma.wCreateDate,
                                   ma.wTerminateDate,
                                   ma.wLineGrp,
                                   'A' AS wStatus,
                                   ma.wCurAgentCodeIn,
                                   ma.wCurAgentCode,
                                   ma.wType,
                                   @pExecutedBy AS wUpdBy,
                                   @sNow AS wUpdDt,
                                   ma.wTelSMS_IOU,
                                   ma.wStoreLock,
                                   ma.wStoreNegative,
                                   ma.wSort1,
                                   ma.wSort2,
                                   ma.wSort3,
                                   ma.wShareJoinDate,
                                   ma.wIsShareGrp,
                                   ma.wShareLevel,
                                   ma.wStoreAmt,
                                   ma.wStoreNoInt,
                                   ma.wTelSMS_Exp,
                                   ma.wSmsSingleRoom,
                                   ma.wTelOther,
                                   ma.wIntroducerStaff,
                                   ma.wAuthIdentity,
                                   ma.wCity,
                                   @pExecutedBy AS wAuthBy,
                                   ma.wInternalRemark,
                                   ma.wGroupNo,
                                   ma.wAgentNo,
                                   ma.wAgentCode_Src,
                                   ma.wAgentCode_Old,
                                   ma.wShareGrp,
                                   ma.wAgentCode_Display,
                                   ma.wInternalUse,
                                   ma.wAcctType,
                                   ma.wAppliedBy,
                                   ma.wTitle,
                                   ma.wTitleOther,
                                   ma.wLastName,
                                   ma.wFirstName,
                                   ma.wPinyin,
                                   ma.wPhoneOthers,
                                   ma.wPhoneSameAsSms,
                                   ma.wSmsTested,
                                   ma.wWeibo,
                                   ma.wQQ,
                                   ma.wFacebook,
                                   ma.wOtherSocialMedia,
                                   ma.wPostalCode,
                                   ma.wStaffReferral,
                                   ma.wSpokenLang,
                                   ma.wSpokenOther,
                                   ma.wWrittenLang,
                                   ma.wContactMethod,
                                   ma.wHasNameCard,
                                   ma.wDtCrt,
                                   ma.wDtApproved,
                                   ma.wCountry,
                                   ma.wTempAppId,
                                   ma.wPassptExpiry,
                                   ma.wApprovedby,
                                   ma.wCrtby,
                                   ma.wCanBeElite,
                                   ma.wIsInterestedInGoft,
                                   ma.wIsBindingMobileSunApps,
                                   ma.wIsNameCardProvided,
                                   ma.wOverseasVIPExp,
                                   ma.wOverseasVIPExpDtl,
                                   ma.wAgentType,
                                   ma.wLevelType,
                                   ma.wHoldStoreCashChip,
                                   ma.wOperateAppsPwd,
                                   ma.wFailCnt,
                                   ma.wOperateAppsDeviceID,
                                   ma.wTelSMS_OpIntroducer,
                                   ma.wStoreNegativeAmt,
                                   ma.wIVRPwd,
                                   ma.wOccupation,
                                   ma.wAssetsReport,
                                   ma.wOverseasTimes,
                                   ma.wOverseasArea,
                                   ma.wOverseasFrequency,
                                   ma.wOtherCageCredit,
                                   ma.wOtherCage,
                                   ma.wOtherCageType,
                                   ma.wPost,
                                   ma.wAuShopping,
                                   ma.wTelSMS_Foreign,
                                   ma.wCounty,
                                   ma.wIOUContractNo,
                                   ma.wCashIOUContractNo,
                                   ma.wRelation,
                                   ma.wRelativeName,
                                   ma.wRelativeDepartment,
                                   ma.wAgentCreateAmt,
                                   ma.wOperateBidPwd,
                                   ma.wPercentAgent,
                                   ma.wPercentPlayer,
                                   ma.wIsDirectCreditAcc,
                                   ma.wNoIVR,
                                   ma.wImportRid,
                                   ma.wFormNumber,
                                   ma.wViewGrp,
                                   ma.wWeChat,
                                   ma.wIDExpireDate,
                                   ma.wExpTerminate,
                                   ma.wExpAutoTransfer,
                                   ma.wSMS_Remark,
                                   ma.wWhatsapp,
                                   ma.wLine,
                                   ma.wExpireDatetime,
                                   ma.wEliteMember,
                                   ma.wOthersIDType,
                                   ma.wTelebetCurrCode,
                                   ma.wIsSysTelbPw,
                                   ma.wTelbCashType,
                                   ma.wLvl2CreditContractNo,
                                   ma.wLineGrp_CompCName,
                                   ma.wGroupID
							FROM RollsMary.dbo.mAgent       AS ma
							INNER JOIN dbo.AgentApplication AS aa
								ON aa.AgentCodeIn = ma.wAgentCodeIn
							WHERE aa.AppRID = @pRowID
								  AND aa.RecType = 'AGLABEL_APP'
								  AND ma.wStatus = 'I'
								  AND EXISTS
							(
								SELECT 1
								FROM dbo.AgentLabelApplicationDtl AS alad
								WHERE alad.RefRID = aa.AppRID
									  AND alad.MainType IN ( 'REMOVE_LABEL', 'TO_CF_NON_STANDARD' )
							)
							FOR XML RAW('Record'), ROOT('DataSet')
						);

						INSERT INTO @sRtn
						EXEC RollsMary.spa.SetAgent @pXML = @sAgentXML,
						                            @pActionType = 'U',
						                            @pMainCompNo = @pMainCompNo,
						                            @pNonceToken = '',
						                            @pErrCode = @pErrCode OUTPUT,
						                            @pErrMsg = @pErrMsg OUTPUT;

						IF @pErrCode > 0
						BEGIN
							RAISERROR(@pErrMsg, 16, 1);
						END;
						
					END;
				END
			END
			ELSE IF @pActionType = 'D'
			BEGIN
				UPDATE 
					pad
				SET
					RecStatus = 'T',
					UpdBy = @pExecutedBy,
					UpdDT = @sNow
				FROM 
					dbo.AgentLabelApplicationDtl pad
				WHERE 
					pad.RefRID = @sRowID
			END
		END
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
			BEGIN
                COMMIT;
			END
        END;
		SELECT @pUpdatedRowID = @sRowID
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
				@sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000),
                @xstate INT;
                
		SET @sProcedureName = OBJECT_NAME(@@PROCID);
        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;
END

GO
