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
			Remark: Exec [spq].[GetRptAccountRateDiff] 'mac01',0, '', '2017-03-31','2017-04-11', '','A'
			exec [spq].[GetRptAccountRateDiff] 'philip02',0, '', '2014-01-01','2016-01-31','',''
	*/
      -- exec spqGetRptAccountRateDiff 'philip02',0, '', '2014-01-01','2016-01-31',''
	  @pLocationGrp AS NVARCHAR(15),
	  @pCompNo AS INT,
      @pAgentCodeIn AS VARCHAR(14),
      @pFDate AS DATETIME,
      @pTDate AS DATETIME,
	  @pLineGrp AS NVARCHAR(10),
	  @pChipType AS NVARCHAR(10) ---2019-04-17  'A':A數 ， 'B':B數 ， ''：所有
    )
AS
--DECLARE 
--	 @pLocationGrp AS NVARCHAR(15) = 'mac01',
--	  @pCompNo AS INT = 10,
--      @pAgentCodeIn AS VARCHAR(14) = '',
--      @pFDate AS DATETIME = '2019-04-01 00:00:00',
--      @pTDate AS DATETIME = '2019-04-02 23:59:59',
--	  @pLineGrp AS NVARCHAR(10) = ''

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
	--  wShowType VARCHAR(3),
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

	
	SELECT pt.RowID 
	INTO #tmpPitTranRowID
	FROM SUNERP.dbo.PitTran AS pt
	INNER JOIN Rollsmary.dbo.mCompany AS mc ON mc.wCompNo = pt.CompNo
	WHERE  (@pCompNo = 0 OR pt.CompNo = @pCompNo)
			AND pt.PitDate BETWEEN @sFDate AND @sTDate
			AND mc.wLocationGrp = @pLocationGrp
			AND (@pAgentCodeIn = '' OR pt.AgentCodeIn = @pAgentCodeIn)

	SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt
	INTO #tmpPitCapital
	FROM  #tmpPitTranRowID tpt
	INNER JOIN SUNERP.dbo.PitTranCapital  ptc ON tpt.RowID = ptc.PitTranRID
	WHERE ptc.RecType='Capital'
	GROUP BY ptc.PitTranRID

	SELECT ptc.PitTranRID, SUM(ptc.amt) AS LeaveAmt 
	INTO #tmpPitLeave  
	FROM  #tmpPitTranRowID tpt
	INNER JOIN SUNERP.dbo.PitTranCapital  ptc ON tpt.RowID = ptc.PitTranRID
	WHERE ptc.RecType='Leave'
	GROUP BY ptc.PitTranRID

	---2019-04-16 加數類Column 分返E, BE, BEX
	--DECLARE @pChipType VARCHAR(1) = 'A'
	SELECT tt.AdmissionID
	INTO #TelebetTranAPlayBEX --取得開數 Agent wRatio =0, 有B數單爲偷食
	FROM SUNERP.dbo.TelebetTran tt
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0


	;WITH 
		ctePitTranSummary AS (
			SELECT pt.RowID,(ISNULL(ptcla.LeaveAmt,0) - ISNULL(ptcca.CapitalAmt,0)) AS  WinLoss, ptr.Rolling,ptcca.CapitalAmt AS CapitalAmt
			FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
			LEFT JOIN  SUNERP.dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			LEFT JOIN  #tmpPitCapital ptcca  ON ptcca.PitTranRID = pt.RowID
			LEFT JOIN  #tmpPitLeave ptcla  ON ptcla.PitTranRID = pt.RowID
		), cteCustWinLoss AS ( 
		SELECT 
		CASE WHEN er.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL  THEN 'BEX' ELSE er.wShowType END AS wShowType, -- 2019-04-16 加數類Column 分返E, BE, BEX
		pt.RollTranNo AS wRollTranNo,pt.RowID AS wCustRowID,pt.PitDate AS wDate,mc.wCName AS wCompName, --ISNULL(ma.wCName, ISNULL(ct.CustName,ISNULL(mcust.wTelbCustomerID,ptc.CustName))) AS wCustName,
		--(CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END) 
		'' AS wCustName,
		ctepts.CapitalAmt AS wCapitalAmt,'' AS wCapitalRemark,'' AS wLeaveRemark,--ct.CustRemark 
		pt.Remark AS wCustRemark,
		pt.CheckInDT AS wStartTime,	er.wChipCode,pt.CheckOutDT AS wEndTime,pt.CurrCode AS wCurrCode,ctepts.WinLoss AS wWinLoss,pt.PlayType AS wPlayType,pt.RecStatus AS wStatus,er.wAgentCodeIn, er.wCardCode, ISNULL(er.wRefNoBPlay, '') AS wRefNoBPlay
		FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
        INNER JOIN RollsMary.dbo.eRollTran er WITH (NOLOCK INDEX(PI_eRollTran01)) ON er.wTranNo = pt.RollTranNo
		INNER JOIN RollsMary.dbo.mCompany mc WITH (NOLOCK) ON  mc.wCompNo = pt.CompNo 
		--LEFT JOIN SUNERP.dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID
		--LEFT JOIN SUNERP.dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
		--LEFT JOIN SUNERP.dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
		--LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
		--LEFT JOIN RollsMary.dbo.mCustomer mcust ON  ptc.ReferRID = mc.RowID AND ptc.CustType  ='TELBCUST'	
		LEFT JOIN ctePitTranSummary ctepts ON ctepts.RowID = pt.RowID
		LEFT JOIN #TelebetTranAPlayBEX ttab ON er.wTelbSessionID = ttab.AdmissionID   --2019-04-16 加數類Column 分返E, BE, BEX
		WHERE    
			(@pCompNo = 0 OR pt.CompNo = @pCompNo)
			AND pt.PitDate BETWEEN @sFDate AND @sTDate
			AND mc.wLocationGrp = @pLocationGrp
			AND (@pAgentCodeIn = '' OR er.wAgentCodeIn = @pAgentCodeIn)
			--AND ((ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND pt.AgentType='AGENT') OR  pt.AgentType='GAMBLERS')
		   AND(ISNULL(@pChipType, '') = '' 
				   --不包括E城碼的Logic跟之前
				   OR (er.wChipCode <> 'EC' AND ((@pChipType = 'A' AND ISNULL(er.wShowType,'') in ('','BX','E')) 
				                                 OR (@pChipType = 'B' AND ISNULL(er.wShowType,'') in ('B','BG','BE'))))
                   --E城碼的
				   OR (er.wChipCode = 'EC' AND (
						  --1.A數 E城碼 BE 包偷食
						 (@pChipType = 'A' AND (ISNULL(er.wShowType,'') in ('','BX','E') OR (er.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL) )) OR
						  --2.B數  E城碼  BE不包偷食
						 (@pChipType = 'B' AND (ISNULL(er.wShowType,'') in ('B','BG') OR (er.wShowType = 'BE' AND ttab.AdmissionID IS  NULL))))
					 )
				)
		),cteCapitalRemark AS (
			SELECT * FROM sunerp.dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT wCustRowID AS RowID FROM cteCustWinLoss FOR XML PATH('XML'))AS XML) )		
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
			    FROM cteCustWinLoss  ctecw
				LEFT JOIN cteCapitalRemark  cteRemark ON cteRemark.PitTranRID=ctecw.wCustRowID			
		),
    cteTranInfo AS ( 
		SELECT erd.wTranNo,e.RowID AS wIOURowID,ISNULL(e.wCheckOutDateTime,e.wCurDateTime) AS wIOUDateTime,rtdi.wIOURefNo,tcw.wRefNoBPlay,tcw.wChipCode,e.wTranType,e.wAmount,e.wTotSetAmt,
				e.wFxRate,e.wAmountHKD,e.wTotSetAmtHKD
		FROM cteCustWinLoss tcw
        INNER JOIN RollsMary.dbo.eRollTranDtl erd WITH (NOLOCK) ON erd.wTranNo = wRollTranNo
		Left JOIN RollsMary.dbo.eRollTranDtlIOU rtdi WITH (NOLOCK) ON rtdi.wReferRID = erd.RowID
        LEFT JOIN RollsMary.dbo.eIOUTran e WITH (NOLOCK INDEX(PI_TranRefNo))
			 ON e.wRefNo = rtdi.wIOURefNo 
			 AND e.wIsVoid != 'Y'
		WHERE erd.wSetType = 'KEY'
		GROUP BY erd.wTranNo,e.RowID,ISNULL(e.wCheckOutDateTime,e.wCurDateTime),erd.wIOURefNo,tcw.wRefNoBPlay,tcw.wChipCode,e.wTranType,e.wAmount,e.wTotSetAmt,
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
		ISNULL(cte2.wRefNoBPlay, cte.wRefNoBPlay) AS wRefNoBPlay,
		cte.wChipCode,cte.wShowType,cte2.wIOURowID,cte2.wIOUDateTime,cte2.wIOURefNo,cte2.wTranType,cte2.wAmount,cte2.wTotSetAmt,cte2.wFxRate,cte2.wAmountHKD,cte2.wTotSetAmtHKD,
		m.wAgentCode,cte.wCardCode,m.wCName AS wAgentName	
	FROM cteWinLossResult cte
    INNER JOIN RollsMary.dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn = cte.wAgentCodeIn
	LEFT JOIN 
		cteTranInfo cte2 ON cte2.wTranNo = cte.wRollTranNo 
	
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

		IF OBJECT_ID('tempdb..#tmpPitTranRowID') IS NOT NULL 
			DROP TABLE #tmpPitTranRowID
		IF OBJECT_ID('tempdb..#tmpPitCapital') IS NOT NULL 
			DROP TABLE #tmpPitCapital
		IF OBJECT_ID('tempdb..#tmpPitLeave') IS NOT NULL 
			DROP TABLE #tmpPitLeave
		IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX')  IS NOT NULL
			DROP TABLE  #TelebetTranAPlayBEX

END






GO
