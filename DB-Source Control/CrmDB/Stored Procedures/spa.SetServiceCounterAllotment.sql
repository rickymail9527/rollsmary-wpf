SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetServiceCounterAllotment]
    @pXML               XML ,
    @pActionType        CHAR(1) , -- I/U/D
    @pMainCompNo        INT ,
    @pReturnResult      CHAR(1),
    @pRoomAllotmentRID  BIGINT,
    @pErrCode           INT OUTPUT ,
    @pErrMsg            NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;	
		
        -- dbml
        --------------------------------------------------------------
        --DECLARE @vResult TABLE (
        --    RowID BIGINT PRIMARY KEY,
        --    wAllotmentGroupRid BIGINT NOT NULL,
        --    wCounterRid BIGINT NOT NULL,
        --    wStatus CHAR(1) NOT NULL,
        --    wCrtDt DATETIME2(7) NOT NULL,
        --    wCrtBy BIGINT NOT NULL,
        --    wUpdDt DATETIME2(7) NOT NULL,
        --    wUpdBy BIGINT NOT NULL,
        --    wName NVARCHAR(100) NOT NULL,
        --    wCode VARCHAR(30) NOT NULL,
        --    wCurrCode VARCHAR(30) NOT NULL,
        --    wDefaultHotelCode VARCHAR(30) NOT NULL,
        --    wRegion VARCHAR(30) NOT NULL,
        --    wRemark NVARCHAR(4000) NOT NULL,
        --    wRollexCompNo INT NOT NULL,
        --    wSeqNo INT NOT NULL,
        --    wSmsRoomID INT NOT NULL
        --);

        --SELECT * FROM @vResult;
        --------------------------------------------------------------
	    DECLARE @sThisTableName     VARCHAR(50) = 'mAllotmentGroupDtl',
		        @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();
		
        SELECT  wRowNum     = ROW_NUMBER() OVER ( ORDER BY @sNow ),
                RowID       = T.tmp.value('@RowID',         'BIGINT'),
				wCounterRid = T.tmp.value('@wCounterRid',   'BIGINT'),
				wSeqNo      = T.tmp.value('@wSeqNo',        'INT'),
				wStatus     = T.tmp.value('@wStatus',       'CHAR(1)'),
				wUpdBy      = T.tmp.value('@wUpdBy',        'BIGINT')
        INTO #AllotmentGroupDtl_DataSet
        FROM @pXML.nodes('DataSet/SetServiceCounterAllotmentResult') T(tmp);

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@trancount;
				
        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
            
            IF @pActionType = 'U'
            BEGIN
                UPDATE dbo.mAllotmentGroupDtl SET wStatus = 'T' WHERE wAllotmentGroupRid = @pRoomAllotmentRID;
            END

            IF @pActionType IN ('I', 'U')
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = ( SELECT COUNT(1) FROM #AllotmentGroupDtl_DataSet );

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
                    UPDATE #AllotmentGroupDtl_DataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;    		        												

                INSERT INTO dbo.mAllotmentGroupDtl (
                    RowID ,
                    wAllotmentGroupRid,
                    wCounterRid,
                    wStatus ,
                    wCrtBy ,
                    wCrtDt ,
                    wUpdBy ,
                    wUpdDt 
                )
                SELECT  RowID,
                        @pRoomAllotmentRID,
                        wCounterRid,
                        wStatus,
                        wUpdBy ,
                        @sNow,
                        wUpdBy ,
                        @sNow
                FROM #AllotmentGroupDtl_DataSet;								
            END;          

           IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;		
            END;

			-- Return RowID affected
            IF @pReturnResult = 'Y'
                SELECT  RowID FROM #AllotmentGroupDtl_DataSet;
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

            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;

		IF OBJECT_ID('tempdb..#AllotmentGroupDtl_DataSet') IS NOT NULL
			DROP TABLE #AllotmentGroupDtl_DataSet;
    END;
GO
