SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustWinLossDtl]
    (
      @pXML XML ,
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sThisTableName VARCHAR(50) = 'eCustWinLossDtl' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT ,
            @sLoopStart INT = 1 ,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now()
        DECLARE @sReturnRowID TABLE ( RowID BIGINT )

        SET @sBeginTranCount = @@trancount;

        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCustWinLossDtl
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sCWLDDataSet
        FROM    OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCustWinLossTranRID BIGINT,
			wTableCodeIn VARCHAR(14),
			wSeatID INT,
			wCapital NUMERIC,
			wWinLoss NUMERIC,
			wRolling NUMERIC,
			wUpdBy BIGINT,
			wUpdDt DATETIME2,
			RecordState VARCHAR(1)
			)

	-- Get param from select dbo.fnGetAllFieldNameInTable('eCustWinLossDtl','','Y','N','N','')
	-- better don't put everything within try, for example
	-- getting mSysTable value
        BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN
                END

            SET @sLoopStart = 1

            WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                     FROM   #sCWLDDataSet
                                   ) )
                BEGIN
                    IF ( SELECT RecordState
                         FROM   #sCWLDDataSet
                         WHERE  wRowNum = @sLoopStart
                       ) = 'I'
                        BEGIN
				--EXEC spa.GetRowId @pMainCompNo,
				--	@sThisTableName,
				--	@sRowID OUTPUT

                            INSERT  INTO dbo.eCustWinLossDtl
                                    ( --RowID - this column value is auto-generated
                                      wCustWinLossTranRID ,
                                      wTableCodeIn ,
                                      wSeatID ,
                                      wCapital ,
                                      wWinLoss ,
                                      wRolling ,
                                      wUpdBy ,
                                      wUpdDt
					                )
                                    SELECT --@sRowID,
                                            wCustWinLossTranRID ,
                                            wTableCodeIn ,
                                            wSeatID ,
                                            wCapital ,
                                            wWinLoss ,
                                            wRolling ,
                                            wUpdBy ,
                                            @sUpdDt
                                    FROM    #sCWLDDataSet
                                    WHERE   wRowNum = @sLoopStart
                        END
                    ELSE
                        IF ( SELECT RecordState
                             FROM   #sCWLDDataSet
                             WHERE  wRowNum = @sLoopStart
                           ) = 'U'
                            BEGIN
				-- Comment field(s) not allow to update
				-- For exmaple Here, wCashChip & wNNChip is not allowed to update
                                UPDATE  cwl
                                SET     -- Can use select dbo.fnGetAllFieldNameInTable('eCustWinLossDtl','','N','N','Y','tmp') to get below string
					--RowID = tmp.RowID,
                                        wCustWinLossTranRID = tmp.wCustWinLossTranRID ,
                                        wTableCodeIn = tmp.wTableCodeIn ,
                                        wSeatID = tmp.wSeatID ,
                                        wCapital = tmp.wCapital ,
                                        wWinLoss = tmp.wWinLoss ,
                                        wRolling = tmp.wRolling ,
                                        wUpdBy = tmp.wUpdBy ,
                                        wUpdDt = @sUpdDt
                                FROM    [dbo].[eCustWinLossDtl] cwl
                                        INNER JOIN #sCWLDDataSet tmp ON tmp.wRowNum = @sLoopStart
                                                              AND cwl.RowID = tmp.RowID
                            END
                        ELSE
                            IF ( SELECT RecordState
                                 FROM   #sCWLDDataSet
                                 WHERE  wRowNum = @sLoopStart
                               ) = 'D'
                                BEGIN
                                    DELETE  cwl
                                    FROM    [dbo].[eCustWinLossDtl] cwl
                                            INNER JOIN #sCWLDDataSet tmp ON tmp.wRowNum = @sLoopStart
                                                              AND cwl.RowID = tmp.RowID
                                END

                    SET @sLoopStart = @sLoopStart + 1
                END

		-- Return RowID affected
            --SELECT  RowID = RowID
            --FROM    #sCWLDDataSet

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT
                END
        END TRY

        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000)

            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID)

            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END

            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
			-- transaction created within this sp
                    ROLLBACK;
                END

		-- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        END CATCH

        EXEC sp_xml_removedocument @sDocHandle
        IF OBJECT_ID('tempdb..#sCWLDDataSet') IS NOT NULL
            DROP TABLE #sCWLDDataSet
    END

GO
