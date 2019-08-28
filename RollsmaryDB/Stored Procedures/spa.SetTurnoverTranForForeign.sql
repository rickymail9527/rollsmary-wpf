SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetTurnoverTranForForeign]
    @pXMLForeignTran    XML,
    @pForeignTranRid    BIGINT,
    @pForeignTranDtlRid BIGINT,
    @pMainCompNo        INT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sIsTurnoverTran    CHAR(1),
                @sSessionID         VARCHAR(50),
                @sCageDate          DATE,
                @sUpdBy             BIGINT,
                @sNow               DATETIME2(7) = GETDATE();

        IF @pXMLForeignTran IS NOT NULL
        BEGIN
            SET @sIsTurnoverTran = @pXMLForeignTran.value('(DataSet/Record/@wIsTurnoverTran)[1]',   'CHAR(1)');
            SET @sSessionID      = @pXMLForeignTran.value('(DataSet/Record/@wSessionID)[1]',        'VARCHAR(50)');
            SET @sCageDate       = @pXMLForeignTran.value('(DataSet/Record/@wTurnoverTranDt)[1]',   'Date');
            SET @sUpdBy          = @pXMLForeignTran.value('(DataSet/Record/@wUpdBy)[1]',            'BIGINT');
        END;

        SET @pForeignTranRid    = IIF(@pForeignTranRid <= 0, NULL, @pForeignTranRid);
        SET @pForeignTranDtlRid = IIF(@pForeignTranDtlRid <= 0, NULL, @pForeignTranDtlRid);
        SET @sIsTurnoverTran    = IIF(@sIsTurnoverTran = 'Y', 'Y', 'N');
        SET @sSessionID         = ISNULL(NULLIF(@sSessionID, ''), '');
        SET @sCageDate          = ISNULL(@sCageDate, @sNow);
        SET @sUpdBy             = ISNULL(@sUpdBy, 0);

        IF @pForeignTranRid IS NOT NULL AND @pForeignTranDtlRid IS NOT NULL
        BEGIN
            DECLARE @vXML XML;

            -- Insert/Update雙面轉碼記錄
            IF @sIsTurnoverTran = 'Y'
            BEGIN
                IF EXISTS (SELECT 1 FROM dbo.eForeignTranDtl ftd INNER JOIN dbo.eForeignTran ft ON ft.RowID = ftd.wForeignTranRID WHERE ft.RowID = @pForeignTranRid AND ftd.RowID = @pForeignTranDtlRid)
                BEGIN
                    SET @vXML = (
                        SELECT RowID               = ISNULL(tt.RowID, 0),
                               RefNo               = ISNULL(tt.RefNo, ft.wRefNo),
                               CompNo              = ftd.wCompNo,
                               CageCodeIn          = ftd.wCageCodeIn,
                               CageDate            = ISNULL(tt.CageDate, @sCageDate),
                               CageYear            = SUBSTRING(ftd.wPeriodCodeIn, 4, 4),
                               CageMonth           = SUBSTRING(ftd.wPeriodCodeIn, 8, 2),
                               AgentCodeIn         = ftd.wAgentCodeIn,
                               ForeignTranRid      = ft.RowID,
                               ForeignTranDtlRid   = ftd.RowID,
                               RouteSessionID      = ISNULL(@sSessionID, ''),
                               TotalAmt            = ISNULL(tt.TotalAmt, 0),
                               WinLossAmt          = ISNULL(tt.WinLossAmt, 0),
                               IsInstantSettlement = ISNULL(tt.IsInstantSettlement, 0),
                               CrtBy               = ISNULL(tt.CrtBy, @sUpdBy),
                               CrtDt               = ISNULL(tt.CrtDt, @sNow),
                               UpdBy               = @sUpdBy,
                               UpdDt               = @sNow,
                               RecordState         = IIF(tt.RowID > 0, 'U', 'I')
                        FROM dbo.eForeignTranDtl ftd
                        INNER JOIN dbo.eForeignTran ft ON ft.RowID = ftd.wForeignTranRID
                        LEFT JOIN SUNERP.dbo.TurnoverTran tt ON tt.ForeignTranRid = ft.RowID AND tt.ForeignTranDtlRid = ftd.RowID AND tt.[Status] = 'A'
                        WHERE ft.RowID = @pForeignTranRid 
                            AND ftd.RowID = @pForeignTranDtlRid
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );
                END;     
            END
            
            -- T掉雙面轉碼記錄
            IF @sIsTurnoverTran != 'Y'
            BEGIN
                SET @vXML = (
                    SELECT RowID        = RowID,
                           UpdBy        = @sUpdBy,
                           UpdDt        = @sNow,
                           RecordState  = 'D'
                    FROM SUNERP.dbo.TurnoverTran 
                    WHERE [Status] = 'A'
                        AND ForeignTranRid = @pForeignTranRid 
                        AND ForeignTranDtlRid = @pForeignTranDtlRid
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
            END;

            IF @vXML IS NOT NULL
            BEGIN
                DECLARE @sErrCode INT,
                        @sErrMsg  NVARCHAR(200);
                            
                EXEC SUNERP.spa.SetTurnoverTran @vXML, @pMainCompNo, 0, 'N', @sErrCode OUTPUT, @sErrMsg OUTPUT;
                    
                IF NULLIF(@sErrMsg, '') IS NOT NULL
                    RAISERROR(@sErrMsg, 16, 1);
            END
        END;
    END;
GO
