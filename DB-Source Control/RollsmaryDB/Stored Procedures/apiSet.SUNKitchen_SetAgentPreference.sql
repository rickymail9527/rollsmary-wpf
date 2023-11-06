SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNKitchen_SetAgentPreference] 
    @pRelateTable   NVARCHAR(50),
    @pRelateRid     BIGINT,
    @pUpdBy         BIGINT,
    @pXMLPreference XML,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
        ----------------------------------------------------------------------
        --DECLARE @vResult TABLE(RowID BIGINT);

        --SELECT * FROM @vResult;
        ----------------------------------------------------------------------

        DECLARE @sNow DATETIME2(7) = GETDATE();

        SET @pRelateTable = NULLIF(@pRelateTable, '');
        SET @pRelateRid = IIF(@pRelateRid <= 0, NULL, @pRelateRid);
        SET @pUpdBy = ISNULL(IIF(@pUpdBy <= 0, NULL, @pUpdBy), 0);
        
        SET @pErrCode = 0;
        SET @pErrMsg = '';

        --DECLARE @vAgentPreference_DataSet TABLE(
        --    RowID           BIGINT, 
        --    wRefTable       VARCHAR(50), 
        --    wRefRid         BIGINT, 
        --    wPreferenceCd   VARCHAR(50), 
        --    wValue          NVARCHAR(1000), 
        --    wStatus         CHAR(1), 
        --    wCrtDt          DATETIME2(7), 
        --    wCrtBy          BIGINT, 
        --    wUpdDt          DATETIME2(7),
        --    wUpdBy          BIGINT, 
        --    RecordState     VARCHAR(1)
        --);

        DECLARE @vAgentPreference_DataSet TABLE(
            wPreferenceCd   VARCHAR(50), 
            wValue          NVARCHAR(1000)
        );

        IF @pXMLPreference IS NOT NULL
        BEGIN
            INSERT INTO @vAgentPreference_DataSet(wPreferenceCd, wValue )
            SELECT wPreferenceCd = T.tmp.value('@wPreferenceCd', 'VARCHAR(50)'), 
                   wValue        = T.tmp.value('@wValue', 'NVARCHAR(1000)')
            FROM @pXMLPreference.nodes('/DataSet/Record') T(tmp)
        END

        IF NULLIF(@pErrMsg, '') IS NULL AND @pRelateTable IS NULL
            SET @pErrMsg = N'relate type is null or empty.';

        IF NULLIF(@pErrMsg, '') IS NULL AND @pRelateTable NOT IN ('mAgent', 'mCustomer', 'mPerson')
            SET @pErrMsg = N'relate type is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND @pRelateRid IS NULL
            SET @pErrMsg = N'relate rowid is invalid.'

        IF NULLIF(@pErrMsg, '') IS NULL AND @pRelateTable = 'mAgent' AND NOT EXISTS ( SELECT 1 FROM RollsMary.dbo.mAgent WHERE wStatus = 'A' AND wType = 'AUTH' AND RowID = @pRelateRid)
            SET @pErrMsg = N'relate rowid is not exists.';

        IF NULLIF(@pErrMsg, '') IS NULL AND @pRelateTable = 'mCustomer' AND NOT EXISTS ( SELECT 1 FROM RollsMary.dbo.mCustomer WHERE wStatus = 'A' AND RowID = @pRelateRid)
            SET @pErrMsg = N'relate rowid is not exists.';

        IF NULLIF(@pErrMsg, '') IS NULL AND @pRelateTable = 'mPerson' AND NOT EXISTS ( SELECT 1 FROM CRM.dbo.mPerson WHERE wStatus = 'A' AND RowID = @pRelateRid)
            SET @pErrMsg = N'relate rowid is not exists.';

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS ( SELECT 1 FROM @vAgentPreference_DataSet ap LEFT JOIN dbo.mPreferenceOptions po ON po.wPreferenceCd = ap.wPreferenceCd WHERE po.RowID IS NULL)
            SET @pErrMsg = N'preferenceCd is invalid.';

        IF NULLIF(@pErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM @vAgentPreference_DataSet GROUP BY wPreferenceCd HAVING COUNT(1) > 1)
            SET @pErrMsg = N'duplicate preferenceCd.';

        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 50001;

        IF NULLIF(@pErrMsg, '') IS NULL
        BEGIN
            DECLARE @vXML XML;
            
            -- 食
            ------------------------------------------------------------------
            CREATE TABLE #vPreferenceOptionResult(
                RowID           BIGINT NOT NULL,
                wPreferenceCd   VARCHAR(50) NOT NULL, 
                wParentCd       VARCHAR(50) NOT NULL,
                wIsTextInput    CHAR(1) NOT NULL, 
                wAcceptMultiple CHAR(1) NOT NULL, 
                wIsOthers       CHAR(1) NOT NULL, 
                wCName          NVARCHAR(100) NOT NULL, 
                wEName          VARCHAR(100) NOT NULL, 
                wSeqNo          INT NOT NULL,
                wLevel          INT NOT NULL
            );
            INSERT INTO #vPreferenceOptionResult EXEC apiGet.SUNKitchen_GetPreferenceOptionLst;
            ------------------------------------------------------------------
           
            SET @vXML = (
                SELECT RowID         = ISNULL(ap.RowID, 0), 
                       wRefTable     = @pRelateTable, 
                       wRefRid       = @pRelateRid, 
                       wPreferenceCd = ISNULL(vp.wPreferenceCd, ap.wPreferenceCd), 
                       wValue        = ISNULL(vp.wValue, ap.wValue), 
                       wStatus       = 'A', 
                       wCrtDt        = IIF(ap.RowID IS NULL, @sNow, ap.wCrtDt), 
                       wCrtBy        = IIF(ap.RowID IS NULL, @pUpdBy, ap.wCrtBy), 
                       wUpdDt        = @sNow,
                       wUpdBy        = @pUpdBy, 
                       RecordState   = IIF(ap.RowID IS NULL, 'I', 'U')
                FROM (SELECT * FROM dbo.mAgentPreference WHERE wStatus = 'A' AND wRefTable = @pRelateTable AND wRefRid = @pRelateRid)  ap
                FULL JOIN @vAgentPreference_DataSet vp ON vp.wPreferenceCd = ap.wPreferenceCd
                INNER JOIN #vPreferenceOptionResult por ON por.wPreferenceCd = ap.wPreferenceCd OR por.wPreferenceCd = vp.wPreferenceCd
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            EXEC [spa].[SetAgentPreference] @vXML, 0, 0, NULL, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT
        END;

        IF OBJECT_ID('tempdb..#vPreferenceOptionResult') IS NOT NULL
            DROP TABLE #vPreferenceOptionResult;
    END;
GO
