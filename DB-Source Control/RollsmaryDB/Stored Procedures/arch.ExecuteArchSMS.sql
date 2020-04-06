SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchSMS]
    /*
		eSMS
		eSMSDtl
		eSMSMessage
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

    PRINT 'eSMS, eSMSDtl, eSMSMessage';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eSMSMessage';

        UPDATE dbo.eSMSMessage
        SET wArchive = 'Y'
        FROM dbo.eSMSMessage AS esmsm
            INNER JOIN RollsMary.dbo.eSMS AS eSMS
                ON eSMS.RowID = esmsm.wRefRowID
        WHERE eSMS.wCurDateTime < @pCutOffDate;

        SET @sTableName = '';

        SET @sTableName = 'eSMSDtl';

        UPDATE dbo.eSMSDtl
        SET wArchive = 'Y'
        FROM RollsMary.dbo.eSMSDtl AS esmsd
            INNER JOIN RollsMary.dbo.eSMS AS eSMS
                ON eSMS.RowID = esmsd.wRefRowID
        WHERE eSMS.wCurDateTime < @pCutOffDate;

        SET @sTableName = '';

        SET @sTableName = 'eSMS';

        UPDATE dbo.eSMS
        SET wArchive = 'Y'
        FROM dbo.eSMS
        WHERE wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eSMSMessage';


        INSERT INTO RollsMaryArch.dbo.eSMSMessage
        (
            RowID,
            wRefRowID,
            wLang,
            wMessage,
            wArchive
        )
        SELECT esmsm.RowID,
               esmsm.wRefRowID,
               esmsm.wLang,
               esmsm.wMessage,
               esmsm.wArchive
        FROM RollsMary.dbo.eSMSMessage AS esmsm
            INNER JOIN RollsMary.dbo.eSMS AS eSMS
                ON eSMS.RowID = esmsm.wRefRowID
            LEFT JOIN RollsMaryArch.dbo.eSMSMessage yert
                ON esmsm.RowID = yert.RowID
        WHERE eSMS.wArchive = 'Y'
              AND yert.RowID IS NULL;

        SET @sTableName = 'eSMSDtl';


        INSERT INTO RollsMaryArch.dbo.eSMSDtl
        (
            RowID,
            wRefRowID,
            wAgentCodeIn,
            wTel,
            wSendDateTime,
            wStatus,
            wTranID,
            wReportDateTime,
            wDoneDateTime,
            wLang,
            wSeqNo,
            wAppsID,
            wAppsStatus,
            wAppReadStatus,
            wSendSMS,
            wSMSProvider,
            wArchive
        )
        SELECT esmsd.RowID,
               esmsd.wRefRowID,
               esmsd.wAgentCodeIn,
               esmsd.wTel,
               esmsd.wSendDateTime,
               esmsd.wStatus,
               esmsd.wTranID,
               esmsd.wReportDateTime,
               esmsd.wDoneDateTime,
               esmsd.wLang,
               esmsd.wSeqNo,
               esmsd.wAppsID,
               esmsd.wAppsStatus,
               esmsd.wAppReadStatus,
               esmsd.wSendSMS,
               esmsd.wSMSProvider,
               esmsd.wArchive
        FROM RollsMary.dbo.eSMSDtl AS esmsd
            INNER JOIN RollsMary.dbo.eSMS AS eSMS
                ON eSMS.RowID = esmsd.wRefRowID
            LEFT JOIN RollsMaryArch.dbo.eSMSDtl yert
                ON esmsd.RowID = yert.RowID
        WHERE eSMS.wArchive = 'Y'
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSMS';


        INSERT INTO RollsMaryArch.dbo.eSMS
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wCurDateTime,
            wShift,
            wSendGrp,
            wMessage,
            wSendDateTime,
            wType,
            wLineGrp,
            wStatus,
            wUpdBy,
            wUpdDt,
            wRelatedAgentCodeIn,
            wRoomId,
            wIsSentUpLvl,
            wBatchNo,
            wAgentLevel,
            wReferRid,
            wActionDt,
            wSendType,
            wArchive
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wDate,
               ert.wCurDateTime,
               ert.wShift,
               ert.wSendGrp,
               ert.wMessage,
               ert.wSendDateTime,
               ert.wType,
               ert.wLineGrp,
               ert.wStatus,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wRelatedAgentCodeIn,
               ert.wRoomId,
               ert.wIsSentUpLvl,
               ert.wBatchNo,
               ert.wAgentLevel,
               ert.wReferRid,
               ert.wActionDt,
               ert.wSendType,
               ert.wArchive
        FROM RollsMary.dbo.eSMS ert
            LEFT JOIN RollsMaryArch.dbo.eSMS yert
                ON ert.RowID = yert.RowID
        WHERE ert.wArchive = 'Y'
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSMSMessage';

        DELETE FROM esmsm
        FROM RollsMary.dbo.eSMSMessage AS esmsm
            INNER JOIN RollsMary.dbo.eSMS AS eSMS
                ON eSMS.RowID = esmsm.wRefRowID
        WHERE eSMS.wArchive = 'Y';

        SET @sTableName = 'eSMSDtl';

        DELETE FROM esmsd
        FROM RollsMary.dbo.eSMSDtl AS esmsd
            INNER JOIN RollsMary.dbo.eSMS AS eSMS
                ON eSMS.RowID = esmsd.wRefRowID
        WHERE eSMS.wArchive = 'Y';

        SET @sTableName = 'eSMS';

        DELETE FROM RollsMary.dbo.eSMS
        WHERE eSMS.wArchive = 'Y';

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
