SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCounterRollInfoV2_Offline]
(
    /* 櫃數表 & B數櫃數表 --> Get轉碼記錄
	FROM  [dbo].[spqGetCounterRollInfoV2]
	
    2018-08-13 OP#20985 好E投櫃數表  1. A,B櫃 的籌碼 不用FILTER 走E, BE 的SHOWTYPE  2.好E投 EB 籌碼 一定要包 E+BE 的SHOWTYPE(Save到eCounterBal.wShowType='BE')
	
	*/
    @pCompNo INT,
    @pCageCodeIn VARCHAR(14),
    @pDate DATETIME,
    @pShift VARCHAR(1),
    @pLineGrp NVARCHAR(10),
    @pGroupByCardCode VARCHAR(1), -- Whether group by card code (Y) or not (N)
    @pCounterChipCode VARCHAR(10),
    @pShowType VARCHAR(3) = ''    -- ''=正常, B=B數,EAB/TAB=好E投(顯示'E','BE'的數據)
)
AS
BEGIN
    -------------------------------------------------------------------------------------------------
    DECLARE @sYearMth VARCHAR(6);
    DECLARE @sIsGroupCompSet VARCHAR(1) = '';
    DECLARE @sGroupCount INT;

    SELECT wLocationGrp,
           wChipCode,
           wCurrCode,
           wShowType,
           wCounterChipCode
    INTO #sRollCombo
    FROM RollsMary.dbo.mRollCombo
    GROUP BY wLocationGrp,
             wChipCode,
             wCurrCode,
             wShowType,
             wCounterChipCode;

    --FOR DBML
    --SELECT a.RowID,
    --		a.wCompNo AS rCompNo,
    --		a.wCageCodeIn AS rCageCodeIn,
    --		a.wDate AS rDate,
    --		a.wShift AS rShift,
    --		a.wCounter AS rCounter,
    --		a.wCurrCode AS rCurrCode,
    --		b.wRolling AS rSumRollTot,
    --		b.wRollDateTime AS rLastRollTime,
    --		b.wRolling AS rLastRollAmt,
    --		b.wMthBal AS rMthBal,
    --		a.wCardCode AS rCardCode,
    --		ag.wAgentCodeIn AS rAgentCodeIn,
    --		ag.wAgentCode AS rAgentCode,
    --		ag.wAgentCode_Display AS rAgentCode_Display,
    --		ag.wCName AS rCName,
    --		ag.wEName AS rEName,
    --		ag.wSort1 AS rSort1,
    --		ag.wSort2 AS rSort2,
    --		ag.wSort3 AS rSort3,
    --		ag.wLineGrp AS rLineGrp
    --FROM dbo.eRollTran AS a
    --INNER JOIN dbo.eRollTranDtl AS b ON a.wTranNo = b.wTranNo AND a.wCompNo = b.wCompNo
    --INNER JOIN mAgent ag ON a.wAgentCodeIn = ag.wAgentCodeIn
    --WHERE 1 = 2

    --RETURN
    --------------------------------------------------------------------------------------------------------------------------------
    IF (
       (
           SELECT COUNT(*)
           FROM RollsMary_Offline.dbo.mSettlePeriod
           WHERE wCompNo = @pCompNo
                 AND wCageCodeIn = @pCageCodeIn
                 AND @pDate
                 BETWEEN wStartDate AND wEndDate
       ) > 0
       )
    BEGIN
        SELECT @sYearMth = wYear + wMonth
        FROM RollsMary_Offline.dbo.mSettlePeriod
        WHERE wCompNo = @pCompNo
              AND wCageCodeIn = @pCageCodeIn
              AND @pDate
              BETWEEN wStartDate AND wEndDate;
    END;
    ELSE
    BEGIN
        SELECT @sYearMth = wYear + wMonth
        FROM RollsMary.dbo.mSettlePeriod
        WHERE wCompNo = @pCompNo
              AND wCageCodeIn = @pCageCodeIn
              AND @pDate
              BETWEEN wStartDate AND wEndDate;
    END;

    --DECLARE @sUseArch VARCHAR(1)
    --SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
    DECLARE @sTable VARCHAR(50),
            @sDateTime VARCHAR(20),
            @sUseArcheRollTran VARCHAR(1);

    SET @sTable = 'eRollTran';
    SET @sDateTime = CONCAT(@sYearMth, '01');
    EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
                        @pDateTime = @sDateTime, -- varchar(20)
                        @pUseArch = @sUseArcheRollTran OUTPUT;

    CREATE TABLE #TmpGroupCompSet
    (
        wCompNo INT,
        wCounterChipCode VARCHAR(10)
    );

    -- OP#17948 華克/仁川/悉尼/墨爾本AB數入同一個櫃數表
    -- 用Setting Table去Check, 之後加係table就可以, Set CompNo, 如果有指定ChipCode就入埋, 空白就全個Comp都去晒A櫃	

    INSERT INTO #TmpGroupCompSet
    (
        wCompNo,
        wCounterChipCode
    )
    SELECT 31,
           ''; -- 墨爾本皇冠
    INSERT INTO #TmpGroupCompSet
    (
        wCompNo,
        wCounterChipCode
    )
    SELECT 35,
           ''; -- 韓國華克
    INSERT INTO #TmpGroupCompSet
    (
        wCompNo,
        wCounterChipCode
    )
    SELECT 42,
           ''; -- 韓國仁川
    INSERT INTO #TmpGroupCompSet
    (
        wCompNo,
        wCounterChipCode
    )
    SELECT 52,
           'HKDCNYT'; -- 柬埔寨櫃數表電AB數合併，B數櫃不會出電B
    INSERT INTO #TmpGroupCompSet
    (
        wCompNo,
        wCounterChipCode
    )
    SELECT 53,
           ''; -- 悉尼星城

    SELECT @sGroupCount = COUNT(*)
    FROM #TmpGroupCompSet tgcs
    WHERE tgcs.wCompNo = @pCompNo
          AND
          (
              tgcs.wCounterChipCode = @pCounterChipCode
              OR tgcs.wCounterChipCode = ''
          );

    -- @sIsGroupCompSet 空白就係分開AB數, 'Y' 就只入A數櫃
    IF (@sGroupCount > 0)
        SET @sIsGroupCompSet = 'Y';

    IF @pGroupByCardCode = N'Y'
    BEGIN
        ;WITH cteAllWriteRollTran
         AS (SELECT RowID,
                    wAgentCodeIn,
                    wCompNo,
                    wCardCode,
                    wChipCode,
                    wCurrCode,
                    wTranNo,
                    wShowType,
                    wCounter
             FROM RollsMary_Offline.arch.vwRollTran WITH
                 (NOLOCK)
             WHERE @sUseArcheRollTran = 'Y'
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wCompNo,
                    wCardCode,
                    wChipCode,
                    wCurrCode,
                    wTranNo,
                    wShowType,
                    wCounter
             FROM RollsMary_Offline.dbo.eRollTran WITH
                 (NOLOCK)),
              cteAllReadRollTran
         AS (SELECT vrt.RowID,
                    vrt.wAgentCodeIn,
                    vrt.wCompNo,
                    vrt.wCardCode,
                    vrt.wChipCode,
                    vrt.wCurrCode,
                    vrt.wTranNo,
                    vrt.wShowType,
                    vrt.wCounter
             FROM RollsMary.arch.vwRollTran vrt WITH
                 (NOLOCK)
                 LEFT JOIN cteAllWriteRollTran wrt
                     ON wrt.wTranNo = vrt.wTranNo
             WHERE wrt.wTranNo IS NULL
                   AND @sUseArcheRollTran = 'Y'
             UNION ALL
             SELECT ert.RowID,
                    ert.wAgentCodeIn,
                    ert.wCompNo,
                    ert.wCardCode,
                    ert.wChipCode,
                    ert.wCurrCode,
                    ert.wTranNo,
                    ert.wShowType,
                    ert.wCounter
             FROM RollsMary.dbo.eRollTran ert WITH
                 (NOLOCK)
                 LEFT JOIN cteAllWriteRollTran wrt
                     ON wrt.wTranNo = ert.wTranNo
             WHERE wrt.wTranNo IS NULL),
              cteAllRollTran
         AS (SELECT RowID,
                    wAgentCodeIn,
                    wCompNo,
                    wCardCode,
                    wChipCode,
                    wCurrCode,
                    wTranNo,
                    wShowType,
                    wCounter
             FROM cteAllWriteRollTran
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wCompNo,
                    wCardCode,
                    wChipCode,
                    wCurrCode,
                    wTranNo,
                    wShowType,
                    wCounter
             FROM cteAllReadRollTran),
              cteAllRollTranDtl
         AS (SELECT RowID,
                    wAgentCodeIn,
                    wRolling,
                    wCurrCode,
                    wRollDateTime,
                    wTranNo,
                    wCompNo,
                    wDate,
                    wShift,
                    wCageCodeIn,
                    wMthBal
             FROM RollsMary.arch.vwRollTranDtl WITH
                 (NOLOCK)
             WHERE @sUseArcheRollTran = 'Y'
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wRolling,
                    wCurrCode,
                    wRollDateTime,
                    wTranNo,
                    wCompNo,
                    wDate,
                    wShift,
                    wCageCodeIn,
                    wMthBal
             FROM RollsMary.dbo.eRollTranDtl WITH
                 (NOLOCK)
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wRolling,
                    wCurrCode,
                    wRollDateTime,
                    wTranNo,
                    wCompNo,
                    wDate,
                    wShift,
                    wCageCodeIn,
                    wMthBal
             FROM RollsMary_Offline.arch.vwRollTranDtl WITH
                 (NOLOCK)
             WHERE @sUseArcheRollTran = 'Y'
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wRolling,
                    wCurrCode,
                    wRollDateTime,
                    wTranNo,
                    wCompNo,
                    wDate,
                    wShift,
                    wCageCodeIn,
                    wMthBal
             FROM RollsMary_Offline.dbo.eRollTranDtl WITH
                 (NOLOCK))
        SELECT RollDtl.RowID,
               RollDtl.rCompNo,
               RollDtl.rCageCodeIn,
               RollDtl.rDate,
               RollDtl.rShift,
               RollDtl.rCounter,
               RollDtl.rCurrCode,
               RollDtl.rSumRollTot,
               RollDtl.rLastRollTime,
               RollDtl.rLastRollAmt,
               RollDtl.rMthBal,
               RollDtl.rCardCode,
               ag.wAgentCodeIn AS rAgentCodeIn,
               ag.wAgentCode AS rAgentCode,
               ag.wAgentCode_Display AS rAgentCode_Display,
               ag.wCName AS rCName,
               ag.wEName AS rEName,
               ag.wSort1 AS rSort1,
               ag.wSort2 AS rSort2,
               ag.wSort3 AS rSort3,
               ag.wLineGrp AS rLineGrp
        FROM
        (
            SELECT TOP 100
                   MAX(b.RowID) AS RowID,
                   a.wAgentCodeIn AS wAgentCodeIn,
                   b.wCompNo AS rCompNo,
                   b.wCageCodeIn AS rCageCodeIn,
                   b.wDate AS rDate,
                   b.wShift AS rShift,
                   a.wCounter AS rCounter,
                   b.wCurrCode AS rCurrCode,
                   SUM(b.wRolling) AS rSumRollTot,
                   MAX(b.wRollDateTime) AS rLastRollTime,
                   (
                       SELECT wRolling FROM cteAllRollTranDtl WHERE (RowID = MAX(b.RowID))
                   ) AS rLastRollAmt,
                   (
                       SELECT wMthBal
                       FROM cteAllRollTranDtl AS eRollTranDtl_1
                       WHERE (RowID = MAX(b.RowID))
                   ) AS rMthBal,
                   a.wCardCode AS rCardCode
            FROM cteAllRollTran AS a
                INNER JOIN cteAllRollTranDtl AS b
                    ON a.wTranNo = b.wTranNo
                       AND a.wCompNo = b.wCompNo
                INNER JOIN RollsMary.dbo.mCompany mcamp
                    ON a.wCompNo = mcamp.wCompNo
                INNER JOIN #sRollCombo rc
                    ON rc.wLocationGrp = mcamp.wLocationGrp
                       AND rc.wChipCode = a.wChipCode
                       AND rc.wCurrCode = a.wCurrCode
                       AND rc.wShowType = ISNULL(a.wShowType, '')
            WHERE b.wDate = @pDate
                  AND b.wShift = @pShift
                  AND b.wCageCodeIn = @pCageCodeIn
                  AND
                  (
                      rc.wCounterChipCode = @pCounterChipCode
                      OR ISNULL(@pCounterChipCode, '') = ''
                  )
                  AND
                  (
                      (
                          (
                              ISNULL(a.wShowType, '') IN ( '', 'E' )
                              AND @pShowType = ''
                              AND @sIsGroupCompSet = ''
                          )
                          OR
                          (
                              @sIsGroupCompSet = 'Y'
                              AND @pShowType = ''
                          )
                      )
                      OR
                      ( --2018-08-13 OP#20985 好E投櫃數表 
                          (@pShowType = 'EAB' OR  @pShowType = 'TAB')
                          AND ISNULL(a.wShowType, '') IN ( 'BE', 'E' )
                          AND @sIsGroupCompSet = ''
                      )
                      OR
                      (
                          @pShowType <> ''
                          AND
                          (
                              ISNULL(a.wShowType, '') = @pShowType
                              OR ISNULL(a.wShowType, '') IN ( 'BX', 'BG', 'BE' )
                          )
                          AND @sIsGroupCompSet = ''
                      )
                  )
            GROUP BY b.wCompNo,
                     b.wCageCodeIn,
                     b.wDate,
                     b.wShift,
                     a.wCounter,
                     b.wCurrCode,
                     a.wCardCode,
                     a.wAgentCodeIn
        ) AS RollDtl
            INNER JOIN RollsMary.dbo.mAgent AS ag
                ON RollDtl.wAgentCodeIn = ag.wAgentCodeIn
        WHERE (
                  (
                      @pLineGrp = ''
                      AND ag.wAgentCodeIn NOT IN
                          (
                              SELECT rAgentCodeIn
                              FROM RollsMary.dbo.fnCounterExcludeLineGrp_Ym(@pCompNo, @pCageCodeIn, @sYearMth)
                          )
                  )
                  OR
                  (
                      ag.wLineGrp = @pLineGrp
                      OR ag.wViewGrp = @pLineGrp
                  )
              );
    END;
    ELSE
    BEGIN
        ;WITH cteAllWriteRollTran
         AS (SELECT RowID,
                    wAgentCodeIn,
                    wCompNo,
                    wCardCode,
                    wChipCode,
                    wCurrCode,
                    wTranNo,
                    wShowType,
                    wCounter
             FROM RollsMary_Offline.arch.vwRollTran WITH
                 (NOLOCK)
             WHERE @sUseArcheRollTran = 'Y'
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wCompNo,
                    wCardCode,
                    wChipCode,
                    wCurrCode,
                    wTranNo,
                    wShowType,
                    wCounter
             FROM RollsMary_Offline.dbo.eRollTran WITH
                 (NOLOCK)),
              cteAllReadRollTran
         AS (SELECT vrt.RowID,
                    vrt.wAgentCodeIn,
                    vrt.wCompNo,
                    vrt.wCardCode,
                    vrt.wChipCode,
                    vrt.wCurrCode,
                    vrt.wTranNo,
                    vrt.wShowType,
                    vrt.wCounter
             FROM RollsMary.arch.vwRollTran vrt WITH
                 (NOLOCK)
                 LEFT JOIN cteAllWriteRollTran wrt
                     ON wrt.RowID = vrt.RowID
             WHERE wrt.RowID IS NULL
                   AND @sUseArcheRollTran = 'Y'
             UNION ALL
             SELECT ert.RowID,
                    ert.wAgentCodeIn,
                    ert.wCompNo,
                    ert.wCardCode,
                    ert.wChipCode,
                    ert.wCurrCode,
                    ert.wTranNo,
                    ert.wShowType,
                    ert.wCounter
             FROM RollsMary.dbo.eRollTran ert WITH
                 (NOLOCK)
                 LEFT JOIN cteAllWriteRollTran wrt
                     ON wrt.RowID = ert.RowID
             WHERE wrt.RowID IS NULL),
              cteAllRollTran
         AS (SELECT RowID,
                    wAgentCodeIn,
                    wCompNo,
                    wCardCode,
                    wChipCode,
                    wCurrCode,
                    wTranNo,
                    wShowType,
                    wCounter
             FROM cteAllWriteRollTran
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wCompNo,
                    wCardCode,
                    wChipCode,
                    wCurrCode,
                    wTranNo,
                    wShowType,
                    wCounter
             FROM cteAllReadRollTran),
              cteAllRollTranDtl
         AS (SELECT RowID,
                    wAgentCodeIn,
                    wRolling,
                    wCurrCode,
                    wRollDateTime,
                    wTranNo,
                    wCompNo,
                    wDate,
                    wShift,
                    wCageCodeIn,
                    wMthBal
             FROM RollsMary.arch.vwRollTranDtl WITH
                 (NOLOCK)
             WHERE @sUseArcheRollTran = 'Y'
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wRolling,
                    wCurrCode,
                    wRollDateTime,
                    wTranNo,
                    wCompNo,
                    wDate,
                    wShift,
                    wCageCodeIn,
                    wMthBal
             FROM RollsMary.dbo.eRollTranDtl WITH
                 (NOLOCK)
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wRolling,
                    wCurrCode,
                    wRollDateTime,
                    wTranNo,
                    wCompNo,
                    wDate,
                    wShift,
                    wCageCodeIn,
                    wMthBal
             FROM RollsMary_Offline.arch.vwRollTranDtl WITH
                 (NOLOCK)
             WHERE @sUseArcheRollTran = 'Y'
             UNION ALL
             SELECT RowID,
                    wAgentCodeIn,
                    wRolling,
                    wCurrCode,
                    wRollDateTime,
                    wTranNo,
                    wCompNo,
                    wDate,
                    wShift,
                    wCageCodeIn,
                    wMthBal
             FROM RollsMary_Offline.dbo.eRollTranDtl WITH
                 (NOLOCK))
        SELECT RollDtl.RowID,
               RollDtl.rCompNo,
               RollDtl.rCageCodeIn,
               RollDtl.rDate,
               RollDtl.rShift,
               RollDtl.rCounter,
               RollDtl.rCurrCode,
               RollDtl.rSumRollTot,
               RollDtl.rLastRollTime,
               RollDtl.rLastRollAmt,
               RollDtl.rMthBal,
               RollDtl.rCardCode,
               ag.wAgentCodeIn AS rAgentCodeIn,
               ag.wAgentCode AS rAgentCode,
               ag.wAgentCode_Display AS rAgentCode_Display,
               ag.wCName AS rCName,
               ag.wEName AS rEName,
               ag.wSort1 AS rSort1,
               ag.wSort2 AS rSort2,
               ag.wSort3 AS rSort3,
               ag.wLineGrp AS rLineGrp
        FROM
        (
            SELECT TOP 100
                   MAX(b.RowID) AS RowID,
                   a.wAgentCodeIn AS wAgentCodeIn,
                   b.wCompNo AS rCompNo,
                   b.wCageCodeIn AS rCageCodeIn,
                   b.wDate AS rDate,
                   b.wShift AS rShift,
                   a.wCounter AS rCounter,
                   b.wCurrCode AS rCurrCode,
                   SUM(b.wRolling) AS rSumRollTot,
                   MAX(b.wRollDateTime) AS rLastRollTime,
                   (
                       SELECT wRolling FROM cteAllRollTranDtl WHERE (RowID = MAX(b.RowID))
                   ) AS rLastRollAmt,
                   (
                       SELECT wMthBal
                       FROM cteAllRollTranDtl AS eRollTranDtl_1
                       WHERE (RowID = MAX(b.RowID))
                   ) AS rMthBal,
                   a.wCardCode AS rCardCode
            FROM cteAllRollTran AS a
                INNER JOIN cteAllRollTranDtl AS b
                    ON a.wTranNo = b.wTranNo
                       AND a.wCompNo = b.wCompNo
                INNER JOIN RollsMary.dbo.mCompany mcamp
                    ON a.wCompNo = mcamp.wCompNo
                INNER JOIN #sRollCombo rc
                    ON rc.wLocationGrp = mcamp.wLocationGrp
                       AND rc.wChipCode = a.wChipCode
                       AND rc.wCurrCode = a.wCurrCode
                       AND rc.wShowType = ISNULL(a.wShowType, '')
            WHERE b.wDate = @pDate
                  AND b.wShift = @pShift
                  AND b.wCageCodeIn = @pCageCodeIn
                  AND
                  (
                      rc.wCounterChipCode = @pCounterChipCode
                      OR ISNULL(@pCounterChipCode, '') = ''
                  )
                  AND
                  (
                      (
                          (
                              ISNULL(a.wShowType, '') IN ( '', 'E' )
                              AND @pShowType = ''
                              AND @sIsGroupCompSet = ''
                          )
                          OR
                          (
                              @sIsGroupCompSet = 'Y'
                              AND @pShowType = ''
                          )
                      )
                      OR
                      ( --2018-08-13 OP#20985 好E投櫃數表 
                          (@pShowType = 'EAB' OR  @pShowType = 'TAB')
                          AND ISNULL(a.wShowType, '') IN ( 'BE', 'E' )
                          AND @sIsGroupCompSet = ''
                      )
                      OR
                      (
                          @pShowType <> ''
                          AND
                          (
                              ISNULL(a.wShowType, '') = @pShowType
                              OR ISNULL(a.wShowType, '') IN ( 'BX', 'BG', 'BE' )
                          )
                          AND @sIsGroupCompSet = ''
                      )
                  )
            GROUP BY b.wCompNo,
                     b.wCageCodeIn,
                     b.wDate,
                     b.wShift,
                     a.wCounter,
                     b.wCurrCode,
                     a.wCardCode,
                     a.wAgentCodeIn
        ) AS RollDtl
            INNER JOIN RollsMary.dbo.mAgent AS ag
                ON RollDtl.wAgentCodeIn = ag.wAgentCodeIn
        WHERE (
                  (
                      @pLineGrp = ''
                      AND ag.wAgentCodeIn NOT IN
                          (
                              SELECT rAgentCodeIn
                              FROM RollsMary.dbo.fnCounterExcludeLineGrp_Ym(@pCompNo, @pCageCodeIn, @sYearMth)
                          )
                  )
                  OR
                  (
                      ag.wLineGrp = @pLineGrp
                      OR ag.wViewGrp = @pLineGrp
                  )
              );

    END;


    IF OBJECT_ID('tempdb..#sRollCombo') IS NOT NULL
        DROP TABLE #sRollCombo;
    IF OBJECT_ID('tempdb..#TmpGroupCompSet') IS NOT NULL
        DROP TABLE #TmpGroupCompSet;
END;
GO
