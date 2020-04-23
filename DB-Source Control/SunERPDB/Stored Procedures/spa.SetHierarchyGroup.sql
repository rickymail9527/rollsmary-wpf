SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetHierarchyGroup]
    @pXML           XML,
    @pMainCompNo    INT,
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------------------------------
        -- DECLARE @vResult TABLE (RowID BIGINT PRIMARY KEY);
        -- SELECT * FROM @vResult;
        -----------------------------------------------------------

        DECLARE @sThisTable         VARCHAR(50) = 'HierarchyGroup',
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @sErrCode           INT,
                @sErrMsg            NVARCHAR(200);

        DECLARE @vGroup_DataSet TABLE (
            RowNum      INT IDENTITY(1, 1),
            RowID       BIGINT,
            [GUID]      VARCHAR(36),
            CName       NVARCHAR(100),
            EName       NVARCHAR(100),
            DeptCd      VARCHAR(30),
            Region      VARCHAR(30), 
            OldRowID    BIGINT, -- DB保存的RowID，RecordState = U/D時，Get到的值不能為空
            OldGUID     VARCHAR(36),
            -- RecStatus   CHAR(1),
            -- CrtBy       BIGINT,
            -- CrtDT       DATETIME2(7), -- 默認取系統時間
            UpdBy       BIGINT,
            -- UpdDt       DATETIME2(7), -- 默認取系統時間
            RecordState    CHAR(1) -- I/U/D
        );

        INSERT INTO @vGroup_DataSet (
            RowID,
            [GUID],
            CName,
            EName,
            DeptCd,
            Region,
            -- RecStatus   CHAR(1),
            -- CrtBy       BIGINT,
            -- CrtDT       DATETIME2(7), -- 默認取系統時間
            UpdBy,
            -- UpdDt       DATETIME2(7), -- 默認取系統時間
            RecordState
        )
        SELECT  RowID       = T.tmp.value('@RowID',         'BIGINT'),
                [GUID]      = T.tmp.value('@GUID',          'VARCHAR(36)'),
                CName       = T.tmp.value('@CName',         'NVARCHAR(100)'),
                EName       = T.tmp.value('@EName',         'NVARCHAR(100)'),
                DeptCd      = T.tmp.value('@DeptCd',        'VARCHAR(30)'),
                Region      = T.tmp.value('@Region',        'VARCHAR(30)'),
                -- RecStatus   = T.tmp.value('@RecStatus',     'CHAR(1)'),
                -- CrtBy       = T.tmp.value('@CrtBy',         'BIGINT'),
                -- CrtDT       = T.tmp.value('@CrtDT',         'DATETIME2(7)'),
                UpdBy       = T.tmp.value('@UpdBy',         'BIGINT'),
                -- UpdDT       = T.tmp.value('@UpdDT',         'DATETIME2(7)'),
                RecordState = T.tmp.value('@RecordState',   'CHAR(1)')
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        -- Checking
        ----------------------------------------------------------------------------------
        UPDATE tmp
        SET OldRowID = g.RowID,
            OldGUID = CONVERT(VARCHAR(36), g.[GUID])
        FROM @vGroup_DataSet tmp
        LEFT JOIN dbo.HierarchyGroup g WITH(NOLOCK) ON g.RowID = tmp.RowID
        WHERE tmp.RecordState IN ('U', 'D');
        
        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroup_DataSet tmp WHERE tmp.RecordState IN ('U', 'D') AND NULLIF(NULLIF(tmp.[GUID], ''), '00000000-0000-0000-0000-000000000000') IS NULL)
            SET @sErrMsg = N'GUID is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroup_DataSet tmp WHERE tmp.RecordState IN ('U', 'D') AND tmp.[GUID] <> tmp.[OldGUID])
            SET @sErrMsg = N'組織信息已被修改';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroup_DataSet tmp WHERE tmp.RecordState IN ('I', 'U') AND ISNULL(tmp.CName, '') = '')
            SET @sErrMsg = N'CName is invalid';

        --IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroup_DataSet tmp WHERE tmp.RecordState IN ('I', 'U') AND ISNULL(tmp.EName, '') = '')
        --    SET @sErrMsg = N'EName is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroup_DataSet tmp WHERE tmp.RecordState IN ('I', 'U') AND ISNULL(tmp.DeptCd, '') = '')
            SET @sErrMsg = N'DeptCode is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroup_DataSet tmp WHERE tmp.RecordState IN ('I', 'U') AND ISNULL(tmp.Region, '') = '')
            SET @sErrMsg = N'Region is invalid';
        
        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGroup_DataSet tmp WHERE tmp.RecordState IN ('U', 'D') AND tmp.OldRowID IS NULL)
            SET @sErrMsg = N'Group.RowID is invalid';
        ----------------------------------------------------------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            IF @sErrMsg IS NOT NULL
                THROW 50001, @sErrMsg, 1;

            -- INSERT: wRecordState = 'I'
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vGroup_DataSet WHERE RecordState = 'I')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM @vGroup_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM @vGroup_DataSet WHERE RowNum = @sRuningIndex AND RecordState = 'I')
                    BEGIN
                        EXEC spa.GetRowID @pMainCompNo, @sThisTable, @sRowID OUTPUT;

                        UPDATE @vGroup_DataSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                    END

                    SET @sRuningIndex = @sRuningIndex + 1;
                END

                INSERT INTO dbo.HierarchyGroup (
                    RowID,
                    [GUID],
                    CName,
                    EName,
                    DeptCd,
                    Region,
                    RecStatus,
                    CrtBy,
                    CrtDT,
                    UpdBy,
                    UpdDT
                )
                SELECT  RowID,
                        NEWID(),
                        CName,
                        ISNULL(EName, ''),
                        DeptCd,
                        Region,
                        RecStatus = 'A',
                        CrtBy = UpdBy,
                        CrtDT = @sNow,
                        UpdBy,
                        UpdDT = @sNow
                FROM @vGroup_DataSet
                WHERE RecordState = 'I';
            END

            -- UPDATE： wRecordState = 'U'
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vGroup_DataSet WHERE RecordState = 'U')
            BEGIN
                UPDATE g
                SET -- RowID       = tmp.RowID,
                    [GUID]      = NEWID(),
                    CName       = tmp.CName,
                    EName       = ISNULL(tmp.EName, ''),
                    DeptCd      = tmp.DeptCd,
                    Region      = tmp.Region,
                    -- RecStatus   = tmp.RecStatus,
                    -- CrtBy       = tmp.CrtBy,
                    -- CrtDT       = tmp.CrtDT,
                    UpdBy       = tmp.UpdBy,
                    UpdDT       = @sNow
                FROM dbo.HierarchyGroup g
                INNER JOIN @vGroup_DataSet tmp ON tmp.RowID = g.RowID
                WHERE tmp.RecordState = 'U';
            END

            -- DELETE: wRecordState = 'D'
            ----------------------------------------------------------------------------------
            IF EXISTS (SELECT 1 FROM @vGroup_DataSet WHERE RecordState = 'D')
            BEGIN
                UPDATE g
                SET -- RowID       = tmp.RowID,
                    [GUID]      = NEWID(),
                    -- CName       = tmp.CName,
                    -- EName       = ISNULL(tmp.EName, ''),
                    -- DeptCd      = tmp.DeptCd,
                    -- Region      = tmp.Region,
                    RecStatus   = 'T',
                    -- CrtBy       = tmp.CrtBy,
                    -- CrtDT       = tmp.CrtDT,
                    UpdBy       = tmp.UpdBy,
                    UpdDT       = @sNow
                FROM dbo.HierarchyGroup g
                INNER JOIN @vGroup_DataSet tmp ON tmp.RowID = g.RowID
                WHERE tmp.RecordState = 'D';
            END

            ----------------------------------------------------------------------------------
            IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK TRAN
                ELSE
                    COMMIT TRAN;
            END

            -- return result
            ----------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT RowID FROM @vGroup_DataSet;
            ----------------------------------------------------------------------------------
        END TRY
        BEGIN CATCH
            DECLARE @xstate             INT ,
                    @sProcedureName     VARCHAR(100) ,
                    @sCatchErrorCode    INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @sRtnCodeLog        INT ,
                    @sErrMessageLog     NVARCHAR(4000);
	        
            SET @xstate             = XACT_STATE();
            SET @sProcedureName     = OBJECT_NAME(@@PROCID);
            SET @sCatchErrorCode    = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            
            SET @pErrCode = IIF(ISNULL(@pErrCode, 0) = 0, @sCatchErrorCode, @pErrCode);
            SET @pErrMsg = CONCAT(IIF(ISNULL(@pErrMsg, '') = '', '', @pErrMsg + CHAR(10)), '(', @sCatchErrorCode, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                ROLLBACK TRAN;
            END
            ELSE
                THROW;
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, 'DB', 'ERROR', @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH
    END
GO
