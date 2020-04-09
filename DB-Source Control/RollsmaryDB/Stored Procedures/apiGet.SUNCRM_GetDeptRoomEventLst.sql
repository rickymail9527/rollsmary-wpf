SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNCRM_GetDeptRoomEventLst]
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sIncludeTerminate  CHAR(1),
                @sNow               DATE;

        SET @sIncludeTerminate = ISNULL(NULLIF(@sIncludeTerminate, ''), 'N');
        SET @sNow = ISNULL(@sNow, CAST(GETDATE() AS DATE));

        SELECT  RowID = 0,
                wName = N'一般',
                wCode = 'General',
                wStartDate = CONVERT(DATE, '2019-01-01'), 
                wEndDate   = CONVERT(DATE, '2099-12-31'),    
                wBookingStartDate = CONVERT(DATE, '2019-01-01'),
                wBookingEndDate   = CONVERT(DATE, '2099-12-31')
        UNION
        SELECT
            RowID,
            wName,
            wCode,
            wStartDate, 
            wEndDate,    
            wBookingStartDate,
            wBookingEndDate
        FROM CRM.dbo.mEvent
        WHERE wStatus = 'A'
            --AND (@sIncludeTerminate = 'Y' OR (wEndDate >= @sNow));
            -- 2019-01-03：OP#24603，result 改為看目前call API 的時間是否在 SunPeople放開時段內
            AND @sNow BETWEEN wSunCRMStartDate AND wSunCRMEndDate;
    END;
GO
