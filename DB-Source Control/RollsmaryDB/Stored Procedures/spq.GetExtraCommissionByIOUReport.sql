SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExtraCommissionByIOUReport]
    (
      /*
		exec spq.GetExtraCommissionByIOUReport '', 0, '', '201809', '', '2018-10-30', ''
		*/
      @pLocationGrp VARCHAR(30) = '' ,
      @pCompNo INT ,
      @pAgentCodeIn AS VARCHAR(14) = '' ,
      @pYearMth AS VARCHAR(6) = '' ,
      @pRefNo AS VARCHAR(15) = '' ,
      @pSettleDate DATETIME , --用于計算Marker 單是否過期
      @pLineGrp AS NVARCHAR(10) = '',
	  @pIncludeInactiveAccount AS VARCHAR(1)= '' -- varchar(1)
    )
AS
    BEGIN
        SET NOCOUNT ON;	
        DECLARE @pCurDate DATE ,
            @sShiftStartDateTime DATETIME2(7) ,--8月31 第1更 開始時間				
            @sBase INT = 10000;		

        SELECT  @sShiftStartDateTime = MIN(cs.wStartDateTime)
        FROM    dbo.eCompShift AS cs
        WHERE   cs.wDate >= '2015'
                AND cs.wShift = '1';
        SET @pSettleDate = CONVERT(DATE, @pSettleDate);
        SET @pCurDate = @pSettleDate;
	 
        SET @pCompNo = ISNULL(@pCompNo, 0);
	
		-- dbml
		/*
        DECLARE @sRtnList TABLE
            (
              wCompNo INT ,
              wCompName NVARCHAR(30) ,
              wLocationGrp VARCHAR(15) ,
              wLocationGrpName NVARCHAR(50) ,
              wCageCodeIn VARCHAR(14) ,
              wCageName NVARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode_Display NVARCHAR(30) ,
              wAgentCode_Old NVARCHAR(30) ,
              wAgentCode NVARCHAR(20) ,
              wAgentName NVARCHAR(30) ,
              wIOURefNo VARCHAR(15) ,
              wCreditDay INT ,
              wCurDateTime DATETIME2(7) ,
              wExpireDate DATETIME2(7) ,
              wIOUAmount NUMERIC(18, 4) ,
              wOutstandingAmt NUMERIC(18, 4) ,
              wInterestAmt NUMERIC(18, 4) ,
             -- wRollTypeCode VARCHAR(5) ,
              wCurrCode VARCHAR(3) ,
              wFxRate NUMERIC(12, 6) ,
              wYearMth VARCHAR(6) ,
              wBorrower NVARCHAR(100) ,
              wRolling NUMERIC(18, 4) ,
              wI_Roll NUMERIC(18, 4) ,
              wI_RollRateDiff NUMERIC(12, 6) ,
              wCI_Roll NUMERIC(18, 4) ,
              wCI_RollRateDiff NUMERIC(12, 6) ,
              --wBasicRate NUMERIC(12, 6) ,
              wTotBasicRate NUMERIC(18, 4) ,
              wIOURateDiff NUMERIC(18, 4) ,
              wTotIOURateDiff NUMERIC(18, 4) ,
              wTotIOURateDiffHKD NUMERIC(18, 4) ,
              wRptStatus VARCHAR(30)
            );
        SELECT  *
        FROM    @sRtnList;
        RETURN;
		*/


        CREATE TABLE #ResultList
            (
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode_Display NVARCHAR(30) ,
              wAgentCode_Old NVARCHAR(30) ,
              wAgentName NVARCHAR(30) ,
              wAgentCode NVARCHAR(20) ,
              wIOURefNo VARCHAR(15) ,
              wCreditDay INT ,
              wCurDateTime DATETIME2(7) ,
              wIsIOUOverdue VARCHAR(1) ,
              wExpireDate DATETIME2(7) ,
              wIOUAmount NUMERIC(18, 4) ,
              wOutstandingAmt NUMERIC(18, 4) ,
              wRolling NUMERIC(18, 4) ,
              wI_Roll NUMERIC(18, 4) ,
              wI_RollRateDiff NUMERIC(12, 6) ,
              wCI_Roll NUMERIC(18, 4) ,
              wCI_RollRateDiff NUMERIC(12, 6) ,
            -- wRollTypeCode VARCHAR(5) ,
              wCurrCode VARCHAR(3) ,
              wFxRate NUMERIC(12, 6) ,
              wYearMth VARCHAR(6) ,
              wBorrower NVARCHAR(100) ,
            
            --wBasicRate NUMERIC(12, 6) ,
              wTotBasicRate NUMERIC(18, 4) ,
              wIOURateDiff NUMERIC(18, 4) ,
              wTotIOURateDiff NUMERIC(18, 4) ,
              wTotIOURateDiffHKD NUMERIC(18, 4) ,
              wRptStatus VARCHAR(30)
            );

		CREATE TABLE #sRateList
		(
			wCompNo INT,
			wCageCodeIn VARCHAR(14), 
    		wRollTypeCode VARCHAR(10) ,
			wPlayType VARCHAR(10) ,
			wChipCode VARCHAR(10) ,
			wCurrCode VARCHAR(3) ,
			wAgentCodeIn VARCHAR(14) ,
			wLvlAgentCodeIn VARCHAR(14) ,
			wCommRate NUMERIC(18,6) DEFAULT 0,
			wDiffRate NUMERIC(18,6) DEFAULT 0,
			wDrinkRate NUMERIC(18,6) DEFAULT 0,
			wIsRewards VARCHAR(1)
		);
	
        DECLARE @sIsSettled VARCHAR(1);
		--2018-10-04 @sEndDateStr用于Check Agent 是否是股東的時間Filter(dbo.eCreditTran wCurDateTime<=@sEndDateStr), 算M特批佣金差額
        DECLARE @sEndDateStr VARCHAR(8) ,
            @sDefaultMainCompNo INT = 95 ,
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

        SELECT  @sEndDateStr = CONVERT(VARCHAR(8), wEndDate, 112)
        FROM    dbo.mSettlePeriod
        WHERE   wCompNo = @sDefaultMainCompNo
                AND wCageCodeIn = @sDefaultMainCageCodeIn
                AND wYear + wMonth = @pYearMth;

	--Check是否月結
        IF EXISTS ( SELECT  1
                    FROM    dbo.eSettleTran AS s
                    WHERE   (s.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') --所有戶口都是一起月結的
                            AND s.wYearMth = @pYearMth )
            BEGIN
                SET @sIsSettled = 'Y';
            END;
	
	--2018-10-11 加上月結從eSettleTranIOUSpecialComm 取Data
        IF @sIsSettled = 'Y'
            BEGIN
	 --月結
	 ;
                WITH    cteAllIOUTran
                          AS ( SELECT   wAgentCodeIn ,
                                        wCompNo ,
                                        wCageCodeIn ,
                                        wCurrCode ,
                                        wRefNo ,
                                        wRollSource ,
                                        RowID ,
                                        wTranType ,
                                        wCurDateTime ,
                                        wCreditDay ,
                                        wAmount ,
                                        wTotSetAmt ,
                                        wBorrower ,
                                        wFxRate
                               FROM     dbo.eIOUTran WITH ( NOLOCK )
                               UNION ALL
                               SELECT   wAgentCodeIn ,
                                        wCompNo ,
                                        wCageCodeIn ,
                                        wCurrCode ,
                                        wRefNo ,
                                        wRollSource ,
                                        RowID ,
                                        wTranType ,
                                        wCurDateTime ,
                                        wCreditDay ,
                                        wAmount ,
                                        wTotSetAmt ,
                                        wBorrower ,
                                        wFxRate
                               FROM     arch.vwIOUTran WITH ( NOLOCK )
                             ),
                        cteEstisctr
                          AS ( SELECT --本月					
                                        esti.RowID ,
                                        esti.wSettleCompNo ,
                                        esti.wSettleCageCodeIn ,
                                        esti.wAgentCodeIn ,
                                        esti.wYearMth ,
                                        esti.wRecType ,
                                        esti.wIOURefNo ,
                                        esti.wCurrCode ,
                                        esti.wRollTypeCode ,
                                        esti.wRollingAmt ,
                                        esti.wSpecialCommRate ,
                                        esti.wSpecialComm ,
                                        esti.wUpdDt ,
                                        esti.wDnAgentCodeIn ,
                                        iou.wCompNo ,
                                        iou.wCageCodeIn ,
                                        iou.wAmount ,
                                        iou.wRefNo ,
                                        iou.wCreditDay ,
                                        iou.wCurDateTime ,
                                        iou.wBorrower ,
                                        iou.wFxRate ,
                                        wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay - 1, CONVERT(DATE, iou.wCurDateTime)) < @pSettleDate THEN 'Y'
                                                             ELSE 'N'
                                                        END ,
                                        wExpireDate = DATEADD(d, iou.wCreditDay - 1, CONVERT(DATE, iou.wCurDateTime)) ,
                                        wOutstandingAmt = ( wAmount - wTotSetAmt )
                               FROM     dbo.eSettleTranIOUSpecialComm esti WITH ( NOLOCK )
                                        INNER JOIN cteAllIOUTran AS iou ON esti.wIOURefNo = iou.wRefNo
                                        INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = iou.wCompNo
                               WHERE    iou.wTranType IN ( 'SO', 'IO', 'CIO' )
										AND esti.wRecType IN ('CUR_COMM','BF_COMM')
                                        AND esti.wYearMth = @pYearMth
                                        AND ( @pLocationGrp = ''
                                              OR mc.wLocationGrp = @pLocationGrp
                                            )
                                        AND ( @pAgentCodeIn = ''
                                              OR esti.wAgentCodeIn = @pAgentCodeIn
                                            )
                                        AND ( @pCompNo = 0
                                              OR iou.wCompNo = @pCompNo
                                            )
                             ),
                        cteAllRollTran
                          AS ( SELECT   RowID ,
                                        wTranNo ,
                                        wPlayType
                               FROM     dbo.eRollTran WITH ( NOLOCK )
                               WHERE    wShowType IN ( '', 'E' )
                               UNION ALL
                               SELECT   RowID ,
                                        wTranNo ,
                                        wPlayType
                               FROM     arch.vwRollTran WITH ( NOLOCK )
                               WHERE    wShowType IN ( '', 'E' )
                             ),
                        cteTotal
                          AS ( SELECT   ird.wCompNo ,
                                        ird.wCageCodeIn ,
                                        ird.wAgentCodeIn ,
                                        ird.wIOURefNo ,
                                        MAX(ird.wAmount) AS wIOUAmount ,
                                        MAX(ird.wCreditDay) AS wCreditDay ,
                                        MAX(ird.wCurDateTime) AS wCurDateTime ,
                        --ird.wRollTypeCode ,
                                        wTotBasicRate = 0 ,
                                        wTotIOURateDiff = SUM(ird.wSpecialComm) ,
                                        MAX(ird.wFxRate) AS wFxRate ,
                                        ird.wCurrCode ,
                                        wTotIOURateDiffHKD = SUM(ird.wSpecialComm * ird.wFxRate) ,
                                        MAX(wIsIOUOverdue) AS wIsIOUOverdue ,
                                        MAX(ird.wExpireDate) AS wExpireDate ,
                                        MAX(wOutstandingAmt) AS wOutstandingAmt ,
                                        wYearMth ,
                                        MAX(ird.wBorrower) AS wBorrower ,
                        --MAX(wBasicRate) AS wBasicRate ,
                                        MAX(ird.wSpecialCommRate) AS wIOURateDiff ,
                                        SUM(ird.wRollingAmt) AS wRolling ,
                                        SUM(CASE WHEN ird.wRollTypeCode = 'I' THEN ird.wRollingAmt
                                                 ELSE 0
                                            END) AS wI_Roll ,
                                        MAX(CASE WHEN ird.wRollTypeCode = 'I' THEN wSpecialCommRate
                                                 ELSE 0
                                            END) AS wI_RollRateDiff ,
                                        SUM(CASE WHEN ird.wRollTypeCode = 'CI' THEN ird.wRollingAmt
                                                 ELSE 0
                                            END) AS wCI_Roll ,
                                        MAX(CASE WHEN ird.wRollTypeCode = 'CI' THEN wSpecialCommRate
                                                 ELSE 0
                                            END) AS wCI_RollRateDiff
                               FROM     cteEstisctr ird
                               GROUP BY ird.wAgentCodeIn ,
                                        ird.wCompNo ,
                                        ird.wCageCodeIn ,
                                        ird.wIOURefNo ,
                        --   ird.wCreditDay ,
                        --   ird.wCurDateTime ,
                        --ird.wRollTypeCode ,
                                        ird.wCurrCode ,
                        --  ird.wIOUCurrCode ,
                        -- ird.wFxRate ,
                        -- wExpireDate ,
                        --  wOutstandingAmt ,
                                        wYearMth
                        --   ird.wBorrower
                             ),
                        cteResultList
                          AS ( SELECT   t.wCompNo ,
                                        t.wCageCodeIn ,
                                        t.wAgentCodeIn ,
                                        a.wAgentCode_Display ,
                                        a.wAgentCode_Old ,
                                        a.wCName AS wAgentName ,
                                        a.wAgentCode ,
                                        t.wIOURefNo ,
                                        t.wCreditDay ,
                                        t.wCurDateTime ,
                                        t.wIsIOUOverdue ,
                                        wExpireDate ,
                                        t.wIOUAmount ,
                                        wOutstandingAmt ,
                         --       t.wRollTypeCode ,
                                        t.wRolling ,
                                        t.wI_Roll ,
                                        t.wI_RollRateDiff ,
                                        t.wCI_Roll ,
                                        t.wCI_RollRateDiff ,
                                        t.wCurrCode ,
                                        t.wFxRate ,
                                        wYearMth ,
                                        t.wBorrower ,
                           --     t.wBasicRate ,
                                        t.wTotBasicRate ,
                                        t.wIOURateDiff ,
                                        t.wTotIOURateDiff ,
                                        t.wTotIOURateDiffHKD ,
                                        CAST('NONEXPIRED' AS VARCHAR(30)) AS wRptStatus
                               FROM     cteTotal AS t
                                        INNER JOIN dbo.mAgent a ON t.wAgentCodeIn = a.wAgentCodeIn   AND (a.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND a.wStatus <> 'T'))
                       --WHERE    --1=1			-- For Test
                               
                                -- a.wLineGrp NOT IN ( 'C', 'G', 'M', 'K' )
                                --AND ( a.wLineGrp = @pLineGrp
                                --      OR a.wViewGrp = @pLineGrp
                                --      OR @pLineGrp = ''
                                --    )
                             )
                    INSERT  INTO #ResultList
                            ( wCompNo ,
                              wCageCodeIn ,
                              wAgentCodeIn ,
                              wAgentCode_Display ,
                              wAgentCode_Old ,
                              wAgentName ,
                              wAgentCode ,
                              wIOURefNo ,
                              wCreditDay ,
                              wCurDateTime ,
                              wIsIOUOverdue ,
                              wExpireDate ,
                              wIOUAmount ,
                              wOutstandingAmt ,
                              wRolling ,
                              wI_Roll ,
                              wI_RollRateDiff ,
                              wCI_Roll ,
                              wCI_RollRateDiff ,
                              wCurrCode ,
                              wFxRate ,
                              wYearMth ,
                              wBorrower ,
                              wTotBasicRate ,
                              wIOURateDiff ,
                              wTotIOURateDiff ,
                              wTotIOURateDiffHKD ,
                              wRptStatus
                            )
                            SELECT  r.wCompNo ,
                                    r.wCageCodeIn ,
                                    r.wAgentCodeIn ,
                                    r.wAgentCode_Display ,
                                    r.wAgentCode_Old ,
                                    r.wAgentName ,
                                    r.wAgentCode ,
                                    r.wIOURefNo ,
                                    r.wCreditDay ,
                                    r.wCurDateTime ,
                                    r.wIsIOUOverdue ,
                                    r.wExpireDate ,
                                    r.wIOUAmount ,
                                    r.wOutstandingAmt ,
                                    r.wRolling ,
                                    r.wI_Roll ,
                                    r.wI_RollRateDiff ,
                                    r.wCI_Roll ,
                                    r.wCI_RollRateDiff ,
                                    r.wCurrCode ,
                                    r.wFxRate ,
                                    r.wYearMth ,
                                    r.wBorrower ,
                                    r.wTotBasicRate ,
                                    r.wIOURateDiff ,
                                    r.wTotIOURateDiff ,
                                    r.wTotIOURateDiffHKD ,
                                    r.wRptStatus
                            FROM    cteResultList r;

            END;
        ELSE
        BEGIN
			DECLARE @sAgentListXML XML

			;WITH    cteAllIOUTran
            AS ( SELECT   wAgentCodeIn ,
                        wCompNo ,
                        wCageCodeIn ,
                        wCurrCode ,
                        wRefNo ,
                        wRollSource ,
                        RowID ,
                        wTranType ,
                        wCurDateTime ,
                        wCreditDay ,
                        wAmount ,
                        wTotSetAmt ,
                        wBorrower
                FROM     dbo.eIOUTran WITH ( NOLOCK )
                UNION ALL
                SELECT   wAgentCodeIn ,
                        wCompNo ,
                        wCageCodeIn ,
                        wCurrCode ,
                        wRefNo ,
                        wRollSource ,
                        RowID ,
                        wTranType ,
                        wCurDateTime ,
                        wCreditDay ,
                        wAmount ,
                        wTotSetAmt ,
                        wBorrower
                FROM     arch.vwIOUTran WITH ( NOLOCK )
                ),cteIOUTran
            AS ( SELECT   wAgentCodeIn 
                FROM     cteAllIOUTran iou
                        INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = iou.wCompNo
                WHERE    --(iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND 
                        iou.wTranType IN ( 'SO', 'IO', 'CIO' )
                        AND iou.wRollSource IN ( 'CIO', 'CIOU', 'CREDIT', 'IOU' )
                        AND ( @pLocationGrp = ''
                                OR mc.wLocationGrp = @pLocationGrp
                            )
                        AND ( @pCompNo = 0
                                OR iou.wCompNo = @pCompNo
                            )
                        AND ( @pAgentCodeIn = ''
                                OR iou.wAgentCodeIn = @pAgentCodeIn
                            )
						AND ( iou.wRefNo = @pRefNo
                                OR @pRefNo = ''
                            )
				GROUP BY iou.wAgentCodeIn
			)

			--2018-11-02 OP#22184, 特批佣金括免股東線(C,G,M,K)，改為XML去Get佣差
			SELECT @sAgentListXML = (SELECT ciout.wAgentCodeIn
									 FROM cteIOUTran ciout
										FOR XML RAW('Record'), ROOT('DataSet'));
			INSERT INTO #sRateList (wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDiffRate, wDrinkRate, wIsRewards)
			EXEC [spq].[GetCommRateV2_ByAgentList] @pYearMth, @sAgentListXML


				;WITH    cteAllIOUTran
                          AS ( SELECT   wAgentCodeIn ,
                                        wCompNo ,
                                        wCageCodeIn ,
                                        wCurrCode ,
                                        wRefNo ,
                                        wRollSource ,
                                        RowID ,
                                        wTranType ,
                                        wCurDateTime ,
                                        wCreditDay ,
                                        wAmount ,
                                        wTotSetAmt ,
                                        wBorrower
                               FROM     dbo.eIOUTran WITH ( NOLOCK )
                               UNION ALL
                               SELECT   wAgentCodeIn ,
                                        wCompNo ,
                                        wCageCodeIn ,
                                        wCurrCode ,
                                        wRefNo ,
                                        wRollSource ,
                                        RowID ,
                                        wTranType ,
                                        wCurDateTime ,
                                        wCreditDay ,
                                        wAmount ,
                                        wTotSetAmt ,
                                        wBorrower
                               FROM     arch.vwIOUTran WITH ( NOLOCK )
                             ),
                --cteCurYearMonth
                --  AS ( SELECT   wPeriodCodeIn ,
                --                wStartDateTime ,
                --                wEndDateTime ,
                --                wCompNo ,
                --                wCageCodeIn ,
                --                wYear + wMonth AS wYearMth
                --       FROM     dbo.mSettlePeriod WITH ( NOLOCK )
                --       WHERE    @pCurDate BETWEEN wStartDate AND wEndDate
                --     ),
                        cteIOUTran
                          AS ( SELECT   wAgentCodeIn ,
                                        iou.wCompNo ,
                                        iou.wCageCodeIn ,
                                        iou.wCurrCode ,
                                        iou.wAmount ,
                                        iou.wRefNo ,
                                        iou.wCreditDay ,
                                        iou.wCurDateTime ,
                                        iou.wBorrower ,
                                        wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay - 1, CONVERT(DATE, iou.wCurDateTime)) < @pSettleDate THEN 'Y'
                                                             ELSE 'N'
                                                        END ,
                                        wExpireDate = DATEADD(d, iou.wCreditDay - 1, CONVERT(DATE, iou.wCurDateTime)) ,
                                        wOutstandingAmt = ( wAmount - wTotSetAmt )
                               FROM     cteAllIOUTran iou
                                        INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = iou.wCompNo
                               WHERE    --(iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND 
                                        iou.wTranType IN ( 'SO', 'IO', 'CIO' )
                                        AND iou.wRollSource IN ( 'CIO', 'CIOU', 'CREDIT', 'IOU' )
                                        AND ( @pLocationGrp = ''
                                              OR mc.wLocationGrp = @pLocationGrp
                                            )
                                        AND ( @pCompNo = 0
                                              OR iou.wCompNo = @pCompNo
                                            )
                                        AND ( @pAgentCodeIn = ''
                                              OR iou.wAgentCodeIn = @pAgentCodeIn
                                            )
                             ),
                        cteAllRollTranDtl
                          AS ( SELECT   RowID ,
                                        wTranNo ,
                                        wFxRate ,
                                        wCurrCode ,
                                        wYear + wMonth AS wYearMth ,
                                        wPeriodCodeIn ,
                                        wCompNo ,
                                        wCageCodeIn ,
                                        wRolling
                               FROM     dbo.eRollTranDtl WITH ( NOLOCK )
                               UNION ALL
                               SELECT   RowID ,
                                        wTranNo ,
                                        wFxRate ,
                                        wCurrCode ,
                                        wYear + wMonth AS wYearMth ,
                                        wPeriodCodeIn ,
                                        wCompNo ,
                                        wCageCodeIn ,
                                        wRolling
                               FROM     arch.vwRollTranDtl WITH ( NOLOCK )
                             ),
                        cteAllRollTran
                          AS ( SELECT   RowID ,
                                        wTranNo ,
                                        wPlayType
                               FROM     dbo.eRollTran WITH ( NOLOCK )
                               WHERE    wShowType IN ( '', 'E' )
                               UNION ALL
                               SELECT   RowID ,
                                        wTranNo ,
                                        wPlayType
                               FROM     arch.vwRollTran WITH ( NOLOCK )
                               WHERE    wShowType IN ( '', 'E' )
                             ),
                        cteRollTranDtlIOURatio
                          AS ( SELECT   rtdi.wRollTypeCode ,
                                        rt.wPlayType ,
                                        rtdi.wRatio ,
                                        rtdi.wAmount ,
                                        rtd.wFxRate ,
                                        rtd.wRolling ,
                                        rtdi.wIOURefNo ,
                                        iou.wCreditDay ,
                                        iou.wIsIOUOverdue ,
                                        iou.wAgentCodeIn ,
                                        iou.wCompNo ,
                                        iou.wCageCodeIn ,
                                        iou.wCurDateTime ,
                                        iou.wCurrCode ,
                                        rtd.wCurrCode AS wRollCurrCode ,
                                        iou.wExpireDate ,
                                        iou.wAmount AS wIOUAmount ,
                                        iou.wOutstandingAmt ,
                                        rtd.wYearMth ,
                                        iou.wBorrower
                               FROM     dbo.eRollTranDtlIOURatio rtdi
                                        INNER JOIN cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID
                                        INNER JOIN cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo
                                        INNER JOIN cteIOUTran AS iou ON rtdi.wIOURefNo = iou.wRefNo
                               --- INNER JOIN cteCurYearMonth AS cym ON rtd.wYearMth = cym.wYearMth
                               --                                      AND rtd.wCompNo = cym.wCompNo
                               --                                      AND rtd.wCageCodeIn = cym.wCageCodeIn
                               WHERE    rtdi.wRollTypeCode IN ( 'I', 'CI' )
                              --  AND iou.wIsIOUOverdue = 'N'
                                        AND iou.wCurDateTime >= @sShiftStartDateTime
                                --AND ( rtd.wYearMth = @pYearMth
                                --      OR @pYearMth = ''
                                --    )
                                        AND ( iou.wRefNo = @pRefNo
                                              OR @pRefNo = ''
                                            )
                             ),
                        cteAllIOURateDiffGroup
                          AS ( SELECT   srl.wCompNo ,
                                        srl.wCageCodeIn ,
                                        srl.wAgentCodeIn ,
                                        srl.wCurrCode ,
                                        srl.wRollTypeCode ,
                                        srl.wPlayType ,
                                        MAX(srl.wCommRate) AS wBasicRate ,
                                        MAX(srl.wDiffRate) AS wIOURateDiff
                               FROM     #sRateList srl
                               GROUP BY srl.wCompNo ,
                                        srl.wCageCodeIn ,
                                        srl.wAgentCodeIn ,
                                        srl.wCurrCode ,
                                        srl.wRollTypeCode ,
                                        srl.wPlayType
                             ),--D073929-BR
                        cteIOURateDiffList
                          AS ( SELECT   esis.wCompNo ,
                                        esis.wCageCodeIn ,
                                        esis.wCurrCode ,
                                        esis.wRollTypeCode ,
                                        esis.wBasicRate ,
                                        esis.wIOURateDiff ,
                                        rtdir.wCurDateTime ,
                                        rtdir.wAmount ,
                                        wIsIOUOverdue ,
                                        rtdir.wIOURefNo ,
                                        rtdir.wCreditDay ,
                                        rtdir.wRatio ,
                                        rtdir.wAgentCodeIn ,
                                        rtdir.wFxRate ,
                                        rtdir.wCurrCode AS wIOUCurrCode ,
                                        rtdir.wRollCurrCode ,
                                        rtdir.wRolling ,
                                        rtdir.wExpireDate ,
                                        rtdir.wIOUAmount ,
                                        rtdir.wOutstandingAmt ,
                                        rtdir.wYearMth ,
                                        rtdir.wBorrower
                               FROM     cteAllIOURateDiffGroup esis
                                        INNER JOIN cteRollTranDtlIOURatio rtdir ON esis.wCompNo = rtdir.wCompNo
                                                                                   AND esis.wCageCodeIn = rtdir.wCageCodeIn
                                                                                   AND esis.wCurrCode = rtdir.wCurrCode
                                                                                   AND esis.wRollTypeCode = rtdir.wRollTypeCode
                                                                                   AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
                                                                                   AND esis.wPlayType = rtdir.wPlayType
				--ORDER BY esis.wCurrCode
                             ),
                        cteTotal
                          AS ( SELECT   ird.wCompNo ,
                                        ird.wCageCodeIn ,
                                        ird.wAgentCodeIn ,
                                        ird.wIOURefNo ,
                                        MAX(ird.wIOUAmount) AS wIOUAmount ,
                                        MAX(ird.wCreditDay) AS wCreditDay ,
                                        MAX(ird.wCurDateTime) AS wCurDateTime ,
                                --ird.wRollTypeCode ,
                                        wTotBasicRate = SUM(ird.wBasicRate * ird.wAmount) ,
                                        wTotIOURateDiff = SUM(IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount) ,
                                        MAX(ird.wFxRate) AS wFxRate ,
                                        ird.wCurrCode ,
                                        wTotIOURateDiffHKD = SUM(IIF(ird.wIOURateDiff < 0, 0, ird.wIOURateDiff) * ird.wAmount * ird.wFxRate) ,
                                        MAX(wIsIOUOverdue) AS wIsIOUOverdue ,
                                        MAX(ird.wExpireDate) AS wExpireDate ,
                                        MAX(wOutstandingAmt) AS wOutstandingAmt ,
                                        wYearMth ,
                                        MAX(ird.wBorrower) AS wBorrower ,
                                --MAX(wBasicRate) AS wBasicRate ,
                                        MAX(ird.wIOURateDiff) AS wIOURateDiff ,
                                        SUM(ird.wRolling) AS wRolling ,
                                        SUM(CASE WHEN ird.wRollTypeCode = 'I' THEN ird.wRolling
                                                 ELSE 0
                                            END) AS wI_Roll ,
                                        MAX(CASE WHEN ird.wRollTypeCode = 'I' THEN wIOURateDiff
                                                 ELSE 0
                                            END) AS wI_RollRateDiff ,
                                        SUM(CASE WHEN ird.wRollTypeCode = 'CI' THEN ird.wRolling
                                                 ELSE 0
                                            END) AS wCI_Roll ,
                                        MAX(CASE WHEN ird.wRollTypeCode = 'CI' THEN wIOURateDiff
                                                 ELSE 0
                                            END) AS wCI_RollRateDiff
                               FROM     cteIOURateDiffList ird
                               GROUP BY ird.wAgentCodeIn ,
                                        ird.wCompNo ,
                                        ird.wCageCodeIn ,
                                        ird.wIOURefNo ,
                             --   ird.wCreditDay ,
                             --   ird.wCurDateTime ,
                                --ird.wRollTypeCode ,
                                        ird.wCurrCode ,
                              --  ird.wIOUCurrCode ,
                               -- ird.wFxRate ,
                               -- wExpireDate ,
                              --  wOutstandingAmt ,
                                        wYearMth
                             --   ird.wBorrower
                             ),
                        cteResultList
                          AS ( SELECT   t.wCompNo ,
                                        t.wCageCodeIn ,
                                        t.wAgentCodeIn ,
                                        a.wAgentCode_Display ,
                                        a.wAgentCode_Old ,
                                        a.wCName AS wAgentName ,
                                        a.wAgentCode ,
                                        t.wIOURefNo ,
                                        t.wCreditDay ,
                                        t.wCurDateTime ,
                                        t.wIsIOUOverdue ,
                                        wExpireDate ,
                                        t.wIOUAmount ,
                                        wOutstandingAmt ,
                         --       t.wRollTypeCode ,
                                        t.wRolling ,
                                        t.wI_Roll ,
                                        t.wI_RollRateDiff ,
                                        t.wCI_Roll ,
                                        t.wCI_RollRateDiff ,
                                        t.wCurrCode ,
                                        t.wFxRate ,
                                        wYearMth ,
                                        t.wBorrower ,
                           --     t.wBasicRate ,
                                        t.wTotBasicRate ,
                                        t.wIOURateDiff ,
                                        t.wTotIOURateDiff ,
                                        t.wTotIOURateDiffHKD ,
                                        CAST('NONEXPIRED' AS VARCHAR(30)) AS wRptStatus
                               FROM     cteTotal AS t
                                        INNER JOIN dbo.mAgent a ON t.wAgentCodeIn = a.wAgentCodeIn AND (a.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND a.wStatus <> 'T'))
                               WHERE    --1=1			-- For Test
                                        t.wTotIOURateDiff > 0
                                        AND a.wLineGrp NOT IN ( 'C', 'G', 'M', 'K' )
                                        AND ( a.wLineGrp = @pLineGrp
                                              OR a.wViewGrp = @pLineGrp
                                              OR @pLineGrp = ''
                                            )
                             )
                    INSERT  INTO #ResultList
                            ( wCompNo ,
                              wCageCodeIn ,
                              wAgentCodeIn ,
                              wAgentCode_Display ,
                              wAgentCode_Old ,
                              wAgentName ,
                              wAgentCode ,
                              wIOURefNo ,
                              wCreditDay ,
                              wCurDateTime ,
                              wIsIOUOverdue ,
                              wExpireDate ,
                              wIOUAmount ,
                              wOutstandingAmt ,
                              wRolling ,
                              wI_Roll ,
                              wI_RollRateDiff ,
                              wCI_Roll ,
                              wCI_RollRateDiff ,
                              wCurrCode ,
                              wFxRate ,
                              wYearMth ,
                              wBorrower ,
                              wTotBasicRate ,
                              wIOURateDiff ,
                              wTotIOURateDiff ,
                              wTotIOURateDiffHKD ,
                              wRptStatus
                            )
                            SELECT  r.wCompNo ,
                                    r.wCageCodeIn ,
                                    r.wAgentCodeIn ,
                                    r.wAgentCode_Display ,
                                    r.wAgentCode_Old ,
                                    r.wAgentName ,
                                    r.wAgentCode ,
                                    r.wIOURefNo ,
                                    r.wCreditDay ,
                                    r.wCurDateTime ,
                                    r.wIsIOUOverdue ,
                                    r.wExpireDate ,
                                    r.wIOUAmount ,
                                    r.wOutstandingAmt ,
                                    r.wRolling ,
                                    r.wI_Roll ,
                                    r.wI_RollRateDiff ,
                                    r.wCI_Roll ,
                                    r.wCI_RollRateDiff ,
                                    r.wCurrCode ,
                                    r.wFxRate ,
                                    r.wYearMth ,
                                    r.wBorrower ,
                                    r.wTotBasicRate ,
                                    r.wIOURateDiff ,
                                    r.wTotIOURateDiff ,
                                    r.wTotIOURateDiffHKD ,
                                    r.wRptStatus
                            FROM    cteResultList r;		

            END;
			-- update Status
			
        IF ( SELECT COUNT(*)
             FROM   dbo.eSettleTran est WITH ( NOLOCK )
             WHERE  est.wSettleLineGrp = ''
                    AND est.wYearMth = @pYearMth
           ) > 0
            BEGIN 
                UPDATE  res
                SET     res.wRptStatus = ( CASE WHEN spiou.wRecType = 'CUR_COMM' THEN 'SETTLED'
                                                WHEN spiou.wRecType = 'EXPIRE_COMM' THEN 'DEDUCTED'
                                                WHEN spiou.wRecType = 'HOLD_COMM' THEN 'NONEXPIRED'
                                                ELSE ''
                                           END )
                FROM    dbo.eSettleTranIOUSpecialComm spiou
                        INNER JOIN #ResultList res ON res.wIOURefNo = spiou.wIOURefNo;
				
            END;
        ELSE
            BEGIN
                UPDATE  res
                SET     res.wRptStatus = ( CASE WHEN ( res.wIsIOUOverdue = 'Y'
                                                       AND res.wOutstandingAmt > 0
                                                     ) THEN 'DEDUCTED'
                                                WHEN res.wOutstandingAmt = 0 THEN 'SETTLED'
                                                ELSE 'NONEXPIRED'
                                           END )
                FROM    #ResultList res;
            END; 
			
		--SELECT * FROM dbo.eSettleTranIOUSpecialComm estisc

        WITH    cteAllIOUPenalty
                  AS ( SELECT   wPeriodCodeIn ,
                                wRefNo ,
                                wCurrCode ,
                                wTotSettleAmt ,
                                wItemType ,
                                wActionType ,
                                wMType ,
                                wDisable_Permanent ,
                                wDisable_Current ,
                                wAgentCodeIn ,
                                wInAmt ,
                                wStatus
                       FROM     dbo.eIOUPenalty AS eip WITH ( NOLOCK )
                     ),
                cteIOUPenalty
                  AS ( SELECT   e.wRefNo ,
                                e.wCurrCode ,
                                SUM(e.wInAmt - e.wTotSettleAmt) AS wPenalty
                       FROM     cteAllIOUPenalty e
                                INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = e.wPeriodCodeIn
                                INNER JOIN #ResultList r ON r.wIOURefNo = e.wRefNo
                       WHERE    e.wItemType = ''
                                AND e.wActionType = ''
                                AND e.wStatus = 'O'
                                AND e.wMType = 'IOU'
                                AND e.wDisable_Permanent != 1
                                AND e.wDisable_Current != 1
                                AND msp.wYear + msp.wMonth <= @pYearMth
                       GROUP BY e.wRefNo ,
                                e.wCurrCode
                     )
            SELECT  r.wCompNo ,
                    mc.wCName AS wCompName ,
                    mc.wLocationGrp ,
                    mlu.wTitle AS wLocationGrpName ,
                    r.wCageCodeIn ,
                    cg.wCName AS wCageName ,
                    r.wAgentCodeIn ,
                    r.wAgentCode_Display ,
                    r.wAgentCode_Old ,
                    r.wAgentCode ,
                    r.wAgentName ,
                    r.wIOURefNo ,
                    r.wCreditDay ,
                    r.wCurDateTime ,
                    r.wExpireDate ,
                    r.wIOUAmount ,
                    r.wOutstandingAmt ,
                    ISNULL(p.wPenalty, 0) AS wInterestAmt ,
                    --r.wRollTypeCode ,
                    r.wCurrCode ,
                    r.wFxRate ,
                    r.wYearMth ,
                    r.wBorrower ,
                    r.wRolling ,
                    r.wI_Roll ,
                    r.wI_RollRateDiff ,
                    r.wCI_Roll ,
                    r.wCI_RollRateDiff ,
                    --r.wBasicRate ,
                    r.wTotBasicRate ,
                    r.wIOURateDiff ,
                    r.wTotIOURateDiff ,
                    r.wTotIOURateDiffHKD ,
                    r.wRptStatus
            FROM    #ResultList AS r
                    INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = r.wCompNo
                    INNER JOIN dbo.mCage cg WITH ( NOLOCK ) ON cg.wCageCodeIn = r.wCageCodeIn
                    LEFT JOIN dbo.mLookUp mlu WITH ( NOLOCK ) ON mc.wLocation = mlu.wCode
                                                                 AND mlu.wType = 'COUNTRY'
                                                                 AND mlu.wActive = 'Y'
                    LEFT JOIN cteIOUPenalty p ON p.wRefNo = r.wIOURefNo
                                                 AND p.wCurrCode = r.wCurrCode
            ORDER BY r.wAgentCode ,
                    r.wIOURefNo;
		
        IF OBJECT_ID('tempdb..#ResultList') IS NOT NULL
            DROP TABLE #ResultList;
		IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
            DROP TABLE #sRateList;
    END; 
GO
