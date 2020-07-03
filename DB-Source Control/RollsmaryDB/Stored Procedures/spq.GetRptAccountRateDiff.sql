SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	會計理應匯差表
*/
CREATE PROCEDURE [spq].[GetRptAccountRateDiff]
    (
	/*
			版面:		#會計理應匯差表
			Remark: 2019-04-17 會計理應匯差表 加數類Column 分返E, BE, BEX, 報表加了參數: mParam加了wFunctionCd = 'RACCOUNTRATEDIFFREPORT'
			2019-04-18 turn速度
			
			Exec [spq].[GetRptAccountRateDiff] 'mac01',0, '', '2017-03-31','2017-04-11', ''
			exec [spq].[GetRptAccountRateDiff] 'philip02',0, '', '2014-01-01','2016-01-31','',''
	*/
      -- exec spqGetRptAccountRateDiff 'philip02',0, '', '2014-01-01','2016-01-31'
	  @pLocationGrp AS NVARCHAR(15),
	  @pCompNo AS INT,
      @pAgentCodeIn AS VARCHAR(14),
      @pFDate AS DATETIME,
      @pTDate AS DATETIME,
	  @pLineGrp AS NVARCHAR(10),
	  @pChipType AS NVARCHAR(10) = '' ---2019-04-17  'A':A數 ， 'B':B數 ， ''：所有
    )
AS
--DECLARE 
--	 @pLocationGrp AS NVARCHAR(15) = 'mac01',
--	  @pCompNo AS INT = 10,
--      @pAgentCodeIn AS VARCHAR(14) = '',
--      @pFDate AS DATETIME = '2019-04-01 00:00:00',
--      @pTDate AS DATETIME = '2019-04-02 23:59:59',
--	  @pLineGrp AS NVARCHAR(10) = '',
--	  @pChipType AS NVARCHAR(10) = ''

