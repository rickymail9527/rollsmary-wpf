SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDeptRoomRequestHotelLst]
    @pDeptCd    VARCHAR(20),
    @pRegionCd  VARCHAR(20),
    @pHotelType VARCHAR(10),
    @pDate      DATE,
    @pLangCd    VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sWeekDay INT;

        SET @pDeptCd    = NULLIF(@pDeptCd, '');
        SET @pRegionCd  = NULLIF(@pRegionCd, '');
        SET @pHotelType = NULLIF(@pHotelType, ''); -- NULL: 全部酒店  HA：有設房額  NA：沒設房額  LH：本館  EH：外館
        SET @pDate      = ISNULL(@pDate, CONVERT(DATE, dbo.fnUTC8Now()));
        SET @sWeekDay   = DATEPART(DW, @pDate);
        SET @pLangCd    = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        CREATE TABLE #vAllotmentHotel(wHotelRid BIGINT PRIMARY KEY);

        -- 部門、日期有設置房額的酒店（值為0等於沒設置有房額）
        INSERT INTO #vAllotmentHotel(wHotelRid)
        SELECT ah.wHotelRid
        FROM dbo.eAllotmentHotel AS ah
        INNER JOIN dbo.eAllotmentHotelDtl AS ahd ON ahd.wAllotmentHotelRid = ah.RowID
        INNER JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ahd.wAllotmentGroupRid AND ag.wDept = @pDeptCd AND ag.wStatus = 'A'
        WHERE ah.wStatus = 'A'
            AND (ah.wStartDate <= @pDate AND (ah.wEndDate IS NULL OR @pDate <= ah.wEndDate))
        GROUP BY ah.wHotelRid
        HAVING (CASE @sWeekDay
                    WHEN 1 THEN SUM(ahd.wSunQty)
                    WHEN 2 THEN SUM(ahd.wMonQty)
                    WHEN 3 THEN SUM(ahd.wTueQty)
                    WHEN 4 THEN SUM(ahd.wWedQty)
                    WHEN 5 THEN SUM(ahd.wThuQty)
                    WHEN 6 THEN SUM(ahd.wFriQty)
                    WHEN 7 THEN SUM(ahd.wSatQty)
                    ELSE 0 END
                ) > 0
        OPTION(RECOMPILE);

        SELECT  h.RowID ,
                h.wCode ,
                h.wName ,
                wDisplayName = CASE @pLangCd WHEN 'en-gb' THEN ISNULL(NULLIF(h.wEname, ''), h.wName)
                                             WHEN 'zh-TW' THEN h.wName
                                             WHEN 'ja-JP' THEN ISNULL(NULLIF(h.wJname, ''), h.wName)
                                             WHEN 'th-TH' THEN ISNULL(NULLIF(h.wThname, ''), h.wName)
                                             WHEN 'ko-KR' THEN ISNULL(NULLIF(h.wKname, ''), h.wName)
                                             ELSE h.wName END,
                h.wEname ,
                h.wJname ,
                h.wThname ,
                h.wKname ,
                h.wRegion,
                h.wCurrCode ,
                h.wIsBase , -- 1:本館  0: 外館
                h.wAddress ,
                h.wStatus ,
                wIsAgentHotel = IIF(ah.wHotelRid IS NULL, 0, 1) -- 0：無房額  1：有房額
        FROM dbo.mHotel AS h
        LEFT JOIN #vAllotmentHotel AS ah ON ah.wHotelRid = h.RowID
        WHERE h.wStatus = 'A'
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pHotelType IS NULL
                OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
                OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
                OR (@pHotelType = 'LH' AND h.wIsBase = '1')
                OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            )
        OPTION(RECOMPILE);

        IF OBJECT_ID('tempdb..#vAllotmentHotel') IS NOT NULL
            DROP TABLE #vAllotmentHotel;
    END;
GO
