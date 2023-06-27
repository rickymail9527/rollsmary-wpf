SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetTelRequest] ( @pXML XML,
                                        @pActionType CHAR(1), -- I/U/D
                                        @pMainCompNo INT,
                                        @pNonceToken VARCHAR(64),
                                        @pErrCode INT = 0 OUTPUT,
                                        @pErrMsg NVARCHAR(200) OUTPUT,
                                        @pReturnRID BIGINT OUTPUT )
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sThisTableName VARCHAR(50) = 'eTelRequest',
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
			wKey	VARCHAR(200),
			wAgentCodeIn VARCHAR(14),
			wReferrerProfileRid BIGINT,
			wType	VARCHAR(50),
			wTelExt_In	VARCHAR(10),
			wTelExt_Out	VARCHAR(10),
			wTelNo	VARCHAR(50),
			wHasIVR	CHAR(1),
			wDuration	INT,
			wStatus VARCHAR(20),
			wCrtDt	DATETIME2(7),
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

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID
                                @pMainCompNo,
                                @sThisTableName,
                                @sRowID OUTPUT;

                            UPDATE  #sDataSet
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;

                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;

                    INSERT  INTO dbo.eTelRequest
                            ( wKey,
							  wAgentCodeIn,
							  wReferrerProfileRid,
                              wType,
                              wTelExt_In,
							  wTelExt_Out,
                              wTelNo,
                              wHasIVR,
                              wDuration,
							  wStatus,
                              wCrtDt,
							  wUpdBy,
                              wUpdDt )
                    SELECT  ISNULL(wKey, ''),
							ISNULL(wAgentCodeIn, ''),
							ISNULL(wReferrerProfileRid, 0),
                            wType,
                            wTelExt_In,
							wTelExt_Out,
                            wTelNo,
                            wHasIVR,
                            wDuration,
							wStatus,
                            dbo.fnUTC8Now(),
							ISNULL(wUpdBy, 0),
                            dbo.fnUTC8Now()
                    FROM    #sDataSet;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  tr
                        SET     wKey = ISNULL(tmp.wKey, tr.wKey),
								wAgentCodeIn = ISNULL(tmp.wAgentCodeIn, tr.wAgentCodeIn),
								wReferrerProfileRid = ISNULL(tmp.wReferrerProfileRid, tr.wReferrerProfileRid),
                                wType = ISNULL(tmp.wType, tr.wType),
                                wTelExt_In = ISNULL(tmp.wTelExt_In, tr.wTelExt_In),
								wTelExt_Out = ISNULL(tmp.wTelExt_Out, tr.wTelExt_Out),
                                wTelNo = ISNULL(tmp.wTelNo, tr.wTelNo),
                                wHasIVR = ISNULL(tmp.wHasIVR, tr.wHasIVR),
                                wDuration = ISNULL(tmp.wDuration, tr.wDuration),
								wStatus =ISNULL(tmp.wStatus, tr.wStatus),
                                wCrtDt = tr.wCrtDt,
								wUpdBy = ISNULL(tmp.wUpdBy, 0),
                                wUpdDt = dbo.fnUTC8Now()
                        FROM    dbo.eTelRequest tr
                        INNER JOIN #sDataSet tmp
                        ON      tr.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.eTelRequest
                            WHERE   RowID IN ( SELECT   RowID
                                               FROM     #sDataSet );
                        END;

            SELECT TOP 1
                    @pReturnRID = RowID
            FROM    #sDataSet;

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
