CREATE PROCEDURE [util].[CalculateRoveTran]
    (
	 @pDate DATE,
	 @pCompNo INT
    )
AS
    BEGIN
	   DECLARE @sContext_info VARBINARY(128);
	   SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
	   SET CONTEXT_INFO @sContext_info;

	   SET NOCOUNT ON;
--SET FMTONLY OFF;

	   DECLARE
		  @sMinAmount NUMERIC(18, 4),
		  @sCompNo INT,
		  @sDate DATE;

	   SET @sDate = @pDate;
	   SET @sCompNo = @pCompNo;

	   SELECT
		  @sMinAmount = mst.wValue
	   FROM
		  dbo.mSysTable AS mst
	   WHERE
		  mst.wItemCode = 'ROVE_MIN_AMT';

	   WITH	 cteChipTran
			   AS (
				   SELECT
				    wCompNo,
				    wAgentCodeIn,
				    wTranType,
				    SUM(wFxRate * wCashChip) AS wAmount,
				    wCustomerRid,
				    CAST(wCurDateTime AS DATE) AS wDate,
				    ISNULL(wIOURefNo, '') AS wIOURefNo,
                --wGuid,
				    COUNT(1) AS wNumOfTran,
				    wRefTable = 'eChipTran'
				   FROM
				    dbo.eChipTran
				   WHERE
				    ( wFxRate * wCashChip ) >= @sMinAmount
				    AND wType = 'B'
				    AND wIsInternal = 'N'
				    AND ISNULL(wCustomerRid, '') <> ''
				    AND CAST(wCurDateTime AS DATE) = @sDate
				   GROUP BY
				    wAgentCodeIn,
				    wCustomerRid,
				    CAST(wCurDateTime AS DATE),
			 --wGuid,
				    wTranType,
				    wCompNo,
				    ISNULL(wIOURefNo, '')
				 ),
			 cteRollTran
			   AS (
				   SELECT
				    ertd.wCompNo,
				    ertd.wAgentCodeIn,
				    wTranType = CASE WHEN ISNULL(ertd.wIOURefNo, '') = '' THEN 'CASH'
								 ELSE 'IOU'
							 END,
				    SUM(( ertd.wRolling * ertd.wFxRate )) AS wAmount,
				    wCustomerRid = CASE WHEN ISNULL(ertd.wIOURefNo, '') = '' THEN NULL
								    ELSE eit.wCustomerRid
							    END,
				    ertd.wDate AS wDate,
				    ISNULL(ertd.wIOURefNo, '') AS wIOURefNo,
				--ertd.wGuid,
				    COUNT(1) AS wNumOfTran,
				    wRefTable = 'eRollTranDtl'
				   FROM
				    dbo.eRollTran AS ert
				    LEFT JOIN dbo.eRollTranDtl AS ertd
				    ON ertd.wTranNo = ert.wTranNo
				    LEFT JOIN dbo.eIOUTran AS eit
				    ON eit.wRefNo = ertd.wIOURefNo
				   WHERE
				    ( ertd.wRolling * ertd.wFxRate ) > @sMinAmount
				    AND ertd.wSetType = 'KEY'
				    AND ertd.wDate = @sDate
				   GROUP BY
				    ertd.wAgentCodeIn,
				    eit.wCustomerRid,
				    ertd.wDate,				
				--ertd.wGuid,
				    ertd.wCompNo,
				    ISNULL(wIOURefNo, '')
				 ),
			 cteAllTran
			   AS (
				   SELECT
				    cct.wCompNo,
				    cct.wAgentCodeIn,
				    cct.wTranType,
				    cct.wAmount,
				    cct.wCustomerRid,
				    cct.wDate,
				    cct.wIOURefNo,
				    cct.wNumOfTran,
				    cct.wRefTable
				   FROM
				    cteChipTran AS cct
				   UNION
				   SELECT
				    crt.wCompNo,
				    crt.wAgentCodeIn,
				    crt.wTranType,
				    crt.wAmount,
				    crt.wCustomerRid,
				    crt.wDate,
				    crt.wIOURefNo,
				    crt.wNumOfTran,
				    crt.wRefTable
				   FROM
				    cteRollTran AS crt
				 )
		  SELECT
			 wRowNum = ROW_NUMBER() OVER ( ORDER BY cat.wCompNo ASC, cat.wAgentCodeIn ASC, cat.wCustomerRid ASC, cat.wDate ASC, cat.wRefTable ASC ),
			 cat.wCompNo,
			 cat.wAgentCodeIn,
			 cat.wTranType,
			 cat.wAmount,
			 cat.wCustomerRid,
			 cat.wDate,
			 cat.wIOURefNo,
        --cteAllTran.wNumOfTran,
			 cat.wRefTable
		  INTO
			 #RoveRecord
		  FROM
			 cteAllTran cat
		  WHERE
			 ( cat.wCompNo = @sCompNo
			   OR @sCompNo = 0 );

	   --SELECT * FROM #RoveRecord AS rr ORDER BY wRowNum; RETURN;


	   SELECT
		  rr.wRowNum,
		  rr.wCompNo,
		  rr.wAgentCodeIn,
		  rr.wTranType,
		  rr.wAmount,
		  rr.wCustomerRid,
		  rr.wDate,
		  rr.wIOURefNo,
		  rr.wRefTable,
		  mc.wCustCName,
		  mc.wCustEName,
		  mc.wNickName AS wCustNickName,
		  mc.wFeatureRemark,
		  mc.wLikeRemark,
		  mc.wAddress AS wCustAddress,
		  mc.wOccupation AS wCustOccupation,
		  mc.wPost AS wCustPost,
		  mc.wSex AS wCustSex,
		  mc.wBirthDate AS wCustBirthDate,
		  mc.wBirthNationality,
		  mc.wIDType AS wCustIDType,
		  mc.wIDNationality,
		  mc.wStatus AS wCustStatus,
		  mc.wType AS wCustType,
		  mc.wIDNo AS wCustIDNo,
		  mc.wEliteCodeIn,
		  mc.wGroup,
		  --mc.wImportRid AS wCustImportRid,
		  --mc.wIsTelbet,
		  --mc.wTelbCustomerID,
		  --mc.wTelbPw,
		  --mc.wTelbSMS,
		  --mc.wTelbCreditType,
		  --mc.wTelbCredit,
		  --mc.wTelbExpireDate,
		  --mc.wTelbCurrCode,
		  --mc.wTelbWrittenLang,
		  --mc.wGameOpUserId,
		  --mc.wTelbBPlayRatio,
		  --mc.wTelbCustomerNumID,
		  --mc.wTelbShadowLoginID,
		  --mc.wTelbShadowLoginPw,
		  --mc.wCreateDateTime,
		  --mc.wTelbNotifyAgent,
		  --mc.wIsSysTelbPw AS wCustIsSysTelbPw,
		  mc.wToUpdateRID,
		  ma.wCageCodeIn,
		  ma.wAgentCode,
		  ma.wSubCode,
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
		  --ma.wWebPassword,
		  --ma.wAgentLevel,
		  --ma.wUpLvlAgentCodeIn,
		  --ma.wIntroducerCodeIn,
		  --ma.wIntroducerCodeIn2,
		  --ma.wIntroducerRemark,
		  --ma.wAllLevelAgentCodeIn,
		  --ma.wMemberCardNo,
		  --ma.wAuComm,
		  --ma.wAuStore,
		  --ma.wAuIOU,
		  --ma.wAuRoom,
		  --ma.wAuTicket,
		  --ma.wAuExp,
		  --ma.wAuStoreBook,
		  --ma.wAuOther,
		  --ma.wAuOtherRemark,
		  --ma.wRelateAgentCodeIn,
		  --ma.wAccountType,
		  --ma.wAccountType1,
		  ma.wCreateDate,
		  ma.wTerminateDate,
		  ma.wLineGrp,
		  ma.wStatus,
		  --ma.wCurAgentCodeIn,
		  --ma.wCurAgentCode,
		  --ma.wType,
		  --ma.wTelSMS_IOU,
		  --ma.wStoreLock,
		  --ma.wStoreNegative,
		  --ma.wSort1,
		  --ma.wSort2,
		  --ma.wSort3,
		  --ma.wShareJoinDate,
		  --ma.wIsShareGrp,
		  --ma.wShareLevel,
		  --ma.wStoreAmt,
		  --ma.wStoreNoInt,
		  --ma.wTelSMS_Exp,
		  --ma.wSmsSingleRoom,
		  --ma.wTelOther,
		  --ma.wIntroducerStaff,
		  --ma.wAuthIdentity,
		  ma.wCity,
		  ma.wAuthBy,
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
		  --ma.wPinyin,
		  --ma.wPhoneOthers,
		  --ma.wPhoneSameAsSms,
		  --ma.wSmsTested,
		  --ma.wWeibo,
		  --ma.wQQ,
		  --ma.wFacebook,
		  --ma.wOtherSocialMedia,
		  --ma.wPostalCode,
		  --ma.wStaffReferral,
		  --ma.wSpokenLang,
		  --ma.wSpokenOther,
		  --ma.wWrittenLang,
		  --ma.wContactMethod,
		  --ma.wHasNameCard,
		  --ma.wDtCrt,
		  --ma.wDtApproved,
		  ma.wCountry,
		  --ma.wTempAppId,
		  --ma.wPassptExpiry,
		  --ma.wApprovedby,
		  --ma.wCrtby,
		  --ma.wCanBeElite,
		  --ma.wIsInterestedInGoft,
		  --ma.wIsBindingMobileSunApps,
		  --ma.wIsNameCardProvided,
		  --ma.wOverseasVIPExp,
		  --ma.wOverseasVIPExpDtl,
		  --ma.wAgentType,
		  --ma.wLevelType,
		  --ma.wHoldStoreCashChip,
		  --ma.wOperateAppsPwd,
		  --ma.wFailCnt,
		  --ma.wOperateAppsDeviceID,
		  --ma.wTelSMS_OpIntroducer,
		  --ma.wStoreNegativeAmt,
		  --ma.wIVRPwd,
		  ma.wOccupation,
		  --ma.wAssetsReport,
		  --ma.wOverseasTimes,
		  --ma.wOverseasArea,
		  --ma.wOverseasFrequency,
		  --ma.wOtherCageCredit,
		  --ma.wOtherCage,
		  --ma.wOtherCageType,
		  --ma.wPost,
		  --ma.wAuShopping,
		  --ma.wTelSMS_Foreign,
		  ma.wCounty,
		  --ma.wIOUContractNo,
		  --ma.wCashIOUContractNo,
		  --ma.wRelation,
		  --ma.wRelativeName,
		  --ma.wRelativeDepartment,
		  --ma.wAgentCreateAmt,
		  --ma.wOperateBidPwd,
		  --ma.wPercentAgent,
		  --ma.wPercentPlayer,
		  --ma.wIsDirectCreditAcc,
		  --ma.wNoIVR,
		  --ma.wImportRid,
		  --ma.wFormNumber,
		  --ma.wViewGrp,
		  --ma.wWeChat,
		  ma.wIDExpireDate,
		  --ma.wExpTerminate,
		  --ma.wExpAutoTransfer,
		  --ma.wSMS_Remark,
		  --ma.wWhatsapp,
		  --ma.wLine,
		  ma.wExpireDatetime,
		  --ma.wEliteMember,
		  --ma.wOthersIDType,
		  --ma.wTelebetCurrCode,
		  --ma.wIsSysTelbPw,
		  --ma.wTelbCashType,
		  --mae.wOutsideCreditRemark,
		  --mae.wIntroducerCredit,
		  --mae.wStopM,
		  --mae.wStopMRecoverCount,
		  --mae.wStopSettleTran,
		  --mae.wCreditBlackList,
		  --mae.wLastSettleDt,
		  --mae.wLastOverdueSettleDt,
		  --mae.wExpCreditAmt,
		  --mae.wStopExp,
		  --mae.wExpAutoPay,
		  --mae.wMarketLevelType,
		  --mae.wAccAppFormData,
		  --mae.wAccAppFormSignRID,
		  --mae.wSmallAmount,
		  --mae.wRollSMSUnderAgent,
		  --mae.wDownloadSunCityApp,
		  --mae.wSubscribeSunCity,
		  --mae.wIntroSunChat,
		  --mae.wDoNotDistrubList,
		  --mae.wCardValidFrom,
		  --mae.wFirstChoiceMessage,
		  --mae.wMembershipClubRemark,
		  mae.wPlaceOfIssue,
		  --mae.wBindingSunAppTel,
		  --mae.wUpdBy,
		  --mae.wUpdDt,
		  mae.wIsSupremacy,
		  mcbl.wCustCName AS wBlCustCName,
		  mcbl.wCustEName AS wBlCustEName,
		  mcbl.wSex AS wBlSex,
		  mcbl.wBirthDate AS wBlBirthDate,
		  mcbl.wIDType AS wBlIDType,
		  mcbl.wIDNo AS wBlIDNo,
		  mcbl.wRemark AS wBlRemark,
		  mcbl.wStatus AS wBlStatus
	   INTO
		  #WorkingDataSet
	   FROM
		  #RoveRecord AS rr
		  LEFT JOIN dbo.mCustomer AS mc
		  ON mc.RowID = rr.wCustomerRid
		  LEFT JOIN dbo.mAgent AS ma
		  ON ma.wAgentCodeIn = rr.wAgentCodeIn
		  LEFT JOIN dbo.mAgentExt AS mae
		  ON mae.wAgentCodeIn = ma.wAgentCodeIn
		  LEFT JOIN dbo.mCustBlackList AS mcbl
		  ON (mcbl.wCustCName = mc.wCustCName
			AND mcbl.wIDNo = mc.wIDNo
			AND mcbl.wStatus = 'A')
			OR (mcbl.wCustCName = ma.wCName
			AND mcbl.wIDNo = ma.wIDNo
			AND mcbl.wStatus = 'A');

	   DECLARE
		  @sBeginTranCount INT = 0,
		  @sRecCount INT = 0,
		  @sRuningIndex INT = 1,
		  @sReturnRID BIGINT = 0,
		  @sNow DATETIME2(7) = dbo.fnUTC8Now(),
		  @pXMLRoveTran XML,
		  @pXMLRoveTranDtl XML,
		  @pMainCompNo INT,
		  @pUpdBy BIGINT = 1000000000,
		  @pErrCode INT = 0,
		  @pErrMsg NVARCHAR(200),
		  @pRtnTable CHAR(1) = 'N',
		  @sCurCompNo INT,
		  @sCurAgentCodeIn BIGINT,
		  @sCurCustomerRid BIGINT,
		  @sCurDate DATE,
		  @sLastCompNo INT = 0,
		  @sLastAgentCodeIn BIGINT = 0,
		  @sLastCustomerRid BIGINT = 0,
		  @sLastDate DATE;

	   SET @sBeginTranCount = @@trancount;
	   SELECT
		  @pErrCode = 0,
		  @pErrMsg = '';


	   BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking	
		  IF @sBeginTranCount = 0
			 BEGIN
				BEGIN TRAN;
			 END;

		  SELECT
			 @sRecCount = COUNT(*)
		  FROM
			 #WorkingDataSet;

    --SET @sRecCount = 1000;

    --SELECT TOP 100
	   --*
    --FROM
	   --#WorkingDataSet AS wds
    --ORDER BY
	   --wds.wRowNum;

		  WHILE @sRuningIndex <= @sRecCount
			 BEGIN
		  --SELECT
			 --dbo.fnGetAllFieldNameInTable('eRoveTranDtl', '', 'N', 'N', 'Y', 'wds');
				SELECT
				    @sCurCompNo = wds.wCompNo,
				    @sCurAgentCodeIn = wds.wAgentCodeIn,
				    @sCurCustomerRid = ISNULL(wds.wCustomerRid, -1),
				    @sCurDate = wds.wDate,
				    @pMainCompNo = wds.wCompNo
				FROM
				    #WorkingDataSet AS wds
				WHERE
				    wRowNum = @sRuningIndex;


				SET @pXMLRoveTranDtl = (
									SELECT
									   wCompNo = wds.wCompNo,
									   wAgentCodeIn = wds.wAgentCodeIn,
									   wCustomerRid = wds.wCustomerRid,
									   wTranNo = @sReturnRID,
									   wTranType = CASE	WHEN wds.wRefTable = 'eChipTran'
														AND wds.wTranType = 'CS' THEN 'D'
													WHEN wds.wRefTable = 'eChipTran'
														AND wds.wTranType = 'CR' THEN 'N'
													WHEN wds.wRefTable = 'eRollTranDtl' THEN 'P'
												END,
									   wTenderType = CASE WHEN wds.wRefTable = 'eChipTran'
														  AND wds.wTranType = 'CS' THEN 'Cash'
													  WHEN wds.wRefTable = 'eChipTran'
														  AND wds.wTranType = 'CR' THEN 'Cash'
													  WHEN wds.wRefTable = 'eRollTranDtl' THEN 'NNC'
												  END,
									   wType = '',
									   wAmount = wds.wAmount,
									   wBankConc = '',
									   wTicketRefNo = wds.wIOURefNo,
									   wRelName = '',
									   wFundTransfer = 'N',
									   wRefTable = wds.wRefTable,
									   wRefRIDs = '',
									   wCurDateTime = @sNow,
									   wUpdBy = @pUpdBy,
									   wUpdDt = @sNow,
									   wAuthBy = NULL,
									   wIsVoid = 'N',
									   RecordState = 'I'
									FROM
									   #WorkingDataSet AS wds
									WHERE
									   wRowNum = @sRuningIndex
								   FOR
									XML RAW('Record'),
									    TYPE,
									    ROOT('DataSet')
								   );


				IF ( @sCurCompNo <> @sLastCompNo
					OR @sCurAgentCodeIn <> @sLastAgentCodeIn
					OR @sCurCustomerRid <> @sLastCustomerRid
					OR @sCurDate <> @sLastDate )
				    BEGIN
		      
					   SET @pXMLRoveTran = (
										SELECT
										  RowID = 0,
										  wCompNo = wds.wCompNo,
										  wAgentCodeIn = wds.wAgentCodeIn,
										  wTranNo = '',
										  wCustomerRid = wds.wCustomerRid,
										  wCurDateTime = @sNow,
										  wUpdBy = @pUpdBy,
										  wUpdDt = @sNow,
										  wAuthBy = NULL,
										  wStatus = 'O',
										  wIsVoid = 'N',
										  wIsBlacklist = CASE WHEN wds.wBlCustCName IS NOT NULL THEN 'Y'
														  ELSE 'N'
													  END,
										  wDate = wds.wDate,
										  wCompName = (
													 SELECT
													   mc.wCName
													 FROM
													   dbo.mCompany AS mc
													 WHERE
													   wds.wCompNo = mc.wCompNo
												    ),
										  wRoomName = '',
										  wMembershipNo = '',
										  wAgentCName = wds.wCName,
										  wAgentEName = wds.wEName,
										  wAgentLastName = '',
										  wAgentFirstName = '',
										  wAgentIDNo = '',
										  wAgentLicenseNo = '',
										  wGender = ISNULL(CASE WHEN wds.wCustomerRid IS NULL THEN wds.wSex
														    ELSE wds.wCustSex
													    END, ''),
										  wCustCName = ISNULL(CASE WHEN wds.wCustomerRid IS NULL THEN wds.wCName
															  ELSE wds.wCustCName
														  END, ''),
										  wCustEName = ISNULL(CASE WHEN wds.wCustomerRid IS NULL THEN wds.wEName
															  ELSE wds.wCustEName
														  END, ''),
										  wCustLastName = '',
										  wCustFirstName = '',
										  wCustIDType = ISNULL(CASE WHEN wds.wCustomerRid IS NULL THEN wds.wIDType
															   ELSE wds.wCustIDType
														   END, ''),
										  wCustIDNationality = ISNULL(CASE	WHEN wds.wCustomerRid IS NULL THEN ''
																	ELSE wIDNationality
																END, ''),
										  wCustIDExpiryDate = CASE WHEN wds.wCustomerRid IS NULL THEN wds.wExpireDatetime
															  ELSE wds.wIDExpireDate
														  END,
										  wCustIDNo = ISNULL(CASE WHEN wds.wCustomerRid IS NULL THEN wds.wIDNo
															 ELSE wds.wCustIDNo
														 END, ''),
										  wOccupation = ISNULL(CASE WHEN wds.wCustomerRid IS NULL THEN wds.wOccupation
															   ELSE wds.wCustOccupation
														   END, ''),
										  wAddress = ISNULL(CASE	WHEN wds.wCustomerRid IS NULL THEN wds.wAddress
															ELSE wds.wCustAddress
														END, ''),
										  wCountry = ISNULL((
														  SELECT
															 ( mc2.wEName + ' ' + mc2.wCName )
														  FROM
															 dbo.mCountry AS mc2
														  WHERE
															 mc2.wCountryCode = ( CASE WHEN wds.wCustomerRid IS NULL THEN wds.wCounty
																				  ELSE wds.wCounty
																			  END )
														), ''),
										  wSourceOfFund = CASE WHEN wds.wTranType IN ( 'CS', 'CR', 'CASH' ) THEN 'SAVING'
														   WHEN wds.wTranType IN ( 'IOU' ) THEN 'IOU'
													   END,
										  wOtherSourceOfFund = '',
										  wBirthDate = CASE	WHEN wds.wCustomerRid IS NULL THEN wds.wBirthDate
														ELSE wds.wCustBirthDate
													END,
										  wBirthPlace = ISNULL((
															SELECT
															 ( mc2.wEName + ' ' + mc2.wCName )
															FROM
															 dbo.mCountry AS mc2
															WHERE
															 mc2.wCountryCode = ( CASE WHEN wds.wCustomerRid IS NULL THEN ''
																				  ELSE wds.wBirthNationality
																			  END )
														   ), ''),
										  wRemark = '',
										  wStaffNo = '',
										  wReviewedBy = NULL,
										  wReviewedByStaffNo = '',
										  wReviewedByStaffTitle = '',
										  wReviewDate = NULL,
										  wReportNo = '',
										  wIsSamePerson = ISNULL(CASE	WHEN wds.wCustomerRid IS NULL THEN 'Y'
																ELSE 'N'
															END, '')
										FROM
										  #WorkingDataSet AS wds
										WHERE
										  wRowNum = @sRuningIndex
									   FOR
										XML RAW('Record'),
										    TYPE,
										    ROOT('DataSet')
									   );

					   EXEC spa.SetRoveTran @pXMLRoveTran, 'I', @pMainCompNo, @pUpdBy, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sReturnRID OUTPUT;

					   EXEC spa.SetRoveTranDtl @pXMLRoveTranDtl, @pMainCompNo, @sReturnRID, @pUpdBy, @pErrCode OUTPUT, @pErrMsg OUTPUT, @pRtnTable;

				    END;
				ELSE
				    BEGIN
					   IF @sReturnRID <> 0
						  BEGIN
							 DECLARE
								@sTmpSource VARCHAR(50),
								@sSource VARCHAR(50);

							 SELECT
								@sTmpSource = CASE WHEN wds.wTranType IN ( 'CS', 'CR', 'CASH' ) THEN 'SAVING'
											    WHEN wds.wTranType IN ( 'IOU' ) THEN 'IOU'
										    END
							 FROM
								#WorkingDataSet AS wds
							 WHERE
								wRowNum = @sRuningIndex;

							 SELECT
								@sSource = ert.wSourceOfFund
							 FROM
								dbo.eRoveTran AS ert
							 WHERE
								ert.RowID = @sReturnRID;

							 IF CHARINDEX(@sTmpSource, @sSource) = 0
								BEGIN
								    UPDATE
									   dbo.eRoveTran
								    SET
									   wSourceOfFund = wSourceOfFund + '|' + @sTmpSource
								    FROM
									   dbo.eRoveTran AS ert
								    WHERE
									   ert.RowID = @sReturnRID;
								END;

							 EXEC spa.SetRoveTranDtl @pXMLRoveTranDtl, @pMainCompNo, @sReturnRID, @pUpdBy, @pErrCode OUTPUT, @pErrMsg OUTPUT, @pRtnTable;
					   --PRINT 'SAME REPORT: ' + CAST(@sReturnRID AS VARCHAR(14));
						  END;			     
				    END;

				SELECT
				    @sLastCompNo = wds.wCompNo,
				    @sLastAgentCodeIn = wds.wAgentCodeIn,
				    @sLastCustomerRid = ISNULL(wds.wCustomerRid, -1),
				    @sLastDate = wds.wDate
				FROM
				    #WorkingDataSet AS wds
				WHERE
				    wRowNum = @sRuningIndex;

				SET @sRuningIndex = @sRuningIndex + 1;
			 END;

		  IF @sBeginTranCount = 0
			 AND @@trancount > 0
			 BEGIN
				PRINT 'COMMIT'
				COMMIT;
			 END
			 ELSE
			 BEGIN
				PRINT 'NO COMMIT '
			 END

			
	   END TRY
	   BEGIN CATCH

		  PRINT 'Error'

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

		  SELECT
			 @pErrMsg;
			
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

	   IF OBJECT_ID('tempdb..#RoveRecord') IS NOT NULL
		  DROP TABLE #RoveRecord;
	   IF OBJECT_ID('tempdb..#WorkingDataSet') IS NOT NULL
		  DROP TABLE #WorkingDataSet;
    END;