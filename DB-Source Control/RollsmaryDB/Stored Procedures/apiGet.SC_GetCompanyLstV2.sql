SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SC_GetCompanyLstV2]
    @pIPAddress     VARCHAR(50),
    @pLongitude     FLOAT,  -- 經度
    @pLatitude      FLOAT,   -- 緯度
    @pLangCd        VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;
        ----------------------------------------------------------
        -- dbml
        --DECLARE @vResult TABLE (
        --    RowID       BIGINT NOT NULL,
        --    wCompNo     INT NOT NULL,
        --    wName       NVARCHAR(200) NOT NULL,
        --    wSortSeq    INT NOT NULL,
        --    wMatchIP    CHAR(1) NOT NULL,
        --    wMatchGPS   CHAR(1) NOT NULL
        --);

        --SELECT * FROM @vResult;
        ----------------------------------------------------------

        SET @pLangCd    = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pIPAddress = NULLIF(@pIPAddress, '');

        DECLARE @vMathIPCompany TABLE(wCompNo INT PRIMARY KEY);

        DECLARE @vMathGPSCompany TABLE(wCompNo INT PRIMARY KEY);

        -- Match IP
        INSERT INTO @vMathIPCompany(wCompNo)
        SELECT DISTINCT wCompNo
        FROM dbo.mCompanyPublicIP
        WHERE wStatus = 'A'
            AND wSitePublicIP = @pIPAddress;

        -- 一個場館可以有多個服務範圍
        -- Match GPS
        INSERT INTO @vMathGPSCompany(wCompNo)
        SELECT DISTINCT wCompNo
        FROM dbo.mCompanyCoverage
        WHERE wStatus = 'A'
            AND dbo.fnGetDistance(@pLongitude, @pLatitude, wLongitude, wLatitude) <= wRadius;
            
        SELECT mc.RowID,
               mc.wCompNo,
               wName = IIF(@pLangCd = 'en-GB', wEName, wCName),
               mc.wSortSeq,
               wMatchIP  = IIF(vip.wCompNo IS NOT NULL, 'Y', 'N'),
               wMatchGPS = IIF(vgps.wCompNo IS NOT NULL, 'Y', 'N')
        FROM dbo.mCompany mc
        LEFT JOIN @vMathIPCompany vip ON vip.wCompNo = mc.wCompNo
        LEFT JOIN @vMathGPSCompany vgps ON vgps.wCompNo = mc.wCompNo
        WHERE wStatus = 'A'
            --AND (
            --    (@pIPAddress IS NULL AND @pLongitude IS NULL AND @pLatitude IS NULL)
            --    OR vip.wCompNo IS NOT NULL 
            --    OR vgps.wCompNo IS NOT NULL
            --);
    END;
GO
