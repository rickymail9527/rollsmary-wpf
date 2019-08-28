SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	會計理應匯差表
*/
create PROCEDURE [test].[OrgGetRptAccountRateDiff]
    (
	/*
			版面:		#會計理應匯差表
			Remark: Exec [spq].[GetRptAccountRateDiff] N'mac01',24,'',null,null,'q'
	*/
      -- exec spqGetRptAccountRateDiff 'philip02',0, '', '2014-01-01','2016-01-31'
	  @pLocationGrp AS NVARCHAR(15),
	  @pCompNo AS INT,
      @pAgentCodeIn AS VARCHAR(14),
      @pFDate AS DATETIME,
      @pTDate AS DATETIME,
	  @pLineGrp AS NVARCHAR(10)
	
    )
AS
BEGIN
SET NOCOUNT ON

	DECLARE
		@sFDate DATETIME2 = ISNULL(@pFDate,'1900-01-01'),
		@sTDate DATETIME2 = ISNULL(@pTDate,GETDATE())

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sFDate)

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = @sFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wChipCode, wCardCode, wRefNoBPlay from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wChipCode, wCardCode, wRefNoBPlay from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wIOURefNo, wSetType from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wIOURefNo, wSetType from dbo.eRollTranDtl WITH (nolock)
	), cteAllIOUTran AS (
		  SELECT RowID, wCheckOutDateTime, wCurDateTime, wTranType, wAmount, wTotSetAmt, wFxRate, wAmountHKD, wTotSetAmtHKD,  wRefNo, wIsVoid FROM dbo.eIOUTran AS eit WITH (NOLOCK INDEX (PI_TranRefNo))
		  UNION ALL
		  SELECT RowID, wCheckOutDateTime, wCurDateTime, wTranType, wAmount, wTotSetAmt, wFxRate, wAmountHKD, wTotSetAmtHKD,  wRefNo, wIsVoid FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	), cteAllCustWinLossTran AS (
		SELECT RowID, wRollTranNo, wDate, wCustName, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark, wStartTime, wEndTime,
		wCurrCode, wWinLoss, wPlayType, wStatus, wCompNo
		FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRollTranNo, wDate, wCustName, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark, wStartTime, wEndTime,
		wCurrCode, wWinLoss, wPlayType, wStatus, wCompNo 
		FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
	), cteCustWinLoss
	AS (
		SELECT ec.wRollTranNo,
			ec.RowID AS wCustRowID,
			ec.wDate,
			mc.wCName AS wCompName,
			ec.wCustName,
			ec.wCapitalAmt,
			ec.wCapitalRemark,
			ec.wLeaveRemark,
			ec.wCustRemark,
			ec.wStartTime,
			er.wChipCode,
			ec.wEndTime,
																									 
																												   
			ec.wCurrCode,
			ec.wWinLoss,
			ec.wPlayType,
			ec.wStatus,
			er.wAgentCodeIn,
			er.wCardCode,
			ISNULL(er.wRefNoBPlay, '') AS wRefNoBPlay
		FROM cteAllCustWinLossTran ec WITH (NOLOCK INDEX (PI_eCustWinLossTran02))
		INNER JOIN cteAllRollTran er WITH (NOLOCK INDEX (PI_eRollTran01))
			ON er.wTranNo = ec.wRollTranNo
		INNER JOIN dbo.mCompany mc WITH (NOLOCK)
			ON mc.wCompNo = ec.wCompNo
		WHERE (
				@pCompNo = 0
				OR ec.wCompNo = @pCompNo
				)
			AND ec.wDate BETWEEN @sFDate AND @sTDate
			AND mc.wLocationGrp = @pLocationGrp
			AND (
				@pAgentCodeIn = ''
				OR er.wAgentCodeIn = @pAgentCodeIn
				)
		),
	cteTranInfo
	AS (
		SELECT erd.wTranNo,
			e.RowID AS wIOURowID,
			ISNULL(e.wCheckOutDateTime, e.wCurDateTime) AS wIOUDateTime,
			erd.wIOURefNo,
			tcw.wRefNoBPlay,
			tcw.wChipCode,
			e.wTranType,
			e.wAmount,
			e.wTotSetAmt,
			e.wFxRate,
			e.wAmountHKD,
			e.wTotSetAmtHKD
		FROM cteCustWinLoss tcw
		INNER JOIN cteAllRollTranDtl erd WITH (NOLOCK)
			ON erd.wTranNo = wRollTranNo
		LEFT JOIN cteAllIOUTran e 
			ON e.wRefNo = erd.wIOURefNo
				AND e.wIsVoid != 'Y'
		WHERE erd.wSetType = 'KEY'
		GROUP BY erd.wTranNo,
			e.RowID,
			ISNULL(e.wCheckOutDateTime, e.wCurDateTime),
			erd.wIOURefNo,
			tcw.wRefNoBPlay,
			tcw.wChipCode,
			e.wTranType,
			e.wAmount,
			e.wTotSetAmt,
			e.wFxRate,
			e.wAmountHKD,
			e.wTotSetAmtHKD
		),
	cteBreakDownInfo
	AS (
		SELECT wCompName,
			cte.wAgentCodeIn,
			wIOURefNo,
			SUM(ISNULL(cte.wCapitalAmt, 0)) AS wCapitalAmt,
			SUM(ISNULL(cte.wWinLoss, 0)) AS wWinLoss
		FROM cteCustWinLoss cte
		LEFT JOIN cteTranInfo cte2
			ON cte2.wTranNo = cte.wRollTranNo
		WHERE RIGHT(ISNULL(cte2.wTranType, 'O'), 1) = 'O'
		GROUP BY wCompName,
			cte.wAgentCodeIn,
			wIOURefNo
		),
	cteRtn
	AS (
		SELECT m.wAgentCodeIn,
			cte.wRollTranNo,
			cte.wCustRowID,
			cte.wCompName,
			cte.wDate,
			m.wAgentCode_Display,
			m.wAgentCode_Old + cte.wCardCode AS wAgentCode_Card,
			cte.wCustName,
			cte.wCapitalAmt,
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCapitalRemark, CHAR(13) + CHAR(10
										), ''), CHAR(61), ''), CHAR(45), ''), CHAR(32), ''), CHAR(9), ''), CHAR(
						10), ''), CHAR(13), '') AS wCapitalRemark,
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wLeaveRemark, CHAR(13) + CHAR(10), 
										''), CHAR(61), ''), CHAR(45), ''), CHAR(32), ''), CHAR(9), ''), CHAR(10)
					, ''), CHAR(13), '') AS wLeaveRemark,
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCustRemark, CHAR(13) + CHAR(10), 
										''), CHAR(61), ''), CHAR(45), ''), CHAR(32), ''), CHAR(9), ''), CHAR(10)
					, ''), CHAR(13), '') AS wCustRemark,
			cte.wStartTime,
			cte.wEndTime,
			cte.wCurrCode,
			cte.wWinLoss,
			cte.wPlayType,
			cte.wStatus,
			ISNULL(cte2.wRefNoBPlay, cte.wRefNoBPlay) AS wRefNoBPlay,
			cte.wChipCode,
			cte2.wIOURowID,
			cte2.wIOUDateTime,
			cte2.wIOURefNo,
			cte2.wTranType,
			cte2.wAmount,
			cte2.wTotSetAmt,
			cte2.wFxRate,
			cte2.wAmountHKD,
			cte2.wTotSetAmtHKD,
			m.wAgentCode,
			cte.wCardCode,
			m.wCName AS wAgentName
		FROM cteCustWinLoss cte
		INNER JOIN dbo.mAgent m WITH (NOLOCK)
			ON m.wAgentCodeIn = cte.wAgentCodeIn
		LEFT JOIN cteTranInfo cte2
			ON cte2.wTranNo = cte.wRollTranNo
	
		UNION ALL
	
		SELECT cbdi.wAgentCodeIn,
			'' AS wRollTranNo,
			0 AS wCustRowID,
			cbdi.wCompName,
			NULL AS wDate,
			'' AS wAgentCode_Display,
			'' AS wAgentCode_Card,
			'' AS wCustName,
			cbdi.wCapitalAmt,
			'' AS wCapitalRemark,
			'' AS wLeaveRemark,
			'' AS wCustRemark,
			NULL AS wStartTime,
			NULL AS wEndTime,
			'' AS wCurrCode,
			cbdi.wWinLoss,
			'' AS wPlayType,
			'' AS wStatus,
			'' AS wRefNoBPlay,
			'' AS wChipCode,
			0 AS wIOURowID,
			NULL AS wIOUDateTime,
			cbdi.wIOURefNo,
			'TOTAL' AS wTranType,
			0 AS wAmount,
			0 AS wTotSetAmt,
			0 AS wFxRate,
			0 AS wAmountHKD,
			0 AS wTotSetAmtHKD,
			'' AS wAgentCode,
			'' AS wCardCode,
			'' AS wAgentName
		FROM cteBreakDownInfo cbdi
		)
	SELECT ROW_NUMBER() OVER (
			ORDER BY cteRtn.wAgentCodeIn,
				cteRtn.wCompName,
				wIOURefNo,
				wTranType
			) AS RowID,
		wRollTranNo,
		wCustRowID,
		wCompName,
		wDate,
		wAgentCode_Display,
		wAgentCode_Card,
		wCustName,
		wCapitalAmt,
		wCapitalRemark,
		wLeaveRemark,
		wCustRemark,
		wStartTime,
		wEndTime,
		wCurrCode,
		wWinLoss,
		wPlayType,
		wStatus,
		wRefNoBPlay,
		wChipCode,
		wIOURowID,
		wIOUDateTime,
		wIOURefNo,
		wTranType,
		wAmount,
		wTotSetAmt,
		wFxRate,
		wAmountHKD,
		wTotSetAmtHKD,
		wAgentCode,
		wCardCode,
		wAgentName
	FROM cteRtn
	/*
	;WITH cteCustWinLoss AS ( 
		SELECT ec.wRollTranNo,ec.RowID AS wCustRowID,ec.wDate,mc.wCName AS wCompName,ec.wCustName,ec.wCapitalAmt,ec.wCapitalRemark,ec.wLeaveRemark,ec.wCustRemark,ec.wStartTime,
				er.wChipCode,ec.wEndTime,ec.wCurrCode,ec.wWinLoss,ec.wPlayType,ec.wStatus,er.wAgentCodeIn, er.wCardCode, ISNULL(er.wRefNoBPlay, '') AS wRefNoBPlay
		FROM dbo.eCustWinLossTran ec WITH (NOLOCK INDEX(PI_eCustWinLossTran02))
        INNER JOIN dbo.eRollTran er WITH (NOLOCK INDEX(PI_eRollTran01)) ON er.wTranNo = ec.wRollTranNo
		INNER JOIN dbo.mCompany mc WITH (NOLOCK) ON  mc.wCompNo = ec.wCompNo 
		WHERE    
			(@pCompNo = 0 OR ec.wCompNo = @pCompNo)
			AND ec.wDate BETWEEN @sFDate AND @sTDate
			AND mc.wLocationGrp = @pLocationGrp
			AND (@pAgentCodeIn = '' OR er.wAgentCodeIn = @pAgentCodeIn)
	),
    cteTranInfo AS ( 
		SELECT erd.wTranNo,e.RowID AS wIOURowID,ISNULL(e.wCheckOutDateTime,e.wCurDateTime) AS wIOUDateTime,erd.wIOURefNo,tcw.wRefNoBPlay,tcw.wChipCode,e.wTranType,e.wAmount,e.wTotSetAmt,
				e.wFxRate,e.wAmountHKD,e.wTotSetAmtHKD
		FROM cteCustWinLoss tcw
        INNER JOIN dbo.eRollTranDtl erd WITH (NOLOCK) ON erd.wTranNo = wRollTranNo
        LEFT JOIN dbo.eIOUTran e WITH (NOLOCK INDEX(PI_TranRefNo))
			 ON e.wRefNo = erd.wIOURefNo 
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
		cte2.wRefNoBPlay,
		cte.wChipCode,cte2.wIOURowID,cte2.wIOUDateTime,cte2.wIOURefNo,cte2.wTranType,cte2.wAmount,cte2.wTotSetAmt,cte2.wFxRate,cte2.wAmountHKD,cte2.wTotSetAmtHKD,
		m.wAgentCode,cte.wCardCode,m.wCName AS wAgentName
	FROM cteCustWinLoss cte
    INNER JOIN dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn = cte.wAgentCodeIn
	LEFT JOIN 
		cteTranInfo cte2 ON cte2.wTranNo = cte.wRollTranNo 
	*/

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
END





GO
