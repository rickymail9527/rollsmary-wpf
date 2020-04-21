SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRptOperateCapitalByMonthly]
(
/*
		exec [dbo].[spqGetRptOperateCapitalByMonthly] '', '201302', null, null, 'Y', 1, 0
		exec [dbo].[spqGetRptOperateCapitalByMonthly] '', '201302', null, null, 'Y', 2, 0
		exec [dbo].[spqGetRptOperateCapitalByMonthly] '', '201302', '01/31/2013', '02/27/2013', 'N', 0
	*/
@pAgentCodeIn varchar(20),
@pYearMth VARCHAR(6),
@pFromDate DATETIME = NULL,
@pToDate DATETIME = NULL,
@pIsSummary VARCHAR(1),
-- Y/N
@pIntroduceMode AS INT,
-- 0 - All, 1 - Main Introduce, 2 - Other Introduce	 (no use)
@pOperateCompRID	AS BIGINT
)
AS
BEGIN
    SET NOCOUNT ON

    CREATE TABLE #sShareHolderLst (
                 wSort INT,
                 wIsOperateShare			VARCHAR(1),
                 wIntroducerCode_Display	NVARCHAR(30)
                                                          NOT NULL,
                 wIntroducerCodeIn		VARCHAR(14)
                                                     NOT NULL,
                 wIntroducerCName			NVARCHAR(1000)
                                                            NULL
                                                            DEFAULT '',
                 wTelSMS					NVARCHAR(1000)
                                                            NULL
                                                            DEFAULT '',
                 wRemark					NVARCHAR(1000)
                                                            NULL
                                                            DEFAULT '',
                 wShare					NUMERIC(18, 4)
    )
    CREATE TABLE #sOperateList
    (
                 wOperateTranRID			BIGINT,
                 wStartDate				DATETIME,
                 wEndDate				DATETIME,
                 wIntroducer				VARCHAR(14),
                 wExternalAgentCodeName  NVARCHAR(100),
                 wCapitalCurrCode		VARCHAR(3),
                 wShowFxRate				NUMERIC(12,6),
                 wCapitalFxRate			NUMERIC(12,6),
                 wCapitalFxRateDiv		NUMERIC(12,6),
                 wCustFxRate				NUMERIC(12,6),
                 wCustFxRateDiv			NUMERIC(12,6),
                 wGameSite				varchar(30),
                 wGameSiteName			NVARCHAR(30),
                 wCapital				NUMERIC(18, 4) DEFAULT 0,
                 wRolling				NUMERIC(18, 4) DEFAULT 0,
                 wWinLoss				NUMERIC(18, 4) DEFAULT 0,
                 wRatio					NUMERIC(18, 4) DEFAULT 0,
                 wCustCommRate			NUMERIC(18, 4) DEFAULT 0
    );
    CREATE TABLE #sWinLossList
    (
                 --RowID					bigint,
                 wAgentType  			NVARCHAR(10),
                 wSort					INT,
                 wIsOperateShare			VARCHAR(1),
                 wRptType				CHAR(1),
                 wOperateTranRID			BIGINT,
                 wType					VARCHAR(30),
                 wRefNo					VARCHAR(20),
                 wStartDate				DATETIME,
                 wEndDate				DATETIME,
                 wIntroducerCodeIn			VARCHAR(14),
                 wIntroducerCode				NVARCHAR(20),
                 wIntroducerCode_Old			NVARCHAR(20),
                 wIntroducerCode_Display		NVARCHAR(40),
                 wIntroducerCName			NVARCHAR(30),
                 wShare					NUMERIC(18, 4),
                 wIntroducerRemark		NVARCHAR(1000)
                                                       NULL
                                                       DEFAULT '',
                 wAgentCodeIn			VARCHAR(14),
                 wAgentCode_Display		NVARCHAR(40),
                 wAgentCName				NVARCHAR(100),
                 wCustCName				NVARCHAR(30),
                 wCapitalCurrCode		VARCHAR(3),
                 wCapitalCurrCName		NVARCHAR(20),
                 wFxRate					NUMERIC(12,6),
                 wRatio					NUMERIC(18, 4) DEFAULT 0,
                 wGameSite				varchar(30),
                 wGameSiteName			NVARCHAR(30),
                 wCapital				NUMERIC(18, 4) DEFAULT 0,
                 wRolling				NUMERIC(18, 4) DEFAULT 0,
                 wWinLoss				NUMERIC(18, 4) DEFAULT 0,
                 wRealWinLossHKD			NUMERIC(18, 4) DEFAULT 0,
                 wRollingRate			NUMERIC(18, 4) DEFAULT 0,
                 wRealWinLossHKD_Daily	NUMERIC(18, 4) DEFAULT 0,
                 wRollingRate_Daily		NUMERIC(18, 4) DEFAULT 0,
                 wCommRate				NUMERIC(18, 4) DEFAULT 0
    );
    ----
    SET @pFromDate = CONVERT(DATE, @pFromDate);
    SET @pToDate = CONVERT(DATE, @pToDate);
    -----------------------------------------------------------------------------------
    DECLARE @sStartDate DATETIME;
    DECLARE @sEndDate   DATETIME;
    DECLARE @rate INT;
    DECLARE @shareRate INT;
    DECLARE @sDefaultMainCompNo INT;
    DECLARE @sIsMainIntroduce VARCHAR(1)
    SET @rate = 10000;
    SET @shareRate = 10000000 * 10;
    SET @sIsMainIntroduce = (CASE WHEN @pIntroduceMode = 0 THEN '' WHEN @pIntroduceMode = 1 THEN 'Y' ELSE 'N' END)
    -----------------------------------------------------------------------------------
    SELECT
           @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, '')
    IF (@pFromDate IS NOT NULL
     OR @pToDate IS NOT NULL)
        BEGIN
            SET @sStartDate = CONVERT(DATE, @pFromDate);
            SET @sEndDate = CONVERT(DATE, @pToDate);
        END
    ELSE
        BEGIN
            SELECT TOP 1
                   @sStartDate = wStartDate,
                   @sEndDate = wEndDate
            FROM mSettlePeriod
            WHERE wCompNo = @sDefaultMainCompNo
				AND wYear + wMonth = @pYearMth
              --AND dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYearMth
        END
    -----------------------------------------------------------------------------------
    --- Add Share List
    INSERT INTO #sShareHolderLst
    SELECT
           1,
           'Y' AS                   wIsOperateShare,
           mg.wAgentCode_Display,
           e.wAgentCodeIn,
           mg.wCName,
           e.wTelSMS,
           e.wRemark,
           (wShare * @shareRate) AS wShare
    FROM
           mOperateCompDtl e
           INNER JOIN mOperateComp oc
           ON oc.RowID = e.wOperateCompRID --And oc.wMain = 1
           LEFT JOIN mAgent mg
           ON mg.wAgentCodeIn = e.wAgentCodeIn
    WHERE ISNULL(e.wAgentCodeIn, '') <> ''
      AND (CONVERT(DATE, e.wTerminatedDatetime) >= @sStartDate
        OR e.wTerminatedDatetime IS NULL)
      AND (@pAgentCodeIn = ''
        OR e.wAgentCodeIn = @pAgentCodeIn)
    --- Add Other Introducer Not at ShareList
    INSERT INTO #sShareHolderLst
    SELECT
           2,
           'N' AS wIsOperateShare,
           mg.wAgentCode_Display,
           d.wIntroducer,
           mg.wCName,
           '',
           '',
           0 AS   wShare
    FROM
           eOperateTranDtl d
           INNER JOIN eOperateTranComp tc
           ON tc.wOperateTranRID = d.wOperateTranRID
           LEFT JOIN mAgent mg
           ON mg.wAgentCodeIn = d.wIntroducer
    WHERE (@pAgentCodeIn = ''
        OR d.wIntroducer = @pAgentCodeIn)
      AND d.wStatusOperate = '11'
      AND d.wIntroducer NOT IN (SELECT
                                       s.wIntroducerCodeIn
                                FROM #sShareHolderLst s)
    GROUP BY
             mg.wAgentCode_Display,
             d.wIntroducer,
             mg.wCName

    --select * from #sShareHolderLst;return;
    -----------------------------------------------------------------------------------
	/* 	OperateTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		OperateTranDtl wOperateStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */;
    WITH cteMainCompTran
        AS (
        SELECT
        DISTINCT
               otc.wOperateTranRID
        FROM
               eOperateTranComp otc
               INNER JOIN eOperateTran ot
               ON ot.RowID = otc.wOperateTranRID
               INNER JOIN mOperateComp oc
               ON otc.wOperateCompRID = oc.RowID
        WHERE
        (@pOperateCompRID = 0
      OR otc.wOperateCompRID = @pOperateCompRID)
    AND (@sIsMainIntroduce = ''
      OR (wIsMainIntroduce = @sIsMainIntroduce))
        )
    , cteOperate
        AS (
        SELECT
               p.RowID AS                                                                                      wOperateTranRID,
               p.wStartDate,
               p.wEndDate,
               p.wIntroducer,
               pd.wExternalAgentCodeName,
               pd.wCapitalCurrCode,
               dbo.fnCalcFxRate(pd.wCapitalFxRate, pd.wCapitalFxRateDiv, pd.wCustFxRate, pd.wCustFxRateDiv) AS wShowFxRate,
               pd.wCapitalFxRate,
               pd.wCapitalFxRateDiv,
               pd.wCustFxRate,
               pd.wCustFxRateDiv,
               pd.wGameSite,
               l.wTitle AS                                                                                     wGameSiteName,
               pde.wCapital,
               pd.wMutiplyPercentage AS                                                                        wRatio,
               pd.wCommRate
        FROM
               eOperateTran p
               INNER JOIN cteMainCompTran mc
               ON mc.wOperateTranRID = p.RowID
               LEFT JOIN eOperateTranDtl pd
               ON pd.wOperateTranRID = p.RowID
              AND pd.wSeqNo = 1 -- first Tran
               LEFT JOIN eOperateTranDtl pde
               ON pde.wOperateTranRID = p.RowID
              AND pde.wSeqNo = p.wLastSeqNo -- first Tran
               LEFT JOIN(SELECT
                                *
                         FROM mLookUp l
                         WHERE l.wType = 'OPERATESITE')l
               ON pd.wGameSite = l.wCode
        WHERE (@pAgentCodeIn = ''
            OR p.wIntroducer = @pAgentCodeIn)
          AND (p.wStatus = '4'
           AND p.wEndDate BETWEEN @sStartDate AND @sEndDate)
        )
        INSERT INTO #sOperateList
        SELECT
               t.wOperateTranRID,
               t.wStartDate,
               t.wEndDate,
               t.wIntroducer,
               MAX(t.wExternalAgentCodeName),
               t.wCapitalCurrCode,
               t.wShowFxRate,
               t.wCapitalFxRate,
               t.wCapitalFxRateDiv,
               t.wCustFxRate,
               t.wCustFxRateDiv,
               t.wGameSite,
               t.wGameSiteName,
               MAX(ISNULL(t.wCapital, 0)),
               SUM(ISNULL(td.wRolling, 0)),
               SUM(ISNULL(td.wWinLoss, 0)),
               MAX(t.wRatio),
               MAX(t.wCommRate)
        FROM
               cteOperate t
               LEFT JOIN eOperateTranDtl td
               ON td.wOperateTranRID = t.wOperateTranRID
        WHERE
        td.wStatusOperate = '11'  -- 已結算
        GROUP BY
                 t.wOperateTranRID,
                 t.wStartDate,
                 t.wEndDate,
                 t.wIntroducer,
                 t.wCapitalCurrCode,
                 t.wShowFxRate,
                 t.wCapitalFxRate,
                 t.wCapitalFxRateDiv,
                 t.wCustFxRate,
                 t.wCustFxRateDiv,
                 t.wGameSite,
                 t.wGameSiteName
    --Select * from #sOperateList;return;
    --------------------------------------------------------------------------------
    -- Customer Win/Loss
    INSERT INTO #sWinLossList
    SELECT
           (CASE WHEN sh.wIsOperateShare = 'Y' THEN N'股東' ELSE '' END) AS                                                                                                                                                                                                                                        wAgentType,
           sh.wSort,
           sh.wIsOperateShare,
           'D',
           tmp.wOperateTranRID,
           tsc.wType,
           t.wRefNo,
           tmp.wStartDate,
           ISNULL(tmp.wEndDate, tmp.wStartDate),
           sh.wIntroducerCodeIn,
           a.wAgentCode,
           a.wAgentCode_Old,
           sh.wIntroducerCode_Display,
           sh.wIntroducerCName,
           sh.wShare,
           sh.wRemark,
           t.wAgentCodeIn,
           a1.wAgentCode_Display,
           (CASE WHEN t.wAgentCodeIn IS NULL THEN tmp.wExternalAgentCodeName ELSE a1.wCName END) AS                                                                                                                                                                                                             wAgentCName,
           mc.wCustCName,
           tmp.wCapitalCurrCode,
           cu.wCName AS                                                                                                                                                                                                                                                                                         wCapitalCurrCName,
           tmp.wShowFxRate,
           ISNULL(tmp.wRatio, 0),
           tmp.wGameSite,
           tmp.wGameSiteName,
           ISNULL(tmp.wCapital, 0),
           ISNULL(tmp.wRolling, 0),
           ISNULL(tmp.wWinLoss, 0),
           ISNULL((tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD), 0) AS                                                                                                                                                                                                                                        wRealWinLossHKD,
           ISNULL(ROUND((tmp.wRolling * (dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) * tmp.wRatio / 100), 0), 0) AS                                                      wRollingRate,
           ------
           isnull((CASE WHEN tmp.wEndDate = @sEndDate THEN (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) ELSE 0 END), 0) AS                                                                                                                                                                                   wRealWinLossHKD_Daily,
           ISNULL(ROUND((CASE WHEN tmp.wEndDate = @sEndDate THEN (tmp.wRolling * (dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) * tmp.wRatio / 100) ELSE 0 END), 0), 0) AS wRollingRate_Daily,
           ------
           tmp.wCustCommRate
    FROM
           #sShareHolderLst sh
           LEFT JOIN #sOperateList tmp
           ON tmp.wIntroducer = sh.wIntroducerCodeIn
           LEFT JOIN eOperateTran t
           ON t.RowID = tmp.wOperateTranRID
           LEFT JOIN eOperateTranSettle tsc
           ON tsc.wOperateTranRID = t.RowID
          AND tsc.wType = 'CUST'
           LEFT JOIN mAgent a
           ON a.wAgentCodeIn = sh.wIntroducerCodeIn
           LEFT JOIN mAgent a1
           ON a1.wAgentCodeIn = t.wAgentCodeIn
           LEFT JOIN mCustomer mc
           ON mc.RowID = t.wCustomerRid
           LEFT JOIN mCurrency cu
           ON cu.wCurrCode = tmp.wCapitalCurrCode
    --Select Sum(wRealWinLossHKD) from #sWinLossList
    --Select * from #sWinLossList;return;	
    ---------------------------------------------------------------------------------------------------
    INSERT INTO #sWinLossList (
                wSort,
                wIsOperateShare,
                wAgentType,
                wRptType,
                wIntroducerCodeIn,
                wIntroducerCode,
                wIntroducerCode_Old,
                wIntroducerCode_Display,
                wIntroducerCName,
                wShare)
    SELECT DISTINCT
           MAX(wSort),
           MAX(wIsOperateShare),
           MAX(wAgentType),
           'B',
           m.wIntroducerCodeIn,
           m.wIntroducerCode,
           m.wIntroducerCode_Old,
           m.wIntroducerCode_Display,
           ISNULL(m.wIntroducerCName, ''),
           MAX(wShare)
    FROM #sWinLossList m
    WHERE wRptType = 'D'
    GROUP BY
             wIntroducerCodeIn,
             wIntroducerCode,
             wIntroducerCode_Old,
             wIntroducerCode_Display,
             wIntroducerCName
    -----------------------------------------------------------------------------------------------------
    --- ** Remark: 食貨剎數只計負數，不用包括正數
    INSERT INTO #sWinLossList (
                wSort,
                wIsOperateShare,
                wAgentType,
                wRptType,
                wIntroducerCodeIn,
                wIntroducerCode,
                wIntroducerCode_Old,
                wIntroducerCode_Display,
                wIntroducerCName,
                wShare,
                wIntroducerRemark,
                wRealWinLossHKD,
                wCapital,
                wRolling,
                wWinLoss,
                wRollingRate,
                wRealWinLossHKD_Daily,
                wRollingRate_Daily)
    SELECT
           MAX(wSort),
           MAX(wIsOperateShare),
           MAX(wAgentType),
           'S',
           m.wIntroducerCodeIn,
           m.wIntroducerCode,
           m.wIntroducerCode_Old,
           m.wIntroducerCode_Display,
           ISNULL(m.wIntroducerCName, ''),
           MAX(wShare),
           MAX(wIntroducerRemark),
           SUM(m.wRealWinLossHKD) AS                  wRealWinLossHKD,
           ISNULL(SUM(tmp.wCapital), 0),
           ISNULL(SUM(tmp.wRolling), 0),
           ISNULL(SUM(tmp.wWinLoss), 0),
           ISNULL(SUM(m.wRollingRate), 0),
           ISNULL(SUM(m.wRealWinLossHKD_Daily), 0) AS wRealWinLossHKD_Daily,
           ISNULL(SUM(m.wRollingRate_Daily), 0)
    FROM
           #sWinLossList m
           LEFT JOIN #sOperateList tmp
           ON m.wOperateTranRID = tmp.wOperateTranRID
    WHERE wRptType = 'D'
    GROUP BY
             wIntroducerCodeIn,
             wIntroducerCode,
             wIntroducerCode_Old,
             wIntroducerCode_Display,
             wIntroducerCName
    -----------------------------------------------------------------------------------------------------
    --INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, wCapital, wRolling, wWinLoss, wRollingRate)
    --	SELECT 'Z', 'Z', SUM(m.wRealWinLossHKD), SUM(m.wCapital), SUM(m.wRolling), SUM(m.wWinLoss), sum(m.wRollingRate)
    --		FROM #sWinLossList m 
    --		Where wRptType ='D'

    -------------------------------------------------------------------------------
    IF (@pIsSummary = 'N')
        BEGIN
            SELECT
                   *
            FROM #sWinLossList
            ORDER BY
                     wSort, wIntroducerCodeIn, wRptType, wEndDate, wRefNo
        END
    ELSE
        BEGIN
            --SELECT (case WHEN wSort=1 THEN '股東' ELSE '' END), w.wIntroducerCode, w.wIntroducerCode_Old,
            --	wIntroducerCode_Display, wIntroducerCName, wShare/10/10000, wShare/10000, wRollingRate/10000, wRealWinLossHKD /10000,
            --	wRollingRate_Daily/10000, wRealWinLossHKD_Daily /10000
            SELECT
                   *
            FROM
                   #sWinLossList w
                   INNER JOIN magent m
                   ON m.wAgentCodeIn = w.wIntroducerCodeIn
            WHERE wRptType = 'S'
            ORDER BY
                     wSort, m.wSort1, m.wSort2, m.wSort3, wRptType, wEndDate, wRefNo
        END

