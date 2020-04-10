SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ActionAllotmentHotel]
    @pXML                   XML ,
    @pActionType            CHAR(1) ,
    @pMainCompNo            INT ,
    @pAllotmentHotelRid    BIGINT = 0 OUTPUT ,
    @pErrCode               INT = 0 OUTPUT ,
    @pErrMsg                NVARCHAR(200) = '' OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;    

        -- dbml
        -----------------------------------------
        --DECLARE @vResult TABLE (RowID BIGINT PRIMARY KEY);

        --SELECT * FROM @vResult;
        -----------------------------------------
        DECLARE @sBeginTranCount    INT = 0,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();
     
        SET @pErrCode = 0 ;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@trancount;
        
        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            IF  @pXML IS NOT NULL
            BEGIN
                DECLARE @sNewStartDate           DATE,
                        @sNewEndDate             DATE,
                        @sNewRoomRid             BIGINT,
                        @sNewAllotmentHotelRowID BIGINT;

                DECLARE @sExistStartDate         DATE,
                        @sExistEndDate           DATE;
                
                SELECT  @sNewStartDate           = T.tmp.value('@wStartDate',   'DATE'),
                        @sNewEndDate             = T.tmp.value('@wEndDate',     'DATE'),
                        @sNewRoomRid             = T.tmp.value('@wRoomRid',     'BIGINT'),
                        @sNewAllotmentHotelRowID = T.tmp.value('@RowID',        'BIGINT')
                FROM @pXML.nodes('DataSet/SetAllotmentHotelResult') T(tmp);

                -- 指定房型，是否存在日期重疊的特別日子房額設定
                SELECT  @sExistStartDate = wStartDate, 
                        @sExistEndDate   = wEndDate
                FROM dbo.eAllotmentHotel WITH(NOLOCK)
                WHERE wStatus = 'A' 
                    AND wIsSpecialDate = 'Y' 
                    AND wRoomRid = @sNewRoomRid
                    AND RowID <> @sNewAllotmentHotelRowID 
                    AND ( wStartDate BETWEEN @sNewStartDate AND @sNewEndDate
                       OR wEndDate BETWEEN @sNewStartDate AND @sNewEndDate
                       OR @sNewStartDate BETWEEN wStartDate AND wEndDate
                       OR @sNewEndDate BETWEEN wStartDate AND wEndDate
                    );
                 
                IF ( @sExistStartDate IS NOT NULL OR @sExistEndDate IS NOT NULL )
                BEGIN
                    SET @pErrMsg = CONCAT(N'特別日子:', FORMAT(@sExistStartDate, 'yyyy-MM-dd'), N'至', FORMAT(@sExistEndDate, 'yyyy-MM-dd'), N'和', FORMAT(@sNewStartDate, 'yyyy-MM-dd'), IIF(@sNewEndDate IS NULL, '', N'至'), FORMAT(@sNewEndDate, 'yyyy-MM-dd'), N'日期不能同時存在');
                    THROW 50001, @pErrMsg, 1;
                END;
            END;

            -- Record's old data(Checking)
            IF @pActionType IN ('D', 'U') AND @pXML IS NOT NULL
            BEGIN
                DECLARE @sUseAllotmentDailyCount    BIGINT,
                        @sOldStartDate              DATE,
                        @sOldEndDate                DATE,
                        @sIsSpecialDate             CHAR(1) = 'N',
                        @sNewStatus                 CHAR(1),
                        @sRoomRid                   BIGINT,
                        @sAllotmentGroupRid         BIGINT,
                        @sAllotmentHotelRid         BIGINT = @pAllotmentHotelRid,
                        @sOriActionType             CHAR(1) = @pActionType;

                SELECT  @sOldStartDate  = wStartDate, 
                        @sOldEndDate    = wEndDate, 
                        @sIsSpecialDate = wIsSpecialDate 
                FROM dbo.eAllotmentHotel WITH(NOLOCK)
                WHERE RowID = @sAllotmentHotelRid;

                -- 狀態
                SELECT @sNewStatus = @pXML.value('(DataSet/SetAllotmentHotelResult/@wStatus)[1]', 'CHAR(1)') ;
                IF (@pActionType = 'D' OR (@pActionType = 'U' AND @sNewStatus = 'T'))
                BEGIN
                    SET @pXML.modify('delete /DataSet/SetAllotmentHotelDtlResult');
                    SET @pActionType = 'U'--如果是按删 则要设置为'U' 这样才会check 是否可以删除，如果可用删除，就会T掉相关的数据
                END;

                SELECT  wRowNum             = ROW_NUMBER() OVER ( ORDER BY @sNow ),
                        RowID               = T.tmp.value('@RowID',                 'BIGINT'),
                        wAllotmentHotelRid  = T.tmp.value('@wAllotmentHotelRid',    'BIGINT'),
                        wAllotmentGroupRid  = T.tmp.value('@wAllotmentGroupRid',    'BIGINT'),
                        wSunQty             = T.tmp.value('@wSunQty',               'BIGINT'),
                        wMonQty             = T.tmp.value('@wMonQty',               'BIGINT'),
                        wTueQty             = T.tmp.value('@wTueQty',               'BIGINT'),
                        wWedQty             = T.tmp.value('@wWedQty',               'BIGINT'),
                        wThuQty             = T.tmp.value('@wThuQty',               'BIGINT'),
                        wFriQty             = T.tmp.value('@wFriQty',               'BIGINT'),
                        wSatQty             = T.tmp.value('@wSatQty',               'BIGINT'),
                        wSeqNo              = T.tmp.value('@wSeqNo',                'BIGINT'),
                        wUpdBy              = T.tmp.value('@wUpdBy',                'BIGINT'),
                        wUpdDt              = T.tmp.value('@wUpdDt',                'DATETIME2(7)')
                INTO #sDataSet_SetAllotmentHotelDtl
                FROM @pXML.nodes('DataSet/SetAllotmentHotelDtlResult') T(tmp);

                -- 計算有多少天是已經被使用過的（eAllotmentHotelDaily.wBookedQty > 0 表示房間配額已經被使用過，此時不允許刪除）
                --------------------------------------------------------------------------------------------------------
            --    IF @sIsSpecialDate = 'Y'
            --    BEGIN
            --        SELECT  @sUseAllotmentDailyCount = COUNT(1)
            --        FROM dbo.eAllotmentHotel ah
            --        INNER JOIN dbo.eAllotmentHotelDtl ahdtl ON ahdtl.wAllotmentHotelRid = ah.RowID
            --        INNER JOIN dbo.eAllotmentHotelDaily ahday ON ahday.wRoomRid = ah.wRoomRid AND ahday.wAllotmentGroupRid = ahdtl.wAllotmentGroupRid AND ahday.wStatus = 'A'
            --        LEFT JOIN #sDataSet_SetAllotmentHotelDtl sahdtl ON sahdtl.wAllotmentGroupRid = ahdtl.wAllotmentGroupRid
            --        WHERE ah.RowID = @sAllotmentHotelRid
            --            AND ahday.wBookedQty > 0
            --            AND ahday.wDate >= @sOldStartDate
            --            AND (@sOldEndDate IS NULL OR ahday.wDate <= @sOldEndDate)
            --            AND (@sNewStartDate != @sOldStartDate OR @sNewEndDate != @sOldEndDate OR sahdtl.wAllotmentGroupRid IS NULL)
            --    END;
            --    ELSE
            --    BEGIN
            --        IF @sNewStatus <> 'A' OR @sOriActionType = 'D'
            --        BEGIN
            --            SET @sUseAllotmentDailyCount = 1; -- 正常日子的Record不可以中止或者刪除
            --        END
            --        ELSE
            --        BEGIN
            --            ;WITH tAllotmentHotel AS (
            --                SELECT  ah.wRoomRid,
            --                    ahdtl.wAllotmentGroupRid
            --                FROM dbo.eAllotmentHotel AS ah
            --                INNER JOIN dbo.eAllotmentHotelDtl AS ahdtl ON ahdtl.wAllotmentHotelRid = ah.RowID
            --                WHERE ah.RowID = @sAllotmentHotelRid
            --            ),
            --            tSpecialAllotmentHotel AS (
            --                SELECT  ahday.RowId,
            --                        ahday.wRoomRid,
            --                        ahday.wAllotmentGroupRid,
            --                        ahday.wDate
            --                FROM dbo.eAllotmentHotel AS ah
            --                INNER JOIN dbo.eAllotmentHotelDtl AS ahdtl ON ahdtl.wAllotmentHotelRid = ah.RowID
            --                INNER JOIN dbo.eAllotmentHotelDaily AS ahday ON ahday.wRoomRid = ah.wRoomRid AND ahday.wAllotmentGroupRid = ahdtl.wAllotmentGroupRid AND ahday.wStatus = 'A'
            --                INNER JOIN tAllotmentHotel AS tah ON tah.wRoomRid = ahday.wRoomRid AND tah.wAllotmentGroupRid = ahday.wAllotmentGroupRid
            --                WHERE ah.wIsSpecialDate = 'Y' 
            --                    AND ahday.wDate >= ah.wStartDate
            --                    AND (ah.wEndDate IS NULL OR ahday.wDate <= ah.wEndDate)
            --            )

            --            SELECT  @sUseAllotmentDailyCount = COUNT(1)
            --            FROM dbo.eAllotmentHotel AS ah
            --            INNER JOIN dbo.eAllotmentHotelDtl AS ahdtl ON ahdtl.wAllotmentHotelRid = ah.RowID
            --            INNER JOIN dbo.eAllotmentHotelDaily AS ahday ON ahday.wRoomRid = ah.wRoomRid AND ahday.wAllotmentGroupRid = ahdtl.wAllotmentGroupRid AND ahday.wStatus = 'A'
            --            LEFT JOIN tSpecialAllotmentHotel AS tsah ON tsah.wRoomRid = ahday.wRoomRid AND tsah.wAllotmentGroupRid = ahday.wAllotmentGroupRid AND tsah.wDate = ahday.wDate
            --            LEFT JOIN #sDataSet_SetAllotmentHotelDtl AS sahdtl ON sahdtl.wAllotmentGroupRid = ahdtl.wAllotmentGroupRid
            --            WHERE ah.RowID = @sAllotmentHotelRid
            --                AND ahday.wDate >= ah.wStartDate
            --                AND (ah.wEndDate IS NULL OR ahday.wDate <= ah.wEndDate)
            --                AND tsah.RowId IS NULL
            --                AND ahday.wBookedQty > 0
            --                AND (@sNewStartDate != ah.wStartDate OR @sNewEndDate != ah.wEndDate OR sahdtl.wAllotmentGroupRid IS NULL)
            --        END;
            --    END;
                    
            --    IF @sUseAllotmentDailyCount > 0
            --    BEGIN
            --        SET @pErrMsg = dbo.fnGetErrorMsg('3001','zh-TW');
            --        SET @pErrCode = 3001; -- 该房额已被使用，不能做更新或者中止操作，屬於正常操作，unit test不應該當作Fail
            --        THROW 50001, @pErrMsg, 1;
            --    END;
            END;
            --------------------------------------------------------------------------------------------------------
                            
            EXEC [spa].[SetAllotmentHotel] @pXML, @pActionType, @pMainCompNo, 'N', @pAllotmentHotelRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

            EXEC [spa].[SetAllotmentHotelDtl] @pXML, @pActionType, @pMainCompNo, 'N', @pAllotmentHotelRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;
                
            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;
            END;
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
                IF @sErrorNum <> 50000
                    SET @pErrCode = 999;
                ELSE
                    SET @pErrCode = 50000;
            END;

            IF NULLIF(@pErrMsg, '') IS NULL
                SET @pErrMsg = @sCatchErrorMessage;

            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                ROLLBACK;
            END;
            
            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;

        IF OBJECT_ID('tempdb..#sDataSet_SetAllotmentHotelDtl') IS NOT NULL 
            DROP TABLE #sDataSet_SetAllotmentHotelDtl;
    END;


GO
