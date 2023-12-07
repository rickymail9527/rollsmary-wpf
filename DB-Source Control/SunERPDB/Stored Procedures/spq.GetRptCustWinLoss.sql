SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	上下數報表
*/
CREATE PROCEDURE [spq].[GetRptCustWinLoss]
    (
	/*版面:
	
	2018-04-19: 上下數報表 需要分得返A/B, 總佔成  數類Column 分返E, BE, BEX: 因爲原本只有A數, 所以不包偷食部分不用顯示, 也不用Param In A數或B數

	*/
      -- exec spqGetWinLoss 'macau','mac01', 16, '', '09/01/2012', '09/10/2012', 0, 'V', 'N','N'
	-- exec spqGetWinLoss 16, '', '09/01/2012', '09/10/2012', 0, '', 'N','N'
	-- exec spq.GetRptCustWinLoss 'macau','mac01', 16, '', '09/01/2012', '09/10/2012', 0, '', 'Y','N'
	--ZU
	-- exec spq.GetRptCustWinLoss '','', 0, '','', '2017-01-01', '2019-04-17', 0, '', 'N','Y'
      @pLocation VARCHAR(15),
      @pLocationGrp VARCHAR(15),
      @pCompNo INT,
	  @pCageCodeIn VARCHAR(14),
      @pAgentCode NVARCHAR(20),
      @pFDate DATE,
      @pTDate DATE,
      @pAmt NUMERIC(18, 4),
      @pLineGrp NVARCHAR(10),
      @pIncludeOthLineGrp VARCHAR(1),
	  @pIncludeInactiveAccount AS VARCHAR(1),
	  @pWithHiddenPlay VARCHAR(1) = 'N' --OP#44929,保密玩
    )
AS



