SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetHotel]
    @pXML           XML ,
    @pActionType    CHAR(1) , -- I/U/D
    @pMainCompNo    INT ,
    @pReturnResult  CHAR(1) ,
    @pErrCode       INT = 0 OUTPUT ,
    @pErrMsg        NVARCHAR(200) = '' OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ------------------------------------------------------------
        -- SELECT * FROM dbo.mHotel;
        ------------------------------------------------------------
        DECLARE @sThisTableName     VARCHAR(50) = 'mHotel' , -- For RowID
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();
	        
        DECLARE @vOldXML XML,
                @vNewXML XML;

        SELECT  wRowNum                 = ROW_NUMBER() OVER (ORDER BY @sNow),
                RowID                   = T.tmp.value('@RowID',                 'BIGINT'),
                wCode                   = T.tmp.value('@wCode',                 'VARCHAR(20)'),
                wName                   = T.tmp.value('@wName',                 'NVARCHAR(100)'),
                wEname                  = T.tmp.value('@wEname',                'NVARCHAR(100)'),
                wJname                  = T.tmp.value('@wJname',                'NVARCHAR(100)'),
                wThname                 = T.tmp.value('@wThname',               'NVARCHAR(100)'),
                wKname                  = T.tmp.value('@wKname',                'NVARCHAR(100)'),
                wRegion                 = T.tmp.value('@wRegion',               'VARCHAR(20)'),
                wDistrictCd             = T.tmp.value('@wDistrictCd',           'VARCHAR(30)'),
                wCurrCode               = T.tmp.value('@wCurrCode',             'VARCHAR(6)'),
                wIsBase                 = T.tmp.value('@wIsBase',               'CHAR(1)'),
                wAddress                = T.tmp.value('@wAddress',              'NVARCHAR(1000)'),
                wRemark                 = T.tmp.value('@wRemark',               'NVARCHAR(1000)'),
                wSmsRemark              = T.tmp.value('@wSmsRemark',            'NVARCHAR(1000)'),
                wSeqNo                  = T.tmp.value('@wSeqNo',                'INT'),
                wGetKeyMethod           = T.tmp.value('@wGetKeyMethod',         'VARCHAR(5)'),
                wIsSunTrip              = T.tmp.value('@wIsSunTrip',            'CHAR(1)'),
                wDebitServiceCounter    = T.tmp.value('@wDebitServiceCounter',  'BIGINT'),
                wHasWIFI                = T.tmp.value('@wHasWIFI',              'CHAR(1)'),
                wNeedEntrancePaper      = T.tmp.value('@wNeedEntrancePaper',    'CHAR(1)'),
                wEntrancePaperTips      = T.tmp.value('@wEntrancePaperTips',    'NVARCHAR(1000)'),
                wRoomServiceDesc        = T.tmp.value('@wRoomServiceDesc',      'NVARCHAR(1000)'),
                wHotelDesktopDesc       = T.tmp.value('@wHotelDesktopDesc',     'NVARCHAR(1000)'),
                wNeedPassengerName      = T.tmp.value('@wNeedPassengerName',    'CHAR(1)'),
                wNeedPassengerID        = T.tmp.value('@wNeedPassengerID',      'CHAR(1)'),
                wNeedPassengerBirthday  = T.tmp.value('@wNeedPassengerBirthday','CHAR(1)'),
                wNeedUploadID           = T.tmp.value('@wNeedUploadID',         'CHAR(1)'),
                wUploadIDType           = T.tmp.value('@wUploadIDType',         'VARCHAR(5)'),
                wRoomQtyOfPerID         = T.tmp.value('@wRoomQtyOfPerID',       'INT'),
                wStatus                 = T.tmp.value('@wStatus',               'CHAR(1)'),
                wUpdBy                  = T.tmp.value('@wUpdBy',                'BIGINT'),
                wUpdDt                  = T.tmp.value('@wUpdDt',                'DATETIME2(7)')
        INTO #vHotel_DataSet
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        -- 新加酒店，Code不能重複，Update/Delete不可以修改Code
        IF @pActionType = 'I' AND EXISTS (SELECT 1 FROM dbo.mHotel mh WITH(NOLOCK) INNER JOIN #vHotel_DataSet tmp ON tmp.wCode = mh.wCode)
        BEGIN
            SET @pErrCode = 50001;
            SET @pErrMsg = CONCAT('Hotel already exist with this code.', CHAR(10), 'Use different code to create the hotel.');

            RETURN;
        END

        IF @pActionType IN ('U', 'D')
        BEGIN
            SET @vOldXML = (
                SELECT h.*
                FROM dbo.mHotel h WITH(NOLOCK)
                INNER JOIN #vHotel_DataSet tmp ON tmp.RowID = h.RowID
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END

		SET @pErrCode = 0 ;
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
                SET @sRecCount = (SELECT COUNT(1) FROM #vHotel_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
                    UPDATE #vHotel_DataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;    		        
				
                INSERT INTO dbo.mHotel ( 
                    RowID ,
                    wCode ,
                    wName ,
                    wEname ,
                    wJname ,
                    wThname ,
                    wKname ,
                    wRegion ,
                    wDistrictCd ,
                    wCurrCode ,
                    wIsBase ,
                    wAddress ,
                    wRemark ,
                    wSmsRemark ,
                    wSeqNo ,
                    wGetKeyMethod,
                    wIsSunTrip,
                    wDebitServiceCounter,
                    wHasWIFI,
                    wNeedEntrancePaper,
                    wEntrancePaperTips,
                    wRoomServiceDesc,
                    wHotelDesktopDesc,
                    wNeedPassengerName,
                    wNeedPassengerID,
                    wNeedPassengerBirthday,
                    wNeedUploadID,
                    wUploadIDType,
                    wRoomQtyOfPerID,
                    wStatus ,
                    wCrtBy ,
                    wCrtDt ,
                    wUpdBy ,
                    wUpdDt
				)
                SELECT  RowID ,
                        wCode ,
                        wName ,
                        wEname ,
                        wJname ,
                        wThname ,
                        wKname ,
                        wRegion ,
                        wDistrictCd ,
                        wCurrCode ,
                        wIsBase ,
                        wAddress ,
                        wRemark ,
                        wSmsRemark ,
                        wSeqNo ,
                        wGetKeyMethod,
                        wIsSunTrip,
                        wDebitServiceCounter,
                        wHasWIFI,
                        wNeedEntrancePaper,
                        wEntrancePaperTips,
                        wRoomServiceDesc,
                        wHotelDesktopDesc,
                        wNeedPassengerName,
                        wNeedPassengerID,
                        wNeedPassengerBirthday,
                        wNeedUploadID,
                        wUploadIDType,
                        wRoomQtyOfPerID,
                        wStatus ,
                        wUpdBy ,
                        @sNow,
                        wUpdBy ,
                        @sNow
                FROM #vHotel_DataSet;
            END;
            
            IF @pActionType = 'U'
            BEGIN
                UPDATE h
                SET wCode                   = tmp.wCode ,
                    wName                   = tmp.wName ,
                    wEname                  = tmp.wEname ,
                    wJname                  = tmp.wJname ,
                    wThname                 = tmp.wThname ,
                    wKname                  = tmp.wKname ,
                    wRegion                 = tmp.wRegion ,
                    wDistrictCd             = tmp.wDistrictCd ,
                    wCurrCode               = tmp.wCurrCode ,
                    wIsBase                 = tmp.wIsBase ,
                    wAddress                = tmp.wAddress ,
                    wRemark                 = tmp.wRemark ,
                    wSmsRemark              = tmp.wSmsRemark ,
                    wSeqNo                  = tmp.wSeqNo ,
                    wGetKeyMethod           = tmp.wGetKeyMethod,
                    wIsSunTrip              = tmp.wIsSunTrip,
                    wDebitServiceCounter    = tmp.wDebitServiceCounter,
                    wHasWIFI                = tmp.wHasWIFI,
                    wNeedEntrancePaper      = tmp.wNeedEntrancePaper,
                    wEntrancePaperTips      = tmp.wEntrancePaperTips,
                    wRoomServiceDesc        = tmp.wRoomServiceDesc,
                    wHotelDesktopDesc       = tmp.wHotelDesktopDesc,
                    wNeedPassengerName      = tmp.wNeedPassengerName,
                    wNeedPassengerID        = tmp.wNeedPassengerID,
                    wNeedPassengerBirthday  = tmp.wNeedPassengerBirthday,
                    wNeedUploadID           = tmp.wNeedUploadID,
                    wUploadIDType           = tmp.wUploadIDType,
                    wRoomQtyOfPerID         = tmp.wRoomQtyOfPerID,
                    wStatus                 = tmp.wStatus ,
                    wUpdBy                  = tmp.wUpdBy ,
                    wUpdDt                  = @sNow
                FROM dbo.mHotel h
                INNER JOIN #vHotel_DataSet tmp ON tmp.RowID = h.RowID;
            END;
                
            IF @pActionType = 'D'
            BEGIN
                UPDATE  h
                SET wStatus = 'T' ,
                    wUpdDt  = @sNow,
                    wUpdBy  = tmp.wUpdBy
                FROM dbo.mHotel h
                INNER JOIN #vHotel_DataSet tmp ON tmp.RowID = h.RowID;
            END;

            -- 如果數據有修改，Sync到SUNTrip
            ------------------------------------------------------------------------------------------------------
            SET @vNewXML = (SELECT *, RecordState = @pActionType FROM #vHotel_DataSet FOR XML RAW('Record'), ROOT('DataSet'));
            
            EXEC spa.SUNTrip_SetHotelChange @pOldXML = @vOldXML, @pNewXML = @vNewXML;
            ------------------------------------------------------------------------------------------------------

            -- 中止掉所有與酒店相關的房間
            ------------------------------------------------------------------------------------------------------
            IF @pActionType = 'D'
            BEGIN
                UPDATE #vHotel_DataSet SET wStatus = 'T';
            END
            
            IF EXISTS (SELECT 1 FROM #vHotel_DataSet WHERE wStatus = 'T')
            BEGIN
                DECLARE @vXML XML; 

                SET @vXML = (
                    SELECT  hr.RowID,
                            tmp.wStatus,
                            tmp.wUpdBy
                    FROM dbo.mHotelRoom hr WITH(NOLOCK)
                    INNER JOIN #vHotel_DataSet tmp ON tmp.RowID = hr.wHotelRid
                    WHERE hr.wStatus = 'A'
                        AND tmp.wStatus = 'T'
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
               
                IF @vXML IS NOT NULL
                BEGIN
                    EXEC spa.SetHotelRoom @pXML          = @vXML,
                                          @pActionType   = 'D',
                                          @pMainCompNo   = @pMainCompNo,
                                          @pReturnResult = 'N',
                                          @pErrCode      = @pErrCode OUTPUT,
                                          @pErrMsg       = @pErrMsg OUTPUT;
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
                SELECT RowID FROM #vHotel_DataSet;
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
	
        IF OBJECT_ID('tempdb..#vHotel_DataSet') IS NOT NULL
            DROP TABLE #vHotel_DataSet;
    END;
GO