/* FOR edmx */
/*
	Declare @sAfterRtnList Table
	(
		wAgentType  			nvarchar(10),
		wSort					int,
		wIsOperateShare			varchar(1),
		wRptType				char(1),
		wOperateTranRID			bigint,
		wType					nvarchar(30),
		wRefNo					nvarchar(20),
		wStartDate				datetime,
		wEndDate				datetime,		
		wIntroducerCodeIn			VARCHAR(18),
		wIntroducerCode			nvarchar(20),
		wIntroducerCode_Old		nvarchar(20),
		wIntroducerCode_Display		nvarchar(30),
		wIntroducerCName			nvarchar(30),
		wShare					numeric(18,4),
		wIntroducerRemark		nvarchar(1000) NULL DEFAULT '',		
		wAgentCodeIn			VARCHAR(18),		
		wAgentCode_Display		nvarchar(30),		
		wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),
		wCapitalCurrCode		nvarchar(5),
        wCapitalCurrCName		nvarchar(20),
		wFxRate					NUMERIC(18, 4),
        wRatio					numeric(18, 4) default 0,
        wGameSite				varchar(30),
		wGameSiteName			nvarchar(30),
		wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wRealWinLossHKD			numeric(18, 4) default 0,
		wRollingRate			numeric(18, 4) default 0,
		wRealWinLossHKD_Daily	numeric(18, 4) default 0,
		wRollingRate_Daily		numeric(18, 4) default 0,
		wCommRate				numeric(18, 4) default 0		
);
SELECT * from @sAfterRtnList;
*/
	IF OBJECT_ID('tempdb..#sShareHolderLst') IS NOT NULL
		DROP TABLE #sShareHolderLst
	IF OBJECT_ID('tempdb..#sOperateList') IS NOT NULL
		DROP TABLE #sOperateList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList

END



GO