--DECLARE @pLocation VARCHAR(15) = 'macau',
--      @pLocationGrp VARCHAR(15) = 'mac01',
--      @pCompNo INT = 10,
--	  @pCageCodeIn VARCHAR(14) = '1000000001',
--      @pAgentCode NVARCHAR(20) = '',
--      @pFDate DATE = '2019-12-01',
--      @pTDate DATE = '2019-12-16',
--      @pAmt NUMERIC(18, 4) = 0,
--      @pLineGrp NVARCHAR(10) = '',
--      @pIncludeOthLineGrp VARCHAR(1) = 'N',
--	  @pIncludeInactiveAccount AS			VARCHAR(1) = 'N'
--IF OBJECT_ID('tempdb..#tmpPitTranRowID') IS NOT NULL 
--	DROP TABLE #tmpPitTranRowID
--IF OBJECT_ID('tempdb..#tmpPitCapital') IS NOT NULL 
--	DROP TABLE #tmpPitCapital
--IF OBJECT_ID('tempdb..#tmpPitLeave') IS NOT NULL 
--	DROP TABLE #tmpPitLeave
--IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX') IS NOT NULL
--    DROP TABLE #TelebetTranAPlayBEX;

 BEGIN
        DECLARE @sLineGrpLst TABLE ( wLineGrp NVARCHAR(10) );

		DECLARE @sStartDT DATETIME2 = GETDATE();
    --------------------------------------------------------------------------------------
        DECLARE @sYearMth VARCHAR(6),
            @sCompNo INT, @sCageCodeIn VARCHAR(14);

        SET @sCompNo = ( CASE WHEN @pCompNo = 0 THEN 10
                              ELSE @pCompNo
                         END );

		SET @sCageCodeIn = ( CASE WHEN @pCageCodeIn = '' THEN '1000000001'
							ELSE @pCageCodeIn
							END );

        SELECT  @sYearMth = wYear + wMonth
        FROM    RollsMary.dbo.mSettlePeriod
        WHERE   wCompNo = @sCompNo
				AND wCageCodeIn = @sCageCodeIn
                AND @pTDate BETWEEN wStartDate AND wEndDate;	
	--------------------------------------------------------------------------------------
	--dbml
	/*
	DECLARE @sRtnList TABLE (
			RowID			bigint,
            rCompNo			int,
            rCompName		nvarchar(60),
			rCageCodeIn		varchar(14),
            rCageCName		nvarchar(60),
            rDate			datetime2(7),
            rCustName		nvarchar(60),
            rCapitalRemark	nvarchar(400),
            rLeaveRemark	nvarchar(400),
            rLikeRemark		nvarchar(400),
            rStartTime		datetime2(7),
            rEndTime		datetime2(7),
            rAgentCode		nvarchar(40),
            rAgentCode_Display nvarchar(60),
            rAgentCodeIn	varchar(14),
            rAgentCode_Old	nvarchar(40),
            rName			nvarchar(60),
            rWinLoss		numeric(18, 4),
            rWinLossHKD		numeric(18, 4), 
            rStatus			varchar(1),
            rCustRemark		nvarchar(400),
            wCurrCode		varchar(3),
			wAgentType		nvarchar(100),
			wPlayType		varchar(10),
			wShowType       varchar(3),
			rWinLossMultiple decimal(18,4),
			wRefNoBPlay		varchar(200),
			wRefNoOperate	varchar(200),
			OperateType		NVARCHAR(5),
			rOwnerCName		nvarchar(60),
			ATARefNo		VARCHAR(30), -- added on 10/01/2020
			ProgramName     nvarchar(200)
		);

	SELECT * FROM @sRtnList
	RETURN  
	--*/
	-------------------------------------------------------------------------------------------------
	--
    -- Get Line Group Info
        DECLARE @sInclude SMALLINT;
	---
        IF ( @pLineGrp = ''
             AND @pIncludeOthLineGrp = 'N'
           )
            BEGIN
                SET @sInclude = 0;
                INSERT  INTO @sLineGrpLst
                        SELECT  wLineGrp
                        FROM    RollsMary.dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
                        WHERE   wLineGrp != '';
            END;
        ELSE
            IF ( @pLineGrp = ''
                 AND @pIncludeOthLineGrp = 'Y'
               )
                BEGIN
                    SET @sInclude = 0;
                END;
            ELSE
                BEGIN
                    SET @sInclude = 1;
                    INSERT  INTO @sLineGrpLst
                            SELECT  @pLineGrp;
                END;
	--SELECT * from @sLineGrpLst; return;

	--CREATE TABLE #sAgentTypeRatioLst
	--(
	--	wAgentCodeIn varchar(14),
	--	wAgentCount int,
	--	wGamblersCount int,
	--	wAgentCapital numeric(22,4),
	--	wGamblersCapital numeric(22,4),
	--	wAgentType varchar(15)
	--)

	-- Get Agent/Gambler Ratio
	--INSERT INTO #sAgentTypeRatioLst (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wAgentType)
	--	EXEC [spq].[GetAgentTypeRatioV2] '','','',0
	
	--------------------------------------------------------------------------------------
        SET @pAmt = @pAmt * 10000;

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'PitTran';
		SET @sDateTime = @pFDate;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFDate;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
		
		DECLARE @sAgentCodeIn VARCHAR(14) = ''

		IF(@pAgentCode <> '') BEGIN
		SELECT @sAgentCodeIn = ag.wAgentCodeIn FROM Rollsmary.dbo.mAgent AS ag
		WHERE ( ag.wAgentCode = @pAgentCode
                      OR ag.wAgentCode_Old = @pAgentCode
                    )
				AND ag.wType = 'AGENT'
				AND ag.wStatus IN ('A', 'I')
		END

		SELECT pt.RowID 
		INTO #tmpPitTranRowID
		FROM SUNERP.dbo.PitTran AS pt
		INNER JOIN Rollsmary.dbo.mCompany AS mc ON mc.wCompNo = pt.CompNo
		WHERE  ( @pCompNo = 0
                  OR pt.CompNo = @pCompNo
                )
				AND( @pCageCodeIn = ''
                  OR pt.CageCodeIn = @pCageCodeIn
                )
                AND pt.PitDate BETWEEN @pFDate AND @pTDate --or (a.wEndTime is not null and a.wEndTime between @pFDate AND @pTDate) )
                AND ( @pLocation = ''
                      OR mc.wLocation = @pLocation
                    )
                AND ( @pLocationGrp = ''
                      OR mc.wLocationGrp = @pLocationGrp
                    )
				AND ( ISNULL(@sAgentCodeIn,'') = ''
                      OR pt.AgentCodeIn = ISNULL(@sAgentCodeIn,'')
                    )
			    AND pt.RecStatus <> 'D'

		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt
		INTO #tmpPitCapital
		FROM  #tmpPitTranRowID tpt
		INNER JOIN SUNERP.dbo.PitTranCapital  ptc ON tpt.RowID = ptc.PitTranRID
		WHERE ptc.RecType='Capital' AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID

		SELECT ptc.PitTranRID, SUM(ptc.amt) AS LeaveAmt 
		INTO #tmpPitLeave  
		FROM  #tmpPitTranRowID tpt
		INNER JOIN SUNERP.dbo.PitTranCapital  ptc ON tpt.RowID = ptc.PitTranRID
		WHERE ptc.RecType='Leave' AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID

		--包偷食AdmissionID
		SELECT tt.AdmissionID
		INTO #TelebetTranAPlayBEX --取得開數 Agent wRatio =0, 有B數單爲偷食
		FROM SUNERP.dbo.TelebetTran tt
		INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
		INNER JOIN [RollsMary].dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
		INNER JOIN [RollsMary].dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
		WHERE ebpta.wRatio = 0

		--SELECT @sStartDT, DATEDIFF(SECOND,@sStartDT, GETDATE())
		--RETURN

		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wShowType,wChipCode,wProgramCentreRID, wIsHiddenPlay from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wShowType,wChipCode,wProgramCentreRID, wIsHiddenPlay from RollsMary.dbo.eRollTran WITH (nolock)
		), ctePitTranSummary AS (
			SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptl.LeaveAmt, ptc.CapitalAmt , ptr.Rolling
			FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
			INNER JOIN #tmpPitTranRowID tptri
				ON tptri.RowID = pt.RowID
			LEFT JOIN SUNERP.dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			LEFT JOIN #tmpPitCapital ptc  ON ptc.PitTranRID = pt.RowID
			LEFT JOIN #tmpPitLeave ptl ON ptl.PitTranRID = pt.RowID
			WHERE pt.RecStatus <> 'D'
		),
		cteAllCustWinLossTran AS (
			SELECT DISTINCT pt.RowID AS RowID, pt.PitDate AS wDate, '' AS wCapitalRemark, '' AS wLeaveRemark, '' AS wLikeRemark, pt.CheckOutDT as wEndTime, pt.CheckInDT AS wStartTime, ptsy.WinLoss AS wWinLoss, ptsy.CapitalAmt AS CapitalAmt, ptsy.LeaveAmt AS LeaveAmt, pt.FxRate AS wFxRate,
			pt.RecStatus AS wStatus, pt.Remark AS wCustRemark, pt.CurrCode AS wCurrCode, pt.PlayType AS wPlayType,pt.RollTranNo AS wRollTranNo, pt.CompNo AS wCompNo, pt.CageCodeIn AS wCageCodeIn, ISNULL(pts.TableRID, 0) AS  wTableCodeIn, ptc.ReferRID as wCustomerRid,
			pt.AgentType AS wAgentType, 
			--(CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END) AS CustName
			ptc.CustName AS CustName,pt.AdmissionID,pt.RollTranNo,ert.wRefNoBPlay,ert.wRefNoOperate , CASE pt.OperateType WHEN 'EXOP' THEN N'私營' WHEN 'OP' THEN N'營運' ELSE '' END AS OperateType,
			ert.wIsHiddenPlay
			FROM SUNERP.dbo.PitTran AS pt WITH (NOLOCK)		
			INNER JOIN Rollsmary.dbo.mCompany AS mc ON mc.wCompNo = pt.CompNo
			INNER JOIN SUNERP.dbo.PitTranCust AS ptc WITH (nolock) 
				ON ptc.PitTranRID=pt.RowID  AND ptc.IsCust = 'Y'
				--AND ((pt.AgentType = 'AGENT' AND ptc.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
				--			OR pt.AgentType = 'GAMBLERS' AND ptc.CustType IN ('OWNER', 'BOSS', 'TELBCUST'))
			INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
			LEFT JOIN SUNERP.dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A' 
			LEFT JOIN RollsMary.dbo.eRollTran ert
			ON ert.wTranNo = pt.RollTranNo
			
			--LEFT JOIN SUNERP.dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
			--LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
			--LEFT JOIN RollsMary.dbo.mCustomer mcust ON  ptc.ReferRID = mcust.RowID AND ptc.CustType  ='TELBCUST'	
			WHERE  ( @pCompNo = 0
                  OR pt.CompNo = @pCompNo
                )
				AND( @pCageCodeIn = ''
                  OR pt.CageCodeIn = @pCageCodeIn
                )
                AND pt.PitDate BETWEEN @pFDate AND @pTDate --or (a.wEndTime is not null and a.wEndTime between @pFDate AND @pTDate) )
                AND ( @pLocation = ''
                      OR mc.wLocation = @pLocation
                    )
                AND ( @pLocationGrp = ''
                      OR mc.wLocationGrp = @pLocationGrp
                    )
				AND ( ISNULL(@sAgentCodeIn,'') = ''
                      OR pt.AgentCodeIn = ISNULL(@sAgentCodeIn,'')
                    )
				AND pt.RecStatus <> 'D'
				AND pt.RollTranNo != '' 
				AND pt.RollTranNo != '0'
				--AND (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND pt.AgentType='AGENT') OR (pt.AgentType='GAMBLERS')
				/*UNION ALL
			SELECT RowID, wDate, wCapitalRemark, wLeaveRemark, wLikeRemark, wEndTime, wStartTime, wWinLoss, wFxRate,
			wStatus, wCustRemark, wCurrCode, wPlayType, wRollTranNo, wCompNo, wCageCodeIn, wTableCodeIn, wCustomerRid,
			wAgentType 
			FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y' */
		)
		--,cteCapitalRemark AS (
		--	SELECT * FROM SUNERP.dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID FROM cteAllCustWinLossTran FOR XML PATH('XML'))AS XML) )		
		--)
		, cteCapitalAmt AS(
			SELECT 	
				ptc.PitTranRID,		
				 STRING_AGG(CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + lui.Title, ' + ') AS AmtDisplay,
				 pt.wIsHiddenPlay
			FROM cteAllCustWinLossTran pt
			INNER JOIN dbo.PitTranCapital ptc ON pt.RowID = ptc.PitTranRID
			INNER JOIN dbo.LookUpItem lui
				ON lui.RecCode = ptc.AmtType
				AND lui.RecType = 'PIT_CAPITAL_TYPE'
			WHERE 
				 ptc.RecStatus = 'A'
				AND ptc.RecType = 'CAPITAL'
			GROUP BY ptc.PitTranRID,pt.wIsHiddenPlay
		), cteLeaveRemark AS(
		SELECT 		
			ptc.PitTranRID,		
			STRING_AGG(ISNULL(lui.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + lui2.Title, ' + ') AS AmtDisplay,
			pt.wIsHiddenPlay
		FROM cteAllCustWinLossTran pt
			INNER JOIN dbo.PitTranCapital ptc ON pt.RowID = ptc.PitTranRID
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = ptc.LeaveAction
			AND lui.RecType = 'PIT_LEAVE_ACTION'
		INNER JOIN dbo.LookUpItem lui2
			ON lui2.RecCode = ptc.AmtType
			AND lui2.RecType = 'PIT_LEAVE_TYPE'
		WHERE 
		
			 ptc.RecStatus = 'A'
			AND ptc.RecType = 'LEAVE'
		GROUP BY ptc.PitTranRID,pt.wIsHiddenPlay
		), cteAtaRefNoList AS (
			SELECT
				DISTINCT
				a.RowID,
				erc.wRefNo,
				a.wIsHiddenPlay
			FROM cteAllCustWinLossTran a
			INNER JOIN RollsMary.dbo.eRollingCentreDtl ercd -- added on 10/01/2020
				ON a.wRollTranNo = ercd.wRefNo
				AND ercd.wType = 'ROLLING'
				AND ercd.wStatus = 'O'
			INNER JOIN RollsMary.dbo.eRollingCentre erc
				ON erc.wBatchGuid = ercd.wBatchGuid AND erc.wIsHiddenPlay = a.wIsHiddenPlay
		)
        SELECT  a.RowID,
                r.wCompNo AS rCompNo,
                c.wCName AS rCompName,
				r.wCageCodeIn AS rCageCodeIn,
				c.wCName AS rCageCName,
                a.wDate AS rDate,
                ISNULL(a.CustName, '') AS rCustName,
				CASE WHEN cca.AmtDisplay IS NOT NULL THEN cca.AmtDisplay ELSE a.wCapitalRemark END AS 	 rCapitalRemark,
			    CASE WHEN clr.AmtDisplay IS NOT NULL THEN clr.AmtDisplay ELSE a.wLeaveRemark END AS 	rLeaveRemark,
                a.wLikeRemark AS rLikeRemark,
                wStartTime AS rStartTime,
                ISNULL(wEndTime, GETDATE()) AS rEndTime,
                ag.wAgentCode AS rAgentCode,
                ag.wAgentCode_Display AS rAgentCode_Display,
                r.wAgentCodeIn AS rAgentCodeIn,
                ag.wAgentCode_Old AS rAgentCode_Old,
                ag.wCName AS rName,
				ISNULL(a.wRefNoBPlay, '') AS wRefNoBPlay,
				ISNULL(a.wRefNoOperate, '') AS wRefNoOperate,
				a.OperateType,
                a.wWinLoss / 10000 AS rWinLoss,
                CAST(( a.wWinLoss * a.wFxRate ) / 10000 AS NUMERIC(24, 10)) AS rWinLossHKD,
                CAST(a.wStatus AS VARCHAR(1)) AS rStatus,
                a.wCustRemark AS rCustRemark,
                a.wCurrCode,
				mlu.wTitle as wAgentType,
				a.wPlayType,
				--r.wShowType,
				wShowType = CASE WHEN r.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL THEN 'BEX' ELSE  r.wShowType END,
				CASE WHEN  a.CapitalAmt IS NULL OR a.LeaveAmt IS NULL THEN 0 ELSE (a.LeaveAmt - a.CapitalAmt) / a.CapitalAmt END AS rWinLossMultiple,		
				ISNULL(ag2.wCName, '') AS rOwnerCName,
				ISNULL(cal.wRefNo,'' ) AS ATARefNo, -- added on 10/01/2020
				ISNULL(p.ProgramName,'') AS ProgramName
        FROM    cteAllCustWinLossTran a
                INNER JOIN cteAllRollTran r WITH (nolock) ON a.wRollTranNo = r.wTranNo AND r.wIsHiddenPlay = a.wIsHiddenPlay
                INNER JOIN RollsMary.dbo.mAgent ag ON r.wAgentCodeIn = ag.wAgentCodeIn
                INNER JOIN RollsMary.dbo.mCompany c ON a.wCompNo = c.wCompNo
				INNER JOIN RollsMary.dbo.mCage cg ON a.wCageCodeIn = cg.wCageCodeIn
                LEFT JOIN RollsMary.dbo.mTable t ON a.wTableCodeIn = t.wTableCodeIn
				LEFT JOIN RollsMary.dbo.mAgent ag2 ON r.wAgentCodeIn = ag2.wUpLvlAgentCodeIn AND ag2.wAuthIdentity = 'OWNER' AND ag2.wStatus = 'A' 
                LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN ( ag.wLineGrp,
                                                            ag.wViewGrp )
                LEFT JOIN RollsMary.dbo.mCustomer mc ON a.wCustomerRid = mc.RowID
				--LEFT JOIN #sAgentTypeRatioLst tat on tat.wAgentCodeIn =r.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'AGENTTYPE' AND mlu.wCode = ag.wAgentType
				--LEFT JOIN cteCapitalRemark  cteRemark ON a.RowID=cteRemark.PitTranRID
				LEFT JOIN #TelebetTranAPlayBEX ttab ON a.AdmissionID = ttab.AdmissionID
				LEFT JOIN cteCapitalAmt cca ON cca.PitTranRID = a.RowID AND cca.wIsHiddenPlay = a.wIsHiddenPlay
				LEFT JOIN cteLeaveRemark clr ON clr.PitTranRID = a.RowID AND clr.wIsHiddenPlay = a.wIsHiddenPlay
				LEFT JOIN cteAtaRefNoList cal ON cal.RowID = a.RowID AND cal.wIsHiddenPlay = a.wIsHiddenPlay
				LEFT JOIN dbo.ProgramCentre pc ON r.wProgramCentreRID = pc.RowID
				LEFT JOIN dbo.Program p ON pc.ProgramRID = p.RowID
				
			--left join mCage ca on ca.wCageCodeIn = r.wCageCodeIn 
        WHERE   ( @pCompNo = 0
                  OR a.wCompNo = @pCompNo
                )
				AND( @pCageCodeIn = ''
                  OR a.wCageCodeIn = @pCageCodeIn
                )
                AND ABS(a.wWinLoss) >= @pAmt
                AND ( @sAgentCodeIn = ''
                      OR ag.wAgentCodeIn = @sAgentCodeIn
                    )
                AND a.wDate BETWEEN @pFDate AND @pTDate --or (a.wEndTime is not null and a.wEndTime between @pFDate AND @pTDate) )
                AND ( ( @sInclude = 0
                        AND g.wLineGrp IS NULL
                      )
                      OR ( @sInclude = 1
                           AND g.wLineGrp IS NOT NULL
                         )
                    )
                AND ( @pLocation = ''
                      OR c.wLocation = @pLocation
                    )
                AND ( @pLocationGrp = ''
                      OR c.wLocationGrp = @pLocationGrp
                    )
				--2019-04-19 上下數報表 需要分得返A/B, 總佔成  數類Column 分返E, BE, BEX,因爲原本只有A數, 所以不包偷食部分不用顯示
				AND (ISNULL(r.wShowType, '') IN ( '', 'BX', 'E' ) OR (r.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))  
                --AND ISNULL(r.wShowType, '') IN ( '', 'BX', 'E' )
				AND (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
				AND (a.wIsHiddenPlay = 'N' OR @pWithHiddenPlay = 'Y')--OP#44929,保密玩
        ORDER BY ag.wAgentCode,
                a.wStartTime; 
		IF OBJECT_ID('tempdb..#tmpPitTranRowID') IS NOT NULL 
			DROP TABLE #tmpPitTranRowID
		IF OBJECT_ID('tempdb..#tmpPitCapital') IS NOT NULL 
			DROP TABLE #tmpPitCapital
		IF OBJECT_ID('tempdb..#tmpPitLeave') IS NOT NULL 
			DROP TABLE #tmpPitLeave
	    IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX') IS NOT NULL
		    DROP TABLE #TelebetTranAPlayBEX;
    END;








GO
