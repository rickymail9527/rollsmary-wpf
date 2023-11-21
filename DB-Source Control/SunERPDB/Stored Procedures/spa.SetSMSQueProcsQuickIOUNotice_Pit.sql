SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcsQuickIOUNotice_Pit]
(   @pAgentCodeIn VARCHAR(14),
	@pRollTranNo	   VARCHAR(14),
    @pPitTranRID	   BIGINT,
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
			@sCheckOut			CHAR(1) = 'N',
            @sJsonSMSQueRequest NVARCHAR(MAX),
			@sJsonSMSPendingRequest NVARCHAR(MAX),
            @sXML_SMSQue        XML,
            @sNow               DATETIME2    = dbo.fnUTC8Now();
	
	SET @sBeginTranCount = @@trancount;

    DECLARE @sGetContinuousCashRollingResult TABLE
    (
        RollDate    DATE,
		CurrCode	VARCHAR(3),
        Rolling		DECIMAL(18, 4),
        RollingKey	DECIMAL(18, 4),
        WinLoss	    DECIMAL(18, 4)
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

		--轉碼卡離場 搵最後一場 場面
		IF	@pPitTranRID <= 0
		BEGIN
			SELECT TOP 1 @pPitTranRID = pt.RowID FROM dbo.PitTran pt WHERE pt.RollTranNo = @pRollTranNo AND pt.RecStatus IN ('A','T') ORDER BY ISNULL(pt.CheckOutDT,GETDATE()) DESC
            SET @sCheckOut = 'Y'
		END

        -- 是否連續3個入場日以現金(非MARKER,不分新舊資金及不分12個袋)為資金來源的本金入場
        INSERT INTO @sGetContinuousCashRollingResult
        EXEC spq.GetContinuousCashRolling_Pit @pAgentCodeIn = @pAgentCodeIn,          -- varchar(14)
                                              @pPitTranRID = @pPitTranRID,            -- bigint
											  @pCheckOut = @sCheckOut,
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
			AND NOT EXISTS (SELECT 1 FROM dbo.SMSPending sp WHERE sp.RecStatus = 'O' AND sp.SMSType = 'QUICK_IOU_NOTICE' AND sp.DisplayType = 'QUICK_IOU_NOTICE_CHECKOUT' AND RefNo = @pRollTranNo)
			BEGIN
				--Set SMS Pending
				SET @sJsonSMSPendingRequest =
				(
					SELECT 
						   'QUICK_IOU_NOTICE'			AS SMSType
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
                SELECT 'QUICK_IOU_NOTICE'			 AS pSMSType,
                       @pAgentCodeIn                 AS pAgentCodeIn,
                       CAST(@pAgentCodeIn AS BIGINT) AS pRowID,
                       ''                            AS pUUID,
					   mclg.wLineGrpCompCName		 AS pCageCName,
                       mclg.wLineGrpCompEName        AS pCageEName,
					   ert.wTranNo					 AS pRollTranNo,
					   CASE WHEN @sCheckOut = 'Y' THEN ert.wStatus ELSE 'O' END  AS pStatus, --防止轉碼卡離場後場面入場
                       ert.wCompNo                   AS pCompNo,
                       ert.wUpdBy                    AS pUpdBy,
					   ert.wCurrCode				 AS pCurrCode,
					   ert.wIsCheckOutSettle		 AS pIsCheckOutSettle,
					   ert.wRolling					 AS pRolling,
					   @sRI_CommissionCutoff		 AS pSettleInstantAmt,
					   (
							SELECT 
								pt.RowID AS PitTranRID,
								MAX(pts.UUID) AS UUID
							FROM SUNERP.dbo.PitTran pt
							INNER JOIN SUNERP.dbo.PitTranSMS pts
							ON pts.PitTranRID = pt.RowID
							WHERE pt.RollTranNo = @pRollTranNo
							AND pts.RecStatus = 'A'
							AND (pt.RowID = @pPitTranRID OR @sCheckOut = 'Y')
							GROUP BY 
								pt.RowID
							FOR JSON PATH						
					   ) AS PitLst,
                       (
                           SELECT sgccrr.RollDate,
								  sgccrr.CurrCode,
                                  sgccrr.Rolling,
                                  sgccrr.RollingKey,
                                  sgccrr.WinLoss
                           FROM @sGetContinuousCashRollingResult AS sgccrr
			               FOR JSON PATH
                       ) AS RollingLst,
					   (
						   SELECT ma.wAgentCodeIn AS AgentCodeIn, 
							ma.wAgentCode AS AgentCode 
						   FROM RollsMary.dbo.mAgentLevel mal
						   INNER JOIN RollsMary.dbo.mAgent ma
						   ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
						   WHERE mal.wAgentCodeIn = ert.wAgentCodeIn
						   AND mal.wAgentLevel > 2
						   AND mal.wLvlAgentCodeIn != ert.wAgentCodeIn
						   AND mal.wExpireYearMth = ''
						   FOR JSON PATH
					   ) AS AgentList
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
                       'QUICK_IOU_NOTICE'        AS SMSType,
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
