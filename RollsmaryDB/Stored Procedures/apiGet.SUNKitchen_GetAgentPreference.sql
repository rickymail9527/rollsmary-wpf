SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNKitchen_GetAgentPreference]
    @pRefTable  VARCHAR(50),
    @pRefRid    BIGINT,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS 
    BEGIN
        SET NOCOUNT ON;

        SET @pRefTable = NULLIF(@pRefTable, '');
        SET @pRefRid = IIF(@pRefRid <= 0, NULL, @pRefRid);

        SET @pErrCode = 0;
        SET @pErrMsg = '';

        IF NULLIF(@pErrMsg, '') IS NULL AND @pRefTable IS NULL
            SET @pErrMsg = N'relate type is null or empty.';

        IF NULLIF(@pErrMsg, '') IS NULL AND @pRefTable NOT IN ('mAgent', 'mCustomer', 'mPerson')
            SET @pErrMsg = N'relate type is invalid.'

        IF NULLIF(@pErrMsg, '') IS NULL AND @pRefRid IS NULL
            SET @pErrMsg = N'relate rowis is invalid.';

        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 5000;

        IF NULLIF(@pErrMsg, '') IS NULL
        BEGIN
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

            SELECT ap.wPreferenceCd, 
                   ap.wValue 
            FROM dbo.mAgentPreference ap
            INNER JOIN #vPreferenceOptionResult por ON por.wPreferenceCd = ap.wPreferenceCd
            WHERE ap.wStatus = 'A'
                AND ap.wRefTable = @pRefTable
                AND ap.wRefRid = @pRefRid
                AND NULLIF(ap.wValue, '') IS NOT NULL;
        END;

        IF OBJECT_ID('tempdb..#vPreferenceOptionResult') IS NOT NULL
            DROP TABLE #vPreferenceOptionResult;
    END

GO
