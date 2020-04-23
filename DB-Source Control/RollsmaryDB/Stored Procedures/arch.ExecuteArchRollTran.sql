SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE PROCEDURE [arch].[ExecuteArchRollTran]
    /*
		eRollTran
		eRollTranDtl
		eRollTranDtlBPlay
		eRollTranDtlForeign
		eRollTranDtlOperate
		eRollTranDtlRatio
		eRollTranDtlSourceRatio
		eRollTranGunnerDtl
		ePlaceNotifyTran
		ePropsChipTran
		eMDContactNotes
		eMDContactNotesDtl
		eIOUBonus
		eIOUBonusDtl
	*/

    -- Add the parameters for the stored procedure here
    @pCutOffDate DATETIME2,
    @pErrCode INT OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET ANSI_WARNINGS OFF;

    ----------------------------------------

    DECLARE @sContext_info VARBINARY(128),
            @sTableName VARCHAR(50),
            @sBeginTranCount INT = 0;

    SET @sContext_info = CAST('skipLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    SET @sContext_info = CAST('skiptableLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    ----------------------------------------

    PRINT 'eRollTran, eRollTranDtl, eRollTranDtlBPlay, eRollTranDtlForeign, eRollTranDtlOperate, eRollTranDtlRatio, eRollTranDtlSourceRatio, eRollTranGunnerDtl, ePlaceNotifyTran, ePropsChipTran, eMDContactNotes, eMDContactNotesDtl, eIOUBonus, eIOUBonusDtl';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = '';

        UPDATE ertdbp
        SET ertdbp.wArchive = 'Y'
        FROM dbo.eRollTranDtlBPlay ertdbp
            INNER JOIN dbo.eRollTran ert
                ON (ertdbp.wTranNo = ert.wTranNo)
        WHERE ert.wInDateTime < @pCutOffDate;

        UPDATE ertdf
        SET ertdf.wArchive = 'Y'
        FROM dbo.eRollTranDtlForeign ertdf
            INNER JOIN dbo.eRollTran ert
                ON (ertdf.wTranNo = ert.wTranNo)
        WHERE ert.wInDateTime < @pCutOffDate;

        UPDATE ertdo
        SET ertdo.wArchive = 'Y'
        FROM dbo.eRollTranDtlOperate ertdo
            INNER JOIN dbo.eRollTran ert
                ON (ertdo.wTranNo = ert.wTranNo)
        WHERE ert.wInDateTime < @pCutOffDate;

        UPDATE ertdr
        SET ertdr.wArchive = 'Y'
        FROM dbo.eRollTranDtlRatio ertdr
            INNER JOIN dbo.eRollTranDtl ertd
                ON (ertdr.wReferRID = ertd.RowID)
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertd.wTranNo = ert.wTranNo
        WHERE ert.wInDateTime < @pCutOffDate;

        UPDATE ertdsr
        SET ertdsr.wArchive = 'Y'
        FROM dbo.eRollTranDtlSourceRatio ertdsr
            INNER JOIN dbo.eRollTranDtl ertd
                ON (ertdsr.wReferRID = ertd.RowID)
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertd.wTranNo = ert.wTranNo
        WHERE ert.wInDateTime < @pCutOffDate;

        UPDATE ertgd
        SET ertgd.wArchive = 'Y'
        FROM dbo.eRollTranGunnerDtl ertgd
            INNER JOIN dbo.eRollTran ert
                ON (ertgd.wTranNo = ert.wTranNo)
        WHERE ert.wInDateTime < @pCutOffDate;

        UPDATE ertd
        SET ertd.wArchive = 'Y'
        FROM dbo.eRollTranDtl ertd
            INNER JOIN dbo.eRollTran ert
                ON (ertd.wTranNo = ert.wTranNo)
        WHERE ert.wInDateTime < @pCutOffDate;

        UPDATE ert
        SET ert.wArchive = 'Y'
        FROM dbo.eRollTran ert
        WHERE ert.wInDateTime < @pCutOffDate;


        SET @sTableName = 'ePropsChipTran';
        INSERT INTO RollsMaryArch.dbo.ePropsChipTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
			wEPlayType,
            wType,
            wDate,
            wCurDateTime,
            wShift,
            wTranType,
            wChipCode,
            wCurrCode,
            wAmount,
            wRemark,
            wChipTranRid,
            wRollTranRid,
            wResponseStatus,
            wUpdBy,
            wUpdDt
        )
        SELECT epct.RowID,
               epct.wCompNo,
               epct.wCageCodeIn,
			   epct.wEPlayType,
               epct.wType,
               epct.wDate,
               epct.wCurDateTime,
               epct.wShift,
               epct.wTranType,
               epct.wChipCode,
               epct.wCurrCode,
               epct.wAmount,
               epct.wRemark,
               epct.wChipTranRid,
               epct.wRollTranRid,
               epct.wResponseStatus,
               epct.wUpdBy,
               epct.wUpdDt
        FROM RollsMary.dbo.ePropsChipTran AS epct
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON epct.wRollTranRid = ert.RowID
            LEFT JOIN RollsMaryArch.dbo.ePropsChipTran yert
                ON epct.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;



        SET @sTableName = 'ePlaceNotifyTran';
        INSERT INTO RollsMaryArch.dbo.ePlaceNotifyTran
        (
            RowID,
            wRollTranRID,
            wCompNo,
            wType,
            wAgentCodeIn,
            wDescrption,
            wAmount,
            wCurDateTime,
            wCreateBy,
            wUpdDt,
            wConfirmBy,
            wConfirmDt
        )
        SELECT epnt.RowID,
               epnt.wRollTranRID,
               epnt.wCompNo,
               epnt.wType,
               epnt.wAgentCodeIn,
               epnt.wDescrption,
               epnt.wAmount,
               epnt.wCurDateTime,
               epnt.wCreateBy,
               epnt.wUpdDt,
               epnt.wConfirmBy,
               epnt.wConfirmDt
        FROM RollsMary.dbo.ePlaceNotifyTran AS epnt
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON epnt.wRollTranRID = ert.RowID
            LEFT JOIN RollsMaryArch.dbo.ePlaceNotifyTran yert
                ON epnt.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;

        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUBonusDtl ON;
        SET @sTableName = 'eIOUBonusDtl';
        INSERT INTO RollsMaryArch.dbo.eIOUBonusDtl
        (
            RowID,
            wCompNo,
            wRollTranNo,
            wYearMth_Create,
            wAgentCodeIn_Gain,
            wRolling,
            wComm_Cash,
            wComm_IOU,
            wComm_Share,
            wComm_CIOU,
            wPartialPercentage,
            wCommGain_Cash,
            wCommGain_IOU,
            wCommGain_Share,
            wCommGain_CIOU,
            wYearMth_Complete,
            wSettleTranNo,
            wType,
            wStatus,
            wUpdBy,
            wUpdDt,
            wRollTypeCode,
            wCurrCode,
            wFxRate,
            wFxRateCurrToLocal,
            wFxRateDivideCurrToLocal,
            wRollingOrg,
            wComm_MIOU,
            wCommGain_MIOU
        )
        SELECT eioubd.RowID,
               eioubd.wCompNo,
               eioubd.wRollTranNo,
               eioubd.wYearMth_Create,
               eioubd.wAgentCodeIn_Gain,
               eioubd.wRolling,
               eioubd.wComm_Cash,
               eioubd.wComm_IOU,
               eioubd.wComm_Share,
               eioubd.wComm_CIOU,
               eioubd.wPartialPercentage,
               eioubd.wCommGain_Cash,
               eioubd.wCommGain_IOU,
               eioubd.wCommGain_Share,
               eioubd.wCommGain_CIOU,
               eioubd.wYearMth_Complete,
               eioubd.wSettleTranNo,
               eioubd.wType,
               eioubd.wStatus,
               eioubd.wUpdBy,
               eioubd.wUpdDt,
               eioubd.wRollTypeCode,
               eioubd.wCurrCode,
               eioubd.wFxRate,
               eioubd.wFxRateCurrToLocal,
               eioubd.wFxRateDivideCurrToLocal,
               eioubd.wRollingOrg,
               eioubd.wComm_MIOU,
               eioubd.wCommGain_MIOU
        FROM RollsMary.dbo.eIOUBonusDtl AS eioubd
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON eioubd.wRollTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eIOUBonusDtl yert
                ON eioubd.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUBonusDtl OFF;

        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUBonus ON;
        SET @sTableName = 'eIOUBonus';
        INSERT INTO RollsMaryArch.dbo.eIOUBonus
        (
            RowID,
            wRollTranNo,
            wDiffAmt,
            wHoldAgentCodeIn,
            wHoldDatetime,
            wCompleteDatetime,
            wCompleteYear,
            wCompleteMonth,
            wStatus,
            wPartialPercentage,
            wShareRolling,
            wIOURolling,
            wCIOURolling,
            wUpdBy,
            wUpdDt,
            wCurrCode,
            wFxRate,
            wMIOURolling
        )
        SELECT eioub.RowID,
               eioub.wRollTranNo,
               eioub.wDiffAmt,
               eioub.wHoldAgentCodeIn,
               eioub.wHoldDatetime,
               eioub.wCompleteDatetime,
               eioub.wCompleteYear,
               eioub.wCompleteMonth,
               eioub.wStatus,
               eioub.wPartialPercentage,
               eioub.wShareRolling,
               eioub.wIOURolling,
               eioub.wCIOURolling,
               eioub.wUpdBy,
               eioub.wUpdDt,
               eioub.wCurrCode,
               eioub.wFxRate,
               eioub.wMIOURolling
        FROM RollsMary.dbo.eIOUBonus AS eioub
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON eioub.wRollTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eIOUBonus yert
                ON eioub.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUBonus OFF;


        SET @sTableName = 'eMDContactNotesDtl';
        INSERT INTO RollsMaryArch.dbo.eMDContactNotesDtl
        (
            RowID,
            wMDContactNotesRid,
            wCategory,
            wOption,
            wValue
        )
        SELECT emdcd.RowID,
               emdcd.wMDContactNotesRid,
               emdcd.wCategory,
               emdcd.wOption,
               emdcd.wValue
        FROM RollsMary.dbo.eMDContactNotesDtl AS emdcd
            INNER JOIN RollsMary.dbo.eMDContactNotes AS emdc
                ON emdc.RowID = emdcd.wMDContactNotesRid
            INNER JOIN RollsMary.dbo.eRollTran AS ert
                ON emdc.wRollTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eMDContactNotesDtl yert
                ON emdcd.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;


        SET @sTableName = 'eMDContactNotes';
        INSERT INTO RollsMaryArch.dbo.eMDContactNotes
        (
            RowID,
            wCompNo,
            wRollTranNo,
            wAgentType,
            wFieldIdentity,
            wAuthIdentity,
            wContactRemark,
            wOnSiteContactBy,
            wOnSiteRemark,
            wIsValid,
            wFollowBy,
            wFollowDt,
            wUpdBy,
            wUpdDt,
            wMDAgentType,
            wOnSiteContactDt
        )
        SELECT emdc.RowID,
               emdc.wCompNo,
               emdc.wRollTranNo,
               emdc.wAgentType,
               emdc.wFieldIdentity,
               emdc.wAuthIdentity,
               emdc.wContactRemark,
               emdc.wOnSiteContactBy,
               emdc.wOnSiteRemark,
               emdc.wIsValid,
               emdc.wFollowBy,
               emdc.wFollowDt,
               emdc.wUpdBy,
               emdc.wUpdDt,
               emdc.wMDAgentType,
               emdc.wOnSiteContactDt
        FROM RollsMary.dbo.eMDContactNotes AS emdc
            INNER JOIN RollsMary.dbo.eRollTran AS ert
                ON emdc.wRollTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eMDContactNotes yert
                ON emdc.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;


        SET IDENTITY_INSERT RollsMaryArch.dbo.eRollTranDtlBPlay ON;
        SET @sTableName = 'eRollTranDtlBPlay';
        INSERT INTO RollsMaryArch.dbo.eRollTranDtlBPlay
        (
            RowID,
            wTranNo,
            wReferRID,
            wBPlayTranRefNo,
            wBPlayTranDtlRID,
            wUpdBy,
            wUpdDt,
            wArchive
        )
        SELECT errdbp.RowID,
               errdbp.wTranNo,
               errdbp.wReferRID,
               errdbp.wBPlayTranRefNo,
               errdbp.wBPlayTranDtlRID,
               errdbp.wUpdBy,
               errdbp.wUpdDt,
               errdbp.wArchive
        FROM RollsMary.dbo.eRollTranDtlBPlay AS errdbp
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON errdbp.wTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eRollTranDtlBPlay yert
                ON errdbp.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eRollTranDtlBPlay OFF;

        SET IDENTITY_INSERT RollsMaryArch.dbo.eRollTranDtlForeign ON;
        SET @sTableName = 'eRollTranDtlForeign';
        INSERT INTO RollsMaryArch.dbo.eRollTranDtlForeign
        (
            RowID,
            wTranNo,
            wReferRID,
            wForeignTourNo,
            wForeignTranRefNo,
            wForeignTranDtlRID,
            wUpdBy,
            wUpdDt,
            wArchive
        )
        SELECT ertdf.RowID,
               ertdf.wTranNo,
               ertdf.wReferRID,
               ertdf.wForeignTourNo,
               ertdf.wForeignTranRefNo,
               ertdf.wForeignTranDtlRID,
               ertdf.wUpdBy,
               ertdf.wUpdDt,
               ertdf.wArchive
        FROM RollsMary.dbo.eRollTranDtlForeign AS ertdf
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertdf.wTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eRollTranDtlForeign yert
                ON ertdf.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eRollTranDtlForeign OFF;

        SET IDENTITY_INSERT RollsMaryArch.dbo.eRollTranDtlOperate ON;
        SET @sTableName = 'eRollTranDtlOperate';
        INSERT INTO RollsMaryArch.dbo.eRollTranDtlOperate
        (
            wTranNo,
            wReferRID,
            wOperateTranRefNo,
            wOperateTranDtlRID,
            wUpdBy,
            wUpdDt,
            wArchive
        )
        SELECT ertdo.wTranNo,
               ertdo.wReferRID,
               ertdo.wOperateTranRefNo,
               ertdo.wOperateTranDtlRID,
               ertdo.wUpdBy,
               ertdo.wUpdDt,
               ertdo.wArchive
        FROM RollsMary.dbo.eRollTranDtlOperate AS ertdo
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertdo.wTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eRollTranDtlOperate yert
                ON ertdo.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eRollTranDtlOperate OFF;


        SET @sTableName = 'eRollTranDtlRatio';
        INSERT INTO RollsMaryArch.dbo.eRollTranDtlRatio
        (
            RowID,
            wReferRID,
            wRollTypeCode,
            wRollInput,
            wRollRatio,
            wRatio,
            wUpdBy,
            wUpdDt,
            wArchive
        )
        SELECT ertdr.RowID,
               ertdr.wReferRID,
               ertdr.wRollTypeCode,
               ertdr.wRollInput,
               ertdr.wRollRatio,
               ertdr.wRatio,
               ertdr.wUpdBy,
               ertdr.wUpdDt,
               ertdr.wArchive
        FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
            INNER JOIN dbo.eRollTranDtl ertd
                ON (ertdr.wReferRID = ertd.RowID)
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertd.wTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eRollTranDtlRatio yert
                ON ertdr.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;



        SET @sTableName = 'eRollTranDtlSourceRatio';
        INSERT INTO RollsMaryArch.dbo.eRollTranDtlSourceRatio
        (
            RowID,
            wReferRID,
            wSourceTypeCode,
            wRollInput,
            wRollRatio,
            wRatio,
            wUpdBy,
            wUpdDt,
            wArchive
        )
        SELECT ertdsr.RowID,
               ertdsr.wReferRID,
               ertdsr.wSourceTypeCode,
               ertdsr.wRollInput,
               ertdsr.wRollRatio,
               ertdsr.wRatio,
               ertdsr.wUpdBy,
               ertdsr.wUpdDt,
               ertdsr.wArchive
        FROM RollsMary.dbo.eRollTranDtlSourceRatio AS ertdsr
            INNER JOIN dbo.eRollTranDtl ertd
                ON (ertdsr.wReferRID = ertd.RowID)
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertd.wTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eRollTranDtlSourceRatio yert
                ON ertdsr.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;



        SET @sTableName = 'eRollTranGunnerDtl';
        INSERT INTO RollsMaryArch.dbo.eRollTranGunnerDtl
        (
            RowID,
            wTranNo,
            wGunnerID,
            wRolling,
            wUpdBy,
            wUpdDt,
            wStatus,
            wArchive
        )
        SELECT ertdgd.RowID,
               ertdgd.wTranNo,
               ertdgd.wGunnerID,
               ertdgd.wRolling,
               ertdgd.wUpdBy,
               ertdgd.wUpdDt,
               ertdgd.wStatus,
               ertdgd.wArchive
        FROM RollsMary.dbo.eRollTranGunnerDtl AS ertdgd
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertdgd.wTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eRollTranGunnerDtl yert
                ON ertdgd.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;



        SET @sTableName = 'eRollTranDtl';
        INSERT INTO RollsMaryArch.dbo.eRollTranDtl
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wTranNo,
            wSeqNo,
            wDate,
            wShift,
            wPeriodCodeIn,
            wRollDateTime,
            wCashType,
            wRolling,
            wDailyBal,
            wMthBal,
            wRemark,
            wSetType,
            wUpdBy,
            wUpdDt,
            wPrtPage,
            wPrtRow,
            wRollTranBal,
            wIOURefNo,
            wSettleInstantTranNo,
            wYear,
            wMonth,
            wAgentCodeIn,
            wCageDailyBal,
            wCageMthBal,
            wCurrCode,
            wFxRate,
            wIsMthInterestRoll,
            wIsLocalCapital,
            wAuthBy,
            wFxRateChip,
            wRollingHKD,
            wTelbSessionID,
            wRollSource,
            wGuid,
            wArchive,
            wSettleCurrCode
        )
        SELECT ertd.RowID,
               ertd.wCompNo,
               ertd.wCageCodeIn,
               ertd.wTranNo,
               ertd.wSeqNo,
               ertd.wDate,
               ertd.wShift,
               ertd.wPeriodCodeIn,
               ertd.wRollDateTime,
               ertd.wCashType,
               ertd.wRolling,
               ertd.wDailyBal,
               ertd.wMthBal,
               ertd.wRemark,
               ertd.wSetType,
               ertd.wUpdBy,
               ertd.wUpdDt,
               ertd.wPrtPage,
               ertd.wPrtRow,
               ertd.wRollTranBal,
               ertd.wIOURefNo,
               ertd.wSettleInstantTranNo,
               ertd.wYear,
               ertd.wMonth,
               ertd.wAgentCodeIn,
               ertd.wCageDailyBal,
               ertd.wCageMthBal,
               ertd.wCurrCode,
               ertd.wFxRate,
               ertd.wIsMthInterestRoll,
               ertd.wIsLocalCapital,
               ertd.wAuthBy,
               ertd.wFxRateChip,
               ertd.wRollingHKD,
               ertd.wTelbSessionID,
               ertd.wRollSource,
               ertd.wGuid,
               ertd.wArchive,
               ertd.wSettleCurrCode
        FROM RollsMary.dbo.eRollTranDtl AS ertd
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertd.wTranNo = ert.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eRollTranDtl yert
                ON ertd.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;



        SET @sTableName = 'eRollTran';
        INSERT INTO RollsMaryArch.dbo.eRollTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wTranNo,
            wDate,
            wShift,
            wInDateTime,
            wOutDateTime,
            wCounter,
            wRollCount,
            wChipCode,
            wAgentCodeIn,
            wCurrCode,
            wCardCode,
            wRolling,
            wRollingKey,
            wCustWinLoss,
            wStatus,
            wStatus_Place,
            wStatus_SMS,
            wPeriodCodeIn,
            wUpdBy,
            wUpdDt,
            wAgentStaffName,
            wSettleInstantTranNo,
            wIsOperateTran,
            wIsGrpFirst,
            wIsCageFirst,
            wFxRate,
            wIsPotentialAgent,
            wPotentialFollowUpBy,
            wPotentialFollowUpDt,
            wTableType,
            wRefNoOperate,
            wRefNoForeign,
            wRefNoBPlay,
            wShowType,
            wTelbSessionID,
            wCustType,
            wPlayType,
            wIsSCGunner,
            wPointSettleType,
            wTableCheckOutAmt,
            wTips,
            wWinLoss,
            wGuid,
            wArchive,
            wIsSkipNation,
            wSettleCurrCode
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wTranNo,
               ert.wDate,
               ert.wShift,
               ert.wInDateTime,
               ert.wOutDateTime,
               ert.wCounter,
               ert.wRollCount,
               ert.wChipCode,
               ert.wAgentCodeIn,
               ert.wCurrCode,
               ert.wCardCode,
               ert.wRolling,
               ert.wRollingKey,
               ert.wCustWinLoss,
               ert.wStatus,
               ert.wStatus_Place,
               ert.wStatus_SMS,
               ert.wPeriodCodeIn,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wAgentStaffName,
               ert.wSettleInstantTranNo,
               ert.wIsOperateTran,
               ert.wIsGrpFirst,
               ert.wIsCageFirst,
               ert.wFxRate,
               ert.wIsPotentialAgent,
               ert.wPotentialFollowUpBy,
               ert.wPotentialFollowUpDt,
               ert.wTableType,
               ert.wRefNoOperate,
               ert.wRefNoForeign,
               ert.wRefNoBPlay,
               ert.wShowType,
               ert.wTelbSessionID,
               ert.wCustType,
               ert.wPlayType,
               ert.wIsSCGunner,
               ert.wPointSettleType,
               ert.wTableCheckOutAmt,
               ert.wTips,
               ert.wWinLoss,
               ert.wGuid,
               ert.wArchive,
               ert.wIsSkipNation,
               ert.wSettleCurrCode
        FROM RollsMary.dbo.eRollTran AS ert
            LEFT JOIN RollsMaryArch.dbo.eRollTran yert
                ON ert.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;


        DELETE FROM epct
        FROM RollsMary.dbo.ePropsChipTran AS epct
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON epct.wRollTranRid = ert.RowID
        WHERE ert.wArchive = 'Y';

        DELETE FROM eioub
        FROM RollsMary.dbo.ePlaceNotifyTran AS epnt
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON epnt.wRollTranRID = ert.RowID
        WHERE ert.wArchive = 'Y';

        DELETE FROM eioubd
        FROM RollsMary.dbo.eIOUBonusDtl AS eioubd
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON eioubd.wRollTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM eioub
        FROM RollsMary.dbo.eIOUBonus AS eioub
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON eioub.wRollTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM emdcd
        FROM RollsMary.dbo.eMDContactNotesDtl AS emdcd
            INNER JOIN RollsMary.dbo.eMDContactNotes AS emdc
                ON emdc.RowID = emdcd.wMDContactNotesRid
            INNER JOIN RollsMary.dbo.eRollTran AS ert
                ON emdc.wRollTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM emdc
        FROM RollsMary.dbo.eMDContactNotes AS emdc
            INNER JOIN RollsMary.dbo.eRollTran AS ert
                ON emdc.wRollTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM ertdbp
        FROM RollsMary.dbo.eRollTranDtlBPlay AS ertdbp
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertdbp.wTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM ertdf
        FROM RollsMary.dbo.eRollTranDtlForeign AS ertdf
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertdf.wTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM ertdo
        FROM RollsMary.dbo.eRollTranDtlOperate AS ertdo
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertdo.wTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM ertdr
        FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
            INNER JOIN RollsMary.dbo.eRollTranDtl ertd
                ON ertdr.wReferRID = ertd.RowID
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertd.wTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM ertdsr
        FROM RollsMary.dbo.eRollTranDtlSourceRatio AS ertdsr
            INNER JOIN RollsMary.dbo.eRollTranDtl ertd
                ON ertdsr.wReferRID = ertd.RowID
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertd.wTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM ertgd
        FROM RollsMary.dbo.eRollTranGunnerDtl AS ertgd
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertgd.wTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM ertd
        FROM RollsMary.dbo.eRollTranDtl AS ertd
            INNER JOIN RollsMary.dbo.eRollTran ert
                ON ertd.wTranNo = ert.wTranNo
        WHERE ert.wArchive = 'Y';

        DELETE FROM RollsMary.dbo.eRollTran
        WHERE wArchive = 'Y';

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @xstate INT;

        SELECT @pErrCode = ERROR_NUMBER(),
               @pErrMsg = CONCAT(@pErrMsg, CHAR(10), @sTableName, ' - ', '(', ERROR_NUMBER(), ') ', ERROR_MESSAGE()),
               @xstate = XACT_STATE();

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;
    END CATCH;
END;




GO
