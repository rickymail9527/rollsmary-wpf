SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNKPI_GetMarkerList]
(
	@pUsrRid AS BIGINT,
    @pYearMth AS VARCHAR(6),
	@pShowType AS VARCHAR(20),  --CurMthIOU, CurMthRTN, All
	@pSearchKey AS NVARCHAR(50),
	@pPageNum INT = 1,
    @pPageSize INT = 50
)
AS
--DECLARE @pUsrRid AS BIGINT = 10000000011226,
--        @pYearMth AS VARCHAR(6) = '201802',
--        @pShowType AS VARCHAR(20) = '', --CurMthIOU, CurMthRTN, All
--        @pSearchKey AS NVARCHAR(50) = '',
--        @pPageNum INT = 1,
--        @pPageSize INT = 50;
BEGIN
    SET NOCOUNT ON;

    --SET @pYearMth = '201802';

    --DECLARE @sRtn TABLE
    --  (
    --      wAgentCodeIn VARCHAR(14),
    --wAgentCode_Display NVARCHAR(30),
    --wAgentCName NVARCHAR(30),
    --wAgentNickName NVARCHAR(40),
    --wRefNo VARCHAR(30),
    --wAmount DECIMAL(18, 4),
    --wAmountHKD DECIMAL(18, 4), -- amountHKD
    --wCurrCode VARCHAR(3),
    --wCurMthSetAmt DECIMAL(18, 4),
    --wCurMthSetAmtHKD DECIMAL(18, 4), --r type
    --wOutStandingAmt DECIMAL(18, 4), -- (wamount - wtotsetamt)
    --wOutStandingAmtHKD DECIMAL(18, 4),
    --wCheckOutDateTime DATETIME2(7),     -- 借貸日期
    --wLatestReturnDateTime DATETIME2(7), -- 最後還款日期
    --wStatus CHAR(1),-- O type status
    --wIsCurMthIOU VARCHAR(1), --
    --wIsCurMthRTN VARCHAR(1) --
    --  );
    --  SELECT *
    --  FROM @sRtn AS sr;
    --  RETURN;

	
    DECLARE @sCurYearMth VARCHAR(6),
            @sCurDateTime DATETIME2(7),
            @sCurMonthStartDateTime DATETIME2(7),
            @sCurMonthEndDateTime DATETIME2(7),
            @sIsCurrent VARCHAR(1) = 'Y';

    SELECT @sCurYearMth = wCurYearMth,
           @sCurDateTime = wCurDateTime,
           @sCurMonthStartDateTime = wCurMonthStartDateTime,
           @sCurMonthEndDateTime = wCurMonthEndDateTime,
           @sIsCurrent = wIsCurrent
    FROM dbo.fnGetMD_MthPeriod(@pYearMth);

    DECLARE @Role VARCHAR(10);

    SELECT @Role = wRole
    FROM dbo.eTeamMembers
    WHERE wUsrRID = @pUsrRid
          AND wStatus = 'A'
          AND
          (
              (
                  wYearMth = @pYearMth
                  AND @sIsCurrent = 'N'
              )
              OR
              (
                  wYearMth = ''
                  AND @sIsCurrent = 'Y'
              )
          );

    --SELECT DISTINCT
    --       wAgentCodeIn
    --INTO #AgentList
    --FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @pYearMth, '', @Role, @sIsCurrent, '');

	DECLARE @pJsonOutput NVARCHAR(MAX);
	EXEC spq.GetMDKPI_AgentFollow @pUsrRid = @pUsrRid,                       
								  @pYearMth = @pYearMth,               
								  @pLineGrp = '',                    
								  @pRole = @Role,                  
								  @pIsCurrent = @sIsCurrent,                  
								  @pTeamList = '',                    
								  @pJsonOutput = @pJsonOutput OUTPUT;

		SELECT DISTINCT
		       wAgentCodeIn
		INTO #AgentList
		--FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @pYearMth, '', @Role, @sIsCurrent, '')
		FROM
		OPENJSON(@pJsonOutput)
		WITH
		(
			wTeamRID BIGINT '$.wTeamRID',
			wGroupID NVARCHAR(100) '$.wGroupID',
			wUsrRiD BIGINT '$.wUsrRiD',
			wRole VARCHAR(10) '$.wRole',
			wLvlAgentCodeIn VARCHAR(14) '$.wLvlAgentCodeIn',
			wAgentCodeIn VARCHAR(14) '$.wAgentCodeIn',
			wIsFollow VARCHAR(1) '$.wIsFollow', -- 'Y' = Follow Agent    
			wKPIDevelopmentRateType VARCHAR(10) '$.wKPIDevelopmentRateType',
			wIncludeCreditRatioTarget VARCHAR(1) '$.wIncludeCreditRatioTarget',
			wIsBossSpecial VARCHAR(1) '$.wIsBossSpecial'
		) AS faf

    SELECT *
    INTO #SettlePeriod
    FROM dbo.mSettlePeriod AS mSettlePeriod
    WHERE mSettlePeriod.wCompNo = 95
          AND mSettlePeriod.wCageCodeIn = '9500000001'
          AND (mSettlePeriod.wYear + mSettlePeriod.wMonth) = @pYearMth;

    SELECT wCurr AS wCurrCode,
           wToCurr AS wToCurrCode,
           wFxRate,
           'D' AS wRateType
    INTO #sCurrRate
    FROM dbo.fnGetCurrListByDate('HKD', '', dbo.fnUTC8Now());



    WITH cteRTN AS
    (
        SELECT et.wAgentCodeIn,
               et.wRefNo,
               et.wCurrCode,
               (sp.wYear + sp.wMonth) AS wYearMth,
               MAX(ISNULL(et.wCheckOutDateTime, et.wCurDateTime)) AS wMthReturnDateTime,
               SUM(et.wAmount) AS wAmount,
               SUM(et.wAmount) * (CASE
                                      WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                          1 / ISNULL(scr.wFxRate, 1)
                                      ELSE
                                          et.wFxRate
                                  END
                                 ) AS wAmountHKD
        FROM #AgentList AS al
        INNER JOIN dbo.eIOUTran AS et
            ON al.wAgentCodeIn = et.wAgentCodeIn
        INNER JOIN #SettlePeriod AS sp
            ON ISNULL(et.wCheckOutDateTime, et.wCurDateTime) >= sp.wStartDateTime
               AND ISNULL(et.wCheckOutDateTime, et.wCurDateTime) <= sp.wEndDateTime
        LEFT JOIN #sCurrRate AS scr
            ON et.wCurrCode = scr.wToCurrCode
        WHERE et.wTranType IN ( 'CIR', 'IR', 'SR','PR' )
        GROUP BY et.wAgentCodeIn,
                 et.wRefNo,
                 et.wCurrCode,
                 (sp.wYear + sp.wMonth),
                 (CASE
                      WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                          1 / ISNULL(scr.wFxRate, 1)
                      ELSE
                          et.wFxRate
                  END
                 )
        UNION
        SELECT et.wAgentCodeIn,
               et.wRefNo,
               et.wCurrCode,
               (sp.wYear + sp.wMonth) AS wYearMth,
               MAX(ISNULL(et.wCheckOutDateTime, et.wCurDateTime)) AS wMthReturnDateTime,
               SUM(et.wAmount) AS wAmount,
               SUM(et.wAmount) * (CASE
                                      WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                          1 / ISNULL(scr.wFxRate, 1)
                                      ELSE
                                          et.wFxRate
                                  END
                                 ) AS wAmountHKD
        FROM #AgentList AS al
        INNER JOIN dbo.eSpecialIOUTran AS et
            ON al.wAgentCodeIn = et.wAgentCodeIn
        INNER JOIN #SettlePeriod AS sp
            ON ISNULL(et.wCheckOutDateTime, et.wCurDateTime) >= sp.wStartDateTime
               AND ISNULL(et.wCheckOutDateTime, et.wCurDateTime) <= sp.wEndDateTime
        LEFT JOIN #sCurrRate AS scr
            ON et.wCurrCode = scr.wToCurrCode
        WHERE et.wTranType IN ( 'CIR', 'IR', 'SR')
        GROUP BY et.wAgentCodeIn,
                 et.wRefNo,
                 et.wCurrCode,
                 (sp.wYear + sp.wMonth),
                 (CASE
                      WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                          1 / ISNULL(scr.wFxRate, 1)
                      ELSE
                          et.wFxRate
                  END
                 )
    ),
         cteIOU AS
    (
        SELECT et.wAgentCodeIn,
               et.wRefNo,
               et.wStatus,
               et.wCurrCode,
               (sp.wYear + sp.wMonth) AS wYearMth,
               ISNULL(et.wCheckOutDateTime, et.wCurDateTime) AS wCheckOutDateTime,
               et.wAmount,
               et.wAmount * (CASE
                                 WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                     1 / ISNULL(scr.wFxRate, 1)
                                 ELSE
                                     et.wFxRate
                             END
                            ) AS wAmountHKD,
               (et.wAmount - et.wTotSetAmt) AS wOutStandingAmt,
               (et.wAmount - et.wTotSetAmt) * (CASE
                                                   WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                                       1 / ISNULL(scr.wFxRate, 1)
                                                   ELSE
                                                       et.wFxRate
                                               END
                                              ) AS wOutStandingAmtHKD
        FROM #AgentList AS al
        INNER JOIN dbo.eIOUTran AS et
            ON al.wAgentCodeIn = et.wAgentCodeIn
        INNER JOIN #SettlePeriod AS sp
            ON ISNULL(et.wCheckOutDateTime, et.wCurDateTime) >= sp.wStartDateTime
               AND ISNULL(et.wCheckOutDateTime, et.wCurDateTime) <= sp.wEndDateTime
        LEFT JOIN #sCurrRate AS scr
            ON et.wCurrCode = scr.wToCurrCode
        WHERE et.wTranType IN ( 'SO', 'IO', 'CIO','PO' )
        UNION
        SELECT et.wAgentCodeIn,
               et.wRefNo,
               et.wStatus,
               et.wCurrCode,
               (msp.wYear + msp.wMonth) AS wYearMth,
               ISNULL(et.wCheckOutDateTime, et.wCurDateTime) AS wCheckOutDateTime,
               et.wAmount,
               et.wAmount * (CASE
                                 WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                     1 / ISNULL(scr.wFxRate, 1)
                                 ELSE
                                     et.wFxRate
                             END
                            ) AS wAmountHKD,
               (et.wAmount - et.wTotSetAmt) AS wOutStandingAmt,
               (et.wAmount - et.wTotSetAmt) * (CASE
                                                   WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                                       1 / ISNULL(scr.wFxRate, 1)
                                                   ELSE
                                                       et.wFxRate
                                               END
                                              ) AS wOutStandingAmtHKD
        FROM cteRTN AS rt
        INNER JOIN dbo.eIOUTran AS et
            ON rt.wRefNo = et.wRefNo
		INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = et.wPeriodCodeIn
        --INNER JOIN #SettlePeriod AS sp
        --    ON ISNULL(et.wCheckOutDateTime, et.wCurDateTime) >= sp.wStartDateTime
        --       AND ISNULL(et.wCheckOutDateTime, et.wCurDateTime) <= sp.wEndDateTime
        LEFT JOIN #sCurrRate AS scr
            ON et.wCurrCode = scr.wToCurrCode
        WHERE et.wTranType IN ( 'SO', 'IO', 'CIO','PO' )
        UNION
        SELECT et.wAgentCodeIn,
               et.wRefNo,
               et.wStatus,
               et.wCurrCode,
               (sp.wYear + sp.wMonth) AS wYearMth,
               ISNULL(et.wCheckOutDateTime, et.wCurDateTime) AS wCheckOutDateTime,
               et.wAmount,
               et.wAmount * (CASE
                                 WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                     1 / ISNULL(scr.wFxRate, 1)
                                 ELSE
                                     et.wFxRate
                             END
                            ) AS wAmountHKD,
               (et.wAmount - et.wTotSetAmt) AS wOutStandingAmt,
               (et.wAmount - et.wTotSetAmt) * (CASE
                                                   WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                                       1 / ISNULL(scr.wFxRate, 1)
                                                   ELSE
                                                       et.wFxRate
                                               END
                                              ) AS wOutStandingAmtHKD
        FROM #AgentList AS al
        INNER JOIN dbo.eSpecialIOUTran AS et
            ON al.wAgentCodeIn = et.wAgentCodeIn
        INNER JOIN #SettlePeriod AS sp
            ON ISNULL(et.wCheckOutDateTime, et.wCurDateTime) >= sp.wStartDateTime
               AND ISNULL(et.wCheckOutDateTime, et.wCurDateTime) <= sp.wEndDateTime
        LEFT JOIN #sCurrRate AS scr
            ON et.wCurrCode = scr.wToCurrCode
        WHERE et.wTranType IN ( 'SO', 'IO', 'CIO' )
        UNION
        SELECT et.wAgentCodeIn,
               et.wRefNo,
               et.wStatus,
               et.wCurrCode,
               (msp.wYear + msp.wMonth) AS wYearMth,
               ISNULL(et.wCheckOutDateTime, et.wCurDateTime) AS wCheckOutDateTime,
               et.wAmount,
               et.wAmount * (CASE
                                 WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                     1 / ISNULL(scr.wFxRate, 1)
                                 ELSE
                                     et.wFxRate
                             END
                            ) AS wAmountHKD,
               (et.wAmount - et.wTotSetAmt) AS wOutStandingAmt,
               (et.wAmount - et.wTotSetAmt) * (CASE
                                                   WHEN ISNULL(et.wRateType, 'D') = 'D' THEN
                                                       1 / ISNULL(scr.wFxRate, 1)
                                                   ELSE
                                                       et.wFxRate
                                               END
                                              ) AS wOutStandingAmtHKD
        FROM cteRTN AS rt
        INNER JOIN dbo.eSpecialIOUTran AS et
            ON rt.wRefNo = et.wRefNo
		INNER JOIN dbo.mSettlePeriod AS msp ON msp.wPeriodCodeIn = et.wPeriodCodeIn
        --INNER JOIN #SettlePeriod AS sp
        --    ON ISNULL(et.wCheckOutDateTime, et.wCurDateTime) >= sp.wStartDateTime
        --       AND ISNULL(et.wCheckOutDateTime, et.wCurDateTime) <= sp.wEndDateTime
        LEFT JOIN #sCurrRate AS scr
            ON et.wCurrCode = scr.wToCurrCode
        WHERE et.wTranType IN ( 'SO', 'IO', 'CIO' )
    ),
         cteLastRtnDate AS
    (
        SELECT et.wRefNo,
               MAX(ISNULL(et.wCheckOutDateTime, et.wCurDateTime)) AS wLastSettleDate
        FROM cteIOU AS iou
        INNER JOIN dbo.eIOUTran AS et
            ON iou.wRefNo = et.wRefNo
        WHERE et.wTranType IN ( 'CIR', 'IR', 'SR','PR' )
        GROUP BY et.wRefNo
		UNION
		SELECT et.wRefNo,
               MAX(ISNULL(et.wCheckOutDateTime, et.wCurDateTime)) AS wLastSettleDate
        FROM cteIOU AS iou
        INNER JOIN dbo.eSpecialIOUTran AS et
            ON iou.wRefNo = et.wRefNo
        WHERE et.wTranType IN ( 'CIR', 'IR', 'SR' )
        GROUP BY et.wRefNo
    )
    SELECT DISTINCT
           iou.wAgentCodeIn,
           ag.wAgentCode_Display,
           ag.wCName AS wAgentCName,
           ag.wNickName AS wAgentNickName,
           iou.wRefNo,
           ROUND((iou.wAmount / 10000), 0, 1) AS wAmount,
           ROUND((iou.wAmountHKD / 10000), 0, 1) AS wAmountHKD,
           iou.wCurrCode,
           ROUND((rtn.wAmount / 10000), 0, 1) AS wCurMthSetAmt,
           ROUND((rtn.wAmountHKD / 10000), 0, 1) AS wCurMthSetAmtHKD,
           ROUND((iou.wOutStandingAmt / 10000), 0, 1) AS wOutStandingAmt,
           ROUND((iou.wOutStandingAmtHKD / 10000), 0, 1) AS wOutStandingAmtHKD,
           iou.wCheckOutDateTime,
           lr.wLastSettleDate,
           iou.wStatus,
           IIF(iou.wYearMth = @pYearMth, 'Y', 'N') AS wIsCurMthIOU,
           IIF(rtn.wMthReturnDateTime IS NOT NULL, 'Y', 'N') AS wIsCurMthRTN
    FROM cteIOU AS iou
    INNER JOIN dbo.mAgent AS ag
        ON iou.wAgentCodeIn = ag.wAgentCodeIn
    LEFT JOIN cteRTN AS rtn
        ON iou.wRefNo = rtn.wRefNo
    LEFT JOIN cteLastRtnDate AS lr
        ON iou.wRefNo = lr.wRefNo
    WHERE (
              (
                  @pShowType = 'CurMthIOU'
                  AND iou.wYearMth = @pYearMth
              )
              OR
              (
                  @pShowType = 'CurMthRTN'
                  AND rtn.wMthReturnDateTime IS NOT NULL
              )
              OR (@pShowType = '')
          )
          AND
          (
              @pSearchKey = ''
              OR ag.wAgentCode_Display LIKE '%' + @pSearchKey + '%'
              OR ag.wAgentCode LIKE '%' + @pSearchKey + '%'
              OR ag.wCName LIKE '%' + @pSearchKey + '%'
              OR ag.wEName LIKE '%' + @pSearchKey + '%'
              OR iou.wRefNo = @pSearchKey
          )
    ORDER BY ag.wAgentCode_Display OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);


    IF OBJECT_ID('tempdb..#AgentList') IS NOT NULL
        DROP TABLE #AgentList;
    IF OBJECT_ID('tempdb..#SettlePeriod') IS NOT NULL
        DROP TABLE #SettlePeriod;
    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;


END;





GO