BEGIN
SET NOCOUNT ON

	--FOR DBML
	
	--DECLARE @sRtnLst AS TABLE (
	--	RowID BIGINT,
	--	wRollTranNo VARCHAR(14),
	--	wCustRowID BIGINT,
	--	wCompName NVARCHAR(30),
	--	wDate DATE NOT NULL,
	--	wAgentCode_Display NVARCHAR(30),
	--	wAgentCode_Card NVARCHAR(25),
	--	wCustName NVARCHAR(50),
	--	wCapitalAmt NUMERIC(18, 4),
	--	wCapitalRemark NVARCHAR(200),
	--	wLeaveRemark NVARCHAR(200),
	--	wCustRemark NVARCHAR(200),
	--	wStartTime DATETIME2(7),
	--	wEndTime DATETIME2(7),
	--	wCurrCode VARCHAR(3),
	--	wWinLoss NUMERIC(18, 4),
	--	wPlayType VARCHAR(10),
	--	wStatus CHAR(1),
	--	wRefNoBPlay VARCHAR(200),
	--	wChipCode VARCHAR(10),
	--    wShowType VARCHAR(3),
	--	wIOURowID BIGINT,
	--	wIOUDateTime DATETIME2(7),
	--	wIOURefNo VARCHAR(50),
	--	wTranType VARCHAR(5),
	--	wAmount NUMERIC(18, 4),
	--	wTotSetAmt NUMERIC(18, 4),
	--	wFxRate NUMERIC(12, 6),
	--	wAmountHKD NUMERIC(18, 4),
	--	wTotSetAmtHKD NUMERIC(18, 4),
	--	wAgentCode NVARCHAR(20),
	--	wCardCode NVARCHAR(5),
	--	wAgentName NVARCHAR(30)
	--	);

	--SELECT *
	--FROM @sRtnLst

	--RETURN

	--DECLARE
	--	@sDbName AS 		VARCHAR(100),
	--	@sSql AS			NVARCHAR(MAX)

	--SELECT @sDbName = 'RollsMary';
	--SET @sSql = ';WITH cteCustWinLoss AS ( 
	--	SELECT ec.wRollTranNo,ec.RowID AS wCustRowID,ec.wDate,mc.wCName AS wCompName,ec.wCustName,ec.wCapitalAmt,ec.wCapitalRemark,ec.wLeaveRemark,ec.wCustRemark,ec.wStartTime,
	--			er.wChipCode,ec.wEndTime,ec.wCurrCode,ec.wWinLoss,ec.wPlayType,ec.wStatus,er.wAgentCodeIn, er.wCardCode, ISNULL(er.wRefNoBPlay, '''') AS wRefNoBPlay
	--	FROM '+@sDbName+'.dbo.eCustWinLossTran ec WITH (NOLOCK INDEX(PI_eCustWinLossTran02))
 --       INNER JOIN '+@sDbName+'.dbo.eRollTran er WITH (NOLOCK INDEX(PI_eRollTran01)) ON er.wTranNo = ec.wRollTranNo
	--	INNER JOIN '+@sDbName+'.dbo.mCompany mc WITH (NOLOCK) ON  mc.wCompNo = ec.wCompNo 
	--	WHERE    
	--		('+CAST(@pCompNo as VARCHAR)+' = 0 OR mc.wCompNo = '+CAST(@pCompNo as VARCHAR)+')
	--		AND ec.wDate BETWEEN ISNULL('''+CAST(@pFDate AS VARCHAR)+''',''1900-01-01'') AND ISNULL('''+CAST(@pTDate AS VARCHAR)+''',GETDATE())
	--		AND wLocationGrp = '''+@pLocationGrp+'''
	--		AND ('''+@pAgentCodeIn+''' = '''' OR er.wAgentCodeIn = '''+@pAgentCodeIn+''')
	--),
	--cteTranInfo AS ( 
	--	SELECT erd.wTranNo,e.RowID AS wIOURowID,ISNULL(e.wCheckOutDateTime,e.wCurDateTime) AS wIOUDateTime,erd.wIOURefNo,tcw.wRefNoBPlay,tcw.wChipCode,e.wTranType,e.wAmount,e.wTotSetAmt,
	--			e.wFxRate,e.wAmountHKD,e.wTotSetAmtHKD
	--	FROM cteCustWinLoss tcw
 --       INNER JOIN '+@sDbName+'.dbo.eRollTranDtl erd WITH (NOLOCK) ON erd.wTranNo = wRollTranNo
 --       LEFT JOIN '+@sDbName+'.dbo.eIOUTran e WITH (NOLOCK INDEX(PI_TranRefNo))
	--		 ON e.wRefNo = erd.wIOURefNo 
	--		 AND e.wIsVoid != ''Y''
	--	WHERE erd.wSetType = ''KEY''
	--	GROUP BY erd.wTranNo,e.RowID,ISNULL(e.wCheckOutDateTime,e.wCurDateTime),erd.wIOURefNo,tcw.wRefNoBPlay,tcw.wChipCode,e.wTranType,e.wAmount,e.wTotSetAmt,
	--			e.wFxRate,e.wAmountHKD,e.wTotSetAmtHKD
	--)
 --   SELECT  
	--	ROW_NUMBER() OVER (
	--		ORDER BY cte.wAgentCodeIn
	--		) AS RowID,
	--	cte.wRollTranNo, cte.wCustRowID, cte.wCompName, cte.wDate, m.wAgentCode_Display, m.wAgentCode_Old + cte.wCardCode AS wAgentCode_Card, cte.wCustName,
	--	cte.wCapitalAmt,
	--	REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCapitalRemark,CHAR(13) + CHAR(10), ''''),CHAR(61), ''''),CHAR(45), ''''),CHAR(32), ''''), CHAR(9), ''''),CHAR(10), ''''), CHAR(13), '''') AS wCapitalRemark ,
	--	REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wLeaveRemark, CHAR(13) + CHAR(10), ''''), CHAR(61), ''''),CHAR(45), ''''),CHAR(32), ''''), CHAR(9), ''''),CHAR(10), ''''), CHAR(13), '''') AS wLeaveRemark ,
 --       REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCustRemark,CHAR(13) + CHAR(10), ''''),CHAR(61), ''''),CHAR(45), ''''),CHAR(32), ''''), CHAR(9), ''''),CHAR(10), ''''), CHAR(13), '''') AS wCustRemark ,
 --       cte.wStartTime,cte.wEndTime,cte.wCurrCode,cte.wWinLoss,cte.wPlayType,cte.wStatus,
	--	cte2.wRefNoBPlay,
	--	cte.wChipCode,cte2.wIOURowID,cte2.wIOUDateTime,cte2.wIOURefNo,cte2.wTranType,cte2.wAmount,cte2.wTotSetAmt,cte2.wFxRate,cte2.wAmountHKD,cte2.wTotSetAmtHKD,
	--	m.wAgentCode,cte.wCardCode,m.wCName AS wAgentName
	--FROM cteCustWinLoss cte
 --   INNER JOIN '+@sDbName+'.dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn = cte.wAgentCodeIn
	--LEFT JOIN 
	--	cteTranInfo cte2 ON cte2.wTranNo = cte.wRollTranNo'
	--EXEC sp_executesql @sSql WITH RECOMPILE

	DECLARE
		@sFDate DATETIME2 = ISNULL(@pFDate,'1900-01-01'),
		@sTDate DATETIME2 = ISNULL(@pTDate,GETDATE())

	
	CREATE TABLE #sPitTranCapitalList (
		PitTranRID		BIGINT,
		CapitalAmt		NUMERIC(18,4)
	)

	CREATE TABLE #sPitTranWinLoss (
		PitTranRID		BIGINT,
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		PitDate			DATE,
		PitYear			VARCHAR(4),
		PitMonth		VARCHAR(2),
		RollTranNo		VARCHAR(14),
		CurrCode		VARCHAR(3),
		FxRate			NUMERIC(9,6),
		WinLoss			NUMERIC(18, 4)
	)

	CREATE TABLE  #sCustWinLoss(
	    wPitTranRID		BIGINT,
		wShowType       VARCHAR(3),
		wRollTranNo     VARCHAR(14),
		wCustRowID      BIGINT,
		wDate           DATE,
		wCompName       NVARCHAR(30), 
		wCustName       NVARCHAR(50),
		wCapitalAmt     NUMERIC(18,4),
		wCapitalRemark  NVARCHAR(500),
		wLeaveRemark    NVARCHAR(500),
		wCustRemark     NVARCHAR(500),
		wStartTime      DATETIME2(7),
		wChipCode       VARCHAR(10),
		wEndTime        DATETIME2(7),
		wCurrCode       VARCHAR(3),
		wWinLoss        NUMERIC(18, 4),
		wPlayType       VARCHAR(10),
		wStatus         CHAR(1),
		wAgentCodeIn    VARCHAR(14), 
		wCardCode       NVARCHAR(5),
		wRefNoBPlay     VARCHAR(200)
	)


	;WITH cteTmpPitTranRoll AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.PitTranRID, 
			pt.CompNo, 
			pt.CageCodeIn, 
			ptr.PitDate, 
			ptr.PitYear, 
			ptr.PitMonth, 
			pt.RollTranNo, 
			pt.CurrCode, 
			pt.FxRate, 
			ptr.WinLoss 
		FROM sunerp.dbo.PitTranRoll ptr
		INNER JOIN SUNERP.dbo.PitTran pt
			ON pt.RowID = ptr.PitTranRID
		INNER JOIN SUNERP.dbo.PitShift ps
			ON ps.CompNo = pt.CompNo
			AND ps.CageCodeIn = pt.CageCodeIn
		WHERE 
			(pt.AgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND ptr.PitDate = ps.PitDate
			AND (
				pt.RecStatus = 'A' AND pt.CheckInDT <= ps.EndDT -- 個更完結前入場
				OR (pt.RecStatus = 'T' AND 
					((pt.CheckOutDT >= ps.StartDT AND pt.CheckOutDT <= ps.EndDT) -- 當日離場
					OR (pt.CheckInDT <= ps.StartDT AND pt.CheckOutDT > ps.EndDT) -- 已離場 + 當日在場
					OR (pt.CheckInDT >= ps.StartDT AND pt.CheckInDT <= ps.EndDT) -- 已離場 + 當日入場
						)
					)
			)
			AND pt.RecStatus <> 'D'
			AND (	  @pCompNo = 0
					  OR pt.CompNo = @pCompNo
				   )		   
			AND
			((   ISNULL(@sFDate, '') = ''
					   OR ptr.PitDate >= @sFDate
					)
					AND (	  ISNULL(@sTDate, '') = ''
						  OR ptr.PitDate <= @sTDate
					)
				   )
	)
	INSERT INTO #sPitTranWinLoss
	(
	    PitTranRID,
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    PitYear,
	    PitMonth,
	    RollTranNo,
	    CurrCode,
	    FxRate,
	    WinLoss
	)
	SELECT 
        pr.PitTranRID,
        pr.CompNo,
        pr.CageCodeIn,
        pr.PitDate,
        pr.PitYear,
        pr.PitMonth,
        pr.RollTranNo,
        pr.CurrCode,
        pr.FxRate,
        pr.WinLoss 
	FROM cteTmpPitTranRoll pr 
	WHERE pr.RowNum = 1

	INSERT INTO #sPitTranCapitalList
	(
	    PitTranRID,
	    CapitalAmt
	)
	SELECT 			
		ptc.PitTranRID, 
		SUM(ptc.Amt) AS CapitalAmt
	FROM sunerp.dbo.PitTranCapital ptc
	INNER JOIN #sPitTranWinLoss sptwl
		ON sptwl.PitTranRID = ptc.PitTranRID
	WHERE 
		ptc.RecStatus = 'A'
		AND ptc.RecType = 'CAPITAL'
	GROUP BY 
		ptc.PitTranRID

	---2019-04-16 加數類Column 分返E, BE, BEX
	SELECT tt.AdmissionID
	INTO #TelebetTranAPlayBEX --取得開數 Agent wRatio =0, 有B數單爲偷食
	FROM SUNERP.dbo.TelebetTran tt
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN RollsMary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0


	;WITH 
		ctePitTranSummary AS (
			SELECT 
				sptwl.PitTranRID, sptwl.PitDate, ISNULL(sptwl.WinLoss, 0) AS WinLoss, ptr.Rolling, sptcl.CapitalAmt AS CapitalAmt
			FROM #sPitTranWinLoss sptwl WITH (NOLOCK)
			LEFT JOIN SUNERP.dbo.PitTranRoll ptr 
				ON ptr.PitTranRID = sptwl.PitTranRID 
				AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			LEFT JOIN #sPitTranCapitalList sptcl 
				ON sptcl.PitTranRID = sptwl.PitTranRID
		)
		    INSERT INTO #sCustWinLoss
			SELECT pt.RowID AS wPitTranRID,
			    CASE WHEN er.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL  THEN 'BEX' ELSE er.wShowType END AS wShowType, -- 2019-04-16 加數類Column 分返E, BE, BEX
				pt.RollTranNo AS wRollTranNo,pt.RowID AS wCustRowID,ctepts.PitDate AS wDate,mc.wCName AS wCompName, 
				'' AS wCustName,
				ctepts.CapitalAmt AS wCapitalAmt,'' AS wCapitalRemark,'' AS wLeaveRemark,
				pt.Remark AS wCustRemark,
				pt.CheckInDT AS wStartTime,	er.wChipCode,pt.CheckOutDT AS wEndTime,pt.CurrCode AS wCurrCode,ctepts.WinLoss AS wWinLoss,pt.PlayType AS wPlayType,pt.RecStatus AS wStatus,er.wAgentCodeIn, er.wCardCode, ISNULL(er.wRefNoBPlay, '') AS wRefNoBPlay
			FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
			INNER JOIN RollsMary.dbo.eRollTran er WITH (NOLOCK INDEX(PI_eRollTran01)) ON er.wTranNo = pt.RollTranNo
			INNER JOIN RollsMary.dbo.mCompany mc WITH (NOLOCK) ON  mc.wCompNo = pt.CompNo 		
			INNER JOIN ctePitTranSummary ctepts ON ctepts.PitTranRID = pt.RowID
		    LEFT JOIN #TelebetTranAPlayBEX ttab ON er.wTelbSessionID = ttab.AdmissionID   --2019-04-16 加數類Column 分返E, BE, BEX

			WHERE    
				(@pCompNo = 0 OR pt.CompNo = @pCompNo)
				AND pt.RecStatus <> 'D'
				--AND pt.PitDate BETWEEN @sFDate AND @sTDate
				AND mc.wLocationGrp = @pLocationGrp
				AND (@pAgentCodeIn = '' OR er.wAgentCodeIn = @pAgentCodeIn)
				AND (ISNULL(@pChipType,'') = '' OR
						--1.A數 BE 包偷食
						(@pChipType = 'A' AND (ISNULL(er.wShowType,'') in ('','BX','E') OR (er.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL) )) OR
						--2.B數 BE不包偷食
						(@pChipType = 'B' AND (ISNULL(er.wShowType,'') in ('B','BG') OR (er.wShowType = 'BE' AND ttab.AdmissionID IS  NULL) )))


		--2019-04-18 turn速度
		DECLARE @sCustWinLossXML AS XML	;

		SELECT @sCustWinLossXML = CAST((SELECT DISTINCT wCustRowID AS RowID FROM #sCustWinLoss FOR XML PATH('XML'))AS XML);

		;WITH cteCapitalRemark AS (
			SELECT * FROM sunerp.dbo.fnGetPitTranCapitalDisplayListbyXml(@sCustWinLossXML)	--改爲先取XML,再Param In	
		),cteWinLossResult AS (
				SELECT 
				       ctecw.wShowType,
					   ctecw.wRollTranNo,
					   ctecw.wCustRowID,
					   ctecw.wDate,
					   ctecw.wCompName,
					   ctecw.wCustName,
					   ctecw.wCapitalAmt,
					 	CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE ctecw.wCapitalRemark END AS wCapitalRemark,
						CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE ctecw.wLeaveRemark END AS wLeaveRemark,
					   ctecw.wCustRemark,
					   ctecw.wStartTime,
					   ctecw.wChipCode,
					   ctecw.wEndTime,
					   ctecw.wCurrCode,
					   ctecw.wWinLoss,
					   ctecw.wPlayType,
					   ctecw.wStatus,
					   ctecw.wAgentCodeIn,
					   ctecw.wCardCode,
					   ctecw.wRefNoBPlay
			    FROM #sCustWinLoss  ctecw
				LEFT JOIN cteCapitalRemark  cteRemark ON cteRemark.PitTranRID=ctecw.wCustRowID			
		),cteRollingCentre AS (		
			SELECT wl.wRollTranNo, rcd.wRefRid AS wIOURowID, rcd.wRefNo AS wIOURefNo FROM #sCustWinLoss wl
			INNER JOIN RollsMary.dbo.eRollingCentreDtl rc
			ON wl.wRollTranNo = rc.wRefNo
			AND rc.wType = 'ROLLING'
			INNER JOIN RollsMary.dbo.eRollingCentreDtl rcd
			ON rc.wBatchGuid = rcd.wBatchGuid
			AND rcd.wType = 'EIOU'
			GROUP BY wl.wRollTranNo, rcd.wRefRid, rcd.wRefNo 		
		),cteRollingCentreIOU AS (
			SELECT rc.wRollTranNo AS wTranNo,e.RowID AS wIOURowID,ISNULL(e.wCheckOutDateTime,e.wCurDateTime) AS wIOUDateTime,rc.wIOURefNo,e.wTranType,e.wAmount,e.wTotSetAmt,
				e.wFxRate,e.wAmountHKD,e.wTotSetAmtHKD 
			FROM cteRollingCentre rc
			INNER JOIN RollsMary.dbo.eIOUTran e WITH (NOLOCK INDEX(PI_TranRefNo))
			 ON e.wRefNo = rc.wIOURefNo 
			 AND e.wIsVoid != 'Y'
		),
    cteTranInfo AS ( 
		SELECT erd.wTranNo,e.RowID AS wIOURowID,ISNULL(e.wCheckOutDateTime,e.wCurDateTime) AS wIOUDateTime,erd.wIOURefNo,tcw.wChipCode,e.wTranType,e.wAmount,e.wTotSetAmt,
				e.wFxRate,e.wAmountHKD,e.wTotSetAmtHKD
		FROM #sCustWinLoss tcw
        INNER JOIN RollsMary.dbo.eRollTranDtl erd WITH (NOLOCK) ON erd.wTranNo = wRollTranNo
        LEFT JOIN RollsMary.dbo.eIOUTran e WITH (NOLOCK INDEX(PI_TranRefNo))
			 ON e.wRefNo = erd.wIOURefNo 
			 AND e.wIsVoid != 'Y'
		WHERE erd.wSetType = 'KEY'
		GROUP BY erd.wTranNo,e.RowID,ISNULL(e.wCheckOutDateTime,e.wCurDateTime),erd.wIOURefNo,tcw.wChipCode,e.wTranType,e.wAmount,e.wTotSetAmt,
				e.wFxRate,e.wAmountHKD,e.wTotSetAmtHKD
	)
    SELECT  
		ROW_NUMBER() OVER (
			ORDER BY cte.wAgentCodeIn
			) AS RowID,
		cte.wRollTranNo, cte.wCustRowID, cte.wCompName, cte.wDate, m.wAgentCode_Display, m.wAgentCode_Old + cte.wCardCode AS wAgentCode_Card, cte.wCustName,
		cte.wCapitalAmt,
		REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCapitalRemark,CHAR(13) + CHAR(10), ''),CHAR(61), ''),CHAR(45), ''),CHAR(32), ''), CHAR(9), ''),CHAR(10), ''), CHAR(13), '') AS wCapitalRemark ,
		REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wLeaveRemark, CHAR(13) + CHAR(10), ''), CHAR(61), ''),CHAR(45), ''),CHAR(32), ''), CHAR(9), ''),CHAR(10), ''), CHAR(13), '') AS wLeaveRemark ,
        REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCustRemark,CHAR(13) + CHAR(10), ''),CHAR(61), ''),CHAR(45), ''),CHAR(32), ''), CHAR(9), ''),CHAR(10), ''), CHAR(13), '') AS wCustRemark ,
        cte.wStartTime,cte.wEndTime,cte.wCurrCode,cte.wWinLoss,cte.wPlayType,cte.wStatus,
		cte.wRefNoBPlay AS wRefNoBPlay,
		cte.wChipCode,
		cte.wShowType,
		ISNULL(cte2.wIOURowID,cte3.wIOURowID) AS wIOURowID,
		ISNULL(cte2.wIOUDateTime,cte3.wIOUDateTime) AS wIOUDateTime,
		ISNULL(cte2.wIOURefNo,cte3.wIOURefNo) AS wIOURefNo,
		ISNULL(cte2.wTranType,cte3.wTranType) AS wTranType,
		ISNULL(cte2.wAmount,cte3.wAmount) AS wAmount,
		ISNULL(cte2.wTotSetAmt,cte3.wTotSetAmt) AS wTotSetAmt,
		ISNULL(cte2.wFxRate,cte3.wFxRate) AS wFxRate,
		ISNULL(cte2.wAmountHKD,cte3.wAmountHKD) AS wAmountHKD,
		ISNULL(cte2.wTotSetAmtHKD,cte3.wTotSetAmtHKD) AS wTotSetAmtHKD ,
		m.wAgentCode,cte.wCardCode,m.wCName AS wAgentName	
	FROM cteWinLossResult cte
    INNER JOIN RollsMary.dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn = cte.wAgentCodeIn
	LEFT JOIN 
		cteTranInfo cte2 ON cte2.wTranNo = cte.wRollTranNo 
	LEFT JOIN
		cteRollingCentreIOU cte3 ON cte3.wTranNo = cte.wRollTranNo
	
	--;WITH cteCustWinLoss AS ( 
	--	SELECT ec.wRollTranNo,ec.RowID AS wCustRowID,ec.wDate,mc.wCName,ec.wCustName,ec.wCapitalAmt,ec.wCapitalRemark,ec.wLeaveRemark,ec.wCustRemark,ec.wStartTime,
	--			er.wChipCode,ec.wEndTime,ec.wCurrCode,ec.wWinLoss,ec.wPlayType,ec.wStatus,m.wAgentCodeIn,m.wAgentCode_Display,m.wCName AS wAgentName,
	--			m.wAgentCode_Old + er.wCardCode AS wAgentCode_Card,m.wAgentCode,er.wCardCode
	--	FROM dbo.eCustWinLossTran ec
	--		INNER JOIN dbo.mCompany mc ON  mc.wCompNo = ec.wCompNo 
 --           INNER JOIN dbo.eRollTran er ON er.wTranNo = ec.wRollTranNo
 --           INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = er.wAgentCodeIn 
	--	WHERE    
	--		(@pCompNo = 0 OR mc.wCompNo = @pCompNo)
	--		AND ec.wDate BETWEEN ISNULL(@pFDate,'1900-01-01') AND ISNULL(@pTDate,GETDATE())
	--		AND wLocationGrp = @pLocationGrp
	--		AND (@pAgentCodeIn = '' OR er.wAgentCodeIn = @pAgentCodeIn)
	--),
 --   cteTranInfo AS ( 
	--	SELECT erd.wTranNo,cteIOU.RowID AS wIOURowID,wIOUDateTime,erd.wIOURefNo,er.wRefNoBPlay,er.wChipCode,cteIOU.wTranType,cteIOU.wAmount,cteIOU.wTotSetAmt,
	--			cteIOU.wFxRate,cteIOU.wAmountHKD,cteIOU.wTotSetAmtHKD
	--	FROM dbo.eRollTranDtl erd
 --            INNER JOIN cteCustWinLoss tcw ON erd.wTranNo = wRollTranNo
 --            LEFT JOIN 
	--		 (
	--		 SELECT e.RowID,ISNULL(e.wCheckOutDateTime,wCurDateTime) AS wIOUDateTime,e.wRefNo,e.wTranType,e.wAmount,e.wTotSetAmt,e.wFxRate,wAmountHKD,e.wTotSetAmtHKD
	--		 FROM dbo.eIOUTran e
	--		 WHERE    ISNULL(wIsVoid, 'N') != 'Y'
	--		 )
	--		  cteIOU ON  cteIOU.wRefNo = erd.wIOURefNo 
 --            INNER JOIN dbo.eRollTran er ON  erd.wTranNo = er.wTranNo 
	--	WHERE erd.wSetType = 'KEY'
	--	GROUP BY erd.wTranNo,cteIOU.RowID,wIOUDateTime,erd.wIOURefNo,er.wRefNoBPlay,er.wChipCode,cteIOU.wTranType,cteIOU.wAmount,cteIOU.wTotSetAmt,
	--			cteIOU.wFxRate,cteIOU.wAmountHKD,cteIOU.wTotSetAmtHKD
	--),
	--cteTranInfoRollHdr AS ( 
	--	SELECT er.wTranNo, null as wIOURowID,  cast( null as datetime) as wIOUDateTime,  '' as wIOURefNo, er.wRefNoBPlay, er.wChipCode,  '' as wTranType, 0 as wAmount, 0 as wTotSetAmt,
	--			0 as wFxRate, 0 as wAmountHKD, 0 as wTotSetAmtHKD
	--	FROM dbo.eRollTran er
 --       INNER JOIN cteCustWinLoss tcw ON er.wTranNo = wRollTranNo        
	--	GROUP BY er.wTranNo, er.wRefNoBPlay,er.wChipCode				
	--)	
 --   SELECT  
	--		ROW_NUMBER() OVER (
	--			ORDER BY wAgentCodeIn
	--			) AS RowID,
	--		cte.wRollTranNo,cte.wCustRowID,cte.wCName AS wCompName,cte.wDate,cte.wAgentCode_Display,cte.wAgentCode_Card,cte.wCustName,
	--		cte.wCapitalAmt,
	--		REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCapitalRemark,CHAR(13) + CHAR(10), ''),CHAR(61), ''),CHAR(45), ''),CHAR(32), ''), CHAR(9), ''),CHAR(10), ''), CHAR(13), '') AS wCapitalRemark ,
	--		REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wLeaveRemark, CHAR(13) + CHAR(10), ''), CHAR(61), ''),CHAR(45), ''),CHAR(32), ''), CHAR(9), ''),CHAR(10), ''), CHAR(13), '') AS wLeaveRemark ,
 --           REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCustRemark,CHAR(13) + CHAR(10), ''),CHAR(61), ''),CHAR(45), ''),CHAR(32), ''), CHAR(9), ''),CHAR(10), ''), CHAR(13), '') AS wCustRemark ,
 --           cte.wStartTime,cte.wEndTime,cte.wCurrCode,cte.wWinLoss,cte.wPlayType,cte.wStatus,
	--		isnull(cte2.wRefNoBPlay, cteRoll.wRefNoBPlay) as wRefNoBPlay,
	--		cte.wChipCode,cte2.wIOURowID,cte2.wIOUDateTime,cte2.wIOURefNo,cte2.wTranType,cte2.wAmount,cte2.wTotSetAmt,cte2.wFxRate,cte2.wAmountHKD,cte2.wTotSetAmtHKD,
	--		cte.wAgentCode,cte.wCardCode,cte.wAgentName
	--FROM    cteCustWinLoss cte
	--LEFT JOIN 
	--	cteTranInfo cte2 ON  cte2.wTranNo = cte.wRollTranNo 
	--LEFT JOIN 
	--	cteTranInfoRollHdr  cteRoll ON  cteRoll.wTranNo = cte.wRollTranNo 
			--WHERE wWinLoss = -580000 AND wRollTranNo = '1000276820'

	IF OBJECT_ID('tempdb..#sPitTranWinLoss') IS NOT NULL 
		DROP TABLE #sPitTranWinLoss

	IF OBJECT_ID('tempdb..#sPitTranCapitalList') IS NOT NULL 
		DROP TABLE #sPitTranCapitalList
	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX')  IS NOT NULL
		DROP TABLE  #TelebetTranAPlayBEX
    IF OBJECT_ID('tempdb..#sCustWinLoss')  IS NOT NULL
		DROP TABLE  #sCustWinLoss
END







GO
