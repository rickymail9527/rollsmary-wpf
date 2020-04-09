SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetLoginInfo]
(
/*
		exec spqGetLoginInfo -1, '', -1, '', ''
		exec dbo.spqGetLoginInfo 33, '1000000001', 33, '1000000001', ''
		exec dbo.spqGetLoginInfo 19, '1900000001', 19, '1900000001','R'
		exec dbo.spqGetLoginInfo 10, '1000000001', 10, '1000000001', '', '01/10/2013', '2'
		exec dbo.spqGetLoginInfo 31, '1000000001', 31, '1000000001', ''
	*/
/* 
		eCompShift - still use lineGrp empty
		Othe use @pLineGrp to get date (eg. mCompanyLineGrp)
		will use lineGrp later for different linegrp get their own eCompShift 
	*/
@pCompMainNo INT,
@pCageMainCodeIn VARCHAR(14),
@pCompNo INT,
@pCageCodeIn varchar(14),
@pLineGrp NVARCHAR(10),
@pAdj_Date DATETIME = NULL,
@pAdj_Shift VARCHAR(1) = NULL,
@pUsrRid BIGINT = 0
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE
    @rCompMainNo INT = 0,
    @rCompMainCName NVARCHAR(30) = '' ,
    @rCompMainEName NVARCHAR(40) = '' ,
    @rCompMainShortName NVARCHAR(10) = '' ,
    @rCageMainCodeIn VARCHAR(14) = '' ,
    @rCageMainCode NVARCHAR(10) = '' ,
    @rCageMainCName NVARCHAR(30) = '' ,
    @rCageMainEName NVARCHAR(40) = '' ,
    @rCompNo INT = 0,
    @rCompCName NVARCHAR(30) = '' ,
    @rCompEName NVARCHAR(40) = '',
    @rCompShortName NVARCHAR(10) = '' ,
    @rCageCodeIn varchar(14) = '' ,
    @rCageCode NVARCHAR(10) = '' ,
    @rCageCName NVARCHAR(30) = '' ,
    @rCageEName NVARCHAR(40) = '',
    @rLocation	VARCHAR(50) = 'macau',
    @rLocationName	NVARCHAR(30) = N'澳門',
    @rCurrCode varchar(3) = 'HKD',
    @rCurrCName NVARCHAR(20) = '' ,
    @rCurrEName NVARCHAR(20) = '' ,
    @rCageCount INT = 0,
    @rCurrCount INT = 0,
    @rUserRid BIGINT = 0, -- get at program
    @rUserId VARCHAR(15) = '' , -- get at program
    @rUserLineGrp VARCHAR(10) = '' , -- get at program
    @rRoleCd VARCHAR(15) = '', -- get at program   
    @rUsrSysLang VARCHAR(20) = '', -- get at program   
    @rInputDate DATETIME,
    @rInputShift VARCHAR(1) = '',
    @rDateStartTime DATETIME,
    @rDateEndTime DATETIME,
    @rCounter VARCHAR(2) = '1', -- default
    @rPeriodCodeIn VARCHAR(14) = '' ,
    @rYearMth varchar(6) = '',
    @rLoginDateTime DATETIME,
    @rNeedCounter NVARCHAR(1) = '' ,
    @rPrintRow_Roll INT = 0,
    @rPrintRow_Exp INT = 0,
    @rNeedSync VARCHAR(1) = 'N',
    @rMainOnline VARCHAR(1) = 'Y',
    @rSyncNormal VARCHAR(1) = 'Y',
    @rPlaceDate DATETIME,
    @rRollVer NVARCHAR(10) = '' ,
    @rDataMode NVARCHAR(10) = 'L',
    @rPrinterChipI NVARCHAR(100) = '',
    @rPrinterChipB NVARCHAR(100) = '' ,
    @rPrinterRolling NVARCHAR(100) = '' ,
    @rPrinterIOU NVARCHAR(100) = '',
    @rPrinterReport NVARCHAR(100) = '',
    @rPrinterExp NVARCHAR(100) = '',
    @rLastMthEndYearMth varchar(6) = '',
    @rProgramVersion NVARCHAR(20),
    @rProgramTitle NVARCHAR(50),
    @rGroupMessage NVARCHAR(900) = '',
    @rCompMessage NVARCHAR(900) = '',
    @rLineGrpCompCName NVARCHAR(40),
	@rLineGrpCompEName NVARCHAR(40),
    @rCompLocation VARCHAR(50),
    @rCompLocationCode VARCHAR(5),
    @rCompLocationGrp varchar(15),
    @rNotForRolling VARCHAR(1),
    @rExtLineGrp NVARCHAR(200),
    @rPwdExpiryDays INT = 0,
    @rACExpiryDays INT = 0,
    @rSHRDeptHiddenModeOn VARCHAR(1),
    @rIsOverseaLocation VARCHAR(1),
    @rRemoteRollingCount INT = 0,
    @rUTCZone SMALLINT = 0,
	@rTimeZoneId NVARCHAR(50),
    @rCurrCodeAvailable VARCHAR(50),
	@rChipCodeAvailable VARCHAR(50),
	@rAccessCode VARCHAR(20),
	@rTelbCompNo AS varchar(50)

    ----------------------------------------------------------------------------------------------------------------------
    DECLARE @sCompMainNo INT, @sCageMainCodeIn NVARCHAR(14), @sCompNo INT, @sCageCodeIn varchar(14), @sNeedCounter VARCHAR(1)
    DECLARE @sNeedSync VARCHAR(1), @sPlaceDate DATETIME, @sDept VARCHAR(15)
    DECLARE @sMainLineGrp NVARCHAR(10)
    -- Get Default Company Setting
    SET @sCompMainNo = @pCompMainNo
    SET @sCageMainCodeIn = @pCageMainCodeIn
    SET @sCompNo = @pCompNo
    SET @sCageCodeIn = @pCageCodeIn
    SET @sNeedCounter = 'N';
    SET @sMainLineGrp = '';
    SET @sDept = '';
    SET @rUsrSysLang = 'zh-TW';
    --
    SELECT
           @rUserRid = u.RowID,
           @rUserId = u.wUsrId,
           @rUserLineGrp = u.wLineGrp,
           @rRoleCd = u.wRoleCd,
           -- get at program   
           @rUsrSysLang = ISNULL(u.wSysLang, 'zh-TW'),
           -- get at program   
           @sDept = u.wDept
    FROM mUsr u
    WHERE
    u.RowID = @pUsrRid

    IF (@pCompMainNo = -1)
        BEGIN
            SELECT
                   @sCompMainNo = COMPNO,
                   @sCageMainCodeIn = CAGECODEIN,
                   @sNeedCounter = COUNTER_NEED
            FROM (
                 SELECT
                        wItemCode,
                        wValue
                 FROM mSysTable
                 WHERE wType = 'SYS') AS p
            PIVOT
            ( MAX(wValue) FOR wItemCode IN (
                              COMPNO,
                              CAGECODEIN,
                              COUNTER_NEED )) AS pvt

            SET @sCompNo = @sCompMainNo
            SET @sCageCodeIn = @sCageMainCodeIn
        END
    -- Add Blank Record
    SELECT
           @rLoginDateTime = GETDATE(),
           @rNeedCounter = @sNeedCounter,
           @rProgramVersion = ''
    -- Get Comp Main Info
    SELECT
           @rCompMainNo = @sCompMainNo,
           @rCageMainCodeIn = @sCageMainCodeIn,
           @rCompMainCName = c.wCName,
           @rCompMainEName = c.wEName,
           @rCompMainShortName = c.wShortName,
           @rCageMainCode = cg.wCageCode,
           @rCageMainCName = (CASE WHEN c.wCageCount = 1 THEN '' ELSE cg.wCName END),
           @rCageMainEName = (CASE WHEN c.wCageCount = 1 THEN '' ELSE cg.wEName END),
		   @rTimeZoneId = c.wTimeZoneId
    FROM
           mCompany c
           LEFT JOIN mCage cg
           ON cg.wCompNo = c.wCompNo
          AND cg.wCageCodeIn = @sCageMainCodeIn
    WHERE c.wCompNo = @sCompMainNo;
    -- Get Comp Info
    SELECT
           @rCompNo = @sCompNo,
           @rCageCodeIn = @sCageCodeIn,
           @rCompCName = c.wCName,
           @rCompEName = c.wEName,
           @rCompShortName = c.wShortName,
           @rCageCode = cg.wCageCode,
           @rCageCName = (CASE WHEN c.wCageCount = 1 THEN '' ELSE cg.wCName END),
           @rCageEName = (CASE WHEN c.wCageCount = 1 THEN '' ELSE cg.wEName END),
           @rCurrCode = c.wCurrCode,
           @rCurrCodeAvailable = c.wCurrCodeAvailable,
		   @rChipCodeAvailable = (
									SELECT TOP 1 stuff((
												SELECT ',' + t2.wChipCode
												FROM mChip t2
												WHERE t1.wCompNo = t2.wCompNo
												FOR XML path('')
												), 1, 1, '') AS wChipCodeAvailable
									FROM mChip t1
									WHERE t1.wCompNo = @sCompNo
									AND t1.wStatus = 'A'
									GROUP BY wCompNo
									),
           @rCurrCName = y.wCName,
           @rCurrEName = y.wEName,
           @rLocation = c.wLocation,
           @rLocationName = ml.wTitle,
           @rCageCount = (SELECT
                                 ISNULL(COUNT(*), 0)
                          FROM mCage
                          WHERE wCompNo = c.wCompNo),
           @rCurrCount = (SELECT
                                 ISNULL(COUNT(*), 0)
                          FROM mCurrency),
           @rCompLocation = c.wLocation,
           @rCompLocationCode = c.wLocationCode,
           @rCompLocationGrp = c.wLocationGrp,
           @rNotForRolling = (CASE WHEN c.wNotForRolling = 0 THEN 'N' ELSE 'Y' END),
           @rIsOverseaLocation = dbo.fnIsOverseaLocation(c.wCompNo, '')
    FROM
           mCompany c
           LEFT JOIN mCurrency y
           ON y.wCurrCode = c.wCurrCode
           LEFT JOIN mCage cg
           ON cg.wCompNo = c.wCompNo
          AND cg.wCageCodeIn = @sCageCodeIn
           LEFT JOIN mLookUp AS ml
           ON c.wLocation = ml.wCode
          AND ml.wType = 'COUNTRY'
    WHERE c.wCompNo = @sCompNo;
    -- Get Date and Shift
    IF (@pAdj_Date IS NULL
    AND @pAdj_Shift IS NULL)
        BEGIN
            SELECT
                   @rInputDate = e.wDate,
                   @rInputShift = e.wShift,
                   @rPeriodCodeIn = p.wPeriodCodeIn,
                   @rYearMth = p.wYear + p.wMonth
            FROM
                   (SELECT TOP 1
                           wCompNo,
                           wDate,
                           wShift,
                           wLineGrp
                    FROM eCompShift
                    WHERE wCompNo = @sCompNo
                      AND wCageCodeIn = @sCageCodeIn
                      AND wLineGrp = @sMainLineGrp
                    ORDER BY
                             wDate DESC, wShift DESC) e
                   LEFT JOIN mSettlePeriod p
                   ON p.wCompNo = e.wCompNo
                  AND e.wDate BETWEEN p.wStartDate AND p.wEndDate
        END
    ELSE
        BEGIN
            SELECT
                   @rInputDate = @pAdj_Date,
                   @rInputShift = @pAdj_Shift
            SELECT
                   @rPeriodCodeIn = wPeriodCodeIn,
                   @rYearMth = wYear + wMonth
            FROM mSettlePeriod
            WHERE wCompNo = @sCompNo
              AND @pAdj_Date BETWEEN wStartDate AND wEndDate
        END
    ---	
    SELECT
           @rDateStartTime = e.wStartDateTime,
           @rDateEndTime = DATEADD(s, -1, DATEADD(hh, 24, e.wStartDateTime))
    FROM eCompShift e
    WHERE e.wCompNo = @sCompNo
      AND e.wDate = @rInputDate
      AND e.wShift = 1
      AND e.wLineGrp = @sMainLineGrp

    -- Get Place Date (場面截更日)
    SELECT
           @rPlaceDate = e.wDate
    FROM(SELECT TOP 1
                wDate
         FROM ePlaceShift
         WHERE wCompNo = @sCompNo
           AND wCageCodeIn = @sCageCodeIn
           AND wComplete = 0
         ORDER BY
                  wDate DESC)e

    -- Get System Info & Sync Status
    SELECT
           @rPrintRow_Roll = ISNULL(PROW_ROLL, 0),
           @rPrintRow_Exp = ISNULL(PROW_EXP, 0),
           @rRollVer = ISNULL(ROLL_VER, ''),
           @rDataMode = ISNULL(DATA_MODE, ''),
           @sNeedSync = ISNULL(NEED_SYNC, 0),
           @rProgramTitle = ISNULL(COMPANY_GROUP, ''),
		   @rAccessCode = ISNULL(ACCESS_CODE, '')
    FROM(SELECT
                wItemCode,
                wValue
         FROM mSysTable)AS p PIVOT(MAX(wValue)FOR wItemCode IN(
                                                  PROW_ROLL,
                                                  PROW_EXP,
                                                  ROLL_VER,
                                                  DATA_MODE,
                                                  NEED_SYNC,
                                                  COMPANY_GROUP,
												  ACCESS_CODE))AS pvt

    SET @rNeedSync = @sNeedSync;
    IF (@sNeedSync = 'Y')
        BEGIN
            SELECT
                   @rMainOnline = (SELECT
                                          (CASE WHEN DATEDIFF(minute , wLastUpDt, GETDATE()) < 5 THEN 'Y' ELSE 'N' END)
                                   FROM mCompany
                                   WHERE wCompNo = @sCompMainNo)
            SELECT
                   @rSyncNormal = (SELECT
                                          (CASE WHEN COUNT(*) > 0 THEN 'N' ELSE 'Y' END)
                                   FROM mCompany
                                   WHERE wStatus = 'A'
                                     AND (wLastUpDt IS NULL
                                       OR DATEDIFF(minute , wLastUpDt, GETDATE()) > 5 ))
        END
    --- Printers & Frontend monitor message
    /*
	Select @rPrinterChipI = isnull(PRT_CHIPI,''), @rPrinterChipB = isnull(PRT_CHIPB,''), @rPrinterRolling = isnull(PRT_ROLLING,''), 
			@rPrinterIOU = isnull(PRT_IOU,''), @rPrinterReport = isnull(PRT_REPORT,''), @rPrinterExp = isnull(PRT_EXP,'')
		from ( select wItemCode, wValue from mSysTable where wType = 'PRINTER' And wCompNo = @pCompMainNo ) as p
		pivot ( max(wValue) for wItemCode in (PRT_CHIPI, PRT_CHIPB, PRT_ROLLING, PRT_IOU, PRT_REPORT, PRT_EXP)) as pvt
    */
    -- Jay modified 2013-03-07 11:49, if there is no setting for such company, take wCompNo=0
    SELECT
           @rPrinterChipI = @rPrinterChipI + CASE WHEN @rPrinterChipI = '' THEN ISNULL(PRT_CHIPI, '') ELSE '' END,
           @rPrinterChipB = @rPrinterChipB + CASE WHEN @rPrinterChipB = '' THEN ISNULL(PRT_CHIPB, '') ELSE '' END,
           @rPrinterRolling = @rPrinterRolling + CASE WHEN @rPrinterRolling = '' THEN ISNULL(PRT_ROLLING, '') ELSE '' END,
           @rPrinterIOU = @rPrinterIOU + CASE WHEN @rPrinterIOU = '' THEN ISNULL(PRT_IOU, '') ELSE '' END,
           @rPrinterReport = @rPrinterReport + CASE WHEN @rPrinterReport = '' THEN ISNULL(PRT_REPORT, '') ELSE '' END,
           @rPrinterExp = @rPrinterExp + CASE WHEN @rPrinterExp = '' THEN ISNULL(PRT_EXP, '') ELSE '' END,
           @rGroupMessage = @rGroupMessage + CASE WHEN @rGroupMessage = '' THEN ISNULL(FRONTMON_GROUPMSG, '') ELSE '' END,
           @rCompMessage = @rCompMessage + CASE WHEN @rCompMessage = '' THEN ISNULL(FRONTMON_COMPMSG, '') ELSE '' END
    FROM(SELECT
                wCompNo,
                wItemCode,
                wValue
         FROM mSysTable
         WHERE(wCompNo = @pCompMainNo
            OR wCompNo = 0))AS p PIVOT(MAX(wValue)FOR wItemCode IN(
                                                      PRT_CHIPI,
                                                      PRT_CHIPB,
                                                      PRT_ROLLING,
                                                      PRT_IOU,
                                                      PRT_REPORT,
                                                      PRT_EXP,
                                                      FRONTMON_GROUPMSG,
                                                      FRONTMON_COMPMSG))AS pvt
    ORDER BY
             wCompNo DESC

    --- Last Month End Period
    SELECT
           @rLastMthEndYearMth = ISNULL((SELECT
                                                MAX(wYearMth)
                                         FROM eSettleTran
                                         WHERE wSettleLineGrp = @pLineGrp), '')

    --- Get LineGrp Company Name (for Rolling Slip PrintOut - Company Name)	
    SELECT
           @rLineGrpCompCName = ISNULL(wLineGrpCompCName, ''),
		   @rLineGrpCompEName = ISNULL(wLineGrpCompEName, '')
    FROM mCompanyLineGrp
    WHERE wCompNo = @pCompNo
      AND wExpireYearMth = ''
      AND wLineGrp = @pLineGrp

    --- Get External LineGrp 
    SELECT
           @rExtLineGrp = COALESCE(@rExtLineGrp, '') + wLineGrp + '|'
    FROM mCompanyLineGrp
    WHERE wExpireYearMth = ''
      AND wLineGrp != ''
    GROUP BY
             wLineGrp
    SET @rExtLineGrp = '|' + @rExtLineGrp;

	SET @rTelbCompNo = ISNULL((SELECT CONVERT(varchar , mclg.wCompNo )+'|'
						FROM dbo.mCompanyLineGrp mclg

						
						WHERE mclg.wLineGrp = @pLineGrp AND mclg.wIsTelbSite = 'Y' AND wExpireYearMth = ''
						GROUP BY mclg.wCompNo
						ORDER BY mclg.wCompNo
						FOR XML PATH('')),'')
	IF @rTelbCompNo != '' BEGIN
		SET @rTelbCompNo = '|' + @rTelbCompNo
	END 

    -- Get Password and Action Expiry Days
    SELECT
           @rPwdExpiryDays = ISNULL(wValue, 0)
    FROM mSysTable
    WHERE wItemCode = 'PASS_EXPIRY_DAYS'

    SELECT
           @rACExpiryDays = ISNULL(wValue, 0)
    FROM mSysTable
    WHERE wItemCode = 'ACTIONCODE_EXPIRY_DAYS'

    -- Get SHR Dept Hidden Mode
    SET @rSHRDeptHiddenModeOn = ISNULL((SELECT
                                               (CASE WHEN wValue LIKE '%|' + @sDept + '|%' THEN 'Y' ELSE 'N' END)
                                        FROM mSysTable
                                        WHERE wItemCode = ('SHRDEPT_MODE' + (CASE WHEN @pLineGrp != '' THEN '_' + @pLineGrp ELSE '' END))), 'N')
    --- GET Group Message and Company Message
    --SELECT TOP 1 @rGroupMessage = wValue FROM mSysTable st WHERE st.wItemCode = 'FRONTMON_GROUPMSG' AND (st.wCompNo = 0 OR st.wCompNo = @pCompMainNo) ORDER BY st.wCompNo DESC
    --SELECT TOP 1 @rCompMessage = wValue FROM mSysTable st WHERE st.wItemCode = 'FRONTMON_COMPMSG' AND (st.wCompNo = 0 OR st.wCompNo = @pCompMainNo) ORDER BY st.wCompNo DESC

    SELECT
           @rRemoteRollingCount = COUNT(*)
    FROM eRemoteOperation
    WHERE wStatus = 'A'
      AND wCompNo = 10
      AND (wType = 'ROLL'
        OR wType = 'ROLL_C')
    ----------------------------------------------------------------------------------------------------------------------
    SELECT
           1 AS                       wRowId,
           ISNULL(@rCompMainNo, 0) AS wCompMainNo,
           @rCompMainCName AS         wCompMainCName,
           @rCompMainEName AS         wCompMainEName,
           @rCompMainShortName AS     wCompMainShortName,
           @rCageMainCodeIn AS        wCageMainCodeIn,
           @rCageMainCode AS          wCageMainCode,
           @rCageMainCName AS         wCageMainCName,
           @rCageMainEName AS         wCageMainEName,
           ISNULL(@rCompNo, 0) AS     wCompNo,
           @rCompCName AS             wCompCName,
           @rCompEName AS             wCompEName,
           @rCompShortName AS         wCompShortName,
           @rCageCodeIn AS            wCageCodeIn,
           @rCageCode AS              wCageCode,
           @rCageCName AS             wCageCName,
           @rCageEName AS             wCageEName,
           @rLocation AS              wLocation,
           @rLocationName AS          wLocationName,
           @rCurrCode AS              wCurrCode,
           @rCurrCodeAvailable AS	  wCurrCodeAvailable,
		   @rChipCodeAvailable AS	  wChipCodeAvailable,
           @rCurrCName AS             wCurrCName,
           @rCurrEName AS             wCurrEName,
           @rCageCount AS             wCageCount,
           @rCurrCount AS             wCurrCount,
           @rUserRid AS               wUserRid,
           @rUserId AS                wUserId,
           @rUserLineGrp AS           wUserLineGrp,
           @rRoleCd AS                wRoleCd,
           @rUsrSysLang AS            wUsrSysLang,
           @rInputDate AS             wInputDate,
           @rInputShift AS            wInputShift,
           @rDateStartTime AS         wDateStartTime,
           @rDateEndTime AS           wDateEndTime,
           @rCounter AS               wCounter,
           @rPeriodCodeIn AS          wPeriodCodeIn,
           @rYearMth AS               wYearMth,
           @rLoginDateTime AS         wLoginDateTime,
           @rNeedCounter AS           wNeedCounter,
           @rPrintRow_Roll AS         wPrintRow_Roll,
           @rPrintRow_Exp AS          wPrintRow_Exp,
           @rNeedSync AS              wNeedSync,
           @rMainOnline AS            wMainOnline,
           @rSyncNormal AS            wSyncNormal,
           @rPlaceDate AS             wPlaceDate,
           @rRollVer AS               wRollVer,
           @rDataMode AS              wDataMode,
           @rPrinterChipI AS          wPrinterChipI,
           @rPrinterChipB AS          wPrinterChipB,
           @rPrinterRolling AS        wPrinterRolling,
           @rPrinterIOU AS            wPrinterIOU,
           @rPrinterReport AS         wPrinterReport,
           @rPrinterExp AS            wPrinterExp,
           @rLastMthEndYearMth AS     wLastMthEndYearMth,
           @rProgramVersion AS        wProgramVersion,
           @rProgramTitle AS          wProgramTitle,
           @rGroupMessage AS          wGroupMessage,
           @rCompMessage AS           wCompMessage,
           @rLineGrpCompCName AS      wLineGrpCompCName,
		   @rLineGrpCompEName AS	  wLineGrpCompEName,
           @rCompLocation AS          wCompLocation,
           @rCompLocationCode AS      wCompLocationCode,
           @rCompLocationGrp AS       wCompLocationGrp,
           @rNotForRolling AS         wNotForRolling,
           @rExtLineGrp AS            wExtLineGrp,
           @rPwdExpiryDays AS         wPwdExpiryDays,
           @rACExpiryDays AS          wACExpiryDays,
           @rSHRDeptHiddenModeOn AS   wSHRDeptHiddenModeOn,
           @rIsOverseaLocation AS     wIsOverseaLocation,
           @sDept AS                  wDept,
           @rRemoteRollingCount AS    wRemoteRollingCount,
           @rUTCZone AS				  wUTCZone,
		   @rTimeZoneId AS			  wTimeZoneId,
		   @rAccessCode AS			  wAccessCode,
		   @rTelbCompNo AS			  wTelbCompNoAvailable
END



GO
