SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetHotel_Master]
    @pName          NVARCHAR(100) ,
    @pEName         NVARCHAR(100) ,
    @pRegion        VARCHAR(20) ,
    @pDistrictCd    VARCHAR(30) ,
    @pIsBase        CHAR(1) ,
    @pCode          VARCHAR(20) ,
    @pCurrCode      VARCHAR(6) ,
    @pStatus        CHAR(1) ,
    @pSort          VARCHAR(200) ,
    @pLangCd        VARCHAR(10) ,
    @pPageSize      INT ,
    @pPageNum       INT
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pName          = NULLIF(@pName, '');
        SET @pEName         = NULLIF(@pEName, '');
        SET @pRegion        = NULLIF(@pRegion, '');
        SET @pDistrictCd    = NULLIF(@pDistrictCd, '');
        SET @pIsBase        = NULLIF(@pIsBase, ' ');
        SET @pCode          = NULLIF(@pCode, '');
        SET @pCurrCode      = NULLIF(@pCurrCode, '');
        SET @pStatus        = NULLIF(@pStatus, ' ');
        SET @pSort          = CASE WHEN ISNULL(@pSort, '') = '' THEN '||' ELSE @pSort END;
        SET @pLangCd        = ISNULL(ISNULL(@pLangCd, ''), 'zh-TW');
        SET @pPageSize      = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 9999);
        SET @pPageNum       = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);
	
        ;WITH tResult AS (
            SELECT  h.RowID ,
                    wHotelCode = h.wCode ,
                    h.wName ,
                    wDisplayName = CASE WHEN @pLangCd = 'en-gb' THEN ( CASE WHEN LEN(h.wEname) > 0 THEN h.wEname ELSE h.wName END )
                                        WHEN @pLangCd = 'zh-TW' THEN h.wName
                                        WHEN @pLangCd = 'ja-JP' THEN ( CASE WHEN LEN(h.wJname) > 0 THEN h.wJname ELSE h.wName END )
                                        WHEN @pLangCd = 'th-TH' THEN ( CASE WHEN LEN(h.wThname) > 0 THEN h.wJname ELSE h.wName END )
                                        WHEN @pLangCd = 'ko-KR' THEN ( CASE WHEN LEN(h.wKname) > 0 THEN h.wKname ELSE h.wName END )
                                        ELSE h.wName END ,
                    wHotelEname = h.wEname ,
                    h.wJname ,
                    h.wThname ,
                    h.wKname ,
                    h.wRegion AS wLocation ,
                    h.wDistrictCd ,
                    h.wCurrCode ,
                    h.wIsBase ,
                    h.wAddress ,
                    h.wRemark ,
                    h.wSmsRemark AS wSMSRemark ,
                    h.wSeqNo ,
                    h.wGetKeyMethod,
                    h.wIsSunTrip,
                    h.wDebitServiceCounter,
                    h.wHasWIFI,
                    h.wNeedEntrancePaper,
                    h.wEntrancePaperTips,
                    h.wRoomServiceDesc,
                    h.wHotelDesktopDesc,
                    h.wNeedPassengerName,
                    h.wNeedPassengerID,
                    h.wNeedPassengerBirthday,
                    h.wNeedUploadID,
                    h.wUploadIDType,
                    h.wRoomQtyOfPerID,
                    h.wStatus ,
                    h.wCrtDt ,
                    h.wCrtBy ,
                    h.wUpdDt ,
                    h.wUpdBy ,
                    wUpdByCName = CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END ,
                    wCreatedByCName = CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END
            FROM dbo.mHotel h
            LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = h.wUpdBy
            LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = h.wCrtBy
            WHERE ( @pName IS NULL
                    OR h.wName LIKE '%' + @pName + '%'
                    OR h.wJname LIKE '%' + @pName + '%'
                    OR h.wThname LIKE '%' + @pName + '%'
                    OR h.wKname LIKE '%' + @pName + '%'
                )
                AND ( @pEName IS NULL OR h.wEname LIKE '%' + @pEName + '%' )
                AND ( @pRegion IS NULL OR @pRegion = h.wRegion )
                AND ( @pDistrictCd IS NULL OR @pDistrictCd = h.wDistrictCd )
                AND ( @pIsBase IS NULL OR @pIsBase = h.wIsBase )
                AND ( @pCode IS NULL OR @pCode = h.wCode )
                AND ( @pStatus IS NULL OR @pStatus = h.wStatus )
        ),
        tCount AS ( 
            SELECT wRecordCount = COUNT(1) FROM tResult
        )

        SELECT  tResult.* ,
                wRecordCount
        FROM    tResult ,
                tCount
        ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCrtDt END DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION(RECOMPILE);
    END;
GO
