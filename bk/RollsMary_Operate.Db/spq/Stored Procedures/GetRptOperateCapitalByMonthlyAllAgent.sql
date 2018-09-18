CREATE  PROCEDURE [spq].[GetRptOperateCapitalByMonthlyAllAgent]
(
/*
		版面:	股東個人交貨月報表,79.股東個人交貨月報表,80.股東個人交貨月報表(Summary)
		Remark: 20170518 R#30577 加上wLineGrp處理 獲取所有wAgentCodeIn,用以過濾外線		@ExportPDFReport@ExportExcelReport,  function
		exec [spq].[GetRptOperateCapitalByMonthlyAllAgent] '', '201302', null, null,1, 0

	*/
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6),
	@pFromDate DATETIME = NULL,
	@pToDate DATETIME = NULL,
	@pIntroduceMode AS INT,		-- 0 - All, 1 - Main Introduce, 2 - Other Introduce	 (no use)	
	@pOperateCompRID	AS BIGINT
)
AS
BEGIN
    SET NOCOUNT ON

    CREATE TABLE #sShareHolderLst (
                 wSort INT,
                 wIsOperateShare			VARCHAR(1),
                 --wIntroducerCode_Display	NVARCHAR(30) NOT NULL,
                 wIntroducerCodeIn		varchar(14) NOT NULL,
                 --wIntroducerCName			NVARCHAR(1000) NULL DEFAULT '',
                 wTelSMS					NVARCHAR(1000) NULL DEFAULT '',
                 wRemark					NVARCHAR(1000) NULL DEFAULT '',
                 wShare					NUMERIC(23, 4)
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
                 --wGameSiteName			NVARCHAR(30),
                 wCapital				NUMERIC(18, 4) DEFAULT 0,
                 wRolling				NUMERIC(18, 4) DEFAULT 0,
                 wWinLoss				NUMERIC(18, 4) DEFAULT 0,
                 wRatio					NUMERIC(18, 4) DEFAULT 0,
                 wCustCommRate			NUMERIC(18, 4) DEFAULT 0
    );
  

	CREATE TABLE #sAgentList(
		wAgentCodeIn	VARCHAR(14)
	
	)

	/*for demo
	DECLARE @sAgentList AS TABLE (
		wAgentCodeIn	VARCHAR(14)
	)
	SELECT * FROM @sAgentList RETURN;
	*/

    SET @pFromDate = CONVERT(DATE, @pFromDate);
    SET @pToDate = CONVERT(DATE, @pToDate);
    -----------------------------------------------------------------------------------
    --DECLARE @sStartDate DATETIME;
    --DECLARE @sEndDate   DATETIME;
    DECLARE @rate INT;
    DECLARE @shareRate INT;
    DECLARE @sDefaultMainCompNo INT;
    DECLARE @sIsMainIntroduce VARCHAR(1)
    SET @rate = 10000;
    SET @shareRate = 10000000 * 10;
    SET @sIsMainIntroduce = (CASE WHEN @pIntroduceMode = 0 THEN '' WHEN @pIntroduceMode = 1 THEN 'Y' ELSE 'N' END)
    -----------------------------------------------------------------------------------
    --SELECT
    --       @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, '')
    --IF (@pFromDate IS NOT NULL
    -- OR @pToDate IS NOT NULL)
    --    BEGIN
    --        SET @sStartDate = CONVERT(DATE, @pFromDate);
    --        SET @sEndDate = CONVERT(DATE, @pToDate);
    --    END
    --ELSE
    --    BEGIN
    --        SELECT TOP 1
    --               @sStartDate = wStartDate,
    --               @sEndDate = wEndDate
    --        FROM mSettlePeriod
    --        WHERE wCompNo = @sDefaultMainCompNo
    --          AND dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYearMth
    --    END
    -----------------------------------------------------------------------------------
    --- Add Share List
    INSERT INTO #sShareHolderLst
    SELECT
           1,
           'Y' AS  wIsOperateShare,
           --mg.wAgentCode_Display,
           e.wAgentCodeIn,
           --mg.wCName,
           e.wTelSMS,
           e.wRemark,
           (ISNULL(wShare,0)* @shareRate) AS wShare
    FROM
           mOperateCompDtl e
           INNER JOIN mOperateComp oc
           ON oc.RowID = e.wOperateCompRID
		   --And oc.wMain = 1
           --LEFT JOIN mAgent mg
           --ON mg.wAgentCodeIn = e.wAgentCodeIn
    WHERE ISNULL(e.wAgentCodeIn, '') <> ''
     AND (CONVERT(DATE, e.wTerminatedDatetime) >= @pFromDate OR e.wTerminatedDatetime IS NULL)
      AND (@pAgentCodeIn = ''
        OR e.wAgentCodeIn = @pAgentCodeIn)
    --- Add Other Introducer Not at ShareList
    INSERT INTO #sShareHolderLst
    SELECT
           2,
           'N' AS wIsOperateShare,
           --mg.wAgentCode_Display,
           d.wIntroducer,
           --mg.wCName,
           '',
           '',
           0 AS   wShare
    FROM
           eOperateTranDtl d
           INNER JOIN eOperateTranComp tc
           ON tc.wOperateTranRID = d.wOperateTranRID
           --LEFT JOIN mAgent mg
           --ON mg.wAgentCodeIn = d.wIntroducer
    WHERE (@pAgentCodeIn = ''
        OR d.wIntroducer = @pAgentCodeIn)
      AND d.wStatusOperate = '11'
      AND d.wIntroducer NOT IN (SELECT
                                       s.wIntroducerCodeIn
                                FROM #sShareHolderLst s)
    GROUP BY
             --mg.wAgentCode_Display,
             d.wIntroducer
             --mg.wCName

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
               p.RowID AS  wOperateTranRID,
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
               --l.wTitle AS wGameSiteName,
               pde.wCapital,
               pd.wMutiplyPercentage AS wRatio,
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
               --LEFT JOIN(SELECT
               --                 *
               --          FROM mLookUp l
               --          WHERE l.wType = 'OPERATESITE')l
               --ON pd.wGameSite = l.wCode
        WHERE (@pAgentCodeIn = ''
            OR p.wIntroducer = @pAgentCodeIn)
          AND (p.wStatus = '4'
           AND p.wEndDate BETWEEN @pFromDate AND  @pToDate)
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
               --t.wGameSiteName,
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
                 t.wGameSite
                 --t.wGameSiteName
    --Select * from #sOperateList;return;
    --------------------------------------------------------------------------------
    -- Customer Win/Loss
    INSERT INTO #sAgentList
    SELECT
           t.wAgentCodeIn
    FROM
           #sShareHolderLst sh
           LEFT JOIN #sOperateList tmp
           ON tmp.wIntroducer = sh.wIntroducerCodeIn
           LEFT JOIN eOperateTran t
           ON t.RowID = tmp.wOperateTranRID
          -- LEFT JOIN eOperateTranSettle tsc
          -- ON tsc.wOperateTranRID = t.RowID
          --AND tsc.wType = 'CUST'
           --LEFT JOIN mAgent a
           --ON a.wAgentCodeIn = sh.wIntroducerCodeIn
           --LEFT JOIN mAgent a1
           --ON a1.wAgentCodeIn = t.wAgentCodeIn
           --LEFT JOIN mCustomer mc
           --ON mc.RowID = t.wCustomerRid
           --LEFT JOIN mCurrency cu
           --ON cu.wCurrCode = tmp.wCapitalCurrCode
	GROUP BY t.wAgentCodeIn
    
	SELECT * FROM #sAgentList WHERE ISNULL(wAgentCodeIn,'') <> ''

	IF OBJECT_ID('tempdb..#sShareHolderLst') IS NOT NULL
		DROP TABLE #sShareHolderLst
	IF OBJECT_ID('tempdb..#sOperateList') IS NOT NULL
		DROP TABLE #sOperateList
	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
END