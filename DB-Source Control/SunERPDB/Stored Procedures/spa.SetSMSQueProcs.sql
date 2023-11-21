SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcs]
    @pXML         XML,
    @pActionType  CHAR(1),           -- I/U/D
    @pMainCompNo  INT,
    @pTestMode    INT           = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pIsReturnRID CHAR(1),
    @pNonceToken  VARCHAR(64),
    @pErrCode     INT           = 0 OUTPUT,
    @pErrMsg      NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
	DECLARE @sThisTableName   VARCHAR(50)  = 'SMSQueProcs', -- For RowID
			@sBeginTranCount  INT          = 0,
			@sRecCount        INT          = 0,
			@sRuningIndex     INT          = 1,
			@sRowID           BIGINT       = 0,
			@sNow             DATETIME2(7) = dbo.fnUTC8Now(),
			@sDelaySec        INT          = 0,
			@sDefaultActionDT DATETIME2(7) = NULL;
			
    DECLARE @vDataSet_SMSQueProcs TABLE
    (
        wRowNum     BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID       BIGINT,
        CompNo      INT,
        SMSType     VARCHAR(50),
        ReferRID    BIGINT,
        UUID        VARCHAR(30),
        JsonRequest NVARCHAR(MAX),
        JsonContent NVARCHAR(MAX),
        RecStatus   VARCHAR(1),
        CrtDT       DATETIME2,
        CrtBy       BIGINT,
        UpdDT       DATETIME2,
        UpdBy       BIGINT,
        Response    NVARCHAR(MAX),
        Priority    INT,
        ActionDT    DATETIME2,
		FailCount	INT
    );

    --for dbml
    /*
	SELECT RowID AS RowID
	FROM @vDataSet_SMSQueProcs;
	RETURN;
	--*/

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';


    INSERT INTO @vDataSet_SMSQueProcs
    (
        RowID,
        CompNo,
        SMSType,
        ReferRID,
        UUID,
        JsonRequest,
        JsonContent,
        RecStatus,
        CrtDT,
        CrtBy,
        UpdDT,
        UpdBy,
        Response,
        Priority,
        ActionDT,
		FailCount
    )
    SELECT T.tmp.value('@RowID', 'BIGINT')              AS RowID,
           T.tmp.value('@CompNo', 'INT')                AS CompNo,
           T.tmp.value('@SMSType', 'VARCHAR(50)')       AS SMSType,
           T.tmp.value('@ReferRID', 'BIGINT')           AS ReferRID,
           T.tmp.value('@UUID', 'VARCHAR(30)')          AS UUID,
           T.tmp.value('@JsonRequest', 'NVARCHAR(MAX)') AS JsonRequest,
           T.tmp.value('@JsonContent', 'NVARCHAR(MAX)') AS JsonContent,
           T.tmp.value('@RecStatus', 'VARCHAR(1)')      AS RecStatus,
           T.tmp.value('@CrtDT', 'DATETIME2')           AS CrtDT,
           T.tmp.value('@CrtBy', 'BIGINT')              AS CrtBy,
           T.tmp.value('@UpdDT', 'DATETIME2')           AS UpdDT,
           T.tmp.value('@UpdBy', 'BIGINT')              AS UpdBy,
           T.tmp.value('@Response', 'NVARCHAR(MAX)')    AS Response,
           T.tmp.value('@Priority', 'INT')              AS Priority,
           T.tmp.value('@ActionDT', 'DATETIME2')        AS ActionDT,
		   T.tmp.value('@FailCount', 'INT')				AS FailCount
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	-- 最細既Action時間
	IF EXISTS
	(
		SELECT 1
		FROM @vDataSet_SMSQueProcs AS vdssqp
		WHERE vdssqp.SMSType IN ( 'SFV2_IVR_INPUT', 'SFV2_IVR_LOCK', 'SFV2_ONETIME_PASSWORD' )
	)
	BEGIN
		SET @sDefaultActionDT = @sNow;
	END;
	ELSE
	BEGIN
		SET @sDefaultActionDT = (DATEADD(SECOND, @sDelaySec, @sNow));
	END;

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF
        (
            SELECT COUNT(1) FROM @vDataSet_SMSQueProcs AS vdssqp
        ) > 1
        BEGIN
            DECLARE @sRtnCodeLog1    INT,
                    @sErrMessageLog1 NVARCHAR(4000);
            DECLARE @slogMsg NVARCHAR(2000);
            SET @slogMsg = N'SMS count > 0' + CAST(@pXML AS NVARCHAR(MAX));
            EXEC spa.WriteErrorLog 99,
                                   99,
                                   'DB',
                                   'SETQUEPROCS',
                                   'SetSMSQueProcs',
                                   @slogMsg,
                                   @sRtnCodeLog1 OUTPUT,
                                   @sErrMessageLog1 OUTPUT;
        END;

        IF (SELECT COUNT(1) FROM @vDataSet_SMSQueProcs AS qp
            WHERE qp.SMSType = 'WEEKLY_ROLLING_GIFT') > 0 BEGIN

			IF (SELECT COUNT(1) 
				FROM @vDataSet_SMSQueProcs AS qp
				INNER JOIN Rollsmary.dbo.eRollTran AS ert ON qp.ReferRID = ert.RowID AND ert.wOutDateTime BETWEEN '2020-11-13' AND '2020-12-03' AND ert.wShowType IN ('','BX') AND ert.wStatus = 'C'
				INNER JOIN Rollsmary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ert.wAgentCodeIn AND ma.wLineGrp NOT IN ('V','Q') AND LEFT(ma.wAccountType,1) <> 'N'
				INNER JOIN Rollsmary.dbo.mCompany AS mc ON mc.wCompNo = ert.wCompNo AND mc.wLocation = 'macau'
				WHERE qp.SMSType = 'WEEKLY_ROLLING_GIFT') < 1 
			BEGIN
				SET @pActionType = 'Q';  --quit
			END

			DECLARE @tmpPromotionPeroid TABLE(
				PeroidNo INT,
				StartDate DATETIME,
				EndDate DATETIME
			)

			--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-03-31', '2020-06-06') --UAT
			--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-06-07', '2020-06-14')
			--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-06-15', '2020-06-21')
			--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-06-22', '2020-06-28')
			--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-06-29', '2020-07-05')
			--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-06', '2020-07-12')
			--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-13', '2020-07-19')
			--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-20', '2020-07-26')
			--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-27', '2020-08-03')

			INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(1, '2020-10-01 08:00:00', '2020-10-12 07:59:59') --UAT
			INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(2, '2020-10-12 08:00:00', '2020-10-19 07:59:59')
			INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(3, '2020-10-19 08:00:00', '2020-10-26 07:59:59')
			INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(4, '2020-10-26 08:00:00', '2020-11-02 07:59:59')
			INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(5, '2020-11-13 08:00:00', '2020-12-01 07:59:59')

			DECLARE @sIsSendWeklyRolling CHAR(1) = 'N'

			;WITH cteRollingHKD AS (
				SELECT ert.wAgentCodeIn, SUM(ertd.wRollingHKD) AS wRollingHKD
				FROM @vDataSet_SMSQueProcs AS qp
				INNER JOIN Rollsmary.dbo.eRollTran AS ert ON qp.ReferRID = ert.RowID AND ert.wOutDateTime BETWEEN '2020-11-13' AND '2020-12-02' AND ert.wShowType IN ('','BX') AND ert.wStatus = 'C'
				--INNER JOIN RollsMary.dbo.eCompShift AS ecs ON ecs.wCompNo = ert.wCompNo AND ecs.wCageCodeIn = ert.wCageCodeIn AND ert.wOutDateTime BETWEEN ecs.wStartDateTime AND ISNULL(ecs.wEndDateTime,'2046-12-31')
				--INNER JOIN @tmpPromotionPeroid AS tpp ON ecs.wDate BETWEEN tpp.StartDate AND tpp.EndDate
				INNER JOIN @tmpPromotionPeroid AS tpp ON (ert.wOutDateTime BETWEEN tpp.StartDate AND tpp.EndDate)
				INNER JOIN RollsMary.dbo.eRollTran AS ert2 ON (ert2.wOutDateTime BETWEEN tpp.StartDate AND tpp.EndDate) AND ert2.wStatus = 'C' AND ert2.wShowType IN ('','BX') AND ert2.wAgentCodeIn = ert.wAgentCodeIn AND ert2.wCurrCode <> 'PHP'
				LEFT JOIN RollsMary.dbo.eRollTranDtl AS ertd ON ert2.wTranNo = ertd.wTranNo AND ISNULL(ertd.wSettleInstantTranNo,'') = '' AND ertd.wAgentCodeIn = ert.wAgentCodeIn
				--INNER JOIN RollsMary.dbo.eRollTran AS ert2 ON ert2.wTranNo = ertd.wTranNo AND ert2.wStatus = 'C' AND ert2.wShowType IN ('','BX')
				--INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = ert2.wCompNo AND mc.wLocation = 'macau'
				WHERE qp.SMSType = 'WEEKLY_ROLLING_GIFT'
				GROUP BY ert.wAgentCodeIn
			)
			--SELECT @sIsSendWeklyRolling = IIF(cr.wRollingHKD >= IIF(LEFT(ma.wAccountType, 1) = 'G',8880000 * 0.8, 18880000 * 0.8),'Y','N')
			SELECT @sIsSendWeklyRolling = IIF(cr.wRollingHKD >= 40000000 * 0.8,'Y','N')
			FROM cteRollingHKD cr
			INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = cr.wAgentCodeIn

			IF @sIsSendWeklyRolling = 'N' BEGIN
				SET @pActionType = 'Q';  --quit
			END

		END

        IF @pActionType = 'I'
        BEGIN
            
            BEGIN
                IF EXISTS
                (
                    SELECT 1
                    FROM @vDataSet_SMSQueProcs AS vdssqp
                    WHERE vdssqp.RecStatus IN ( 'H' )
                          AND vdssqp.SMSType IN ( 'PITTRAN', 'PITTRAN_TRIP' )
                )
				BEGIN
					-- Special Handling for 'PITTRAN', 'PITTRAN_TRIP' Hold SMS, 因為有可能係 Gen SMS 期間做左接觸, 所以要由 H --> O
					UPDATE vdssqp
					SET vdssqp.RecStatus = 'O'
					FROM @vDataSet_SMSQueProcs               AS vdssqp
					INNER JOIN dbo.PitTran                   AS pt
						ON pt.RowID = vdssqp.ReferRID
					INNER JOIN RollsMary.dbo.eMDContactNotes AS emcn WITH (READCOMMITTEDLOCK)
						ON emcn.wRollTranNo = pt.RollTranNo
						   AND vdssqp.RecStatus IN ( 'H' )
						   AND vdssqp.SMSType IN ( 'PITTRAN', 'PITTRAN_TRIP' )
					WHERE pt.RecStatus <> 'D'
						  AND
						  (
							  ISNULL(emcn.wOnSiteContactBy, 0) <> 0
							  OR ISNULL(emcn.wIsAbsent, 'Y') <> 'Y'
						  );

					-- Special Handling for 帳房先離場, 再場面離場, 但未接觸
					UPDATE vdssqp
					SET vdssqp.RecStatus = 'E',
						vdssqp.ActionDT = DATEADD(MINUTE,IIF(DATEPART(HOUR, ert.wOutDateTime) BETWEEN 0 AND 7, 240, 120), ert.wOutDateTime)
					FROM @vDataSet_SMSQueProcs               AS vdssqp
					INNER JOIN dbo.PitTran                   AS pt
						ON pt.RowID = vdssqp.ReferRID					
					INNER JOIN RollsMary.dbo.eRollTran AS ert
						ON ert.wTranNo = pt.RollTranNo
					LEFT JOIN RollsMary.dbo.eMDContactNotes AS emcn WITH (READCOMMITTEDLOCK)
						ON emcn.wRollTranNo = pt.RollTranNo						   
					WHERE pt.RecStatus <> 'D'
						  AND ert.wStatus = 'C'
						  AND
						  (
							  ISNULL(emcn.wOnSiteContactBy, 0) = 0
							  AND ISNULL(emcn.wIsAbsent, 'Y') = 'Y'
						  )
						  AND vdssqp.RecStatus IN ( 'H' )
						  AND vdssqp.SMSType IN ( 'PITTRAN', 'PITTRAN_TRIP' );
				END;
            END;

            -- Set RowID by Sequence
            UPDATE @vDataSet_SMSQueProcs
            SET RowID = 0;
            SELECT @sRecCount = COUNT(*)
            FROM @vDataSet_SMSQueProcs;
            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                UPDATE @vDataSet_SMSQueProcs
                SET RowID = @sRowID
                WHERE wRowNum = @sRuningIndex;
                SET @sRuningIndex = @sRuningIndex + 1;
            END;

            -- MAIN Logic here, example here is inserting dataset to eChipTran
            INSERT INTO dbo.SMSQueProcs
            (
                RowID,
                CompNo,
                SMSType,
                ReferRID,
                UUID,
                JsonRequest,
                JsonContent,
                RecStatus,
                CrtDT,
                CrtBy,
                UpdDT,
                UpdBy,
                Response,
                Priority,
                ActionDT,
				FailCount
            )
            SELECT TOP 1
                   qp.RowID,
                   qp.CompNo,
                   qp.SMSType,
                   qp.ReferRID,
                   qp.UUID,
                   qp.JsonRequest,
                   qp.JsonContent,
                   qp.RecStatus,
                   @sNow                                                                                                                                         AS CrtDT,
                   qp.CrtBy,
                   --IIF(qp.SMSType IN ( 'TABLEROLL', 'TELEBETEXIT' ), DATEADD(SECOND, @sDelaySec, @sNow), IIF(qp.RecStatus = 'O', DATEADD(SECOND, @sDelaySec, @sNow), qp.ActionDT)) AS UpdDT,
				   @sNow AS UpdDT,
                   qp.UpdBy,
                   qp.Response,
                   qp.Priority,
                   --IIF(qp.SMSType IN ( 'TABLEROLL', 'TELEBETEXIT' ), DATEADD(SECOND, @sDelaySec, @sNow), IIF(qp.RecStatus = 'O', DATEADD(SECOND, @sDelaySec, @sNow), qp.ActionDT)) AS ActionDT
				   IIF(qp.RecStatus = 'O', IIF(qp.ActionDT > @sDefaultActionDT, qp.ActionDT, @sDefaultActionDT), qp.ActionDT) AS ActionDT,
				   ISNULL(qp.FailCount,0)
            FROM @vDataSet_SMSQueProcs AS qp
            WHERE qp.SMSType NOT IN ( 'PITTRAN', 'PITTRAN_TRIP', 'MD_TRIP' );

            INSERT INTO dbo.SMSQueProcs
            (
                RowID,
                CompNo,
                SMSType,
                ReferRID,
                UUID,
                JsonRequest,
                JsonContent,
                RecStatus,
                CrtDT,
                CrtBy,
                UpdDT,
                UpdBy,
                Response,
                Priority,
                ActionDT,
				FailCount
            )
            SELECT TOP 1
                   qp.RowID,
                   qp.CompNo,
                   qp.SMSType,
                   qp.ReferRID,
                   qp.UUID,
                   qp.JsonRequest,
                   qp.JsonContent,
                   qp.RecStatus,
                   @sNow                                                                                                                                         AS CrtDT,
                   qp.CrtBy,
                   --IIF(qp.SMSType IN ( 'TABLEROLL', 'TELEBETEXIT' ), DATEADD(SECOND, @sDelaySec, @sNow), IIF(qp.RecStatus = 'O', DATEADD(SECOND, @sDelaySec, @sNow), qp.ActionDT)) AS UpdDT,
				   @sNow AS UpdDT,
                   qp.UpdBy,
                   qp.Response,
                   qp.Priority,
                   --IIF(qp.SMSType IN ( 'TABLEROLL', 'TELEBETEXIT' ), DATEADD(SECOND, @sDelaySec, @sNow), IIF(qp.RecStatus = 'O', DATEADD(SECOND, @sDelaySec, @sNow), qp.ActionDT)) AS ActionDT
				   IIF(qp.RecStatus = 'O', IIF(qp.ActionDT > @sDefaultActionDT, qp.ActionDT, @sDefaultActionDT), qp.ActionDT) AS ActionDT,
				   ISNULL(qp.FailCount,0)
            FROM @vDataSet_SMSQueProcs        AS qp
            LEFT JOIN dbo.PitTran             AS pt
                ON qp.ReferRID = pt.RowID
            LEFT JOIN RollsMary.dbo.mSysTable AS mst
                ON mst.wItemCode IN ( 'PROPS_CHIP_ACCT', 'PROPS_CHIP_ACCT_SCMV3' )
                   AND mst.wValue = pt.AgentCodeIn
            WHERE qp.SMSType IN ( 'PITTRAN', 'PITTRAN_TRIP', 'MD_TRIP' )
                  AND mst.wValue IS NULL;
        END;
        ELSE IF @pActionType = 'U'
        BEGIN
            -- Comment field(s) not allow to update
            -- For exmaple Here, wCashChip & wNNChip is not allowed to update
            UPDATE ci
            SET ci.CompNo = tmp.CompNo,
                ci.SMSType = tmp.SMSType,
                ci.ReferRID = tmp.ReferRID,
                ci.UUID = tmp.UUID,
                ci.JsonRequest = tmp.JsonRequest,
                ci.JsonContent = tmp.JsonContent,
                ci.RecStatus = tmp.RecStatus,
                ci.UpdDT = @sNow,
                ci.UpdBy = tmp.UpdBy,
                ci.Response = tmp.Response,
                ci.Priority = tmp.Priority,
                ci.ActionDT = tmp.ActionDT,
				ci.FailCount = ISNULL(tmp.FailCount, ci.FailCount)
            FROM dbo.SMSQueProcs             AS ci
            INNER JOIN @vDataSet_SMSQueProcs AS tmp
                ON ci.RowID = tmp.RowID;
        END;
        ELSE IF @pActionType = 'D'
        BEGIN
            --DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
            -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            SET @pErrCode = 1;
            RAISERROR('Deleted operation is not allowed', 16, 1);
        END;

        -- Return RowID affected
        IF @pIsReturnRID = 'Y'
        BEGIN
            SELECT RowID AS RowID
            FROM @vDataSet_SMSQueProcs;
        END;
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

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


END;










GO
