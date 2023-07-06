SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [apiGet].[SUNCRM_GetAgentComplexSMS]
    (
      /*
		SUN CRM 1.28 GetAgentComplexSMS
		exec apiGet.SUNCRM_GetAgentComplexSMS  '1000031235', 'THISMONTH'
		exec apiGet.SUNCRM_GetAgentComplexSMS  '1000010180', 'QUARTER'
		exec apiGet.SUNCRM_GetAgentComplexSMS  '1000010180', 'HALFYEAR'
		exec apiGet.SUNCRM_GetAgentComplexSMS  '1000010180', 'ONEYEAR'

		THISMONTH = 當月		(如1月1號匯出，只得1日的data)
		QUARTER   = 三個月	(如匯出報表為2月1日，需匯出當月及前兩個月的數據	）
		HALFYEAR  = 半年		(如匯出表日為2月1日，需匯出當月及前5個月的數據	） 
		ONEYEAR   = 一年		(如匯出表日為2月1日，需匯出當月及前11個月的數據	）
		*/
      @pAgentCodeIn AS VARCHAR(14) ,
      @pDateOption AS VARCHAR(30) = 'THISMONTH'
	
    )
AS
    BEGIN
        DECLARE @sAgentCode_Display NVARCHAR(60)= '';
        DECLARE @sComment NVARCHAR(MAX)= '';
        DECLARE @sNewLine VARCHAR(10) = CHAR(13) + CHAR(10);
        DECLARE @sStartDate DATE ,
            @sEndDate DATE;
        DECLARE @sCurDate DATE;
        SET @sCurDate = CAST(GETDATE() AS DATE);
		
		-- For UAT Demo
        IF ( @@servername = 'DATACU-RLMDB02\SQL2016' )
            BEGIN
                SET @sCurDate = '2018-02-01';
            END;
		-- For V2-DB01
        ELSE
            IF ( @@servername = 'V2-DB01' )
                BEGIN
                    SET @sCurDate = '2015-10-01';
                END;
        
		-- dbml
		/*
		DECLARE @sRtnList AS TABLE
            (
              wAgentCodeIn VARCHAR(14) ,
			  wAgentCode_Old NVARCHAR(40),
              wComment NVARCHAR(MAX)
            );    
		SELECT * FROM @sRtnList    
		RETURN;
		*/

        IF @pDateOption = 'THISMONTH'
            BEGIN
                SELECT  @sStartDate = CAST(CONVERT (VARCHAR(6), @sCurDate, 112) + '01' AS DATE);
                SELECT  @sEndDate = @sCurDate;				--DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, @sCurDate) + 1, 0));
			
            END; 
        ELSE
            IF @pDateOption = 'QUARTER'
                BEGIN				
                    SELECT  @sStartDate = CAST(CONVERT (VARCHAR(6), DATEADD(MONTH, -2, @sCurDate), 112) + '01' AS DATE);
                    SELECT  @sEndDate = @sCurDate;			
                END; 
            ELSE
                IF @pDateOption = 'HALFYEAR'
                    BEGIN				
                        SELECT  @sStartDate = CAST(CONVERT (VARCHAR(6), DATEADD(MONTH, -5, @sCurDate), 112) + '01' AS DATE);
                        SELECT  @sEndDate = @sCurDate;			
                    END; 
                ELSE
                    IF @pDateOption = 'ONEYEAR'
                        BEGIN				
                            SELECT  @sStartDate = CAST(CONVERT (VARCHAR(6), DATEADD(YEAR, -1, @sCurDate), 112) + '01' AS DATE);
                            SELECT  @sEndDate = @sCurDate;			
                        END; 



        CREATE TABLE #tmpCurrRate
            (
              wCurrCode VARCHAR(3) ,
              wCName NVARCHAR(30) ,
              wEName VARCHAR(30) ,
              wFxRate DECIMAL(18, 6) ,
              wFxRateDivide DECIMAL(18, 6) ,
              wFxRate_Mth DECIMAL(18, 6) ,
              wFxRateDivide_Mth DECIMAL(18, 6) ,
              wToCurrCode VARCHAR(3) ,
              wCurrCodeAvailable CHAR(1)
            );

	

        CREATE TABLE #sAgentList
            (
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode_Old NVARCHAR(40) ,
              wAgentCode_Display NVARCHAR(60) ,
              wAgentCName NVARCHAR(60) ,
              wWinLoss NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wWin NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wWinAmt NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wLoss NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wLossAmt NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wStoreCard NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wStoreCard_Freeze NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wIn_Cash NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wIn_Chip NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wIn_Win NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wIn_BPlay NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wIn_CommAndInterest NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wOut_Cash NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wOut_Chip NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wOut_IOU NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wOut_BPlay NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wOut_Chip_Start NUMERIC(18, 4) DEFAULT ( 0 ) ,
              wTotal_IOU NUMERIC(18, 4) DEFAULT ( 0 )
            );



        CREATE TABLE #sRtnData
            (
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode_Old NVARCHAR(40) ,
              wComment NVARCHAR(MAX)
            );

	
        INSERT  INTO #tmpCurrRate
                SELECT  *
                FROM    RollsMary.[dbo].[fnGetCurrList_All]('', '', '', '');
	

        INSERT  INTO #sAgentList
                ( wAgentCodeIn ,
                  wAgentCode_Old ,
                  wAgentCode_Display ,
                  wAgentCName 		        
		        )
                SELECT  wAgentCodeIn ,
                        wAgentCode_Old ,
                        wAgentCode_Display ,
                        wCName
                FROM    RollsMary.dbo.mAgent
                WHERE   wStatus = 'A'
                        AND wType = 'AGENT'
                        AND wAgentCodeIn = @pAgentCodeIn; 		

       -- 戶口總上下數
        WITH      
		ctePitTranCapitalAmt AS (
					SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
					FROM  dbo.PitTranCapital  ptc 
					WHERE ptc.RecType='Capital'
					AND ptc.RecStatus = 'A'
					GROUP BY ptc.PitTranRID
				),
	    ctePitTranLevelAmt AS (
					SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
					FROM  dbo.PitTranCapital  ptc 
					WHERE ptc.RecType='Leave'
					AND ptc.RecStatus = 'A'
					GROUP BY ptc.PitTranRID
				),
		cteWinLoss
                  AS ( SELECT   ag.wAgentCodeIn ,
                                SUM(pt.FxRate * (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0))) AS wWinLoss ,
                                SUM(CASE WHEN (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) > 0 THEN pt.FxRate * (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0))
                                         ELSE 0
                                    END) AS wWin ,
                                SUM(CASE WHEN (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) < 0 THEN pt.FxRate * (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0))
                                         ELSE 0
                                    END) AS wLoss
                       FROM     dbo.PitTran pt										
                                INNER JOIN RollsMary.dbo.eRollTran rt ON rt.wTranNo = pt.RollTranNo
                                INNER JOIN #sAgentList ag ON ag.wAgentCodeIn = rt.wAgentCodeIn
							--	LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
							    LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
	                        LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID					
                       WHERE    pt.PitDate  >= @sStartDate
                                AND pt.PitDate  <= @sEndDate
								AND pt.RecStatus <> 'D'
                       GROUP BY ag.wAgentCodeIn
                     )
            UPDATE  ag
            SET     ag.wWinLoss = cwl.wWinLoss ,
                    ag.wWin = cwl.wWin ,
                    ag.wLoss = cwl.wLoss
            FROM    #sAgentList ag
                    INNER JOIN cteWinLoss cwl ON cwl.wAgentCodeIn = ag.wAgentCodeIn;

        -- 戶口存卡
        WITH    cteDeposit
                  AS ( SELECT   ct.wAgentCodeIn ,
                                SUM(( CASE WHEN wTranType = 'CS' THEN 1
                                           ELSE -1
                                      END ) * wCashChip * wFxRate) AS wAmount
                       FROM     RollsMary.dbo.eChipTran ct
                                INNER JOIN #sAgentList ag ON ag.wAgentCodeIn = ct.wAgentCodeIn
                       WHERE    wType = 'B'
                                AND ct.wDate >= @sStartDate
                                AND ct.wDate <= @sEndDate
                       GROUP BY ct.wAgentCodeIn
                     )
            UPDATE  ag
            SET     ag.wStoreCard = d.wAmount
            FROM    #sAgentList ag
                    INNER JOIN cteDeposit d ON d.wAgentCodeIn = ag.wAgentCodeIn;

		-- 已凍結存卡
        WITH    cteFreeze
                  AS ( SELECT   ectfd.wAgentCodeIn ,
                                ISNULL(SUM(ectfd.wFreezeAmt * ( 1 / curr.wFxRate )), 0) AS wFreezeAmt
                       FROM     RollsMary.dbo.eCapitalTranFreezeDtl AS ectfd
                                INNER JOIN #sAgentList ag ON ag.wAgentCodeIn = ectfd.wAgentCodeIn
                                LEFT JOIN #tmpCurrRate curr ON curr.wCurrCode = 'HKD'
                                                               AND curr.wToCurrCode = ectfd.wCurrCode
                       WHERE    wEndDate IS NULL
                                AND ectfd.wStartDate >= @sStartDate
                       GROUP BY ectfd.wAgentCodeIn
                     )
            UPDATE  ag
            SET     ag.wStoreCard_Freeze = d.wFreezeAmt
            FROM    #sAgentList ag
                    INNER JOIN cteFreeze d ON d.wAgentCodeIn = ag.wAgentCodeIn;

		-- 
        SELECT  ct.RowID
        INTO    #sReturnIOU
        FROM    RollsMary.dbo.eChipTran ct
                INNER JOIN #sAgentList ag ON ag.wAgentCodeIn = ct.wAgentCodeIn
                LEFT JOIN RollsMary.dbo.eIOUTran iou ON iou.wGuid = ct.wGuid
                LEFT JOIN RollsMary.dbo.eIOUPenalty p ON p.wGuid = ct.wGuid
        WHERE   ct.wTranType = 'CR'
                AND ct.wDate >= @sStartDate
                AND ct.wDate <= @sEndDate
                AND ( iou.RowID IS NOT NULL
                      OR p.RowID IS NOT NULL
                    )
        GROUP BY ct.RowID;

        WITH    cteChipTran
                  AS ( SELECT   ct.wAgentCodeIn ,
                                SUM(CASE WHEN wStoreType IN ('STORE_C','STORE_C_N')
                                              AND wType = 'B'
                                              AND wTranType = 'CS'
                                              AND RIGHT(wGuid, 3) != 'BPE'
                                              AND RIGHT(wGuid, 3) != 'STP'
                                              AND ( wMonthlyRowID <= 0
                                                    OR ct.wMonthlyRowID IS NULL
                                                  )
                                              AND ct.wIsInterest != 'Y' THEN wCashChip * wFxRate
                                         ELSE 0
                                    END) AS wIn_Cash ,		-- 存C 入
                                SUM(CASE WHEN wStoreType = 'STORE_C'
                                              AND wType = 'I'
                                              AND wTranType = 'CS'
                                              AND RIGHT(wGuid, 3) != 'BPE'
                                              AND RIGHT(wGuid, 3) != 'STP'
                                              AND ( wMonthlyRowID <= 0
                                                    OR ct.wMonthlyRowID IS NULL
                                                  )
                                              AND ct.wIsInterest != 'Y' THEN wCashChip * wFxRate
                                         ELSE 0
                                    END) AS wIn_Chip ,		-- 存碼 
                                SUM(CASE WHEN wStoreType IN ('WIN','WIN_N')
                                              AND wType = 'B'
                                              AND wTranType = 'CS'
                                              AND RIGHT(wGuid, 3) != 'BPE'
                                              AND RIGHT(wGuid, 3) != 'STP'
                                              AND ( wMonthlyRowID <= 0
                                                    OR ct.wMonthlyRowID IS NULL
                                                  )
                                              AND ct.wIsInterest != 'Y' THEN wCashChip * wFxRate
                                         ELSE 0
                                    END) AS wIn_Win ,		-- 贏錢存入
                                SUM(CASE WHEN wTranType = 'CS'
                                              AND RIGHT(wGuid, 3) = 'BPE' THEN wCashChip * wFxRate
                                         ELSE 0
                                    END) AS wIn_BPlay ,		-- B數 存入
                                SUM(CASE WHEN wTranType = 'CS'
                                              AND ( RIGHT(wGuid, 3) = 'STP'
                                                    OR wMonthlyRowID > 0
                                                    OR ct.wIsInterest = 'Y'
                                                  ) THEN wCashChip * wFxRate
                                         ELSE 0
                                    END) AS wIn_CommAndInterest ,	-- 佣金 + 日息+ 月息
                                SUM(CASE WHEN wStoreType IN ('STORE_C','STORE_C_N')
                                              AND wType = 'B'
                                              AND wTranType = 'CR'
                                              AND RIGHT(wGuid, 3) != 'BPE'
                                              AND RIGHT(wGuid, 3) != 'STP'
                                              AND ( wMonthlyRowID <= 0
                                                    OR ct.wMonthlyRowID IS NULL
                                                  )
                                              AND ct.wIsInterest != 'Y' THEN wCashChip * wFxRate
                                         ELSE 0
                                    END) AS wOut_Cash ,		-- 取C
                                SUM(CASE WHEN wStoreType IN ('STORE_C','STORE_C_N')
                                              AND wType = 'I'
                                              AND wTranType = 'CR'
                                              AND RIGHT(wGuid, 3) != 'BPE'
                                              AND RIGHT(wGuid, 3) != 'STP'
                                              AND ( wMonthlyRowID <= 0
                                                    OR ct.wMonthlyRowID IS NULL
                                                  )
                                              AND ct.wIsInterest != 'Y' THEN wCashChip * wFxRate
                                         ELSE 0
                                    END) AS wOut_Chip , 	-- 取碼 
                                SUM(CASE WHEN wTranType = 'CR'
                                              AND RIGHT(wGuid, 3) = 'BPE' THEN wCashChip * wFxRate
                                         ELSE 0
                                    END) AS wOut_BPlay 		-- B數提取
                       FROM     RollsMary.dbo.eChipTran ct
                                INNER JOIN #sAgentList ag ON ag.wAgentCodeIn = ct.wAgentCodeIn
                       WHERE    wDate >= @sStartDate
                                AND wDate <= @sEndDate
                                AND NOT EXISTS ( SELECT RowID
                                                 FROM   #sReturnIOU
                                                 WHERE  RowID = ct.RowID )
                       GROUP BY ct.wAgentCodeIn
                     )
            UPDATE  ag
            SET     ag.wIn_Cash = d.wIn_Cash ,
                    ag.wIn_Chip = d.wIn_Chip ,
                    ag.wIn_Win = d.wIn_Win ,
                    ag.wIn_BPlay = d.wIn_BPlay ,
                    ag.wIn_CommAndInterest = d.wIn_CommAndInterest ,
                    ag.wOut_Cash = d.wOut_Cash ,
                    ag.wOut_Chip = d.wOut_Chip ,
                    ag.wOut_BPlay = d.wOut_BPlay
            FROM    #sAgentList ag
                    INNER JOIN cteChipTran d ON d.wAgentCodeIn = ag.wAgentCodeIn;

        WITH    cteChipTran
                  AS ( SELECT   ct.wAgentCodeIn ,
                                SUM(ct.wCashChip * wFxRate) AS wOut_IOU
                       FROM     RollsMary.dbo.eChipTran ct
                                INNER JOIN #sReturnIOU rtniou ON rtniou.RowID = ct.RowID
                       GROUP BY ct.wAgentCodeIn
                     )
            UPDATE  ag
            SET     ag.wOut_IOU = d.wOut_IOU
            FROM    #sAgentList ag
                    INNER JOIN cteChipTran d ON d.wAgentCodeIn = ag.wAgentCodeIn;	   
		
		
		--SELECT * FROM #sAgentList;
        
		--SELECT  ct.*
        --FROM    dbo.eChipTran ct
        --        INNER JOIN #sReturnIOU iou ON iou.RowID = ct.RowID WHERE RIGHT(ct.wGuid,3)='BPE';
		
		-- 總回M : sum of 現碼還M，贏錢回舊M和佣金回M
        WITH    cteIOUTran
                  AS ( SELECT   eit.wAgentCodeIn ,
                                SUM(( CASE WHEN wReturnType = 'C' THEN 1
                                           ELSE 0
                                      END ) * eit.wAmount * eit.wFxRate) AS wCashChip_toM ,	--現碼還M
                                SUM(( CASE WHEN wReturnType = 'W' THEN 1
                                           ELSE 0
                                      END ) * eit.wAmount * eit.wFxRate) AS wWinCash_toM ,	--贏錢回舊M
                                SUM(( CASE WHEN wReturnType = 'S' THEN 1
                                           ELSE 0
                                      END ) * eit.wAmount * eit.wFxRate) AS wComm_toM		--佣金回M
                       FROM     RollsMary.dbo.eIOUTran eit WITH ( NOLOCK )
                                INNER JOIN #sAgentList ag ON ag.wAgentCodeIn = eit.wAgentCodeIn
                       WHERE    wDate >= @sStartDate
                                AND wDate <= @sEndDate
                       GROUP BY eit.wAgentCodeIn
                     )
            UPDATE  ag
            SET     ag.wTotal_IOU = d.wCashChip_toM + d.wWinCash_toM + d.wComm_toM
            FROM    #sAgentList ag
                    INNER JOIN cteIOUTran d ON d.wAgentCodeIn = ag.wAgentCodeIn;

			-- (萬位) round up (就算9000 和10000 均以一萬顯示)
        DECLARE @sBase NUMERIC(18, 4) = 10000;
			
        UPDATE  ag
        SET     ag.wWinLoss = CEILING(ABS(wWinLoss / @sBase)) * ( CASE WHEN wWinLoss < 0 THEN -1
                                                                       ELSE 1
                                                                  END ) ,
                ag.wWin = CEILING(ABS(wWin / @sBase)) * ( CASE WHEN wWin < 0 THEN -1
                                                               ELSE 1
                                                          END ) ,
                ag.wWinAmt = CEILING(ABS(wWinAmt / @sBase)) * ( CASE WHEN wWinAmt < 0 THEN -1
                                                                     ELSE 1
                                                                END ) ,
                ag.wLoss = CEILING(ABS(wLoss / @sBase)) * ( CASE WHEN wLoss < 0 THEN -1
                                                                 ELSE 1
                                                            END ) ,
                ag.wLossAmt = CEILING(ABS(wLossAmt / @sBase)) * ( CASE WHEN wLossAmt < 0 THEN -1
                                                                       ELSE 1
                                                                  END ) ,
                ag.wStoreCard = CEILING(ABS(wStoreCard / @sBase)) * ( CASE WHEN wStoreCard < 0 THEN -1
                                                                           ELSE 1
                                                                      END ) ,
                ag.wStoreCard_Freeze = CEILING(ABS(wStoreCard_Freeze / @sBase)) * ( CASE WHEN wStoreCard_Freeze < 0 THEN -1
                                                                                         ELSE 1
                                                                                    END ) ,
                ag.wIn_Cash = CEILING(ABS(wIn_Cash / @sBase)) * ( CASE WHEN wIn_Cash < 0 THEN -1
                                                                       ELSE 1
                                                                  END ) ,
                ag.wIn_Chip = CEILING(ABS(wIn_Chip / @sBase)) * ( CASE WHEN wIn_Chip < 0 THEN -1
                                                                       ELSE 1
                                                                  END ) ,
                ag.wIn_Win = CEILING(ABS(wIn_Win / @sBase)) * ( CASE WHEN wIn_Win < 0 THEN -1
                                                                     ELSE 1
                                                                END ) ,
                ag.wIn_BPlay = CEILING(ABS(wIn_BPlay / @sBase)) * ( CASE WHEN wIn_BPlay < 0 THEN -1
                                                                         ELSE 1
                                                                    END ) ,
                ag.wIn_CommAndInterest = CEILING(ABS(wIn_CommAndInterest / @sBase)) * ( CASE WHEN wIn_CommAndInterest < 0 THEN -1
                                                                                             ELSE 1
                                                                                        END ) ,
                ag.wOut_Cash = CEILING(ABS(wOut_Cash / @sBase)) * ( CASE WHEN wOut_Cash < 0 THEN -1
                                                                         ELSE 1
                                                                    END ) ,
                ag.wOut_Chip = CEILING(ABS(wOut_Chip / @sBase)) * ( CASE WHEN wOut_Chip < 0 THEN -1
                                                                         ELSE 1
                                                                    END ) ,
                ag.wOut_IOU = CEILING(ABS(wOut_IOU / @sBase)) * ( CASE WHEN wOut_IOU < 0 THEN -1
                                                                       ELSE 1
                                                                  END ) ,
                ag.wOut_BPlay = CEILING(ABS(wOut_BPlay / @sBase)) * ( CASE WHEN wOut_BPlay < 0 THEN -1
                                                                           ELSE 1
                                                                      END ) ,
                ag.wOut_Chip_Start = CEILING(ABS(wOut_Chip_Start / @sBase)) * ( CASE WHEN wOut_Chip_Start < 0 THEN -1
                                                                                     ELSE 1
                                                                                END ) ,
                ag.wTotal_IOU = CEILING(ABS(wTotal_IOU / @sBase)) * ( CASE WHEN wTotal_IOU < 0 THEN -1
                                                                           ELSE 1
                                                                      END )
        FROM    #sAgentList ag;

	   /*
	    SET @sComment = N'戶口上下數與存卡狀況分析' + @sNewLine;
        SET @sComment = @sComment + N'戶口 : AA9999' + @sNewLine;
        SET @sComment = @sComment + N'名稱 : 陳大文' + @sNewLine + @sNewLine;

        SET @sComment = @sComment + N'戶口總上下數 : 取場面管理的上下數' + @sNewLine;
        SET @sComment = @sComment + N'上水數金額 : 戶口上數總額' + @sNewLine;
        SET @sComment = @sComment + N'下水數金額 : 戶口下數總額' + @sNewLine + @sNewLine;

        SET @sComment = @sComment + N'現戶口存卡 : 集團概況總和' + @sNewLine;
        SET @sComment = @sComment + N'已凍結存卡 : 信貸額概況V2的凍結數(包下線)' + @sNewLine + @sNewLine;

        SET @sComment = @sComment + N'所有存入總和: ' + @sNewLine;
        SET @sComment = @sComment + N'明細：' + @sNewLine;
        SET @sComment = @sComment + N'1) 存C + 存碼 : 顯示離場的A數+營運存入' + @sNewLine;
        SET @sComment = @sComment + N'2) 贏錢存入 : 計WinC存入' + @sNewLine;
        SET @sComment = @sComment + N'3) B數存入 : B數存入戶口的1,000' + @sNewLine;
        SET @sComment = @sComment + N'4) 佣金 + 日息 + 月息 : 公司出的佣金, 日息(回贈)及月息(已派發)' + @sNewLine + @sNewLine;
        
        SET @sComment = @sComment + N'所有提取總和 : 123,465' + @sNewLine;
        SET @sComment = @sComment + N'明細' + @sNewLine;
        SET @sComment = @sComment + N'1) 取C + 取碼 : 提卡+取碼(除B數外的數)' + @sNewLine;
        SET @sComment = @sComment + N'2) 回M回息 : A數+營運的回M數及回罰息' + @sNewLine;
        SET @sComment = @sComment + N'3) B數提取 : B數回M' + @sNewLine;
        SET @sComment = @sComment + N'4) 開工取碼 :現金買碼 (A+營運)' + @sNewLine;
        SET @sComment = @sComment + @sNewLine;
        SET @sComment = @sComment + N'綜上分析 :' + @sNewLine;
        SET @sComment = @sComment + N'存C與取C對比 :取C - 存C (提取總和-存入總和)' + @sNewLine;
        SET @sComment = @sComment + N'總回M : sum of 現碼還M，贏錢回舊M和佣金回M' + @sNewLine;
		*/
		 
		--from 		 戶口上下數與存卡狀況分析

        INSERT  INTO #sRtnData
                ( wAgentCodeIn ,
                  wAgentCode_Old ,
                  wComment
                )
                SELECT  wAgentCodeIn ,
                        wAgentCode_Old, 
                        wComment = N'賬戶編號: [' + ag.wAgentCode_Display + '](rollsmary://' + ag.wAgentCodeIn + ')' + @sNewLine + 
						N'名稱:' + ag.wAgentCName + @sNewLine + N'戶口總上下數:' +RollsMary. dbo.FormatNumber(ag.wWinLoss, 2, 0) + N'萬' + @sNewLine + 
						--N'上水數金額:' + dbo.FormatNumber(ag.wWinAmt, 2, 0) + @sNewLine + 
                        N'戶口上數總額:' + RollsMary.dbo.FormatNumber(ag.wWin, 2, 0) + N'萬' + @sNewLine + 
						--N'下水數金額:' + dbo.FormatNumber(ag.wLossAmt, 2, 0) + @sNewLine + 
                        N'戶口下數總額:' + RollsMary.dbo.FormatNumber(ag.wLoss, 2, 0) + N'萬' + @sNewLine + 
						N'現戶口存卡:' + RollsMary.dbo.FormatNumber(ag.wStoreCard, 2, 0) + N'萬' + @sNewLine + 
						N'已凍結存卡:' +RollsMary.dbo.FormatNumber(ag.wStoreCard_Freeze, 2, 0) + N'萬' + @sNewLine + @sNewLine + 
						N'所有存入總和:' + RollsMary.dbo.FormatNumber(ag.wIn_Cash + ag.wIn_Chip + ag.wIn_Win + ag.wIn_BPlay + ag.wIn_CommAndInterest, 2, 0) + 
						N'萬' + @sNewLine + N'明細:' + @sNewLine + 
						N'存C + 存碼:' + RollsMary.dbo.FormatNumber(ag.wIn_Cash + ag.wIn_Chip, 2, 0) + N'萬' + @sNewLine + 
						N'贏錢存入:' + RollsMary.dbo.FormatNumber(ag.wIn_Win, 2, 0) + N'萬' + @sNewLine + 
						N'B數存入:' + RollsMary.dbo.FormatNumber(ag.wIn_BPlay, 2, 0) + N'萬' + @sNewLine + 
						N'佣金 + 日息 + 月息:' + RollsMary.dbo.FormatNumber(ag.wIn_CommAndInterest, 2, 0) + N'萬' + @sNewLine + @sNewLine + 
						N'所有提取總和:' + RollsMary.dbo.FormatNumber(ag.wOut_Cash + ag.wOut_Chip + ag.wOut_IOU + ag.wOut_BPlay + ag.wOut_Chip_Start, 2, 0) + N'萬' + @sNewLine + 
						N'明細:' + @sNewLine + 
						N'取C + 取碼:' + RollsMary.dbo.FormatNumber(ag.wOut_Cash + ag.wOut_Chip, 2, 0) + N'萬' + @sNewLine + 
						N'回M回息:' + RollsMary.dbo.FormatNumber(ag.wOut_IOU, 2, 0) + N'萬' + @sNewLine + 
						N'B數提取:' + RollsMary.dbo.FormatNumber(ag.wOut_BPlay, 2, 0) + N'萬' + @sNewLine + 
						N'開工取碼:' + RollsMary.dbo.FormatNumber(ag.wOut_Chip_Start, 2, 0) + N'萬' + @sNewLine + @sNewLine + 
						N'綜上分析 :' + @sNewLine + 
						N'存C與取C對比:' + RollsMary.dbo.FormatNumber(( ag.wOut_Cash + ag.wOut_Chip + ag.wOut_IOU + ag.wOut_BPlay + ag.wOut_Chip_Start ) - ( ag.wIn_Cash + ag.wIn_Chip + ag.wIn_Win + ag.wIn_BPlay + ag.wIn_CommAndInterest ), 2, 0) + N'萬' + @sNewLine + 
						N'總回M:' + RollsMary.dbo.FormatNumber(ag.wTotal_IOU, 2, 0) + N'萬'						
                FROM    #sAgentList ag;
		

		--return 
        SELECT  *
        FROM    #sRtnData;

        IF OBJECT_ID('tempdb..#sRtnData') IS NOT NULL
            DROP TABLE #sRtnData;
        IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
            DROP TABLE #sAgentList;	
        IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
            DROP TABLE #tmpCurrRate;
        IF OBJECT_ID('tempdb..#sReturnIOU') IS NOT NULL
            DROP TABLE #sReturnIOU;					
    END;



GO
