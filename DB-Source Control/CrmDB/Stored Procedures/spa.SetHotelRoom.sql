SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetHotelRoom]
    @pXML           XML ,
    @pActionType    CHAR(1) , -- I/U/D
    @pMainCompNo    INT ,
    @pReturnResult  CHAR(1),
    @pErrCode       INT = 0 OUTPUT ,
    @pErrMsg        NVARCHAR(200) = '' OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
		
        -- dbml
        ---------------------------------------------------------
        --SELECT * FROM dbo.mHotelRoom;
        ---------------------------------------------------------
        DECLARE @sThisTableName     VARCHAR(50) = 'mHotelRoom' , -- For RowID
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();
	        
        DECLARE @vOldXML XML,
                @vNewXML XML;

        SELECT  RowNum              = ROW_NUMBER() OVER (ORDER BY @sNow),
                RowID               = T.tmp.value('@RowID',              'BIGINT'),
                wHotelRid           = T.tmp.value('@wHotelRid',          'BIGINT'),
                wCode               = T.tmp.value('@wCode',              'VARCHAR(30)'),
                wName               = T.tmp.value('@wName',              'NVARCHAR(200)'),
                wEname              = T.tmp.value('@wEname',             'NVARCHAR(100)'),
                wJname              = T.tmp.value('@wJname',             'NVARCHAR(100)'),
                wThname             = T.tmp.value('@wThname',            'NVARCHAR(100)'),
                wKname              = T.tmp.value('@wKname',             'NVARCHAR(100)'),
                wRemarks            = T.tmp.value('@wRemarks',           'NVARCHAR(500)'),
                wSeqNo              = T.tmp.value('@wSeqNo',             'INT'),
                wMaxPeopleQty       = T.tmp.value('@wMaxPeopleQty',      'INT'),            -- 入住人數上限
                wCanExtBedType      = T.tmp.value('@wCanExtBedType',     'CHAR(1)'),        -- 可否加床位
                wBreakfastType      = T.tmp.value('@wBreakfastType',     'VARCHAR(30)'),    -- 早餐方式
                wBedType            = T.tmp.value('@wBedType' ,          'VARCHAR(30)'),    -- 床類
                wCRoomIntroduction  = T.tmp.value('@wCRoomIntroduction', 'NVARCHAR(1000)'), -- 房間簡述(中)
                wERoomIntroduction  = T.tmp.value('@wERoomIntroduction', 'NVARCHAR(1000)'), -- 房間簡述(英)
                wCRoomDescription   = T.tmp.value('@wCRoomDescription',  'NVARCHAR(1000)'), -- 房間描述(中)
                wERoomDescription   = T.tmp.value('@wERoomDescription',  'NVARCHAR(1000)'), -- 房間描述(英)
                wCRoomCondition     = T.tmp.value('@wCRoomCondition',    'NVARCHAR(1000)'), -- 房間使用條款(中)
                wERoomCondition     = T.tmp.value('@wERoomCondition',    'NVARCHAR(1000)'), -- 房間使用條款(英)
                wIsSunTrip          = T.tmp.value('@wIsSunTrip',         'CHAR(1)'),        -- SunTrip使用
                wRoomArea           = T.tmp.value('@wRoomArea',          'NUMERIC(18, 4)'), -- 房間面積
                wAllOpenDeposit     = T.tmp.value('@wAllOpenDeposit',    'NUMERIC(18, 4)'), -- All Open押金
                wAllLockDeposit     = T.tmp.value('@wAllLockDeposit',    'NUMERIC(18, 4)'), -- All Lock押金
                wIsMinibarFree      = T.tmp.value('@wIsMinibarFree',     'CHAR(1)'),        -- 免費Mini Bar
                wIsMinibarLock      = T.tmp.value('@wIsMinibarLock',     'CHAR(1)'),        -- 上鎖Mini Bar
                wIsSmoking          = T.tmp.value('@wIsSmoking',         'CHAR(1)'),        -- 吸菸房
                wIsNoSmoking        = T.tmp.value('@wIsNoSmoking',       'CHAR(1)'),        -- 非吸菸房
                wIsLongRoom         = T.tmp.value('@wIsLongRoom',        'CHAR(1)'),        -- 長房
                wStatus             = T.tmp.value('@wStatus',            'CHAR(1)'),
                wUpdDt              = T.tmp.value('@wUpdDt',             'DATETIME2(7)'),
                wUpdBy              = T.tmp.value('@wUpdBy',             'BIGINT')
        INTO #vHotelRoom_DateSet
        FROM @pXML.nodes('DataSet/Record') T(tmp);
	    
        IF @pActionType IN ('U', 'D')
        BEGIN
            SET @vOldXML = (
                SELECT hr.*
                FROM dbo.mHotelRoom hr WITH(NOLOCK)
                INNER JOIN #vHotelRoom_DateSet tmp ON tmp.RowID = hr.RowID
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
	        
            IF @pActionType = 'I'
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM #vHotelRoom_DateSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                        
                    UPDATE #vHotelRoom_DateSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                        
                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.mHotelRoom (
                    RowID,
                    wHotelRid,
                    wCode,
                    wName,
                    wEname,
                    wJname,
                    wThname,
                    wKname,
                    wRemarks,
                    wSeqNo,
                    wMaxPeopleQty,
                    wCanExtBedType,
                    wBreakfastType,
                    wBedType,
                    wCRoomIntroduction,
                    wERoomIntroduction,
                    wCRoomDescription,
                    wERoomDescription,
                    wCRoomCondition,
                    wERoomCondition,
                    wIsSunTrip,
                    wRoomArea,
                    wAllOpenDeposit,
                    wAllLockDeposit,
                    wIsMinibarFree,
                    wIsMinibarLock,
                    wIsSmoking,
                    wIsNoSmoking,
                    wIsLongRoom,
                    wStatus,
                    wCrtDt,
                    wCrtBy,
                    wUpdDt,
                    wUpdBy
				)
                SELECT  RowID,
                        wHotelRid,
                        wCode,
                        wName,
                        wEname,
                        wJname,
                        wThname,
                        wKname,
                        wRemarks,
                        wSeqNo,
                        wMaxPeopleQty,
                        wCanExtBedType,
                        wBreakfastType,
                        wBedType,
                        wCRoomIntroduction,
                        wERoomIntroduction,
                        wCRoomDescription,
                        wERoomDescription,
                        wCRoomCondition,
                        wERoomCondition,
                        wIsSunTrip,
                        wRoomArea,
                        wAllOpenDeposit,
                        wAllLockDeposit,
                        wIsMinibarFree,
                        wIsMinibarLock,
                        wIsSmoking,
                        wIsNoSmoking,
                        wIsLongRoom,
                        wStatus,
                        @sNow,
                        wUpdBy,
                        @sNow,
                        wUpdBy
                FROM #vHotelRoom_DateSet;
            END;
            
            IF @pActionType = 'U'
            BEGIN
                UPDATE hr
                SET wHotelRid           = tmp.wHotelRid ,
                    wCode               = tmp.wCode ,
                    wName               = tmp.wName ,	
                    wEname              = tmp.wEname ,
                    wJname              = tmp.wJname ,
                    wThname             = tmp.wThname ,
                    wKname              = tmp.wKname ,
                    wRemarks            = tmp.wRemarks ,
                    wSeqNo              = tmp.wSeqNo ,
                    wMaxPeopleQty       = tmp.wMaxPeopleQty,
                    wCanExtBedType      = tmp.wCanExtBedType,
                    wBreakfastType      = tmp.wBreakfastType,
                    wBedType            = tmp.wBedType,
                    wCRoomIntroduction  = tmp.wCRoomIntroduction,
                    wERoomIntroduction  = tmp.wERoomIntroduction,
                    wCRoomDescription   = tmp.wCRoomDescription,
                    wERoomDescription   = tmp.wERoomDescription,
                    wCRoomCondition     = tmp.wCRoomCondition,
                    wERoomCondition     = tmp.wERoomCondition,
                    wIsSunTrip          = tmp.wIsSunTrip,
                    wRoomArea           = tmp.wRoomArea,
                    wAllOpenDeposit     = tmp.wAllOpenDeposit,
                    wAllLockDeposit     = tmp.wAllLockDeposit,
                    wIsMinibarFree      = tmp.wIsMinibarFree,
                    wIsMinibarLock      = tmp.wIsMinibarLock,
                    wIsSmoking          = tmp.wIsSmoking,
                    wIsNoSmoking        = tmp.wIsNoSmoking,
                    wIsLongRoom         = tmp.wIsLongRoom,
                    wStatus             = tmp.wStatus,
                    wUpdDt              = @sNow,
                    wUpdBy              = tmp.wUpdBy
                FROM dbo.mHotelRoom hr
                INNER JOIN #vHotelRoom_DateSet tmp ON tmp.RowID = hr.RowID;
            END;
                
            IF @pActionType = 'D'
            BEGIN
                UPDATE hr
                SET wStatus = 'T',
                    wUpdBy  = tmp.wUpdBy ,
                    wUpdDt  = @sNow
                FROM dbo.mHotelRoom hr
                INNER JOIN #vHotelRoom_DateSet tmp ON tmp.RowID = hr.RowID;		
            END;

            -- 如果數據有修改，Sync到SUNTrip
            ------------------------------------------------------------------------------------------------------
            SET @vNewXML = (SELECT *, RecordState = @pActionType FROM #vHotelRoom_DateSet FOR XML RAW('Record'), ROOT('DataSet'));
            
            EXEC spa.SUNTrip_SetHotelRoomChange @pOldXML = @vOldXML, @pNewXML = @vNewXML;
            ------------------------------------------------------------------------------------------------------

            -- 中止掉所有與中止房間類型相關的房間配額數量、房價設定
            ------------------------------------------------------------------------------------------------------
            IF @pActionType = 'D'
            BEGIN
                UPDATE #vHotelRoom_DateSet SET wStatus = 'T';
            END
            
            IF EXISTS (SELECT 1 FROM #vHotelRoom_DateSet WHERE wStatus = 'T')
            BEGIN
                DECLARE @sUpdBy BIGINT,
                        @vXML   XML;
                
                SET @sUpdBy = (SELECT TOP(1) wUpdBy FROM #vHotelRoom_DateSet);

                SET @vXML = (
                    SELECT RowID 
                    FROM #vHotelRoom_DateSet tmp
                    WHERE tmp.wStatus = 'T'
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                IF @vXML IS NOT NULL
                BEGIN
                    EXEC spa.SetTerminateAllotmentRoom @pXML        = @vXML,
                                                       @pUpdBy      = @sUpdBy,
                                                       @pMainCompNo = @pMainCompNo,
                                                       @pErrCode    = @pErrCode OUTPUT,
                                                       @pErrMsg     = @pErrMsg OUTPUT;
                END
            END
            ------------------------------------------------------------------------------------------------------

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;
            END;

            -- Result
            ------------------------------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT RowID FROM #vHotelRoom_DateSet;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum          INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @xstate             INT ,
                    @sProcedureName     VARCHAR(100) ,
                    @sRtnCodeLog        INT ,
                    @sErrMessageLog     NVARCHAR(4000);
	        
            SELECT  @sErrorNum          = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate             = XACT_STATE() ,
                    @sProcedureName     = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;

            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
                ROLLBACK;
            ELSE
                THROW;
	        
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;

        IF OBJECT_ID('tempdb..#vHotelRoom_DateSet') IS NOT NULL
            DROP TABLE #vHotelRoom_DateSet;
    END;
GO
