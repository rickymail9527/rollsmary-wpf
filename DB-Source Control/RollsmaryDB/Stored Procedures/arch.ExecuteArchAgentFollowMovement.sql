SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO







CREATE PROCEDURE [arch].[ExecuteArchAgentFollowMovement]
    /*
		eAgentFollowMovementDtl
		eAgentFollowMovement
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

    PRINT 'eAgentFollowMovement, eAgentFollowMovementDtl';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eAgentFollowMovementDtl';
        INSERT INTO RollsMaryArch.dbo.eAgentFollowMovementDtl
        (
            RowID,
            wAgentFollowMovementRid,
            wAgentFollowDtlRid,
            wAgentCodeIn,
            wTeamRid,
            wUsrRid,
            wIsMainInCharge,
            wTeamRid_org,
            wUsrRid_org,
            wIsMainInCharge_org,
            wAction,
            wUpdDt,
            wUpdBy,
            wActionCode,
            wActionDesc,
            wActionRemark
        )
        SELECT eafmd.RowID,
               eafmd.wAgentFollowMovementRid,
               eafmd.wAgentFollowDtlRid,
               eafmd.wAgentCodeIn,
               eafmd.wTeamRid,
               eafmd.wUsrRid,
               eafmd.wIsMainInCharge,
               eafmd.wTeamRid_org,
               eafmd.wUsrRid_org,
               eafmd.wIsMainInCharge_org,
               eafmd.wAction,
               eafmd.wUpdDt,
               eafmd.wUpdBy,
			   eafmd.wActionCode,
			   eafmd.wActionDesc,
			   eafmd.wActionRemark
        FROM RollsMary.dbo.eAgentFollowMovementDtl eafmd
            INNER JOIN RollsMary.dbo.eAgentFollowMovement eafm
                ON eafmd.wAgentFollowMovementRid = eafm.RowID
            LEFT JOIN RollsMaryArch.dbo.eAgentFollowMovementDtl yeafmd
                ON eafmd.RowID = yeafmd.RowID
        WHERE eafm.wUpdDt < @pCutOffDate
              AND eafm.wStatus = 'C'
              AND yeafmd.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eAgentFollowMovementDtl OFF;


        SET @sTableName = 'eAgentFollowMovement';

        INSERT INTO RollsMaryArch.dbo.eAgentFollowMovement
        (
            RowID,
            wCreateDate,
            wCreateBy,
            wStatus,
            wApproveStatus,
            wExportPDFVersion,
            wExportPDFDate,
            wExportPDFBy,
            wUpdDt,
            wUpdBy
        )
        SELECT eafm.RowID,
               eafm.wCreateDate,
               eafm.wCreateBy,
               eafm.wStatus,
               eafm.wApproveStatus,
               eafm.wExportPDFVersion,
               eafm.wExportPDFDate,
               eafm.wExportPDFBy,
               eafm.wUpdDt,
               eafm.wUpdBy
        FROM RollsMary.dbo.eAgentFollowMovement AS eafm
            LEFT JOIN RollsMaryArch.dbo.eAgentFollowMovement yeafm
                ON eafm.RowID = yeafm.RowID
        WHERE eafm.wUpdDt < @pCutOffDate
              AND yeafm.wStatus = 'C'
              AND yeafm.RowID IS NULL;

        SET @sTableName = 'eAgentFollowMovementDtl';
        DELETE FROM eafmd
        FROM RollsMary.dbo.eAgentFollowMovementDtl AS eafmd
            INNER JOIN RollsMary.dbo.eAgentFollowMovement eafm
                ON eafmd.wAgentFollowMovementRid = eafm.RowID
        WHERE eafm.wUpdDt < @pCutOffDate
              AND eafm.wStatus = 'C';

        SET @sTableName = 'eAgentFollowMovement';

        DELETE FROM RollsMary.dbo.eAgentFollowMovement
        WHERE wUpdDt < @pCutOffDate
              AND wStatus = 'C';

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
