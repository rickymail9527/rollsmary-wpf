SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcsRealTimePitStatus]
(   @pErrCode     INT           = 0 OUTPUT,
    @pErrMsg      NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    DECLARE @sBeginTranCount    INT          = 0,
            @sJsonSMSQueRequest NVARCHAR(MAX),
            @sXML_SMSQue        XML,
            @sNow               DATETIME2    = dbo.fnUTC8Now();


    BEGIN TRY
	

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
   
			----------------------------------------------------------------------------------------------------------------
			DECLARE @sResult TABLE
			(
				[GroupType] VARCHAR(30),
				[GroupSeqNo] INT,
				[RecType] VARCHAR(30),
				[RecSeqNo] INT,
				[RecDesc] NVARCHAR(50),
				[CheckInCount] INT,
				[CheckOutCount] INT,
				[ShareGrpCount] INT,
				[AgentCount] INT,
				[GamblersCount] INT
			);

			INSERT INTO @sResult
			EXEC spq.GetSMSRealTimePitStatus;

            SET @sJsonSMSQueRequest =
            (
				SELECT 'REALTIMEPITSTATUS' AS pSMSType, 
				(SELECT 
					   GroupType,
					   GroupSeqNo,
					   RecType,
					   RecSeqNo,
					   RecDesc,
					   CheckInCount,
					   CheckOutCount,
					   ShareGrpCount,
					   AgentCount,
					   GamblersCount 
				FROM @sResult 
				FOR JSON PATH) AS RealTimePitLst
				FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
            );

            SET @sXML_SMSQue =
            (
                SELECT 0                             AS RowID,
                       99                            AS CompNo,
                       'REALTIMEPITSTATUS'            AS SMSType,
                       CAST(0 AS BIGINT) AS ReferRID,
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
