SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNCRM_GetEventCodeLst]
    @pStartDate     DATE = NULL,
    @pEndDate       DATE = NULL,
    @pLangCd        VARCHAR(10) = NULL
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sNow DATE = GETDATE();

        SET @pStartDate = ISNULL(@pStartDate, '0001-01-01');
        SET @pEndDate   = ISNULL(@pEndDate,   '9999-12-31');
        SET @pLangCd    = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        ;WITH tResult AS (
            SELECT
                RowID,
                wEventCode,
                wEventName = IIF(@pLangCd = 'en-GB', wEName, wCName),
                wStartDt = ISNULL(NULLIF(wStartDt, '0001-01-01'), @sNow),
                wEndDt = ISNULL(NULLIF(wEndDt, '0001-01-01'), @sNow),
                wStatus
            FROM CRM.dbo.mEventCode
        )

        SELECT
            RowID,
            wEventCode,
            wEventName
        FROM tResult
        WHERE wStatus = 'A'
            AND wStartDt <= wEndDt
            AND (wStartDt BETWEEN @pStartDate AND @pEndDate
               OR wEndDt BETWEEN @pStartDate AND @pEndDate
               OR @pStartDate BETWEEN wStartDt AND wEndDt
               OR @pEndDate BETWEEN wStartDt AND wEndDt);
    END
GO
