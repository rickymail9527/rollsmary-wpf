SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCreditControlContact]
    /*
		eCreditControlContactDtl
		eCreditControlContact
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

    PRINT 'eCreditControlContactDtl, eCreditControlContact';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCreditControlContactDtl';

        INSERT INTO RollsMaryArch.dbo.eCreditControlContactDtl
        (
            wContactRID,
            wSeqNo,
            wLabel,
            wRefNo,
            wCount,
            wContCount,
            wUpdBy,
            wUpdDt
        )
        SELECT ecccd.wContactRID,
               ecccd.wSeqNo,
               ecccd.wLabel,
               ecccd.wRefNo,
               ecccd.wCount,
               ecccd.wContCount,
               ecccd.wUpdBy,
               ecccd.wUpdDt
        FROM RollsMary.dbo.eCreditControlContactDtl AS ecccd
            INNER JOIN RollsMary.dbo.eCreditControlContact AS eccc
                ON eccc.RowID = ecccd.wContactRID
            LEFT JOIN RollsMaryArch.dbo.eCreditControlContactDtl yecccd
                ON ecccd.wContactRID = yecccd.wContactRID
        WHERE eccc.wCurDateTime < @pCutOffDate
              AND yecccd.wContactRID IS NULL;


        SET @sTableName = 'eCreditControlContact';

        INSERT INTO RollsMaryArch.dbo.eCreditControlContact
        (
            RowID,
            wSeq,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wDate,
            wShift,
            wPeriodCodeIn,
            wAgentCodeIn,
            wContactPersonRID,
            wRefNo,
            wType,
            wCallNo,
            wLocation,
            wContactDate,
            wIOURefNo,
            wResponse,
            wSolution,
            wRemark,
            wFollowDateTime,
            wAppointmentDate,
            wSolutionExpDate,
            wStatus,
            wIOUOutstanding,
            wIOUOutstandingF,
            wIOUOutstandingY,
            wIOUOverdue,
            wPenalty,
            wUpdBy,
            wUpdDt,
            wAppointmentStatus,
            wSolutionExtDay,
            wResponseStatus,
            wExpContactDate,
            wCannotContactDate,
            wAppointmentDay,
            wIsNotice,
            wIsSolution,
            wIsFailSolution,
            wIsCreditContract,
            wIsCashCheckNotice,
            wIsCheckNotice,
            wIsPromissoryNote,
            wIsCheck
        )
        SELECT eccc.RowID,
               eccc.wSeq,
               eccc.wCompNo,
               eccc.wCageCodeIn,
               eccc.wCurDateTime,
               eccc.wDate,
               eccc.wShift,
               eccc.wPeriodCodeIn,
               eccc.wAgentCodeIn,
               eccc.wContactPersonRID,
               eccc.wRefNo,
               eccc.wType,
               eccc.wCallNo,
               eccc.wLocation,
               eccc.wContactDate,
               eccc.wIOURefNo,
               eccc.wResponse,
               eccc.wSolution,
               eccc.wRemark,
               eccc.wFollowDateTime,
               eccc.wAppointmentDate,
               eccc.wSolutionExpDate,
               eccc.wStatus,
               eccc.wIOUOutstanding,
               eccc.wIOUOutstandingF,
               eccc.wIOUOutstandingY,
               eccc.wIOUOverdue,
               eccc.wPenalty,
               eccc.wUpdBy,
               eccc.wUpdDt,
               eccc.wAppointmentStatus,
               eccc.wSolutionExtDay,
               eccc.wResponseStatus,
               eccc.wExpContactDate,
               eccc.wCannotContactDate,
               eccc.wAppointmentDay,
               eccc.wIsNotice,
               eccc.wIsSolution,
               eccc.wIsFailSolution,
               eccc.wIsCreditContract,
               eccc.wIsCashCheckNotice,
               eccc.wIsCheckNotice,
               eccc.wIsPromissoryNote,
               eccc.wIsCheck
        FROM RollsMary.dbo.eCreditControlContact eccc
            LEFT JOIN RollsMaryArch.dbo.eCreditControlContact yeccc
                ON eccc.RowID = yeccc.RowID
        WHERE eccc.wCurDateTime < @pCutOffDate
              AND yeccc.RowID IS NULL;

        SET @sTableName = 'eCreditControlContactDtl';

        DELETE FROM ecccd
        FROM RollsMary.dbo.eCreditControlContactDtl AS ecccd
            INNER JOIN RollsMary.dbo.eCreditControlContact AS eccc
                ON eccc.RowID = ecccd.wContactRID
        WHERE eccc.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eCreditControlContact';

        DELETE FROM RollsMary.dbo.eCreditControlContact
        WHERE wCurDateTime < @pCutOffDate;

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
