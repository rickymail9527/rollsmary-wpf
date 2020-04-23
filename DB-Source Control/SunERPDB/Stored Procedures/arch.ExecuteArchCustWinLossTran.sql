SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO







CREATE PROCEDURE [arch].[ExecuteArchCustWinLossTran]
    /*
		eCustWinLossDtl
		eCustWinLossDtl_Draft
		eCustWinLossReading
		eCustWinLossRemark
		eCustWinLossStaff
		eCustWinLossTran
		eCustWinLossTranLog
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

    PRINT 'eCustWinLossDtl, eCustWinLossDtl_Draft, eCustWinLossReading, eCustWinLossRemark, eCustWinLossStaff, eCustWinLossTran, eCustWinLossTranLog';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCustWinLossTranLog';


        INSERT INTO RollsMaryArch.dbo.eCustWinLossTranLog
        (
            RowID,
            wCustWinLossTranRID,
            wStep,
            wOperationType,
            wCustomerRid,
            wAgentStaffName,
            wTableCodeIn,
            wSeatType,
            wSeatID,
            wOccupiedTable,
            wCapitalRemark,
            wLeaveRemark,
            wCustRemark,
            wLikeRemark,
            wOperateType,
            wPlayType,
            wFollowBy,
            wPendingFollowBy,
            wTableFollowBy,
            wUpdBy,
            wUpdDt,
            wAgentNickName,
            wStatus,
            wWinLoss_IPad,
            wStatus_IPad,
            wEndTime_IPad,
            wRemark_IPad,
            wCapitalRemark_IPad,
            wLeaveRemark_IPad,
            wPlayRatio,
            wTopAmt,
            wRemark,
            wStartTime,
            wEndTime,
            wCurrCode,
            wWinLoss,
            wRollingAmt,
            wRefNoBPlay,
            wCustName
        )
        SELECT ecwltl.RowID,
               ecwltl.wCustWinLossTranRID,
               ecwltl.wStep,
               ecwltl.wOperationType,
               ecwltl.wCustomerRid,
               ecwltl.wAgentStaffName,
               ecwltl.wTableCodeIn,
               ecwltl.wSeatType,
               ecwltl.wSeatID,
               ecwltl.wOccupiedTable,
               ecwltl.wCapitalRemark,
               ecwltl.wLeaveRemark,
               ecwltl.wCustRemark,
               ecwltl.wLikeRemark,
               ecwltl.wOperateType,
               ecwltl.wPlayType,
               ecwltl.wFollowBy,
               ecwltl.wPendingFollowBy,
               ecwltl.wTableFollowBy,
               ecwltl.wUpdBy,
               ecwltl.wUpdDt,
               ecwltl.wAgentNickName,
               ecwltl.wStatus,
               ecwltl.wWinLoss_IPad,
               ecwltl.wStatus_IPad,
               ecwltl.wEndTime_IPad,
               ecwltl.wRemark_IPad,
               ecwltl.wCapitalRemark_IPad,
               ecwltl.wLeaveRemark_IPad,
               ecwltl.wPlayRatio,
               ecwltl.wTopAmt,
               ecwltl.wRemark,
               ecwltl.wStartTime,
               ecwltl.wEndTime,
               ecwltl.wCurrCode,
               ecwltl.wWinLoss,
               ecwltl.wRollingAmt,
               ecwltl.wRefNoBPlay,
               ecwltl.wCustName
        FROM RollsMary.dbo.eCustWinLossTranLog AS ecwltl
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwltl.wCustWinLossTranRID = ecwlt.RowID
            LEFT JOIN RollsMaryArch.dbo.eCustWinLossTranLog yecwltl
                ON ecwltl.RowID = yecwltl.RowID
        WHERE ecwlt.wDate < @pCutOffDate
              AND yecwltl.RowID IS NULL;

        SET @sTableName = 'eCustWinLossStaff';

        INSERT INTO RollsMaryArch.dbo.eCustWinLossStaff
        (
            RowID,
            wCustWinLossTranRID,
            wOperateTranDtlRID,
            wFollowBy,
            wStartDt,
            wEndDt,
            wStatus,
            wUpdDt,
            wAuthBy,
            wRemark
        )
        SELECT ecwls.RowID,
               ecwls.wCustWinLossTranRID,
               ecwls.wOperateTranDtlRID,
               ecwls.wFollowBy,
               ecwls.wStartDt,
               ecwls.wEndDt,
               ecwls.wStatus,
               ecwls.wUpdDt,
               ecwls.wAuthBy,
               ecwls.wRemark
        FROM RollsMary.dbo.eCustWinLossStaff AS ecwls
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwls.wCustWinLossTranRID = ecwlt.RowID
            LEFT JOIN RollsMaryArch.dbo.eCustWinLossStaff yecwls
                ON ecwls.RowID = yecwls.RowID
        WHERE ecwlt.wDate < @pCutOffDate
              AND yecwls.RowID IS NULL;


        SET @sTableName = 'eCustWinLossRemark';

        INSERT INTO RollsMaryArch.dbo.eCustWinLossRemark
        (
            RowID,
            wCustWinLossTranRID,
            wRemarkType,
            wAction,
            wAmt,
            wAmtType,
            wSeqNo,
            wUpdDt,
            wDate,
            wIsAddCapital,
            wInputType
        )
        SELECT ecwlrm.RowID,
               ecwlrm.wCustWinLossTranRID,
               ecwlrm.wRemarkType,
               ecwlrm.wAction,
               ecwlrm.wAmt,
               ecwlrm.wAmtType,
               ecwlrm.wSeqNo,
               ecwlrm.wUpdDt,
               ecwlrm.wDate,
               ecwlrm.wIsAddCapital,
               ecwlrm.wInputType
        FROM RollsMary.dbo.eCustWinLossRemark AS ecwlrm
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwlrm.wCustWinLossTranRID = ecwlt.RowID
            LEFT JOIN RollsMaryArch.dbo.eCustWinLossRemark yecwlrm
                ON ecwlrm.RowID = yecwlrm.RowID
        WHERE ecwlt.wDate < @pCutOffDate
              AND yecwlrm.RowID IS NULL;


        SET @sTableName = 'eCustWinLossReading';

        INSERT INTO RollsMaryArch.dbo.eCustWinLossReading
        (
            RowID,
            wCustWinLossTranRID,
            wSeqNo,
            wCurDateTime,
            wTableCodeIn,
            wBanker_NN,
            wBanker_Cash,
            wPlayer_NN,
            wPlayer_Cash,
            wBankerPair_NN,
            wBankerPair_Cash,
            wPlayerPair_NN,
            wPlayerPair_Cash,
            wTie_NN,
            wTie_Cash,
            wIn_NN,
            wIn_Cash,
            wOut_NN,
            wOut_Cash,
            wTableAmt_NN,
            wTableAmt_Cash,
            wWinLoss_NN,
            wWinLoss_Cash,
            wRolling_NN,
            wRolling_Cash,
            wAmtType,
            wIsCapital,
            wStatus,
            wCustWinLossRemarkRID,
            wCustWinLossRemarkVoidRID,
            wFortuneNum,
            wUpdBy,
            wUpdDt
        )
        SELECT ecwlr.RowID,
               ecwlr.wCustWinLossTranRID,
               ecwlr.wSeqNo,
               ecwlr.wCurDateTime,
               ecwlr.wTableCodeIn,
               ecwlr.wBanker_NN,
               ecwlr.wBanker_Cash,
               ecwlr.wPlayer_NN,
               ecwlr.wPlayer_Cash,
               ecwlr.wBankerPair_NN,
               ecwlr.wBankerPair_Cash,
               ecwlr.wPlayerPair_NN,
               ecwlr.wPlayerPair_Cash,
               ecwlr.wTie_NN,
               ecwlr.wTie_Cash,
               ecwlr.wIn_NN,
               ecwlr.wIn_Cash,
               ecwlr.wOut_NN,
               ecwlr.wOut_Cash,
               ecwlr.wTableAmt_NN,
               ecwlr.wTableAmt_Cash,
               ecwlr.wWinLoss_NN,
               ecwlr.wWinLoss_Cash,
               ecwlr.wRolling_NN,
               ecwlr.wRolling_Cash,
               ecwlr.wAmtType,
               ecwlr.wIsCapital,
               ecwlr.wStatus,
               ecwlr.wCustWinLossRemarkRID,
               ecwlr.wCustWinLossRemarkVoidRID,
               ecwlr.wFortuneNum,
               ecwlr.wUpdBy,
               ecwlr.wUpdDt
        FROM RollsMary.dbo.eCustWinLossReading AS ecwlr
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
            LEFT JOIN RollsMaryArch.dbo.eCustWinLossReading yecwlr
                ON ecwlr.RowID = yecwlr.RowID
        WHERE ecwlt.wDate < @pCutOffDate
              AND yecwlr.RowID IS NULL;



        SET @sTableName = 'eCustWinLossDtl_Draft';

        INSERT INTO RollsMaryArch.dbo.eCustWinLossDtl_Draft
        (
            RowID,
            wCustWinLossTranRID,
            wWinLoss,
            wStatus,
            wEndTime,
            wRemark,
            wUpdBy,
            wUpdDt,
            wCapitalRemark_IPad,
            wLeaveRemark_IPad,
            wTableAmt_IPad
        )
        SELECT ecwldd.RowID,
               ecwldd.wCustWinLossTranRID,
               ecwldd.wWinLoss,
               ecwldd.wStatus,
               ecwldd.wEndTime,
               ecwldd.wRemark,
               ecwldd.wUpdBy,
               ecwldd.wUpdDt,
               ecwldd.wCapitalRemark_IPad,
               ecwldd.wLeaveRemark_IPad,
               ecwldd.wTableAmt_IPad
        FROM RollsMary.dbo.eCustWinLossDtl_Draft AS ecwldd
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwldd.wCustWinLossTranRID = ecwlt.RowID
            LEFT JOIN RollsMaryArch.dbo.eCustWinLossDtl_Draft yecwldd
                ON ecwldd.RowID = yecwldd.RowID
        WHERE ecwlt.wDate < @pCutOffDate
              AND yecwldd.RowID IS NULL;


        SET @sTableName = 'eCustWinLossDtl';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eCustWinLossDtl ON;
        INSERT INTO RollsMaryArch.dbo.eCustWinLossDtl
        (
            RowID,
            wCustWinLossTranRID,
            wTableCodeIn,
            wSeatID,
            wCapital,
            wWinLoss,
            wRolling,
            wUpdBy,
            wUpdDt
        )
        SELECT ecwld.RowID,
               ecwld.wCustWinLossTranRID,
               ecwld.wTableCodeIn,
               ecwld.wSeatID,
               ecwld.wCapital,
               ecwld.wWinLoss,
               ecwld.wRolling,
               ecwld.wUpdBy,
               ecwld.wUpdDt
        FROM RollsMary.dbo.eCustWinLossDtl AS ecwld
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwld.wCustWinLossTranRID = ecwlt.RowID
            LEFT JOIN RollsMaryArch.dbo.eCustWinLossDtl yecwld
                ON ecwld.RowID = yecwld.RowID
        WHERE ecwlt.wDate < @pCutOffDate
              AND yecwld.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eCustWinLossDtl OFF;

        SET @sTableName = 'eCustWinLossTran';

        INSERT INTO RollsMaryArch.dbo.eCustWinLossTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wRollTranNo,
            wDate,
            wCustName,
            wCapitalRemark,
            wLeaveRemark,
            wCustRemark,
            wLikeRemark,
            wStartTime,
            wEndTime,
            wWinLoss,
            wTableCodeIn,
            wRealStartTime,
            wRealEndTime,
            wStatus,
            wRemark,
            wUpdBy,
            wUpdDt,
            wCapitalAmt,
            wCustomerRid,
            wRollingAmt,
            wBatchNo,
            wCurrCode,
            wFxRate,
            wOperateType,
            wPlayType,
            wRouteUsrID,
            wRouteSessionID,
            wAgentType,
            wRelateCustWLTranRID,
            wIsShareGame,
            wIsGambleTableUp,
            wGambleTableUpAmt,
            wPotentialSMS,
            wSeatType,
            wOccupiedTable,
            wGunterLogin,
            wGunterPassword,
            wSMSRemark,
            wShowSMSRemark,
            wMDAgentType,
            wOpenSMSStatus,
            wGuid,
            wAgentCodeIn,
            wAgentStaffName
        )
        SELECT ecwlt.RowID,
               ecwlt.wCompNo,
               ecwlt.wCageCodeIn,
               ecwlt.wRollTranNo,
               ecwlt.wDate,
               ecwlt.wCustName,
               ecwlt.wCapitalRemark,
               ecwlt.wLeaveRemark,
               ecwlt.wCustRemark,
               ecwlt.wLikeRemark,
               ecwlt.wStartTime,
               ecwlt.wEndTime,
               ecwlt.wWinLoss,
               ecwlt.wTableCodeIn,
               ecwlt.wRealStartTime,
               ecwlt.wRealEndTime,
               ecwlt.wStatus,
               ecwlt.wRemark,
               ecwlt.wUpdBy,
               ecwlt.wUpdDt,
               ecwlt.wCapitalAmt,
               ecwlt.wCustomerRid,
               ecwlt.wRollingAmt,
               ecwlt.wBatchNo,
               ecwlt.wCurrCode,
               ecwlt.wFxRate,
               ecwlt.wOperateType,
               ecwlt.wPlayType,
               ecwlt.wRouteUsrID,
               ecwlt.wRouteSessionID,
               ecwlt.wAgentType,
               ecwlt.wRelateCustWLTranRID,
               ecwlt.wIsShareGame,
               ecwlt.wIsGambleTableUp,
               ecwlt.wGambleTableUpAmt,
               ecwlt.wPotentialSMS,
               ecwlt.wSeatType,
               ecwlt.wOccupiedTable,
               ecwlt.wGunterLogin,
               ecwlt.wGunterPassword,
               ecwlt.wSMSRemark,
               ecwlt.wShowSMSRemark,
               ecwlt.wMDAgentType,
               ecwlt.wOpenSMSStatus,
               ecwlt.wGuid,
               ecwlt.wAgentCodeIn,
               ecwlt.wAgentStaffName
        FROM RollsMary.dbo.eCustWinLossTran AS ecwlt
            LEFT JOIN RollsMaryArch.dbo.eCustWinLossTran yecwlt
                ON ecwlt.RowID = yecwlt.RowID
        WHERE ecwlt.wDate < @pCutOffDate
              AND yecwlt.RowID IS NULL;


        SET @sTableName = 'eCustWinLossTranLog';
        DELETE FROM ecwltl
        FROM RollsMary.dbo.eCustWinLossTranLog AS ecwltl
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwltl.wCustWinLossTranRID = ecwlt.RowID
        WHERE ecwlt.wDate < @pCutOffDate;

        SET @sTableName = 'eCustWinLossStaff';

        DELETE FROM ecwls
        FROM RollsMary.dbo.eCustWinLossStaff AS ecwls
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwls.wCustWinLossTranRID = ecwlt.RowID
        WHERE ecwlt.wDate < @pCutOffDate;

        SET @sTableName = 'eCustWinLossRemark';

        DELETE FROM ecwlrm
        FROM RollsMary.dbo.eCustWinLossRemark AS ecwlrm
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwlrm.wCustWinLossTranRID = ecwlt.RowID
        WHERE ecwlt.wDate < @pCutOffDate;

        SET @sTableName = 'eCustWinLossReading';

        DELETE FROM ecwlr
        FROM RollsMary.dbo.eCustWinLossReading AS ecwlr
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
        WHERE ecwlt.wDate < @pCutOffDate;

        SET @sTableName = 'eCustWinLossDtl_Draft';

        DELETE FROM ecwldd
        FROM RollsMary.dbo.eCustWinLossDtl_Draft AS ecwldd
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwldd.wCustWinLossTranRID = ecwlt.RowID
        WHERE ecwlt.wDate < @pCutOffDate;

        SET @sTableName = 'eCustWinLossDtl';

        DELETE FROM ecwld
        FROM RollsMary.dbo.eCustWinLossDtl AS ecwld
            INNER JOIN RollsMary.dbo.eCustWinLossTran ecwlt
                ON ecwld.wCustWinLossTranRID = ecwlt.RowID
        WHERE ecwlt.wDate < @pCutOffDate;

        SET @sTableName = 'eCustWinLossTran';

        DELETE FROM RollsMary.dbo.eCustWinLossTran
        WHERE wDate < @pCutOffDate;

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
