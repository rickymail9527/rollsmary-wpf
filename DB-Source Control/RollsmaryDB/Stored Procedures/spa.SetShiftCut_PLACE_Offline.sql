SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetShiftCut_PLACE_Offline]
(
    @pCompNo INT,
    @pCageCodeIn VARCHAR(14),
    @pUpdBy BIGINT,
    @pNonceToken VARCHAR(64),
	@pOfflineParamUpdateXML	XML OUTPUT,
	@pOfflineRIDMappingXML XML OUTPUT,
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT    
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sBeginTranCount INT = 0;
    DECLARE @sUTCTime DATETIME2 = DATEADD(HOUR, 8, SYSUTCDATETIME());
    DECLARE @sShiftDate DATETIME2 = DATEADD(DAY, DATEDIFF(DAY, 0, @sUTCTime), 0);
    DECLARE @sStartTime DATETIME2;
    DECLARE @sUpdBy BIGINT;
    DECLARE @sUpdDt DATETIME2;
    --Table Row ID
    DECLARE @sPlaceShiftRID BIGINT;
    DECLARE @sCustWinLossRID BIGINT;
    DECLARE @sLastDateRID BIGINT = 0;
    DECLARE @sTableCodeIn VARCHAR(14);
    DECLARE @sXMLStr NVARCHAR(MAX);
    DECLARE @sLoopStart INT = 1;
    DECLARE @pRtnRowID BIGINT;
    DECLARE @sDocHandle AS INT;

    CREATE TABLE #sDataSet_OfflineRIDMapping
    (
        RowID BIGINT,
		wHeadTranDtlRID BIGINT,
		wTailTranDtlRID BIGINT,
        wTableName VARCHAR(50),
        wOfflineRID BIGINT,
        wMappingStr VARCHAR(50),
        wOnlineRID BIGINT,
        wIsDeleted CHAR(1)
    );

    DECLARE @sRtnXML AS XML;

	CREATE TABLE #sData_PlaceShiftRID (
		RowID BIGINT
	);

    BEGIN TRY
        -->>>>for result set
        --SELECT @sShiftDate AS wShiftDate
        --RETURN;
        --<<<<
        SET @sBeginTranCount = @@trancount;

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        EXEC spa.GetRowID_Offline @pCompNo, 'ePlaceShift', @sPlaceShiftRID OUTPUT;

        DECLARE @sIsOfflineCnt INT = 0;

        SELECT @sIsOfflineCnt = COUNT(*)
        FROM RollsMary_Offline.dbo.ePlaceShift eps
        WHERE eps.wCompNo = @pCompNo
              AND eps.wCageCodeIn = @pCageCodeIn
              AND eps.wComplete = 0;

        IF (@sIsOfflineCnt > 0)
        BEGIN
            SELECT TOP 1
                   @sLastDateRID = eps.RowID
            FROM RollsMary_Offline.dbo.ePlaceShift eps
            WHERE eps.wCompNo = @pCompNo
                  AND eps.wCageCodeIn = @pCageCodeIn
                  AND eps.wComplete = 0
            ORDER BY eps.RowID DESC;
        END;
        ELSE
        BEGIN
            SELECT TOP 1
                   @sLastDateRID = eps.RowID
            FROM RollsMary.dbo.ePlaceShift eps
            WHERE eps.wCompNo = @pCompNo
                  AND eps.wCageCodeIn = @pCageCodeIn
                  AND eps.wComplete = 0
            ORDER BY eps.RowID DESC;
        END;

        IF @sLastDateRID > 0
        BEGIN
            /*Start moving offline data to write data*/
            IF (@sIsOfflineCnt = 0)
            BEGIN
                INSERT INTO RollsMary_Offline.dbo.ePlaceShift
                (
                    RowID,
                    wCompNo,
                    wCageCodeIn,
                    wDate,
                    wEndDateTime,
                    wComplete,
                    wUpdBy,
                    wUpdDt
                )
                SELECT eps.RowID,
                       eps.wCompNo,
                       eps.wCageCodeIn,
                       eps.wDate,
                       eps.wEndDateTime,
                       eps.wComplete,
                       eps.wUpdBy,
                       eps.wUpdDt
                FROM RollsMary.dbo.ePlaceShift eps
                WHERE eps.RowID = @sLastDateRID;
				
				--Offline Tran Dtl Row Mapping
                INSERT INTO #sDataSet_OfflineRIDMapping
                (
                    RowID,
			        wHeadTranDtlRID,
					wTailTranDtlRID,
                    wTableName,
                    wOfflineRID,
                    wMappingStr,
                    wOnlineRID,
                    wIsDeleted
                )
                SELECT 0,
                       0,
					   0,
                       'ePlaceShift',
                       eps.RowID,
                       CAST(eps.RowID AS VARCHAR(50)) + 'U',
                       0,
                       'Y'
                FROM RollsMary.dbo.ePlaceShift eps
                WHERE eps.RowID = @sLastDateRID;
				--End Offline Tran Dtl Row Mapping
            END;
            /*End moving offline data to write data*/

            UPDATE RollsMary_Offline.dbo.ePlaceShift
            SET wComplete = 1 -- smallint
            WHERE RowID = @sLastDateRID;

            SELECT TOP 1
                   @sShiftDate = DATEADD(DAY, 1, eps.wDate)
            FROM RollsMary_Offline.dbo.ePlaceShift eps
            WHERE eps.RowID = @sLastDateRID;
        END;
        ELSE
        BEGIN
            SELECT TOP 1
                   @sShiftDate = ISNULL(ecs.wDate, DATEADD(HOUR, 8, SYSUTCDATETIME()))
            FROM RollsMary.dbo.eCompShift ecs
            WHERE ecs.wCageCodeIn = @pCageCodeIn
                  AND ecs.wComplete = 0
                  AND ecs.wLineGrp = '';
        END;
        --INSERT INTO dbo.ePlaceShift (
        --	RowID,
        --	wCompNo,
        --	wCageCodeIn,
        --	wDate,
        --	wEndDateTime,
        --	wComplete,
        --	wUpdBy,
        --	wUpdDt
        --	)
        --VALUES (
        --	@sPlaceShiftRID, -- RowID - bigint
        --	@pCompNo, -- wCompNo - int
        --	@pCageCodeIn, -- wCageCodeIn - varchar
        --	@sShiftDate, -- wDate - date
        --	@sUTCTime, -- wEndDateTime - datetime2
        --	0, -- wComplete - smallint
        --	@pUpdBy, -- wUpdBy - bigint
        --	@sUTCTime -- wUpdDt - datetime2
        --	)
        SET @sXMLStr =
        (
            SELECT @sPlaceShiftRID AS RowID,    -- RowID - bigint
                   @pCompNo AS wCompNo,         -- wCompNo - int
                   @pCageCodeIn AS wCageCodeIn, -- wCageCodeIn - varchar
                   @sShiftDate AS wDate,        -- wDate - date
                   @sUTCTime AS wEndDateTime,   -- wEndDateTime - datetime2
                   0 AS wComplete,              -- wComplete - smallint
                   @pUpdBy AS wUpdBy,           -- wUpdBy - bigint
                   @sUTCTime AS wUpdDt          -- wUpdDt - datetime2
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        IF ISNULL(@sXMLStr, '') <> ''
        BEGIN
			INSERT INTO #sData_PlaceShiftRID
            EXEC spa.SetPlaceShift_Offline @sXMLStr,
                                           'I',
                                           @pCompNo,
                                           @pNonceToken,
                                           @sRtnXML OUTPUT,
                                           @pErrCode OUTPUT,
                                           @pErrMsg OUTPUT;

			SELECT TOP 1 @sPlaceShiftRID = RowID FROM #sData_PlaceShiftRID;

            --Offline Tran Dtl Row Mapping
            EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sRtnXML;

            INSERT INTO #sDataSet_OfflineRIDMapping
            (
                RowID,
			    wHeadTranDtlRID,
				wTailTranDtlRID,
                wTableName,
                wOfflineRID,
                wMappingStr,
                wOnlineRID,
                wIsDeleted
            )
            SELECT RowID,
				   wHeadTranDtlRID ,
				   wTailTranDtlRID ,
                   wTableName,
                   wOfflineRID,
                   wMappingStr,
                   wOnlineRID,
                   wIsDeleted
            FROM
                OPENXML(@sDocHandle, 'DataSet/Record', 1)
                WITH
                (
                    RowID BIGINT,
					wHeadTranDtlRID BIGINT ,
					wTailTranDtlRID BIGINT ,
                    wTableName VARCHAR(50),
                    wOfflineRID BIGINT,
                    wMappingStr VARCHAR(50),
                    wOnlineRID BIGINT,
                    wIsDeleted CHAR(1)
                );
			--End Offline Tran Dtl Row Mapping
        END;

        WITH cteAllWriteCustWinLossTran
        AS (SELECT ecwlt.RowID,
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
				   ecwlt.wAgentStaffName,
                   'Y' AS wIsOfflineData
            FROM RollsMary_Offline.dbo.eCustWinLossTran ecwlt),
             cteAllReadCustWinLossTran
        AS (SELECT ecwlt.RowID,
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
				   ecwlt.wAgentStaffName,
                   'N' AS wIsOfflineData
            FROM RollsMary.dbo.eCustWinLossTran ecwlt
                LEFT JOIN cteAllWriteCustWinLossTran wcwlt
                    ON wcwlt.RowID = ecwlt.RowID
            WHERE wcwlt.RowID IS NULL),
             cteAllCustWinLossTran
        AS (SELECT wcwlt.RowID,
                   wcwlt.wCompNo,
                   wcwlt.wCageCodeIn,
                   wcwlt.wRollTranNo,
                   wcwlt.wDate,
                   wcwlt.wCustName,
                   wcwlt.wCapitalRemark,
                   wcwlt.wLeaveRemark,
                   wcwlt.wCustRemark,
                   wcwlt.wLikeRemark,
                   wcwlt.wStartTime,
                   wcwlt.wEndTime,
                   wcwlt.wWinLoss,
                   wcwlt.wTableCodeIn,
                   wcwlt.wRealStartTime,
                   wcwlt.wRealEndTime,
                   wcwlt.wStatus,
                   wcwlt.wRemark,
                   wcwlt.wUpdBy,
                   wcwlt.wUpdDt,
                   wcwlt.wCapitalAmt,
                   wcwlt.wCustomerRid,
                   wcwlt.wRollingAmt,
                   wcwlt.wBatchNo,
                   wcwlt.wCurrCode,
                   wcwlt.wFxRate,
                   wcwlt.wOperateType,
                   wcwlt.wPlayType,
                   wcwlt.wRouteUsrID,
                   wcwlt.wRouteSessionID,
                   wcwlt.wAgentType,
                   wcwlt.wRelateCustWLTranRID,
                   wcwlt.wIsShareGame,
                   wcwlt.wIsGambleTableUp,
                   wcwlt.wGambleTableUpAmt,
                   wcwlt.wPotentialSMS,
                   wcwlt.wSeatType,
                   wcwlt.wOccupiedTable,
                   wcwlt.wGunterLogin,
                   wcwlt.wGunterPassword,
                   wcwlt.wSMSRemark,
                   wcwlt.wShowSMSRemark,
                   wcwlt.wMDAgentType,
                   wcwlt.wOpenSMSStatus,
                   wcwlt.wGuid,
				   wcwlt.wAgentCodeIn,
				   wcwlt.wAgentStaffName,
                   wcwlt.wIsOfflineData
            FROM cteAllWriteCustWinLossTran wcwlt
            UNION ALL
            SELECT rcwlt.RowID,
                   rcwlt.wCompNo,
                   rcwlt.wCageCodeIn,
                   rcwlt.wRollTranNo,
                   rcwlt.wDate,
                   rcwlt.wCustName,
                   rcwlt.wCapitalRemark,
                   rcwlt.wLeaveRemark,
                   rcwlt.wCustRemark,
                   rcwlt.wLikeRemark,
                   rcwlt.wStartTime,
                   rcwlt.wEndTime,
                   rcwlt.wWinLoss,
                   rcwlt.wTableCodeIn,
                   rcwlt.wRealStartTime,
                   rcwlt.wRealEndTime,
                   rcwlt.wStatus,
                   rcwlt.wRemark,
                   rcwlt.wUpdBy,
                   rcwlt.wUpdDt,
                   rcwlt.wCapitalAmt,
                   rcwlt.wCustomerRid,
                   rcwlt.wRollingAmt,
                   rcwlt.wBatchNo,
                   rcwlt.wCurrCode,
                   rcwlt.wFxRate,
                   rcwlt.wOperateType,
                   rcwlt.wPlayType,
                   rcwlt.wRouteUsrID,
                   rcwlt.wRouteSessionID,
                   rcwlt.wAgentType,
                   rcwlt.wRelateCustWLTranRID,
                   rcwlt.wIsShareGame,
                   rcwlt.wIsGambleTableUp,
                   rcwlt.wGambleTableUpAmt,
                   rcwlt.wPotentialSMS,
                   rcwlt.wSeatType,
                   rcwlt.wOccupiedTable,
                   rcwlt.wGunterLogin,
                   rcwlt.wGunterPassword,
                   rcwlt.wSMSRemark,
                   rcwlt.wShowSMSRemark,
                   rcwlt.wMDAgentType,
                   rcwlt.wOpenSMSStatus,
                   rcwlt.wGuid,
				   rcwlt.wAgentCodeIn,
				   rcwlt.wAgentStaffName,
                   rcwlt.wIsOfflineData
            FROM cteAllReadCustWinLossTran rcwlt),
             cteAllWriteRollTran
        AS (SELECT ert.RowID,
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
            FROM RollsMary_Offline.dbo.eRollTran ert),
             cteAllReadRollTran
        AS (SELECT ert.RowID,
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
            FROM RollsMary.dbo.eRollTran ert
                LEFT JOIN cteAllWriteRollTran wrt
                    ON wrt.wTranNo = ert.wTranNo
            WHERE wrt.wTranNo IS NULL),
             cteAllRollTran
        AS (SELECT wrt.RowID,
                   wrt.wCompNo,
                   wrt.wCageCodeIn,
                   wrt.wTranNo,
                   wrt.wDate,
                   wrt.wShift,
                   wrt.wInDateTime,
                   wrt.wOutDateTime,
                   wrt.wCounter,
                   wrt.wRollCount,
                   wrt.wChipCode,
                   wrt.wAgentCodeIn,
                   wrt.wCurrCode,
                   wrt.wCardCode,
                   wrt.wRolling,
                   wrt.wRollingKey,
                   wrt.wCustWinLoss,
                   wrt.wStatus,
                   wrt.wStatus_Place,
                   wrt.wStatus_SMS,
                   wrt.wPeriodCodeIn,
                   wrt.wUpdBy,
                   wrt.wUpdDt,
                   wrt.wAgentStaffName,
                   wrt.wSettleInstantTranNo,
                   wrt.wIsOperateTran,
                   wrt.wIsGrpFirst,
                   wrt.wIsCageFirst,
                   wrt.wFxRate,
                   wrt.wIsPotentialAgent,
                   wrt.wPotentialFollowUpBy,
                   wrt.wPotentialFollowUpDt,
                   wrt.wTableType,
                   wrt.wRefNoOperate,
                   wrt.wRefNoForeign,
                   wrt.wRefNoBPlay,
                   wrt.wShowType,
                   wrt.wTelbSessionID,
                   wrt.wCustType,
                   wrt.wPlayType,
                   wrt.wIsSCGunner,
                   wrt.wPointSettleType,
                   wrt.wTableCheckOutAmt,
                   wrt.wTips,
                   wrt.wWinLoss,
                   wrt.wGuid,
                   wrt.wArchive,
                   wrt.wIsSkipNation,
                   wrt.wSettleCurrCode
            FROM cteAllWriteRollTran wrt
            UNION ALL
            SELECT rrt.RowID,
                   rrt.wCompNo,
                   rrt.wCageCodeIn,
                   rrt.wTranNo,
                   rrt.wDate,
                   rrt.wShift,
                   rrt.wInDateTime,
                   rrt.wOutDateTime,
                   rrt.wCounter,
                   rrt.wRollCount,
                   rrt.wChipCode,
                   rrt.wAgentCodeIn,
                   rrt.wCurrCode,
                   rrt.wCardCode,
                   rrt.wRolling,
                   rrt.wRollingKey,
                   rrt.wCustWinLoss,
                   rrt.wStatus,
                   rrt.wStatus_Place,
                   rrt.wStatus_SMS,
                   rrt.wPeriodCodeIn,
                   rrt.wUpdBy,
                   rrt.wUpdDt,
                   rrt.wAgentStaffName,
                   rrt.wSettleInstantTranNo,
                   rrt.wIsOperateTran,
                   rrt.wIsGrpFirst,
                   rrt.wIsCageFirst,
                   rrt.wFxRate,
                   rrt.wIsPotentialAgent,
                   rrt.wPotentialFollowUpBy,
                   rrt.wPotentialFollowUpDt,
                   rrt.wTableType,
                   rrt.wRefNoOperate,
                   rrt.wRefNoForeign,
                   rrt.wRefNoBPlay,
                   rrt.wShowType,
                   rrt.wTelbSessionID,
                   rrt.wCustType,
                   rrt.wPlayType,
                   rrt.wIsSCGunner,
                   rrt.wPointSettleType,
                   rrt.wTableCheckOutAmt,
                   rrt.wTips,
                   rrt.wWinLoss,
                   rrt.wGuid,
                   rrt.wArchive,
                   rrt.wIsSkipNation,
                   rrt.wSettleCurrCode
            FROM cteAllReadRollTran rrt)
        SELECT IDENTITY(INT) AS TmpID,
               ecwlt.RowID AS RowID,
               ecwlt.RowID AS NewRowID, -- will replaced by new generated one
               ecwlt.wTableCodeIn AS wTableCodeIn,
               ecwlt.wStartTime AS wStartTime,
               ert.wAgentCodeIn AS wAgentCodeIn,
               ecwlt.wCustName AS wCustName,
               ecwlt.wUpdBy AS wUpdBy,
               ecwlt.wUpdDt AS wUpdDt,
               ecwlt.wIsOfflineData AS wIsOfflineData
        INTO #sCustWinLossRID
        FROM cteAllCustWinLossTran ecwlt
            INNER JOIN cteAllRollTran ert WITH
            (NOLOCK)
                ON ecwlt.wRollTranNo = ert.wTranNo
        WHERE ecwlt.wStatus = 'O'
              AND ecwlt.wCageCodeIn = @pCageCodeIn;

        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sCustWinLossRID))
        BEGIN
            EXEC spa.GetRowID_Offline @pCompNo,
                                      'eCustWinLossTran',
                                      @sCustWinLossRID OUTPUT;

            UPDATE dbo.#sCustWinLossRID
            SET NewRowID = @sCustWinLossRID
            WHERE TmpID = @sLoopStart;

            SET @sLoopStart = @sLoopStart + 1;
        END;

        /*Start Moving offline data to write data*/
        INSERT INTO RollsMary_Offline.dbo.eCustWinLossTran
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
        FROM RollsMary.dbo.eCustWinLossTran ecwlt
            INNER JOIN #sCustWinLossRID scwlr
                ON scwlr.RowID = ecwlt.RowID
        WHERE scwlr.wIsOfflineData = 'N';

        --Offline Tran Dtl Row Mapping
        INSERT INTO #sDataSet_OfflineRIDMapping
        (
            RowID,
			wHeadTranDtlRID ,
			wTailTranDtlRID ,
            wTableName,
            wOfflineRID,
            wMappingStr,
            wOnlineRID,
            wIsDeleted
        )
        SELECT 0,
               0,
			   0,
               'eCustWinLossTran',
               ecwlt.RowID,
               CAST(ecwlt.RowID AS VARCHAR(50)) + 'U',
               0,
               'Y'
        FROM RollsMary.dbo.eCustWinLossTran ecwlt
            INNER JOIN #sCustWinLossRID scwlr
                ON scwlr.RowID = ecwlt.RowID
        WHERE scwlr.wIsOfflineData = 'N';
        --End Offline Tran Dtl Row Mapping
        /*End Moving offline data to write data*/

        --SELECT @sTableCodeIn = ecwlt.wTableCodeIn,
        --	@sCustName = wCustName,
        --	@sStartTime = wStartTime,
        --	@sUpdBy = wUpdBy,
        --	@sUpdDt = wUpdDt
        --FROM dbo.eCustWinLossTran ecwlt
        --WHERE RowID = (
        --		SELECT RowID
        --		FROM dbo.#sCustWinLossRID scwlr
        --		WHERE scwlr.TmpID = @sLoopStart
        --		)
        UPDATE ecwlt
        SET ecwlt.wEndTime = @sUTCTime, -- datetime2			   
            ecwlt.wRealEndTime = NULL,  -- datetime2
            ecwlt.wStatus = 'C'         -- char
        FROM RollsMary_Offline.dbo.eCustWinLossTran AS ecwlt
            INNER JOIN #sCustWinLossRID scwlr
                ON ecwlt.RowID = scwlr.RowID;

        WITH cteAllWriteCustWinLossTran
        AS (SELECT ecwlt.RowID,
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
            FROM RollsMary_Offline.dbo.eCustWinLossTran ecwlt),
             cteAllReadCustWinLossTran
        AS (SELECT ecwlt.RowID,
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
            FROM RollsMary.dbo.eCustWinLossTran ecwlt
                LEFT JOIN cteAllWriteCustWinLossTran wcwlt
                    ON wcwlt.RowID = ecwlt.RowID
            WHERE wcwlt.RowID IS NULL),
             cteAllCustWinLossTran
        AS (SELECT wcwlt.RowID,
                   wcwlt.wCompNo,
                   wcwlt.wCageCodeIn,
                   wcwlt.wRollTranNo,
                   wcwlt.wDate,
                   wcwlt.wCustName,
                   wcwlt.wCapitalRemark,
                   wcwlt.wLeaveRemark,
                   wcwlt.wCustRemark,
                   wcwlt.wLikeRemark,
                   wcwlt.wStartTime,
                   wcwlt.wEndTime,
                   wcwlt.wWinLoss,
                   wcwlt.wTableCodeIn,
                   wcwlt.wRealStartTime,
                   wcwlt.wRealEndTime,
                   wcwlt.wStatus,
                   wcwlt.wRemark,
                   wcwlt.wUpdBy,
                   wcwlt.wUpdDt,
                   wcwlt.wCapitalAmt,
                   wcwlt.wCustomerRid,
                   wcwlt.wRollingAmt,
                   wcwlt.wBatchNo,
                   wcwlt.wCurrCode,
                   wcwlt.wFxRate,
                   wcwlt.wOperateType,
                   wcwlt.wPlayType,
                   wcwlt.wRouteUsrID,
                   wcwlt.wRouteSessionID,
                   wcwlt.wAgentType,
                   wcwlt.wRelateCustWLTranRID,
                   wcwlt.wIsShareGame,
                   wcwlt.wIsGambleTableUp,
                   wcwlt.wGambleTableUpAmt,
                   wcwlt.wPotentialSMS,
                   wcwlt.wSeatType,
                   wcwlt.wOccupiedTable,
                   wcwlt.wGunterLogin,
                   wcwlt.wGunterPassword,
                   wcwlt.wSMSRemark,
                   wcwlt.wShowSMSRemark,
                   wcwlt.wMDAgentType,
                   wcwlt.wOpenSMSStatus,
                   wcwlt.wGuid,
                   wcwlt.wAgentCodeIn,
                   wcwlt.wAgentStaffName
            FROM cteAllWriteCustWinLossTran wcwlt
            UNION ALL
            SELECT rcwlt.RowID,
                   rcwlt.wCompNo,
                   rcwlt.wCageCodeIn,
                   rcwlt.wRollTranNo,
                   rcwlt.wDate,
                   rcwlt.wCustName,
                   rcwlt.wCapitalRemark,
                   rcwlt.wLeaveRemark,
                   rcwlt.wCustRemark,
                   rcwlt.wLikeRemark,
                   rcwlt.wStartTime,
                   rcwlt.wEndTime,
                   rcwlt.wWinLoss,
                   rcwlt.wTableCodeIn,
                   rcwlt.wRealStartTime,
                   rcwlt.wRealEndTime,
                   rcwlt.wStatus,
                   rcwlt.wRemark,
                   rcwlt.wUpdBy,
                   rcwlt.wUpdDt,
                   rcwlt.wCapitalAmt,
                   rcwlt.wCustomerRid,
                   rcwlt.wRollingAmt,
                   rcwlt.wBatchNo,
                   rcwlt.wCurrCode,
                   rcwlt.wFxRate,
                   rcwlt.wOperateType,
                   rcwlt.wPlayType,
                   rcwlt.wRouteUsrID,
                   rcwlt.wRouteSessionID,
                   rcwlt.wAgentType,
                   rcwlt.wRelateCustWLTranRID,
                   rcwlt.wIsShareGame,
                   rcwlt.wIsGambleTableUp,
                   rcwlt.wGambleTableUpAmt,
                   rcwlt.wPotentialSMS,
                   rcwlt.wSeatType,
                   rcwlt.wOccupiedTable,
                   rcwlt.wGunterLogin,
                   rcwlt.wGunterPassword,
                   rcwlt.wSMSRemark,
                   rcwlt.wShowSMSRemark,
                   rcwlt.wMDAgentType,
                   rcwlt.wOpenSMSStatus,
                   rcwlt.wGuid,
                   rcwlt.wAgentCodeIn,
                   rcwlt.wAgentStaffName
            FROM cteAllReadCustWinLossTran rcwlt),
             cteAllCustWinLossDtl
        AS (SELECT ecwld.RowID,
                   ecwld.wCustWinLossTranRID,
                   ecwld.wTableCodeIn,
                   ecwld.wSeatID,
                   ecwld.wCapital,
                   ecwld.wWinLoss,
                   ecwld.wRolling,
                   ecwld.wUpdBy,
                   ecwld.wUpdDt
            FROM RollsMary_Offline.dbo.eCustWinLossDtl ecwld
            UNION ALL
            SELECT ecwld.RowID,
                   ecwld.wCustWinLossTranRID,
                   ecwld.wTableCodeIn,
                   ecwld.wSeatID,
                   ecwld.wCapital,
                   ecwld.wWinLoss,
                   ecwld.wRolling,
                   ecwld.wUpdBy,
                   ecwld.wUpdDt
            FROM RollsMary.dbo.eCustWinLossDtl ecwld),
             cteAllCustWinLossDtl_Draft
        AS (SELECT ecwldd.RowID,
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
            FROM RollsMary_Offline.dbo.eCustWinLossDtl_Draft ecwldd
            UNION ALL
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
            FROM RollsMary.dbo.eCustWinLossDtl_Draft ecwldd)
        SELECT @sXMLStr =
            (
                SELECT scwlr.NewRowID AS RowID,                                              -- bigint
                       ecwlt.wCompNo AS wCompNo,                                             -- int
                       ecwlt.wCageCodeIn AS wCageCodeIn,                                     -- varchar
                       ecwlt.wRollTranNo AS wRollTranNo,                                     -- varchar
                       @sShiftDate AS wDate,                                                 -- date
                       ecwlt.wCustName AS wCustName,                                         -- nvarchar
                       '<' + ecwlt.wCapitalRemark + '>' AS wCapitalRemark,                   -- nvarchar
                       ecwlt.wLeaveRemark AS wLeaveRemark,                                   -- nvarchar
                       ecwlt.wCustRemark AS wCustRemark,                                     -- nvarchar
                       ecwlt.wLikeRemark AS wLikeRemark,                                     -- nvarchar
                       DATEADD(mi, 1, @sUTCTime) AS wStartTime,                              -- datetime2
                       NULL AS wEndTime,                                                     -- datetime2
                       ecwlt.wWinLoss AS wWinLoss,                                           -- numeric
                       ecwlt.wTableCodeIn AS wTableCodeIn,                                   -- varchar
                       ecwlt.wRealStartTime AS wRealStartTime,                               -- datetime2
                       ecwlt.wRealEndTime AS wRealEndTime,                                   -- datetime2
                       'O' AS wStatus,                                                       -- char
                       ecwlt.wRemark AS wRemark,                                             -- nvarchar
                       ecwlt.wUpdBy AS wUpdBy,                                               -- bigint
                       @sUTCTime AS wUpdDt,                                                  -- datetime2
                       ecwlt.wCapitalAmt AS wCapitalAmt,                                     -- numeric
                       ecwlt.wCustomerRid AS wCustomerRid,                                   -- bigint
                       ecwlt.wRollingAmt AS wRollingAmt,                                     -- numeric
                       ISNULL(ecwlt.wBatchNo, CAST(ecwlt.RowID AS VARCHAR(14))) AS wBatchNo, -- varchar
                       ISNULL(ecwlt.wCurrCode, 'HKD') AS wCurrCode,                          -- char
                       ecwlt.wFxRate AS wFxRate,                                             -- numeric
                       ecwlt.wOperateType AS wOperateType,                                   -- varchar
                       ecwlt.wPlayType AS wPlayType,                                         -- varchar
                       ecwlt.wRouteUsrID AS wRouteUsrID,                                     -- varchar
                       ecwlt.wRouteSessionID AS wRouteSessionID,                             -- varchar
                       ecwlt.wAgentType AS wAgentType,                                       -- varchar
                       CASE
                           WHEN ISNULL(ecwlt.wRelateCustWLTranRID, 0) = 0 THEN
                               ecwlt.RowID
                           ELSE
                               ecwlt.wRelateCustWLTranRID
                       END AS wRelateCustWLTranRID,
                       ecwlt.wPotentialSMS AS wPotentialSMS,
                       ecwlt.wIsShareGame AS wIsShareGame,
                       ecwlt.wIsGambleTableUp AS wIsGambleTableUp,
                       ecwlt.wSMSRemark AS wSMSRemark,
                       ecwlt.wShowSMSRemark AS wShowSMSRemark,
                       ecwld.wSeatID,
                       ecwldd.wWinLoss AS wIpadWinLoss,
                       ecwldd.wStatus AS wIpadStatus,
                       ecwldd.wEndTime AS wIpadEndTime,
                       ecwldd.wRemark AS wIpadRemark,
                       '<' + ecwldd.wCapitalRemark_IPad + '>' AS wIpadCapitalRemark,
                       ecwldd.wLeaveRemark_IPad AS wIpadLeaveRemark,
                       ecwlt.wMDAgentType,
                       ecwlt.wOpenSMSStatus,
                       ecwlt.wGuid,
					   ecwlt.wAgentCodeIn,
					   ecwlt.wAgentStaffName
                FROM cteAllCustWinLossTran AS ecwlt
                    INNER JOIN #sCustWinLossRID AS scwlr
                        ON ecwlt.RowID = scwlr.RowID
                    LEFT JOIN cteAllCustWinLossDtl ecwld
                        ON ecwld.wCustWinLossTranRID = ecwlt.RowID
                    LEFT JOIN cteAllCustWinLossDtl_Draft AS ecwldd
                        ON ecwldd.wCustWinLossTranRID = ecwlt.RowID
                FOR XML RAW('Record'), ROOT('DataSet')
            );
		
        EXEC spa.SetCustWinLossTran_Offline @sXMLStr,
                                            'I',
                                            @pCompNo,
                                            @pNonceToken,
                                            @sRtnXML OUTPUT,
                                            @pErrCode OUTPUT,
                                            @pErrMsg OUTPUT;

		--Offline Tran Dtl Row Mapping
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sRtnXML;

        INSERT INTO #sDataSet_OfflineRIDMapping
        (
            RowID,
			wHeadTranDtlRID ,
			wTailTranDtlRID ,
            wTableName,
            wOfflineRID,
            wMappingStr,
            wOnlineRID,
			wIsDeleted
        )
        SELECT RowID,
			   wHeadTranDtlRID ,
			   wTailTranDtlRID ,
               wTableName,
               wOfflineRID,
               wMappingStr,
               wOnlineRID,
			   wIsDeleted
        FROM
            OPENXML(@sDocHandle, 'DataSet/Record', 1)
            WITH
            (
                RowID BIGINT,
				wHeadTranDtlRID BIGINT ,
				wTailTranDtlRID BIGINT ,
                wTableName VARCHAR(50),
                wOfflineRID BIGINT,
                wMappingStr VARCHAR(50),
                wOnlineRID BIGINT,
				wIsDeleted CHAR(1)
            );
		--End Offline Tran Dtl Row Mapping


        SET @sXMLStr =
        (
            SELECT *
            FROM
            (
                SELECT
                    --0, -- RowID - bigint
                    scwlr.NewRowID AS wCustWinLossTranRID,                    -- wCustWinLossTranRID - bigint
                    ecwlr.wRemarkType AS wRemarkType,                         -- wRemarkType - varchar
                    ecwlr.wAction AS wAction,                                 -- wAction - varchar
                    ecwlr.wAmt AS wAmt,                                       -- wAmt - numeric
                    ecwlr.wAmtType AS wAmtType,                               -- wAmtType - varchar
                    ecwlr.wSeqNo AS wSeqNo,                                   -- wSeqNo - smallint
                    @sUTCTime AS wUpdDt,                                      -- wUpdDt - datetime2
                    ISNULL(ecwlr.wDate, CONVERT(DATE, @sShiftDate)) AS wDate, -- wDate - date
                    ecwlr.wIsAddCapital AS wIsAddCapital,                     -- wIsAddCapital - char
                    'I' AS RecordState,
                    ecwlr.wInputType
                FROM RollsMary_Offline.dbo.eCustWinLossRemark AS ecwlr
                    INNER JOIN dbo.#sCustWinLossRID AS scwlr
                        ON ecwlr.wCustWinLossTranRID = scwlr.RowID
            ) AS tempXML
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        IF ISNULL(@sXMLStr, '') <> ''
        BEGIN
            EXEC spa.SetCustWinLossRemark_Offline @sXMLStr,
                                                  @pCompNo,
                                                  @pNonceToken,
												  @sRtnXML OUTPUT,
                                                  @pErrCode OUTPUT,
                                                  @pErrMsg OUTPUT;

			--Offline Tran Dtl Row Mapping
            EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sRtnXML;


        /*Switch Shift update Follow Staff*/
        DECLARE @sFollowStaffXMLStr XML;

        /*Start moving offline follow staff to write data*/
        INSERT INTO RollsMary_Offline.dbo.eCustWinLossStaff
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
        FROM RollsMary.dbo.eCustWinLossStaff ecwls
            INNER JOIN #sCustWinLossRID scwlr
                ON ecwls.wCustWinLossTranRID = scwlr.RowID
                   AND ecwls.wStatus IN ( 'O', 'P' )
        WHERE scwlr.wIsOfflineData = 'N';

        --Offline Tran Dtl Row Mapping
        INSERT INTO #sDataSet_OfflineRIDMapping
        (
            RowID,
			wHeadTranDtlRID ,
			wTailTranDtlRID ,
            wTableName,
            wOfflineRID,
            wMappingStr,
            wOnlineRID,
            wIsDeleted
        )
        SELECT 0,
               0,
			   0,
               'eCustWinLossStaff',
               ecwls.RowID,
               CAST(ecwls.RowID AS VARCHAR(50)) + 'U',
               0,
               'Y'
        FROM RollsMary.dbo.eCustWinLossStaff ecwls
            INNER JOIN #sCustWinLossRID scwlr
                ON ecwls.wCustWinLossTranRID = scwlr.RowID
                   AND ecwls.wStatus IN ( 'O', 'P' )
		WHERE scwlr.wIsOfflineData = 'N';
        --End Offline Tran Dtl Row Mapping
        /*End moving offline follow staff to write data*/

        SET @sFollowStaffXMLStr =
        (
            SELECT *
            FROM
            (
                SELECT ecwls.RowID AS RowID,
                       scwlr.NewRowID AS wCustWinLossTranRID,
                       ecwls.wOperateTranDtlRID,
                       ecwls.wFollowBy,
                       ecwls.wStartDt,
                       ecwls.wEndDt,
                       ecwls.wStatus AS wStatus,
                       ecwls.wUpdDt,
                       ecwls.wAuthBy
                FROM RollsMary_Offline.dbo.eCustWinLossStaff ecwls
                    INNER JOIN #sCustWinLossRID scwlr
                        ON ecwls.wCustWinLossTranRID = scwlr.RowID
                           AND ecwls.wStatus IN ( 'O', 'P' )
            ) AS tempXML
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        EXEC spa.SetCustWinLossStaff @sFollowStaffXMLStr,
                                     'U',
                                     @pCompNo,
                                     @pNonceToken,
                                     @pRtnRowID OUTPUT,
                                     @pErrCode OUTPUT,
                                     @pErrMsg OUTPUT;

        --SELECT @sAgentCodeIn = wAgentCodeIn
        --FROM dbo.eRollTran ert
        --INNER JOIN dbo.eCustWinLossTran ecwlt
        --	ON ert.wTranNo = ecwlt.wRollTranNo

        /*Start moving offline table tran data to write data*/
        INSERT INTO RollsMary_Offline.dbo.eTableTran
        (
            RowID,
            wCompNo,
            wTableCodeIn,
            wCurDateTime,
            wAgentCodeIn,
            wCustName,
            wBookDateTime,
            wBookDateTimeTo,
            wInDateTime,
            wOutDateTime,
            wCapital,
            wRemark,
            wStatus,
            wUpdBy,
            wUpdDt,
            wCurrCode,
            wFxRate
        )
        SELECT ett.RowID,
               ett.wCompNo,
               ett.wTableCodeIn,
               ett.wCurDateTime,
               ett.wAgentCodeIn,
               ett.wCustName,
               ett.wBookDateTime,
               ett.wBookDateTimeTo,
               ett.wInDateTime,
               ett.wOutDateTime,
               ett.wCapital,
               ett.wRemark,
               ett.wStatus,
               ett.wUpdBy,
               ett.wUpdDt,
               ett.wCurrCode,
               ett.wFxRate
        FROM RollsMary.dbo.eTableTran ett
            INNER JOIN #sCustWinLossRID scwlr
                ON ett.wTableCodeIn = scwlr.wTableCodeIn
                   AND ett.wStatus = 'O'
                   AND ett.wAgentCodeIn = scwlr.wAgentCodeIn
                   AND ett.wCustName = scwlr.wCustName
        WHERE scwlr.wIsOfflineData = 'N';

        --Offline Tran Dtl Row Mapping
        INSERT INTO #sDataSet_OfflineRIDMapping
        (
            RowID,
			wHeadTranDtlRID ,
			wTailTranDtlRID ,
            wTableName,
            wOfflineRID,
            wMappingStr,
            wOnlineRID,
			wIsDeleted
        )
        SELECT 0,
               0,
			   0,
               'eTableTran',
               ett.RowID,
               CAST(ett.RowID AS VARCHAR(50)) + 'U',
               0,
			   'Y'
        FROM RollsMary.dbo.eTableTran ett
            INNER JOIN #sCustWinLossRID scwlr
                ON ett.wTableCodeIn = scwlr.wTableCodeIn
                   AND ett.wStatus = 'O'
                   AND ett.wAgentCodeIn = scwlr.wAgentCodeIn
                   AND ett.wCustName = scwlr.wCustName
        WHERE scwlr.wIsOfflineData = 'N';
		--End Offline Tran Dtl Row Mapping
        /*End moving offline table tran data to write data*/

        UPDATE ett
        SET --wInDateTime = @sStartTime, -- datetime2								    
            ett.wStatus = 'C',                           -- char
            ett.wUpdBy = ISNULL(scwlr.wUpdBy, 0),        -- bigint
            ett.wUpdDt = ISNULL(scwlr.wUpdDt, @sUTCTime) -- datetime2	
        FROM RollsMary_Offline.dbo.eTableTran ett
            INNER JOIN #sCustWinLossRID scwlr
                ON ett.wTableCodeIn = scwlr.wTableCodeIn
                   AND ett.wStatus = 'O'
                   AND ett.wAgentCodeIn = scwlr.wAgentCodeIn
                   AND ett.wCustName = scwlr.wCustName;            INSERT INTO #sDataSet_OfflineRIDMapping
            (
                RowID,
			    wHeadTranDtlRID ,
				wTailTranDtlRID ,
                wTableName,
                wOfflineRID,
                wMappingStr,
                wOnlineRID,
				wIsDeleted
            )
            SELECT RowID,
				   wHeadTranDtlRID ,
				   wTailTranDtlRID ,
                   wTableName,
                   wOfflineRID,
                   wMappingStr,
                   wOnlineRID,
				   wIsDeleted
            FROM
                OPENXML(@sDocHandle, 'DataSet/Record', 1)
                WITH
                (
                    RowID BIGINT,
					wHeadTranDtlRID BIGINT ,
					wTailTranDtlRID BIGINT ,
                    wTableName VARCHAR(50),
                    wOfflineRID BIGINT,
                    wMappingStr VARCHAR(50),
                    wOnlineRID BIGINT,
					wIsDeleted CHAR(1)
                );
			--End Offline Tran Dtl Row Mapping
        END;

		-- Start Alfred Offline Output 20180314
		SET @pOfflineParamUpdateXML = (
		SELECT *
		FROM (
			SELECT	'ePlaceShift' AS wTableName,
					@sPlaceShiftRID AS RowID,
					@sShiftDate AS wShiftDateTime,
					@sUTCTime AS wUpdDt
		) cteData
		FOR XML RAW('Record'), ROOT('DataSet'));
		-- End Alfred Offline Output 20180314	

		-- Start Update Guid to wRelateGustWLTranRID
		WITH cteData ( wTableName, RowID, wGuid, wRelateCustWLTranRID ) AS (
			SELECT 'eCustWinLossTran' AS wTableName, ecwlt.RowID AS RowID, ecwlt.wGuid AS wGuid, ecwlt.wRelateCustWLTranRID AS wRelateCustWLTranRID
			FROM dbo.eCustWinLossTran ecwlt
			INNER JOIN #sCustWinLossRID scwlr ON scwlr.NewRowID = ecwlt.RowID
			WHERE ecwlt.wStatus = 'O'

			UNION ALL

			SELECT 'eCustWinLossDtl' AS wTableName, ecwld.RowID AS RowID, ecwlt.wGuid AS wGuid, ecwlt.wRelateCustWLTranRID AS wRelateCustWLTranRID
			FROM dbo.eCustWinLossTran ecwlt
			INNER JOIN #sCustWinLossRID scwlr ON scwlr.NewRowID = ecwlt.RowID
			INNER JOIN dbo.eCustWinLossDtl ecwld ON ecwld.wCustWinLossTranRID = ecwlt.RowID
			WHERE ecwlt.wStatus = 'O'

			UNION ALL

			SELECT 'eCustWinLossDtl_Draft' AS wTableName, ecwldd.RowID AS RowID, ecwlt.wGuid AS wGuid, ecwlt.wRelateCustWLTranRID AS wRelateCustWLTranRID
			FROM dbo.eCustWinLossTran ecwlt
			INNER JOIN #sCustWinLossRID scwlr ON scwlr.NewRowID = ecwlt.RowID
			INNER JOIN dbo.eCustWinLossDtl_Draft ecwldd ON ecwldd.wCustWinLossTranRID = ecwlt.RowID
			WHERE ecwlt.wStatus = 'O'

			UNION ALL

			SELECT 'eCustWinLossRemark' AS wTableName, ecwlr.RowID AS RowID, ecwlt.wGuid AS wGuid, ecwlt.wRelateCustWLTranRID AS wRelateCustWLTranRID
			FROM dbo.eCustWinLossTran ecwlt
			INNER JOIN #sCustWinLossRID scwlr ON scwlr.NewRowID = ecwlt.RowID
			INNER JOIN dbo.eCustWinLossRemark ecwlr ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
			WHERE ecwlt.wStatus = 'O'
			
			UNION ALL

			SELECT 'eCustWinLossReading' AS wTableName, ecwlr.RowID AS RowID, ecwlt.wGuid AS wGuid, ecwlt.wRelateCustWLTranRID AS wRelateCustWLTranRID
			FROM dbo.eCustWinLossTran ecwlt
			INNER JOIN #sCustWinLossRID scwlr ON scwlr.NewRowID = ecwlt.RowID
			INNER JOIN dbo.eCustWinLossReading ecwlr ON ecwlr.wCustWinLossTranRID = ecwlt.RowID
			WHERE ecwlt.wStatus = 'O'
		)
		UPDATE sdsorm
		SET sdsorm.wMappingStr = REPLACE(sdsorm.wMappingStr, cd.wGuid, CAST(cd.wRelateCustWLTranRID AS VARCHAR(50)))
        FROM #sDataSet_OfflineRIDMapping sdsorm
		INNER JOIN cteData cd ON SDSORM.wTableName = cd.wTableName AND sdsorm.wOfflineRID = cd.RowID;
		-- End Update Guid to wRelateGustWLTranRID

        -- Start Offline Tran Dtl Row Mapping Output 20180424
        SET @pOfflineRIDMappingXML =
        (
            SELECT sdsorm.RowID,
                    sdsorm.wHeadTranDtlRID,
					sdsorm.wTailTranDtlRID,
                    sdsorm.wTableName,
                    sdsorm.wOfflineRID,
                    sdsorm.wMappingStr,
                    sdsorm.wOnlineRID,
                    sdsorm.wIsDeleted
            FROM #sDataSet_OfflineRIDMapping sdsorm
            FOR XML RAW('Record'), ROOT('DataSet')
        );
        -- End Offline Tran Dtl Row Mapping Output 20180424

        --CLOSE vCursor
        --DEALLOCATE vCursor
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

        SELECT @sShiftDate AS wShiftDate;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SELECT @sErrorNum = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate = XACT_STATE(),
               @sProcedureName = OBJECT_NAME(@@PROCID);

        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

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

        -- Write Log
        EXEC spa.WriteErrorLog @pCompNo,
                               @pCageCodeIn,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    IF OBJECT_ID('tempdb..#sCustWinLossRID') IS NOT NULL
        DROP TABLE #sCustWinLossRID;

    IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
        DROP TABLE #sDataSet_OfflineRIDMapping;

	IF OBJECT_ID('tempdb..##sData_PlaceShiftRID') IS NOT NULL
		DROP TABLE #sData_PlaceShiftRID;
END;

GO
