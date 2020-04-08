SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSBirthdayReminder]
(
    @pCurDateTime AS  DATETIME2,
    @pDaysBeforeBD AS INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE
    (
        wAgentCodeIn           VARCHAR(14),
        wAgentCode_Display     NVARCHAR(30),
        wAgentCode_Old         NVARCHAR(20),
        wAgentCName            NVARCHAR(30),
        wAgentNickName         NVARCHAR(40),
        wMDBOSSCodeIn          VARCHAR(14),
        wMDBOSSCName           NVARCHAR(30),
        wMDBOSSNickName        NVARCHAR(40),
        wAgentType             NVARCHAR(50),
        wAccountType           NVARCHAR(50),
        wIsStar                NVARCHAR(1),
        wBirthDate             DATE,
        wAge                   INT,
        wCountry               NVARCHAR(100),
        wProvince              NVARCHAR(120),
        wCity                  NVARCHAR(120),
        wCounty                NVARCHAR(120),
        wTel                   NVARCHAR(150),
        wCapitalAmt            NUMERIC(18, 4),
        wMthInterestAmt        NUMERIC(18, 4),
        wCreditAmt             NUMERIC(18, 4),
        wCreditCapitalAmt      NUMERIC(18, 4),
        wMasterCasinoCreditAmt NUMERIC(18, 4),
        wCashLoanAmt           NUMERIC(18, 4),
        wDaysAfterLastInDate   INT,
        wLastInDate            DATETIME2(7),
        wTotalRollingHKD       NUMERIC(18, 4),
        wTotalWinLossHKD       NUMERIC(18, 4)
    );
    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    DECLARE @sNow DATETIME2 = @pCurDateTime;

    CREATE TABLE #sMDAgentLst
    (
        wAgentCodeIn VARCHAR(14),
        wUpdDt       DATETIME2(7)
    );

    INSERT INTO #sMDAgentLst
    (
        wAgentCodeIn,
        wUpdDt
    )
    EXEC RollsMary.spq.GetMDAgentLst @pAgentCodeIn = '';

    SELECT fgcla.wCurrCode,
           fgcla.wCName,
           fgcla.wEName,
           fgcla.wFxRate,
           fgcla.wFxRateDivide,
           fgcla.wFxRate_Mth,
           fgcla.wFxRateDivide_Mth,
           fgcla.wToCurrCode,
           fgcla.wCurrCodeAvailable
    INTO #sAllCurrList
    FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

    SELECT DISTINCT
           ma.wAgentCodeIn,
           ma.wAgentCode_Display,
           ma.wAgentCode_Old,
           ma.wCName AS wAgentCName,
           ma.wNickName AS wAgentNickName,
           ma.wNationality,
           ma.wAccountType,
           ma.wAgentType,
           ma.wBirthDate,
           ma.wTel
    INTO #sAgentBDLst
    FROM #sMDAgentLst AS smal
    INNER JOIN RollsMary.dbo.mAgentFollow AS maf
        ON maf.wAgentCodeIn = smal.wAgentCodeIn
           AND maf.wYearMth = ''
           AND maf.wStatus = 'A'
    INNER JOIN RollsMary.dbo.mAgentFollowDtl AS mafd
        ON mafd.wAgentFollowRid = maf.RowID
           AND mafd.wYearMth = ''
           AND mafd.wStatus = 'A'
           AND mafd.wIsMainInCharge = 'Y'
    INNER JOIN RollsMary.dbo.mUsr AS mu
        ON mu.RowID = mafd.wUsrRid
           AND mu.wDept = 'DEVELOP'
           AND mu.wADAccount <> ''
    INNER JOIN RollsMary.dbo.mAgent AS ma
        ON ma.wAgentCodeIn = smal.wAgentCodeIn
    WHERE DATEDIFF(DAY, @sNow, DATEADD(YEAR, DATEDIFF(YEAR, ma.wBirthDate, @sNow), ma.wBirthDate)) = @pDaysBeforeBD
          AND ma.wStatus = 'A';


    WITH cteRolling AS
    (
        SELECT sabl.wAgentCodeIn,
               ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wTotalRollingHKD,
               ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wWinLoss * tcr.wFxRate), 0) AS wTotalWinLossHKD
        FROM #sAgentBDLst AS sabl
        INNER JOIN RollsMary.opt.eOPTranDtlSection AS otds WITH (NOLOCK)
            ON otds.wAgentCodeIn = sabl.wAgentCodeIn
        INNER JOIN #sAllCurrList AS tcr
            ON tcr.wCurrCode = otds.wSettleCurrCode
        WHERE otds.wStatusOperate NOT IN ( '4', '9' )
        GROUP BY sabl.wAgentCodeIn
        UNION ALL
        SELECT sabl.wAgentCodeIn,
               SUM(mabrd.wRollingAPlayHKD_WithoutInstant + mabrd.wRollingBPlayHKD_WithoutInstant + mabrd.wForeignTranHKD) AS wTotalRollingHKD,
               SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD) AS wTotalWinLossHKD
        FROM #sAgentBDLst AS sabl
        INNER JOIN RollsMary.dbo.mAgentBalRollingMonth AS mabrd
            ON mabrd.wAgentCodeIn = sabl.wAgentCodeIn
        GROUP BY sabl.wAgentCodeIn
    ),
         cteTotalRollingSum AS
    (
        SELECT cr.wAgentCodeIn,
               SUM(cr.wTotalRollingHKD) AS wTotalRollingHKD,
               SUM(cr.wTotalWinLossHKD) AS wTotalWinLossHKD
        FROM cteRolling AS cr
        GROUP BY cr.wAgentCodeIn
    ),
         cteLastCheckIn AS
    (
        SELECT sabl.wAgentCodeIn,
               DATEDIFF(DAY, MAX(pt.CheckInDT), @sNow) AS wDaysAfterLastCheckIn,
               MAX(pt.CheckInDT) AS wLastCheckInDate
        FROM #sAgentBDLst AS sabl
        INNER JOIN RollsMary.dbo.eRollTran AS rt WITH (NOLOCK)
            ON rt.wAgentCodeIn = sabl.wAgentCodeIn
        INNER JOIN dbo.PitTran AS pt WITH (NOLOCK)
            ON pt.RollTranNo = rt.wTranNo
        INNER JOIN RollsMary.dbo.mCompany AS mc
            ON rt.wCompNo = mc.wCompNo
        GROUP BY sabl.wAgentCodeIn
    )
    INSERT INTO @sRtn
    (
        wAgentCodeIn,
        wAgentCode_Display,
        wAgentCode_Old,
        wAgentCName,
        wAgentNickName,
        wMDBOSSCodeIn,
        wMDBOSSCName,
        wMDBOSSNickName,
        wAgentType,
        wAccountType,
        wIsStar,
        wBirthDate,
        wAge,
        wCountry,
        wProvince,
        wCity,
        wCounty,
        wTel,
        wCapitalAmt,
        wMthInterestAmt,
        wCreditAmt,
        wCreditCapitalAmt,
        wMasterCasinoCreditAmt,
        wCashLoanAmt,
        wDaysAfterLastInDate,
        wLastInDate,
        wTotalRollingHKD,
        wTotalWinLossHKD
    )
    SELECT ma.wAgentCodeIn,
           ma.wAgentCode_Display,
           ma.wAgentCode_Old,
           ma.wAgentCName,
           ma.wAgentNickName,
           ISNULL(ma2.wAgentCodeIn, '') AS wMDBOSSCodeIn,
           ISNULL(ma2.wCName, '') AS wMDBOSSCName,
           ISNULL(ma2.wNickName, '') AS wMDBOSSNickName,
           IIF(ISNULL(mac.wCapitalAmt, 0) > 0, N'股東', ISNULL(agty.wTitle, '')) AS wAgentType,
           ISNULL(acctt.wTitle, '') AS wAccountType,
           IIF(mai.RowID IS NOT NULL, N'是', N'否') AS wIsStar,
           ma.wBirthDate AS wBirthDate,
           DATEDIFF(YEAR, ma.wBirthDate, @sNow) AS wAge,
           ISNULL(mc.wCName, '') AS wCountry,
           ISNULL(mcd.wCName + mcd.wCSuffix, '') AS wProvince,
           ISNULL(mcd2.wCName + mcd2.wCSuffix, '') AS wCity,
           ISNULL(mcd3.wCName + mcd3.wCSuffix, '') AS wCounty,
           ma.wTel,
           ISNULL(mac.wCapitalAmt, 0) AS wCapitalAmt,
           ISNULL(mac.wMthInterestAmt, 0) AS wMthInterestAmt,
           ISNULL(mac.wCreditAmt, 0) AS wCreditAmt,
           ISNULL(mac.wCreditCapitalAmt, 0) AS wCreditCapitalAmt,
           ISNULL(mac.wMasterCasinoCreditAmt, 0) AS wMasterCasinoCreditAmt,
           ISNULL(mac.wCashLoanAmt, 0) AS wCashLoanAmt,
           ISNULL(clci.wDaysAfterLastCheckIn, -1) AS wDaysAfterLastInDate,
           clci.wLastCheckInDate AS wLastInDate,
           ISNULL(mabrd.wTotalRollingHKD, 0) AS wTotalRollingHKD,
           ISNULL(mabrd.wTotalWinLossHKD, 0) AS wTotalWinLossHKD
    FROM #sAgentBDLst AS ma
    INNER JOIN RollsMary.dbo.mAgentExt AS mae
        ON mae.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN RollsMary.dbo.mAgent AS ma2
        ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
           AND ma2.wAuthIdentity = 'MDBOSS'
           AND ma2.wType = 'AUTH'
           AND ma2.wStatus = 'A'
    LEFT JOIN cteTotalRollingSum AS mabrd
        ON mabrd.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN cteLastCheckIn AS clci
        ON clci.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN RollsMary.dbo.mAgentCredit AS mac
        ON mac.wAgentCodeIn = ma.wAgentCodeIn
           AND mac.wType = 'LIVE'
    LEFT JOIN RollsMary.dbo.mAgentIdentity AS mai
        ON mai.wType = 'STAR'
           AND mai.wValue = 'Y'
           AND mai.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN RollsMary.dbo.mCountry AS mc
        ON mc.wCountryCode = ma.wNationality
    LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd
        ON mcd.wCountryDtlCode = mae.wProvinceCode
    LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd2
        ON mcd2.wCountryDtlCode = mae.wCityCode
    LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd3
        ON mcd3.wCountryDtlCode = mae.wCountyCode
    LEFT JOIN RollsMary.dbo.mLookUp AS acctt
        ON acctt.wType = 'AGENT_ACCT_TYPE'
           AND acctt.wCode = ma.wAccountType
    LEFT JOIN RollsMary.dbo.mLookUp AS agty
        ON agty.wType = 'AGENTTYPE'
           AND agty.wCode = ma.wAgentType;

    SELECT *
    FROM @sRtn AS sr;

    IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
        DROP TABLE #sMDAgentLst;
    IF OBJECT_ID('tempdb..#sAgentBDLst') IS NOT NULL
        DROP TABLE #sAgentBDLst;
    IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
        DROP TABLE #sAllCurrList;
END;




GO
