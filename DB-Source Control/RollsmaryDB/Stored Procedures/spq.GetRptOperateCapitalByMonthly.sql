SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptOperateCapitalByMonthly]
(
/*
		版面: 股東個人交貨月報表
		Remark: 
		exec [dbo].[spqGetRptOperateCapitalByMonthly] '', '201302', null, null, 'Y', 1, 0
		exec [dbo].[spqGetRptOperateCapitalByMonthly] '', '201302', null, null, 'Y', 2, 0
		exec [dbo].[spqGetRptOperateCapitalByMonthly] '', '201302', '01/31/2013', '02/27/2013', 'N', 0
	*/
	@pAgentCodeIn VARCHAR(14),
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
                 wIntroducerCodeIn		varchar(14)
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
                 wCapitalCurrCode varchar(3),
                 wShowFxRate				NUMERIC(12,6),
                 wCapitalFxRate			NUMERIC(12,6),
                 wCapitalFxRateDiv		NUMERIC(12,6),
                 wCustFxRate				NUMERIC(12,6),
                 wCustFxRateDiv			NUMERIC(18, 4),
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
                 wAgentType  			NVARCHAR(15),
                 wSort					INT,
                 wIsOperateShare			VARCHAR(1),
                 wRptType				CHAR(1),
                 wOperateTranRID			BIGINT,
                 wType					VARCHAR(30),
                 wRefNo varchar(15),
                 wStartDate				DATETIME,
                 wEndDate				DATETIME,
                 wIntroducerCodeIn			varchar(14),
                 wIntroducerCode				NVARCHAR(20),
                 wIntroducerCode_Old			NVARCHAR(20),
                 wIntroducerCode_Display		NVARCHAR(30),
                 wIntroducerCName			NVARCHAR(30),
                 wShare					NUMERIC(18, 4),
                 wIntroducerRemark		NVARCHAR(1000)
                                                       NULL
                                                       DEFAULT '',
                 wAgentCodeIn varchar(14),
                 wAgentCode_Display		NVARCHAR(30),
                 wAgentCName				NVARCHAR(100),
                 wCustCName				NVARCHAR(30),
                 wCapitalCurrCode varchar(3),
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
		wRefNo varchar(15),
		wStartDate				datetime,
		wEndDate				datetime,		
		wIntroducerCodeIn			varchar(14),
		wIntroducerCode			nvarchar(20),
		wIntroducerCode_Old		nvarchar(20),
		wIntroducerCode_Display		nvarchar(30),
		wIntroducerCName			nvarchar(30),
		wShare					numeric(18,4),
		wIntroducerRemark		nvarchar(1000) NULL DEFAULT '',		
		wAgentCodeIn varchar(14),		
		wAgentCode_Display		nvarchar(30),		
		wAgentCName				nvarchar(100),
		wCustCName				nvarchar(30),
		wCapitalCurrCode varchar(3),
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

    ----
    SET @pFromDate = CONVERT(DATE, @pFromDate);
    SET @pToDate = CONVERT(DATE, @pToDate);
    -----------------------------------------------------------------------------------
    DECLARE @sStartDate DATETIME;
    DECLARE @sEndDate   DATETIME;
    DECLARE @rate INT;
    DECLARE @shareRate INT;
    DECLARE @sDefaultMainCompNo INT;
	DECLARE @sDefaultMainCageCodeIn varchar(14);
    DECLARE @sIsMainIntroduce VARCHAR(1)
    SET @rate = 10000;
    SET @shareRate = 10000000 * 10;
    SET @sIsMainIntroduce = (CASE WHEN @pIntroduceMode = 0 THEN '' WHEN @pIntroduceMode = 1 THEN 'Y' ELSE 'N' END)
    -----------------------------------------------------------------------------------
    SELECT @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, '')
	Select @sDefaultMainCageCodeIn = wCageCodeIn from dbo.mCage where wCompNo =  @sDefaultMainCompNo AND wCageCode ='001'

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
            FROM dbo.mSettlePeriod
            WHERE wCompNo = @sDefaultMainCompNo
			  AND wCageCodeIn = @sDefaultMainCageCodeIn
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
           (e.wShare * @shareRate) AS wShare
    FROM
           dbo.mOperateCompDtl e
           INNER JOIN dbo.mOperateComp oc
           ON oc.RowID = e.wOperateCompRID --And oc.wMain = 1
           LEFT JOIN dbo.mAgent mg
           ON mg.wAgentCodeIn = e.wAgentCodeIn
    WHERE ISNULL(e.wAgentCodeIn, '') <> ''
      AND (CONVERT(DATE, e.wTerminatedDatetime) >= @sStartDate
        OR e.wTerminatedDatetime IS NULL)
      AND (@pAgentCodeIn = ''
        OR e.wAgentCodeIn = @pAgentCodeIn);
    --- Add Other Introducer Not at ShareList
    WITH cteAllOperateTranComp AS (
	   SELECT eotc.wOperateTranRID FROM dbo.eOperateTranComp AS eotc
	--    UNION ALL
	--    SELECT votc.wOperateTranRID FROM arch.vwOperateTranComp AS votc
    ),
    cteAllOperateTranDtl AS (
	   SELECT eotd.wIntroducer, eotd.wOperateTranRID, eotd.wStatusOperate FROM dbo.eOperateTranDtl AS eotd
	--    UNION ALL
	--    SELECT votd.wIntroducer, votd.wOperateTranRID, votd.wStatusOperate FROM arch.vwOperateTranDtl AS votd
    )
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
           cteAllOperateTranDtl d
           INNER JOIN cteAllOperateTranComp tc
           ON tc.wOperateTranRID = d.wOperateTranRID
           LEFT JOIN dbo.mAgent mg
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
    WITH cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wIsMainIntroduce, eot.wStartDate, eot.wEndDate, eot.wIntroducer, eot.wLastSeqNo, eot.wStatus FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wIsMainIntroduce, vot.wStartDate, vot.wEndDate, vot.wIntroducer, vot.wLastSeqNo, vot.wStatus FROM arch.vwOperateTran AS vot
    ),
    cteAllOperateTranComp AS (
	   SELECT eotc.wOperateTranRID, eotc.wOperateCompRID FROM dbo.eOperateTranComp AS eotc
	--    UNION ALL
	--    SELECT votc.wOperateTranRID, votc.wOperateCompRID FROM arch.vwOperateTranComp AS votc
    ),
    cteMainCompTran
        AS (
        SELECT
        DISTINCT
               otc.wOperateTranRID
        FROM
               cteAllOperateTranComp otc
               INNER JOIN cteAllOperateTran ot
               ON ot.RowID = otc.wOperateTranRID
               INNER JOIN dbo.mOperateComp oc
               ON otc.wOperateCompRID = oc.RowID
        WHERE
        (@pOperateCompRID = 0
      OR otc.wOperateCompRID = @pOperateCompRID)
    AND (@sIsMainIntroduce = ''
      OR (ot.wIsMainIntroduce = @sIsMainIntroduce))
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
               cteAllOperateTran p
               INNER JOIN cteMainCompTran mc
               ON mc.wOperateTranRID = p.RowID
               LEFT JOIN dbo.eOperateTranDtl pd
               ON pd.wOperateTranRID = p.RowID
              AND pd.wSeqNo = 1 -- first Tran
               LEFT JOIN dbo.eOperateTranDtl pde
               ON pde.wOperateTranRID = p.RowID
              AND pde.wSeqNo = p.wLastSeqNo -- first Tran
               LEFT JOIN(SELECT
                                l.RowID,
						  l.wType,
						  l.wCode,
						  l.wSeqNo,
						  l.wTitle,
						  l.wDescr,
						  l.wActive,
						  l.wUpdBy,
						  l.wUpdDt,
						  l.wUserLineGrp,
						  l.wParentCode,
						  l.wCanEdit,
						  l.wCanSelect
                         FROM dbo.mLookUp l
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
               LEFT JOIN dbo.eOperateTranDtl td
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
    ;WITH cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wRefNo, eot.wAgentCodeIn, eot.wCustomerRID FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wRefNo, vot.wAgentCodeIn, vot.wCustomerRID FROM arch.vwOperateTran AS vot
    ),
    cteAllOperateTranSettle AS (
	   SELECT wType, wRealWinLossHKD, wRealWinLossDiffHKD, wOperateTranRID FROM dbo.eOperateTranSettle AS eots
	--    UNION ALL
	--    SELECT wType, wRealWinLossHKD, wRealWinLossDiffHKD, wOperateTranRID FROM arch.vwOperateTranSettle AS vots
    )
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
           ISNULL(ROUND((tmp.wRolling * (dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(tmp.wCustFxRate) / dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(tmp.wCustFxRateDiv)) * tmp.wRatio / 100), 0), 0) AS                                                      wRollingRate,
           ------
           isnull((CASE WHEN tmp.wEndDate = @sEndDate THEN (tsc.wRealWinLossHKD + tsc.wRealWinLossDiffHKD) ELSE 0 END), 0) AS                                                                                                                                                                                   wRealWinLossHKD_Daily,
           ISNULL(ROUND((CASE WHEN tmp.wEndDate = @sEndDate THEN (tmp.wRolling * (dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRate) * dbo.fnZeroThanOneElseValue(tmp.wCustFxRate) / dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(tmp.wCustFxRateDiv)) * tmp.wRatio / 100) ELSE 0 END), 0), 0) AS wRollingRate_Daily,
           ------
           tmp.wCustCommRate
    FROM
           #sShareHolderLst sh
           LEFT JOIN #sOperateList tmp
           ON tmp.wIntroducer = sh.wIntroducerCodeIn
           LEFT JOIN cteAllOperateTran t
           ON t.RowID = tmp.wOperateTranRID
           LEFT JOIN cteAllOperateTranSettle tsc
           ON tsc.wOperateTranRID = t.RowID
          AND tsc.wType = 'CUST'
           LEFT JOIN dbo.mAgent a
           ON a.wAgentCodeIn = sh.wIntroducerCodeIn
           LEFT JOIN dbo.mAgent a1
           ON a1.wAgentCodeIn = t.wAgentCodeIn
           LEFT JOIN dbo.mCustomer mc
           ON mc.RowID = t.wCustomerRID
           LEFT JOIN dbo.mCurrency cu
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
           MAX(m.wSort),
           MAX(m.wIsOperateShare),
           MAX(m.wAgentType),
           'B',
           m.wIntroducerCodeIn,
           m.wIntroducerCode,
           m.wIntroducerCode_Old,
           m.wIntroducerCode_Display,
           ISNULL(m.wIntroducerCName, ''),
           MAX(m.wShare)
    FROM #sWinLossList m
    WHERE m.wRptType = 'D'
    GROUP BY
             m.wIntroducerCodeIn,
             m.wIntroducerCode,
             m.wIntroducerCode_Old,
             m.wIntroducerCode_Display,
             m.wIntroducerCName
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
           MAX(m.wSort),
           MAX(m.wIsOperateShare),
           MAX(m.wAgentType),
           'S',
           m.wIntroducerCodeIn,
           m.wIntroducerCode,
           m.wIntroducerCode_Old,
           m.wIntroducerCode_Display,
           ISNULL(m.wIntroducerCName, ''),
           MAX(m.wShare),
           MAX(m.wIntroducerRemark),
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
    WHERE m.wRptType = 'D'
    GROUP BY
             m.wIntroducerCodeIn,
             m.wIntroducerCode,
             m.wIntroducerCode_Old,
             m.wIntroducerCode_Display,
             m.wIntroducerCName
    -----------------------------------------------------------------------------------------------------
    --INSERT INTO #sWinLossList (wRptType, wIntroducerCodeIn, wRealWinLossHKD, wCapital, wRolling, wWinLoss, wRollingRate)
    --	SELECT 'Z', 'Z', SUM(m.wRealWinLossHKD), SUM(m.wCapital), SUM(m.wRolling), SUM(m.wWinLoss), sum(m.wRollingRate)
    --		FROM #sWinLossList m 
    --		Where wRptType ='D'

    -------------------------------------------------------------------------------
    IF (@pIsSummary = 'N')
        BEGIN
            SELECT
                   wAgentType,
			    wSort,
			    wIsOperateShare,
			    wRptType,
			    wOperateTranRID,
			    wType,
			    wRefNo,
			    wStartDate,
			    wEndDate,
			    wIntroducerCodeIn,
			    wIntroducerCode,
			    wIntroducerCode_Old,
			    wIntroducerCode_Display,
			    wIntroducerCName,
			    wShare,
			    wIntroducerRemark,
			    wAgentCodeIn,
			    wAgentCode_Display,
			    wAgentCName,
			    wCustCName,
			    wCapitalCurrCode,
			    wCapitalCurrCName,
			    wFxRate,
			    wRatio,
			    wGameSite,
			    wGameSiteName,
			    wCapital,
			    wRolling,
			    wWinLoss,
			    wRealWinLossHKD,
			    wRollingRate,
			    wRealWinLossHKD_Daily,
			    wRollingRate_Daily,
			    wCommRate
            FROM #sWinLossList
            ORDER BY
                     wSort, wIntroducerCodeIn, wRptType, wEndDate, wRefNo
        END
    ELSE
        BEGIN
            --SELECT (case WHEN wSort=1 THEN '股東' ELSE '' END), w.wIntroducerCode, w.wIntroducerCode_Old,
            --	wIntroducerCode_Display, wIntroducerCName, wShare/10/10000, wShare/10000, wRollingRate/10000, wRealWinLossHKD /10000,
            --	wRollingRate_Daily/10000, wRealWinLossHKD_Daily /10000
			;WITH cteAuthAccess AS (
				SELECT maaa.wAgentCodeIn,
					ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
					ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU,
					ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_ROOM') THEN maaa.wValue END), 'N') AS wAuRoom,
					ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
					ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS wAuShopping
				FROM dbo.mLookUp mlu
				LEFT JOIN dbo.mAgentAuthAccess maaa
					ON maaa.wAuTypeCode = mlu.wCode
				WHERE mlu.wType = 'AG_AUTH_ACCESS'
					AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_ROOM', 'AU_STORE', 'AU_SHOPPING')
					AND (
						wAgentCodeIn = ISNULL(@pAgentCodeIn, wAgentCodeIn)
						OR @pAgentCodeIn = ''
						)
				GROUP BY maaa.wAgentCodeIn
			)
            SELECT
                w.wAgentType,
			    w.wSort,
			    w.wIsOperateShare,
			    w.wRptType,
			    w.wOperateTranRID,
			    w.wType,
			    w.wRefNo,
			    w.wStartDate,
			    w.wEndDate,
			    w.wIntroducerCodeIn,
			    w.wIntroducerCode,
			    w.wIntroducerCode_Old,
			    w.wIntroducerCode_Display,
			    w.wIntroducerCName,
			    w.wShare,
			    w.wIntroducerRemark,
			    w.wAgentCodeIn,
			    w.wAgentCode_Display,
			    w.wAgentCName,
			    w.wCustCName,
			    w.wCapitalCurrCode,
			    w.wCapitalCurrCName,
			    w.wFxRate,
			    w.wRatio,
			    w.wGameSite,
			    w.wGameSiteName,
			    w.wCapital,
			    w.wRolling,
			    w.wWinLoss,
			    w.wRealWinLossHKD,
			    w.wRollingRate,
			    w.wRealWinLossHKD_Daily,
			    w.wRollingRate_Daily,
			    w.wCommRate,
			    m.RowID,
			    m.wCompNo,
			    m.wCageCodeIn,
			    m.wAgentCode,
			    m.wSubCode,
			    m.wAgentCodeIn,
			    m.wCName,
			    m.wEName,
			    m.wNickName,
			    m.wSex,
			    m.wBirthDate,
			    m.wAddress,
			    m.wTel,
			    m.wTelSMS,
			    m.wTelSMS_Roll,
			    m.wIDType,
			    m.wIDNo,
			    m.wNationality,
			    m.wProvince,
			    m.wLang1,
			    m.wLang2,
			    m.wEmail,
			    m.wRemark,
			    m.wGroupRemark,
			    m.wWebPassword,
			    m.wAgentLevel,
			    m.wUpLvlAgentCodeIn,
			    m.wIntroducerCodeIn,
			    m.wIntroducerCodeIn2,
			    m.wIntroducerRemark,
			    m.wAllLevelAgentCodeIn,
			    m.wMemberCardNo,
			    ISNULL(caa.wAuComm, 'N') AS wAuComm,
			    ISNULL(caa.wAuStore, 'N') as wAuStore,
			    ISNULL(caa.wAuIOU, 'N') as wAuIOU,
			    ISNULL(caa.wAuRoom, 'N') as wAuRoom,
			    m.wAuTicket,
			    m.wAuExp,
			    m.wAuStoreBook,
			    m.wAuOther,
			    m.wAuOtherRemark,
			    m.wRelateAgentCodeIn,
			    m.wAccountType,
			    m.wAccountType1,
			    m.wCreateDate,
			    m.wTerminateDate,
			    m.wLineGrp,
			    m.wStatus,
			    m.wCurAgentCodeIn,
			    m.wCurAgentCode,
			    m.wType,
			    m.wUpdBy,
			    m.wUpdDt,
			    m.wTelSMS_IOU,
			    m.wStoreLock,
			    m.wStoreNegative,
			    m.wSort1,
			    m.wSort2,
			    m.wSort3,
			    m.wShareJoinDate,
			    m.wIsShareGrp,
			    m.wShareLevel,
			    m.wStoreAmt,
			    m.wStoreNoInt,
			    m.wTelSMS_Exp,
			    m.wSmsSingleRoom,
			    m.wTelOther,
			    m.wIntroducerStaff,
			    m.wAuthIdentity,
			    m.wCity,
			    m.wAuthBy,
			    m.wInternalRemark,
			    m.wGroupNo,
			    m.wAgentNo,
			    m.wAgentCode_Src,
			    m.wAgentCode_Old,
			    m.wShareGrp,
			    m.wAgentCode_Display,
			    m.wInternalUse,
			    m.wAcctType,
			    m.wAppliedBy,
			    m.wTitle,
			    m.wTitleOther,
			    m.wLastName,
			    m.wFirstName,
			    m.wPinyin,
			    m.wPhoneOthers,
			    m.wPhoneSameAsSms,
			    m.wSmsTested,
			    m.wWeibo,
			    m.wQQ,
			    m.wFacebook,
			    m.wOtherSocialMedia,
			    m.wPostalCode,
			    m.wStaffReferral,
			    m.wSpokenLang,
			    m.wSpokenOther,
			    m.wWrittenLang,
			    m.wContactMethod,
			    m.wHasNameCard,
			    m.wDtCrt,
			    m.wDtApproved,
			    m.wCountry,
			    m.wTempAppId,
			    m.wPassptExpiry,
			    m.wApprovedby,
			    m.wCrtby,
			    m.wCanBeElite,
			    m.wIsInterestedInGoft,
			    m.wIsBindingMobileSunApps,
			    m.wIsNameCardProvided,
			    m.wOverseasVIPExp,
			    m.wOverseasVIPExpDtl,
			    m.wAgentType,
			    m.wLevelType,
			    m.wHoldStoreCashChip,
			    m.wOperateAppsPwd,
			    m.wFailCnt,
			    m.wOperateAppsDeviceID,
			    m.wTelSMS_OpIntroducer,
			    m.wStoreNegativeAmt,
			    m.wIVRPwd,
			    m.wOccupation,
			    m.wAssetsReport,
			    m.wOverseasTimes,
			    m.wOverseasArea,
			    m.wOverseasFrequency,
			    m.wOtherCageCredit,
			    m.wOtherCage,
			    m.wOtherCageType,
			    m.wPost,
			    ISNULL(caa.wAuShopping, 'N') AS wAuShopping,
			    m.wTelSMS_Foreign,
			    m.wCounty,
			    m.wIOUContractNo,
			    m.wCashIOUContractNo,
			    m.wRelation,
			    m.wRelativeName,
			    m.wRelativeDepartment,
			    m.wAgentCreateAmt,
			    m.wOperateBidPwd,
			    m.wPercentAgent,
			    m.wPercentPlayer,
			    m.wIsDirectCreditAcc,
			    m.wNoIVR,
			    m.wImportRid,
			    m.wFormNumber,
			    m.wViewGrp,
			    m.wWeChat,
			    m.wIDExpireDate,
			    m.wExpTerminate,
			    m.wExpAutoTransfer,
			    m.wSMS_Remark,
			    m.wWhatsapp,
			    m.wLine,
			    m.wExpireDatetime,
			    m.wEliteMember,
			    m.wOthersIDType,
			    m.wTelebetCurrCode,
			    m.wIsSysTelbPw,
			    m.wTelbCashType,
			    m.wLvl2CreditContractNo
			FROM #sWinLossList w
			INNER JOIN dbo.mAgent m
				ON m.wAgentCodeIn = w.wIntroducerCodeIn
			LEFT JOIN cteAuthAccess caa
				ON caa.wAgentCodeIn = m.wAgentCodeIn
            WHERE w.wRptType = 'S'
            ORDER BY
                     w.wSort, m.wSort1, m.wSort2, m.wSort3, w.wRptType, w.wEndDate, w.wRefNo
        END


	IF OBJECT_ID('tempdb..#sShareHolderLst') IS NOT NULL
		DROP TABLE #sShareHolderLst
	IF OBJECT_ID('tempdb..#sOperateList') IS NOT NULL
		DROP TABLE #sOperateList
	IF OBJECT_ID('tempdb..#sWinLossList') IS NOT NULL
		DROP TABLE #sWinLossList

END



GO
