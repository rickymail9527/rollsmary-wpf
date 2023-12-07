SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetIVRSuccess] ( @pXML XML,
                                        @pActionType CHAR(1), -- I/U/D
                                        @pMainCompNo INT,
                                        @pNonceToken VARCHAR(64),
                                        @pErrCode INT = 0 OUTPUT,
                                        @pErrMsg NVARCHAR(200) OUTPUT )
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sThisTableName VARCHAR(50) = 'eIVRSuccess',
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT;

        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
		--SELECT * FROM @sReturnRowID; RETURN;

        SET @sBeginTranCount = @@trancount;

        SELECT  @pErrCode = 0,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument
            @sDocHandle OUTPUT,
            @pXML;

        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                *
        INTO    #sDataSet
        FROM    OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID	BIGINT,
			wAgentCodeIn VARCHAR(14),
			wUpdBy	BIGINT,
			wUpdDt	DATETIME2(7)	
			);

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF @pActionType = 'I'
                BEGIN
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet;

                    INSERT  INTO dbo.eIVRSuccess
                            ( wAgentCodeIn,
							  wUpdBy,
                              wUpdDt )
                    SELECT  ISNULL(wAgentCodeIn, ''),
							ISNULL(wUpdBy, 0),
                            dbo.fnUTC8Now()
                    FROM    #sDataSet;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  ivr
                        SET     wAgentCodeIn = ISNULL(tmp.wAgentCodeIn, ivr.wAgentCodeIn),
								wUpdBy = ISNULL(tmp.wUpdBy, 0),
                                wUpdDt = dbo.fnUTC8Now()
                        FROM    dbo.eIVRSuccess ivr
                        INNER JOIN #sDataSet tmp
                        ON      ivr.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.eIVRSuccess
                            WHERE   RowID IN ( SELECT   RowID
                                               FROM     #sDataSet );
                        END;

            SELECT  RowID = RowID
            FROM    #sDataSet;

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

            SELECT  @sErrorNum = ERROR_NUMBER(),
                    @sCatchErrorMessage = ERROR_MESSAGE(),
                    @xstate = XACT_STATE(),
                    @sProcedureName = OBJECT_NAME(@@PROCID);

            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;

            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1 )
                BEGIN
			-- transaction created within this sp
                    ROLLBACK;
                END;

		-- Write Log
            EXEC spa.WriteErrorLog
                @pMainCompNo,
                @pMainCompNo,
                @sProcedureName,
                @pErrMsg,
                @sRtnCodeLog OUTPUT,
                @sErrMessageLog OUTPUT;
        END CATCH;

        EXEC sp_xml_removedocument
            @sDocHandle;
    END;
GO
