SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetRoomAllotment]
    @pXML               XML ,
    @pActionType        CHAR(1) , -- I/U/D
    @pMainCompNo        INT ,
    @pReturnResult      CHAR(1),
    @pRoomAllotmentRID  BIGINT OUTPUT ,
    @pErrCode           INT OUTPUT ,
    @pErrMsg            NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;			

        -- dbml
        ------------------------------------------------------
		-- SELECT * FROM dbo.mAllotmentGroup
        ------------------------------------------------------
        DECLARE @sThisTableName     VARCHAR(50) = 'mAllotmentGroup' , -- For RowID
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();
		 
        DECLARE @sErrMsg NVARCHAR(200);

        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY @sNow ),
                RowID   = T.tmp.value('@RowID',     'BIGINT'),
				wCode   = T.tmp.value('@wCode',     'VARCHAR(20)'),
                wDept   = T.tmp.value('@wDept',     'NVARCHAR(20)'),
				wName   = T.tmp.value('@wName',     'NVARCHAR(200)'),
				wRemark = T.tmp.value('@wRemark',   'NVARCHAR(400)'),
				wSeqNo  = T.tmp.value('@wSeqNo',    'INT'),
				wStatus = T.tmp.value('@wStatus',   'CHAR(1)'),
				wUpdBy  = T.tmp.value('@wUpdBy',    'BIGINT')
        INTO #vAllotmentGroup_DataSet
        FROM @pXML.nodes('DataSet/SetRoomAllotmentResult') T(tmp);

        -- checking
        --------------------------------------------------------------
        IF EXISTS ( SELECT 1 FROM #vAllotmentGroup_DataSet tmp 
                    WHERE EXISTS (  SELECT 1 
                                    FROM dbo.mAllotmentGroup ag WITH(NOLOCK)
                                    WHERE (ag.wCode = tmp.wCode AND ag.wName = tmp.wName AND ag.wStatus = 'A') 
                                        AND (@pActionType = 'I' OR ( @pActionType = 'U' AND ag.RowID <> tmp.RowID ))
                                 )
                    )
        BEGIN
            SET @sErrMsg = N'房間配額已存在';
        END
        --------------------------------------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
            
            IF @sErrMsg IS NOT NULL
                THROW 50001, @sErrMsg, 1;

            -- INSERT
            -------------------------------------------------------  
            IF @pActionType = 'I'
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = ( SELECT COUNT(1) FROM #vAllotmentGroup_DataSet );

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
                    UPDATE #vAllotmentGroup_DataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;
                
                INSERT INTO dbo.mAllotmentGroup ( 
                    RowID ,
                    wCode ,
                    wName ,
                    wRemark ,
                    wSeqNo ,
                    wStatus ,
                    wCrtDt ,
                    wCrtBy ,
                    wUpdDt ,
                    wUpdBy,
                    wDept
				)
                SELECT  RowID,
                        wCode,
                        wName,
                        wRemark,
                        wSeqNo,
                        wStatus,
                        @sNow,
                        wUpdBy,
                        @sNow,
                        wUpdBy,
                        wDept
                FROM #vAllotmentGroup_DataSet;
            END;

            -- UPDATE
            -------------------------------------------------------
            IF @pActionType = 'U'
            BEGIN
                UPDATE  ag
                SET wCode   = tmp.wCode ,
                    wName   = tmp.wName ,
                    wRemark = tmp.wRemark ,
                    wSeqNo  = tmp.wSeqNo ,
                    wStatus = tmp.wStatus ,
                    wUpdBy  = tmp.wUpdBy ,
                    wUpdDt  = @sNow ,
                    wDept   = tmp.wDept
                FROM dbo.mAllotmentGroup ag
                INNER JOIN #vAllotmentGroup_DataSet tmp ON tmp.RowID = ag.RowID;
            END;

            -- DELETE
            -------------------------------------------------------
            IF @pActionType = 'D'
            BEGIN
                UPDATE  ag
                SET wStatus = 'T' ,
                    wUpdDt = @sNow,
                    ag.wUpdBy = tmp.wUpdBy
                FROM dbo.mAllotmentGroup ag
                INNER JOIN #vAllotmentGroup_DataSet tmp ON tmp.RowID = ag.RowID;                  		
            END;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;
            END;

            SET @pRoomAllotmentRID = (SELECT TOP(1) RowID FROM #vAllotmentGroup_DataSet)

			-- Return RowID affected
            IF @pReturnResult = 'Y'
                SELECT RowID FROM #vAllotmentGroup_DataSet;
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
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;

        IF OBJECT_ID('tempdb..#vAllotmentGroup_DataSet') IS NOT NULL
            DROP TABLE #vAllotmentGroup_DataSet
    END;
GO
