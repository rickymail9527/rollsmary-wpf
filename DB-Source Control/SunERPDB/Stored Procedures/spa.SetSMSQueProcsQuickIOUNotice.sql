SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcsQuickIOUNotice]
(   @pAgentCodeIn VARCHAR(14),
    @pRollTranNo  VARCHAR(14),
    @pErrCode     INT           = 0 OUTPUT,
    @pErrMsg      NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    DECLARE @sBeginTranCount    INT          = 0,
            @sIsValid           BIT,
            @sJsonSMSQueRequest NVARCHAR(MAX),
			@sJsonSMSPendingRequest NVARCHAR(MAX),
            @sXML_SMSQue        XML,
            @sNow               DATETIME2    = dbo.fnUTC8Now();

	SET @sBeginTranCount = @@trancount;

    DECLARE @sGetContinuousCashRollingResult TABLE
    (
        RollDate      DATE,
        RollingHKD    DECIMAL(18, 4),
        RollingKeyHKD DECIMAL(18, 4),
        WinLossHKD    DECIMAL(18, 4)
    );

    BEGIN TRY
		-- macau only
		IF NOT EXISTS (SELECT 1 FROM Rollsmary.dbo.eRollTran rt
		INNER JOIN Rollsmary.dbo.mCompany mc
		ON rt.wCompNo = mc.wCompNo
		WHERE rt.wTranNo = @pRollTranNo
		AND mc.wLocation = 'macau')
		BEGIN
			RETURN 0;
		END

        -- 是否現金客
        IF RollsMary.dbo.fnGetCashCustByAgent(@pAgentCodeIn) <> 'Y' RETURN 0;

        -- 是否連續3個入場日以現金(非MARKER,不分新舊資金及不分12個袋)為資金來源的本金入場
        INSERT INTO @sGetContinuousCashRollingResult
        EXEC spq.GetContinuousCashRolling @pAgentCodeIn = @pAgentCodeIn,
										  @pRollTranNo = @pRollTranNo,
                                          @pNumOfCashDate = 3,
                                          @pIsReturnResult = 'Y',
                                          @pIsValid = @sIsValid OUTPUT;

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF @sIsValid = 1
        BEGIN

			
			--如果有SEND入場就要SET 離場
			IF EXISTS (SELECT 1 FROM RollsMary.dbo.eRollTran ert WHERE ert.wTranNo = @pRollTranNo AND ert.wStatus = 'O')
			BEGIN
				--Set SMS Pending
				SET @sJsonSMSPendingRequest =
				(
					SELECT 
						   'QUICK_IOU_NOTICE'				AS SMSType
						   ,'QUICK_IOU_NOTICE_CHECKOUT'		AS DisplayType
						   ,'Rollsmary'						AS DBName
						   ,'eRollTran'						AS TableName
						   ,'wTranNo'						AS ColName
						   ,0								AS RefRID
						   ,@pRollTranNo					AS RefNo
						   ,'O'								AS RecStatus
						   ,@sNow							AS CrtTimestamp
						   ,NULL							AS SendDateTime
						   ,@sNow							AS UpdDT
						   ,'I'								AS RecordState
					 
						FOR JSON PATH, INCLUDE_NULL_VALUES
				);

				EXEC spa.SetSMSPending @pBaseJson = null,             -- nvarchar(max)
									   @pJson = @sJsonSMSPendingRequest,                 -- nvarchar(max)
									   @pMainCompNo = 0,             -- int
									   @pReturnResultSet = 'N',       -- char(1)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
									  
				IF (@pErrCode > 0)
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
			END
			----------------------------------------------------------------------------------------------------------------
			DECLARE @sRI_CommissionCutoff NUMERIC(18, 4) = 0

			SELECT TOP 1 @sRI_CommissionCutoff = esti.wCommissionCutoff 
			FROM RollsMary.dbo.eSettleTranInstant esti
			INNER JOIN RollsMary.dbo.eSettleTranInstantDtlSum estids
				ON esti.wSettleTranNo = estids.wSettleTranNo
			WHERE 
				esti.wSettleType = 'RI'
				AND estids.wTranType = 'D'
				AND CAST(estids.wReferRID AS VARCHAR(14)) = @pRollTranNo
				AND esti.wType = 'NORMAL'

            SET @sJsonSMSQueRequest =
            (
                SELECT 'QUICK_IOU_NOTICE'            AS pSMSType,
                       @pAgentCodeIn                 AS pAgentCodeIn,
                       CAST(@pAgentCodeIn AS BIGINT) AS pRowID,
                       ''                            AS pUUID,
                       mclg.wLineGrpCompCName		 AS pCageCName,
                       mclg.wLineGrpCompEName        AS pCageEName,
					   ert.wStatus					 AS pStatus,
                       ert.wCompNo                   AS pCompNo,
                       ert.wUpdBy                    AS pUpdBy,
					   ert.wRollingKey				 AS pRollingKey,
					   ert.wRolling				     AS pRolling,
					   ert.wCurrCode				 AS pCurrCode,
					   ert.wWinLoss					 AS pWinLoss,
					   ert.wInDateTime				 AS pInDateTime,
					   ert.wOutDateTime				 AS pOutDateTime,
					   ert.wIsCheckOutSettle		 AS pIsCheckOutSettle,
					   @sRI_CommissionCutoff		 AS pSettleInstantAmt,
                       (
                           SELECT sgccrr.RollDate,
                                  sgccrr.RollingHKD,
                                  sgccrr.RollingKeyHKD,
                                  sgccrr.WinLossHKD
                           FROM @sGetContinuousCashRollingResult AS sgccrr
			               FOR JSON PATH
                       ) AS RollingLst
					   FROM RollsMary.dbo.eRollTran ert
					   INNER JOIN RollsMary.dbo.mCompanyLineGrp mclg
					   ON mclg.wExpireYearMth = ''
					   AND mclg.wCompNo = ert.wCompNo					   
					   AND mclg.wCageCodeIn = ert.wCageCodeIn
					   AND mclg.wLineGrp = ''
					   WHERE ert.wTranNo = @pRollTranNo
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
            );

            SET @sXML_SMSQue =
            (
                SELECT 0                             AS RowID,
                       99                            AS CompNo,
                       'QUICK_IOU_NOTICE'            AS SMSType,
                       CAST(@pAgentCodeIn AS BIGINT) AS ReferRID,
                       ''                            AS UUID,
                       @sJsonSMSQueRequest           AS JsonRequest,
                       ''                            AS JsonContent,
                       'O'                           AS RecStatus,
                       @sNow                         AS CrtDT,
                       1000000000                    AS CrtBy,
                       @sNow                         AS UpdDT,
                       1000000000                    AS UpdBy,
                       ''                            AS Response,
                       5                             AS Priority,
                       @sNow                         AS ActionDT,
					   0							 AS FailCount
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
                                    @pActionType = 'I',
                                    @pMainCompNo = 99,
                                    @pTestMode = 0,
                                    @pIsReturnRID = 'N',
                                    @pNonceToken = '',
                                    @pErrCode = @pErrCode OUTPUT,
                                    @pErrMsg = @pErrMsg OUTPUT;

            IF (@pErrCode > 0)
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

    END TRY
    BEGIN CATCH

        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000),
                @sErrorMessage      NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
            SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog 99,
                                   99,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @sErrorMessage,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;






END;

GO
