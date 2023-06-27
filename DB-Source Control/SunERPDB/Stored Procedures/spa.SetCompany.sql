SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCompany]
(
    @pJSON NVARCHAR(MAX),
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    --DECLARE @dbml AS TABLE(
    --	RowID bigint
    --)
    --SELECT * FROM  @dbml
    --RETURN 

    CREATE TABLE #sCompanyEdit
    (
        wRowNum BIGINT,
		RowID BIGINT,
        wCompNo INT,
        wCName NVARCHAR(30),
        wEName NVARCHAR(40),
        wShortName NVARCHAR(10),
        wSortSeq INT,
        wCurrCode VARCHAR(3),
        wLocation VARCHAR(50),
        wStatus CHAR(1),
        wTerminateDate DATE,
        wCageCount INT,
        wDrinkGrp INT,
        wMapCompNo INT,
        wMain SMALLINT,
        wUpdBy BIGINT,
        wUpdDt DATETIME2(7),
        wLastUpDt DATETIME2(7),
        wLastDownDt DATETIME2(7),
        wLastDownRowID BIGINT,
        wUserGrp VARCHAR(50),
        wSmsStaff VARCHAR(800),
        wRoomId SMALLINT,
        wTel VARCHAR(30),
        wHaveStaff SMALLINT,
        wNotForRolling SMALLINT,
        wRollingSeq INT,
        wHavePlaceStaff SMALLINT,
        wLocationCode VARCHAR(5),
        wLocationGrp VARCHAR(15),
        wTimeZoneId VARCHAR(50),
        wSmsStaffCage VARCHAR(500),
        wEmail NVARCHAR(300),
        wCurrCodeAvailable VARCHAR(50),
        wEmailMemberDept VARCHAR(100)
    );

    DECLARE @sThisTableName VARCHAR(50) = 'mCompany', -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
			@vNow DATETIME2,
            @sDocHandle INT;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '',
		   @vNow = dbo.fnUTC8Now();

	INSERT INTO #sCompanyEdit
    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY wSortSeq),
           *
    FROM OPENJSON(@pJSON)
        WITH
        (
            RowID BIGINT,
            wCompNo INT,
            wCName NVARCHAR(30),
            wEName NVARCHAR(40),
            wShortName NVARCHAR(10),
            wSortSeq INT,
            wCurrCode VARCHAR(3),
            wLocation VARCHAR(50),
            wStatus CHAR(1),
            wTerminateDate DATE,
            wCageCount INT,
            wDrinkGrp INT,
            wMapCompNo INT,
            wMain SMALLINT,
            wUpdBy BIGINT,
            wUpdDt DATETIME2(7),
            wLastUpDt DATETIME2(7),
            wLastDownDt DATETIME2(7),
            wLastDownRowID BIGINT,
            wUserGrp VARCHAR(50),
            wSmsStaff VARCHAR(800),
            wRoomId SMALLINT,
            wTel VARCHAR(30),
            wHaveStaff SMALLINT,
            wNotForRolling SMALLINT,
            wRollingSeq INT,
            wHavePlaceStaff SMALLINT,
            wLocationCode VARCHAR(5),
            wLocationGrp VARCHAR(15),
            wTimeZoneId VARCHAR(50),
            wSmsStaffCage VARCHAR(500),
            wEmail NVARCHAR(300),
            wCurrCodeAvailable VARCHAR(50),
            wEmailMemberDept VARCHAR(100)
        );

    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...
	
    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF @pActionType = 'I'
        BEGIN
            -- Set RowID by Sequence
            UPDATE #sCompanyEdit
            SET RowID = 0;
            SELECT @sRecCount = COUNT(*)
            FROM #sCompanyEdit;
            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                UPDATE #sCompanyEdit
                SET RowID = @sRowID
                WHERE wRowNum = @sRuningIndex;
                SET @sRuningIndex = @sRuningIndex + 1;
            END;

            -- MAIN Logic here, example here is inserting dataset to eChipTran
            INSERT INTO RollsMary.dbo.mCompany
            (
                RowID,
                wCompNo,
                wCName,
                wEName,
                wShortName,
                wSortSeq,
                wCurrCode,
                wLocation,
                wStatus,
                wTerminateDate,
                wCageCount,
                wDrinkGrp,
                wMapCompNo,
                wMain,
                wUpdBy,
                wUpdDt,
                wLastUpDt,
                wLastDownDt,
                wLastDownRowID,
                wUserGrp,
                wSmsStaff,
                wRoomId,
                wTel,
                wHaveStaff,
                wNotForRolling,
                wRollingSeq,
                wHavePlaceStaff,
                wLocationCode,
                wLocationGrp,
                wTimeZoneId,
                wSmsStaffCage,
                wEmail,
                wCurrCodeAvailable,
                wEmailMemberDept
            )
            SELECT
                -- Can use dbo.fnGetAllFieldNameInTable('eChipTran','','N','N','N','') to get below string
                -- Select  dbo.fnGetAllFieldNameInTable ('mCompany','','N','N')
                RowID,
                wCompNo,
                wCName,
                wEName,
                wShortName,
                wSortSeq,
                wCurrCode,
                wLocation,
                wStatus,
                wTerminateDate,
                wCageCount,
                wDrinkGrp,
                wMapCompNo,
                wMain,
                wUpdBy,
                wUpdDt = @vNow,
                wLastUpDt,
                wLastDownDt,
                wLastDownRowID,
                wUserGrp,
                wSmsStaff,
                wRoomId,
                wTel,
                wHaveStaff,
                wNotForRolling,
                wRollingSeq,
                wHavePlaceStaff,
                wLocationCode,
                wLocationGrp,
                wTimeZoneId,
                wSmsStaffCage,
                wEmail,
                wCurrCodeAvailable,
                wEmailMemberDept
            FROM #sCompanyEdit;
        END;
        ELSE IF @pActionType = 'U'
        BEGIN
            -- Comment field(s) not allow to update
            -- For exmaple Here, wCashChip & wNNChip is not allowed to update
            UPDATE ct
            SET
                -- Can use dbo.fnGetAllFieldNameInTable('eChipTran','','N','N','Y','tmp') to get below string
                wCompNo = tmp.wCompNo,
                wCName = tmp.wCName,
                wEName = tmp.wEName,
                wShortName = tmp.wShortName,
                wSortSeq = tmp.wSortSeq,
                wCurrCode = tmp.wCurrCode,
                wLocation = tmp.wLocation,
                wStatus = tmp.wStatus,
                wTerminateDate = tmp.wTerminateDate,
                wCageCount = tmp.wCageCount,
                wDrinkGrp = tmp.wDrinkGrp,
                wMapCompNo = tmp.wMapCompNo,
                wMain = tmp.wMain,
                wUpdBy = tmp.wUpdBy,
                wUpdDt = tmp.wUpdDt,
                wLastUpDt = tmp.wLastUpDt,
                wLastDownDt = tmp.wLastDownDt,
                wLastDownRowID = tmp.wLastDownRowID,
                wUserGrp = tmp.wUserGrp,
                wSmsStaff = tmp.wSmsStaff,
                wRoomId = tmp.wRoomId,
                wTel = tmp.wTel,
                wHaveStaff = tmp.wHaveStaff,
                wNotForRolling = tmp.wNotForRolling,
                wRollingSeq = tmp.wRollingSeq,
                wHavePlaceStaff = tmp.wHavePlaceStaff,
                wLocationCode = tmp.wLocationCode,
                wLocationGrp = tmp.wLocationGrp,
                wTimeZoneId = tmp.wTimeZoneId,
                wSmsStaffCage = tmp.wSmsStaffCage,
                wEmail = tmp.wEmail,
                wCurrCodeAvailable = tmp.wCurrCodeAvailable,
                wEmailMemberDept = tmp.wEmailMemberDept
            FROM RollsMary.dbo.mCompany ct
                INNER JOIN #sCompanyEdit tmp
                    ON ct.RowID = tmp.RowID;
        END;
        ELSE IF @pActionType = 'D'
        BEGIN
            --DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
            -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            SET @pErrCode = 1;
            RAISERROR('Deleted operation is not allowed', 16, 1);
        END;

        -- Return RowID affected
        SELECT RowID = RowID
        FROM #sCompanyEdit;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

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

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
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
    --EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH;

 --   spExit:
	--IF OBJECT_ID('tempdb..#sCompanyEdit') IS NOT NULL
	--DROP TABLE sCompanyEdit
END;

GO
