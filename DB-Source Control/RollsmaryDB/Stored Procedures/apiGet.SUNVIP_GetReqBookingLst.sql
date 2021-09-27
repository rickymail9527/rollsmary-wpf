SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNVIP_GetReqBookingLst]
    @pXML   XML
AS  
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------------------
        --DECLARE @vResult TABLE ( wBookingType VARCHAR(30) NOT NULL, wValue XML NOT NULL );

        --SELECT * FROM @vResult;
        -------------------------------------------------

        DECLARE @vXML XML;

        DECLARE @pRequestStaff  BIGINT,
                @pBookingType   VARCHAR(30),
                @pStartDate     DATE,
                @pReqBookingRid BIGINT;

        SELECT  @pRequestStaff  = T.tmp.value('@wReqUserRid',       'BIGINT'),
                @pBookingType   = T.tmp.value('@wBookingType',      'VARCHAR(30)'),
                @pStartDate     = NULLIF(T.tmp.value('@wStartDate', 'VARCHAR(20)'), ''),
                @pReqBookingRid = T.tmp.value('@wReqBookingRid',    'BIGINT')
        FROM @pXML.nodes('Filter') T(tmp);

        SET @pReqBookingRid = IIF(@pReqBookingRid <= 0, NULL, @pReqBookingRid); -- 如果RowID > 0，其他Filter全部無效
        SET @pRequestStaff  = IIF(@pReqBookingRid IS NOT NULL, NULL, IIF(@pRequestStaff <= 0, NULL, @pRequestStaff));
        SET @pBookingType   = IIF(@pReqBookingRid IS NOT NULL, NULL, NULLIF(@pBookingType, ''));
        SET @pStartDate     = IIF(@pReqBookingRid IS NOT NULL, NULL, @pStartDate);

        CREATE TABLE #vResult ( wBookingType VARCHAR(30), wValue XML );

        -- 戶口級別
        ---------------------------------------------------------------------------------
        CREATE TABLE #vAccountType (
            wCode       VARCHAR(30) PRIMARY KEY,
            wTitle      NVARCHAR(50),
            wBackground CHAR(7),
            wForeground CHAR(7),
            wSeqNo      INT
        );
        INSERT INTO #vAccountType ( wCode, wTitle, wBackground, wForeground, wSeqNo )
        SELECT wCode, wTitle, wBackground, wForeground, wSeqNo FROM CRM.dbo.fnGetAgentAccountType('zh-TW');
        ---------------------------------------------------------------------------------

        -- 戶口類型
        ---------------------------------------------------------------------------------
        CREATE TABLE #vAgentType (
            wCode       VARCHAR(30) PRIMARY KEY,
            wTitle      NVARCHAR(50),
            wBackground CHAR(7),
            wForeground CHAR(7),
            wSeqNo      INT
        );
        INSERT INTO #vAgentType ( wCode, wTitle, wBackground, wForeground, wSeqNo )
        SELECT wCode, wTitle, wBackground, wForeground, wSeqNo FROM CRM.dbo.fnGetAgentType('zh-TW');
        ---------------------------------------------------------------------------------

        -- 戶口身份
        --------------------------------------------------------------------------------
        CREATE TABLE #vAgentIdentityType (
            wCode       VARCHAR(30) PRIMARY KEY,
            wTitle      NVARCHAR(50),
            wBgColor    CHAR(7),
            wFontColor  CHAR(7)
        );
        INSERT INTO #vAgentIdentityType(wCode, wTitle, wBgColor, wFontColor)
        SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentIdentityType('zh-TW');
        --------------------------------------------------------------------------------

        -- 部門
        ---------------------------------------------------------------------------------
        CREATE TABLE #vDeparment (
            wCode       VARCHAR(30) PRIMARY KEY,
            wCRMCode    VARCHAR(30),
            wName       NVARCHAR(50)
        )
        INSERT INTO #vDeparment (
            wCode,
            wCRMCode,
            wName
        )
        SELECT  wCode,
                wDeptCode_CRM,
                wCName
        FROM dbo.mDepartment WITH(NOLOCK)
        WHERE wUserLineGrp = '';
        ---------------------------------------------------------------------------------

        -- 需求狀態
        ---------------------------------------------------------------------------------
        CREATE TABLE #vReqBookingStatus (
            wCode   VARCHAR(30) PRIMARY KEY,
            wTitle  NVARCHAR(50)
        );
        INSERT INTO #vReqBookingStatus ( wCode, wTitle )
        SELECT  wCode, wTitle 
        FROM CRM.dbo.mLookUp WITH(NOLOCK) 
        WHERE wType = 'REQBOOKING_STATUS' AND wLangCd = 'zh-TW';
        ---------------------------------------------------------------------------------

        -- 酒店
        ---------------------------------------------------------------------------------
        SELECT wReqBookingRID = rb.RowID,
               ma.wAgentCodeIn
        INTO #vReqBookingHotel
        FROM CRM.dbo.eReqBooking rb WITH(NOLOCK)
        INNER JOIN CRM.dbo.eReqBookingHotel rbh WITH(NOLOCK) ON rbh.wReqBookingRid = rb.RowID
        INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = rb.wAgentCodeIn
        WHERE (@pReqBookingRid IS NOT NULL OR (rb.wStatus = 'A' AND rbh.wStatus = 'A'))
            AND ( @pRequestStaff IS NULL OR @pRequestStaff = rb.wReqUserRid )
            AND ( @pBookingType IS NULL OR @pBookingType = rb.wBookingType )
            AND ( @pStartDate IS NULL OR rbh.wCheckInDate >= @pStartDate OR rbh.wCheckOutDate > @pStartDate )
            AND ( @pReqBookingRid IS NULL OR @pReqBookingRid = rb.RowID );

        -- 戶口身份
        -----------------------------------------------------------------------
        CREATE TABLE #vAgentIdentity (
            wAgentCodeIn    VARCHAR(14) PRIMARY KEY,
            wShareLevel     INT,
            wAgentLevel     INT,
            wAgentType      VARCHAR(15),
            wDirectCredit   CHAR(1),
            wIsDownLevel    CHAR(1),
            wIsCapital      CHAR(1),
            wIsCredit       CHAR(1),
            wAgentIdentity  VARCHAR(20)
        );

        SET @vXML = ( SELECT wAgentCodeIn FROM #vReqBookingHotel GROUP BY wAgentCodeIn FOR XML RAW('Record'), ROOT('DataSet') );
        DELETE FROM #vAgentIdentity;
        INSERT INTO #vAgentIdentity EXEC spq.GetAgentIdentity @pXML = @vXML;

        CREATE TABLE #vAgentResult (
            wAgentCodeIn          VARCHAR(14) PRIMARY KEY,
            wAgentCode_Display    NVARCHAR(30),
            wAgentCName           NVARCHAR(50) ,
            wAgentNickName        NVARCHAR(50),
            wAgentLevelCd         VARCHAR(50),
            wAgentLevelName       NVARCHAR(50),
            wAgentLevelBgColor    VARCHAR(10),
            wAgentLevelFontColor  VARCHAR(10),
            wAgentTypeCd          VARCHAR(50),
            wAgentTypeName        NVARCHAR(50),
            wAgentTypeBgColor     VARCHAR(10),
            wAgentTypeFontColor   VARCHAR(10)
        );

        INSERT INTO #vAgentResult (
            wAgentCodeIn,
            wAgentCode_Display,
            wAgentCName,
            wAgentNickName,
            wAgentLevelCd,
            wAgentLevelName,
            wAgentLevelBgColor,
            wAgentLevelFontColor,
            wAgentTypeCd,
            wAgentTypeName,
            wAgentTypeBgColor,
            wAgentTypeFontColor
        ) 
        SELECT  wAgentCodeIn            = ma.wAgentCodeIn,
                wAgentCode_Display      = ma.wAgentCode_Display,
                wAgentCName             = ISNULL(ma.wCName, ''),
                wAgentNickName          = ISNULL(ma.wNickName, ''),
                wAgentLevelCd           = ISNULL(vat.wCode, ''),
                wAgentLevelName         = ISNULL(vat.wTitle, ''),
                wAgentLevelBgColor      = ISNULL(vat.wBackground, ''),
                wAgentLevelFontColor    = ISNULL(vat.wForeground, ''),
                wAgentTypeCd            = ISNULL(vai.wCode, ''),
                wAgentTypeName          = ISNULL(vai.wTitle, ''),
                wAgentTypeBgColor       = ISNULL(vai.wBackground, ''),
                wAgentTypeFontColor     = ISNULL(vai.wForeground, '')
        FROM (SELECT wAgentCodeIn FROM #vReqBookingHotel GROUP BY wAgentCodeIn) rbh
        INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = rbh.wAgentCodeIn
        LEFT JOIN #vAgentIdentity vair ON vair.wAgentCodeIn = ma.wAgentCodeIn
        LEFT JOIN #vAgentType vai ON vai.wCode = vair.wAgentIdentity
        LEFT JOIN #vAccountType vat ON vat.wCode = ma.wAccountType
        -----------------------------------------------------------------------
        
        SELECT  wReqBookingRID = rb.RowID,
                rb.wBookingType,
                wDeptReqRoomRID = rb.wRefRid,
                wDeptReqRoomNo = rb.wRefNo,
                ma.wAgentCodeIn,
                ma.wAgentCode_Display,
                ma.wAgentCName,
                ma.wAgentNickName,
                ma.wAgentLevelCd,
                ma.wAgentLevelName,
                ma.wAgentLevelFontColor,
                ma.wAgentLevelBgColor,
                ma.wAgentTypeCd,
                ma.wAgentTypeName,
                ma.wAgentTypeFontColor,
                ma.wAgentTypeBgColor,
                wHotelName = h.wName,
                rbh.wBigBedRoomQty,
                rbh.wTwinBedRoomQty,
                rbh.wSuiteRoom1Qty,
                rbh.wSuiteRoom2Qty,
                rbh.wSuiteRoom3Qty,
                wDayOfSet = DATEDIFF(DAY, rbh.wCheckInDate, rbh.wCheckOutDate),
                rbh.wCheckInDate,
                rbh.wCheckOutDate,
                rbh.wRemark,
                wFollowUserRid = ISNULL(rb.wFollowUserRid, 0),
                wFollowUserName = ISNULL(fol_u.wCName, ''),
                wFollowDeptCd = IIF(fol_dept.wCode IS NULL, '', IIF(fol_dept.wCRMCode = '', fol_dept.wCode, fol_dept.wCRMCode)),
                wFollowDeptName = ISNULL(fol_dept.wName, ''),
                wReqUserRid = ISNULL(rb.wReqUserRid, 0),
                wReqUserName = IIF(req_u.RowID IS NULL, '', CONCAT(req_u.wCName, ' | ', req_u.wUsrId)),
                rb.wReqStatus,
                wReqStatusName = ISNULL(rbs.wTitle, ''),
                wCrtDT = FORMAT(rb.wCrtDt, 'yyyy-MM-dd HH:mm:ss'),
                wUpdDT = FORMAT(rb.wUpdDt, 'yyyy-MM-dd HH:mm:ss')
        INTO #vReqBookingHotelResult
        FROM #vReqBookingHotel vrbh
        INNER JOIN CRM.dbo.eReqBooking rb WITH(NOLOCK) ON rb.RowID = vrbh.wReqBookingRID
        INNER JOIN CRM.dbo.eReqBookingHotel rbh WITH(NOLOCK) ON rbh.wReqBookingRid = rb.RowID
        INNER JOIN CRM.dbo.mHotel h WITH(NOLOCK) ON h.RowID = rbh.wHotelRid
        INNER JOIN #vAgentResult ma ON ma.wAgentCodeIn = rb.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mUsr fol_u WITH(NOLOCK) ON fol_u.RowID = rb.wFollowUserRid
        LEFT JOIN RollsMary.dbo.mUsr req_u WITH(NOLOCK) ON req_u.RowID = rb.wReqUserRid
        LEFT JOIN #vDeparment fol_dept ON fol_dept.wCode = rb.wFollowDeptCd
        LEFT JOIN #vReqBookingStatus rbs ON rbs.wCode = rb.wReqStatus;
        
        -- 戶口身份
        ---------------------------------------------------------------------------------
        CREATE TABLE #vAgentIdentityResult (
            wAgentCodeIn          VARCHAR(14),
            wDept                 NVARCHAR(50),
            wType                 VARCHAR(50),
            wTypeName             NVARCHAR(50),
            wBgColor              VARCHAR(10),
            wFontColor            VARCHAR(10)
        );

        INSERT INTO #vAgentIdentityResult(
            wAgentCodeIn,
            wDept,
            wType,
            wTypeName,
            wBgColor,
            wFontColor
        )
        SELECT  a.wAgentCodeIn,
                wDept       = ISNULL(NULLIF(md.wDeptCode_CRM, ''), md.wCode),
                wType       = mai.wType,
                wTypeName   = ISNULL(vait.wTitle, ''),
                wBgColor    = ISNULL(vait.wBgColor, ''),
                wFontColor  = ISNULL(vait.wFontColor, '')
        FROM dbo.mAgentIdentity mai
        INNER JOIN #vAgentResult a ON a.wAgentCodeIn= mai.wAgentCodeIn
        LEFT JOIN dbo.mDepartment md ON md.RowID = mai.wDeptRid
        LEFT JOIN #vAgentIdentityType vait ON vait.wCode = mai.wType
        WHERE mai.wValue = 'Y';
        ---------------------------------------------------------------------------------

        INSERT INTO #vResult (
            wBookingType,
            wValue
        )
        SELECT wBookingType,
               wValue
        FROM #vReqBookingHotelResult A
        OUTER APPLY ( SELECT wValue = ( 
            SELECT  A.*, 
                    (SELECT ai.wDept,
                            ai.wType,
                            ai.wTypeName,
                            ai.wBgColor,
                            ai.wFontColor 
                    FROM #vAgentIdentityResult ai 
                    WHERE ai.wAgentCodeIn = A.wAgentCodeIn
                    FOR XML RAW('AgentIdentity'), TYPE, ROOT('AgentIdentityLst')) 
            FOR XML RAW('Record')) 
        ) B;
        ---------------------------------------------------------------------------------

        SELECT * FROM #vResult;

        IF OBJECT_ID('tempdb..#vAccountType') IS NOT NULL
            DROP TABLE #vAccountType;

        IF OBJECT_ID('tempdb..#vAgentType') IS NOT NULL
            DROP TABLE #vAgentType;

        IF OBJECT_ID('tempdb..#vAgentIdentityType') IS NOT NULL
            DROP TABLE #vAgentIdentityType;

        IF OBJECT_ID('tempdb..#vDeparment') IS NOT NULL
            DROP TABLE #vDeparment;

        IF OBJECT_ID('tempdb..#vReqBookingStatus') IS NOT NULL
            DROP TABLE #vReqBookingStatus;

        IF OBJECT_ID('tempdb..#vAgentIdentity') IS NOT NULL
            DROP TABLE #vAgentIdentity;

        IF OBJECT_ID('tempdb..#vAgentResult') IS NOT NULL
            DROP TABLE #vAgentResult;

        IF OBJECT_ID('tempdb..#vAgentIdentityResult') IS NOT NULL
            DROP TABLE #vAgentIdentityResult;

        IF OBJECT_ID('tempdb..#vReqBookingHotel') IS NOT NULL
            DROP TABLE #vReqBookingHotel;

        IF OBJECT_ID('tempdb..#vReqBookingHotelResult') IS NOT NULL
            DROP TABLE #vReqBookingHotelResult;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
