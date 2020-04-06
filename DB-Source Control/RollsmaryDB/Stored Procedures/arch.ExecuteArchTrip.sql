SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchTrip]
    /*
		eTrip
		eTripDtl
		eTripSMSTrace
		eTripSMSTraceLog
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

    PRINT 'eTrip, eTripDtl, eTripSMSTrace, eTripSMSTraceLog';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eTripSMSTraceLog';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eTripSMSTraceLog ON;
        INSERT INTO RollsMaryArch.dbo.eTripSMSTraceLog
        (
            RowID,
            wTripRid,
            wTripDtlRid,
            wInfoType,
            wPriority,
            wIsNew,
            wMsg,
            wSMSRid
        )
        SELECT etsmstl.RowID,
               etsmstl.wTripRid,
               etsmstl.wTripDtlRid,
               etsmstl.wInfoType,
               etsmstl.wPriority,
               etsmstl.wIsNew,
               etsmstl.wMsg,
               etsmstl.wSMSRid
        FROM RollsMary.dbo.eTripSMSTraceLog AS etsmstl
            INNER JOIN RollsMary.dbo.eTrip AS et
                ON et.RowID = etsmstl.wTripRid
            LEFT JOIN RollsMaryArch.dbo.eTripSMSTraceLog yert
                ON etsmstl.RowID = yert.RowID
        WHERE et.wStartDateTime < @pCutOffDate
              AND yert.RowID IS NULL;
        SET @sTableName = 'eTripSMSTrace';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eTripSMSTraceLog OFF;

        SET IDENTITY_INSERT RollsMaryArch.dbo.eTripSMSTrace ON;
        INSERT INTO RollsMaryArch.dbo.eTripSMSTrace
        (
            RowID,
            wTripRid,
            wTripDtlRid,
            wInfoType,
            wPriority,
            wIsNew,
            wMsg,
            wUpdDt,
            wUpdBy
        )
        SELECT etsmst.RowID,
               etsmst.wTripRid,
               etsmst.wTripDtlRid,
               etsmst.wInfoType,
               etsmst.wPriority,
               etsmst.wIsNew,
               etsmst.wMsg,
               etsmst.wUpdDt,
               etsmst.wUpdBy
        FROM RollsMary.dbo.eTripSMSTrace AS etsmst
            INNER JOIN RollsMary.dbo.eTrip AS et
                ON et.RowID = etsmst.wTripRid
            LEFT JOIN RollsMaryArch.dbo.eTripSMSTrace yert
                ON etsmst.RowID = yert.RowID
        WHERE et.wStartDateTime < @pCutOffDate
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eTripSMSTrace OFF;

        SET @sTableName = 'eTripDtl';
        INSERT INTO RollsMaryArch.dbo.eTripDtl
        (
            RowID,
            wTripRid,
            wTableName,
            wTableRid,
            wStatus,
            wUpdBy,
            wUpdDt,
            wAgentActivitiesRid
        )
        SELECT etd.RowID,
               etd.wTripRid,
               etd.wTableName,
               etd.wTableRid,
               etd.wStatus,
               etd.wUpdBy,
               etd.wUpdDt,
               etd.wAgentActivitiesRid
        FROM RollsMary.dbo.eTripDtl AS etd
            INNER JOIN RollsMary.dbo.eTrip AS et
                ON et.RowID = etd.wTripRid
            LEFT JOIN RollsMaryArch.dbo.eTripDtl yert
                ON etd.RowID = yert.RowID
        WHERE et.wStartDateTime < @pCutOffDate
              AND yert.RowID IS NULL;

        SET @sTableName = 'eTrip';
        INSERT INTO RollsMaryArch.dbo.eTrip
        (
            RowID,
            wAgentCodeIn,
            wTripTitle,
            wLocationGrp,
            wStartDateTime,
            wEndDateTime,
            wType,
            wTripType,
            wRemark,
            wStatus,
            wCreateDateTime,
            wCreateBy,
            wUpdBy,
            wUpdDt
        )
        SELECT ert.RowID,
               ert.wAgentCodeIn,
               ert.wTripTitle,
               ert.wLocationGrp,
               ert.wStartDateTime,
               ert.wEndDateTime,
               ert.wType,
               ert.wTripType,
               ert.wRemark,
               ert.wStatus,
               ert.wCreateDateTime,
               ert.wCreateBy,
               ert.wUpdBy,
               ert.wUpdDt
        FROM RollsMary.dbo.eTrip ert
            LEFT JOIN RollsMaryArch.dbo.eTrip yert
                ON ert.RowID = yert.RowID
        WHERE ert.wStartDateTime < @pCutOffDate
              AND yert.RowID IS NULL;

        SET @sTableName = 'eTripSMSTraceLog';

        DELETE FROM etsmstl
        FROM RollsMary.dbo.eTripSMSTraceLog AS etsmstl
            INNER JOIN RollsMary.dbo.eTrip AS et
                ON et.RowID = etsmstl.wTripRid
        WHERE wStartDateTime < @pCutOffDate;

        SET @sTableName = 'eTripSMSTrace';

        DELETE FROM etsmst
        FROM RollsMary.dbo.eTripSMSTrace AS etsmst
            INNER JOIN RollsMary.dbo.eTrip AS et
                ON et.RowID = etsmst.wTripRid
        WHERE wStartDateTime < @pCutOffDate;

        SET @sTableName = 'eTripDtl';

        DELETE FROM etd
        FROM RollsMary.dbo.eTripDtl AS etd
            INNER JOIN RollsMary.dbo.eTrip AS et
                ON et.RowID = etd.wTripRid
        WHERE wStartDateTime < @pCutOffDate;

        SET @sTableName = 'eTrip';

        DELETE FROM RollsMary.dbo.eTrip
        WHERE wStartDateTime < @pCutOffDate;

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
