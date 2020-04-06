SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	會計理應匯差表
*/
CREATE PROCEDURE [dbo].[spqGetRptAccountRateDiff]
    (
      -- exec spqGetRptAccountRateDiff 'philip02',0, '', '2014-01-01','2016-01-31'
	  @pLocationGrp AS NVARCHAR(15),
	  @pCompNo AS INT,
      @pAgentCodeIn AS VARCHAR(14),
      @pFDate AS DATETIME,
      @pTDate AS DATETIME
	
    )
AS
    BEGIN
	
	;WITH cteCustWinLoss AS ( 
		SELECT ec.wRollTranNo,ec.RowID AS wCustRowID,ec.wDate,mc.wCName,ec.wCustName,ec.wCapitalAmt,ec.wCapitalRemark,ec.wLeaveRemark,ec.wCustRemark,ec.wStartTime,
				er.wChipCode,ec.wEndTime,ec.wCurrCode,ec.wWinLoss,ec.wPlayType,ec.wStatus,m.wAgentCodeIn,m.wAgentCode_Display,m.wCName AS wAgentName,
				m.wAgentCode_Old + er.wCardCode AS wAgentCode_Card,m.wAgentCode,er.wCardCode
		FROM dbo.eCustWinLossTran ec
			INNER JOIN dbo.mCompany mc ON  mc.wCompNo = ec.wCompNo 
            INNER JOIN dbo.eRollTran er ON er.wTranNo = ec.wRollTranNo
            INNER JOIN dbo.mAgent m ON m.wAgentCodeIn = er.wAgentCodeIn 
		WHERE    
			(@pCompNo = 0 OR mc.wCompNo = @pCompNo)
			AND ec.wDate BETWEEN ISNULL(@pFDate,'1900-01-01') AND ISNULL(@pTDate,GETDATE())
			AND wLocationGrp = @pLocationGrp
			AND (@pAgentCodeIn = '' OR er.wAgentCodeIn = @pAgentCodeIn)
	),
    cteTranInfo AS ( 
		SELECT ertdi.wTranNo,cteIOU.RowID AS wIOURowID,wIOUDateTime,ertdi.wIOURefNo,er.wRefNoBPlay,er.wChipCode,cteIOU.wTranType,cteIOU.wAmount,cteIOU.wTotSetAmt,
				cteIOU.wFxRate,cteIOU.wAmountHKD,cteIOU.wTotSetAmtHKD
		FROM dbo.eRollTranDtl erd  			
             INNER JOIN cteCustWinLoss tcw ON erd.wTranNo = wRollTranNo
			  left JOIN dbo.eRollTranDtlIOU ertdi	 ON ertdi.wReferRID=erd.RowID 
             LEFT JOIN 
			 (
			 SELECT e.RowID,ISNULL(e.wCheckOutDateTime,wCurDateTime) AS wIOUDateTime,e.wRefNo,e.wTranType,e.wAmount,e.wTotSetAmt,e.wFxRate,wAmountHKD,e.wTotSetAmtHKD
			 FROM dbo.eIOUTran e
			 WHERE    ISNULL(wIsVoid, 'N') != 'Y'
			 )
			  cteIOU ON  cteIOU.wRefNo = ertdi.wIOURefNo 
             INNER JOIN dbo.eRollTran er ON  ertdi.wTranNo = er.wTranNo 
		WHERE erd.wSetType = 'KEY'
		GROUP BY ertdi.wTranNo,cteIOU.RowID,wIOUDateTime,ertdi.wIOURefNo,er.wRefNoBPlay,er.wChipCode,cteIOU.wTranType,cteIOU.wAmount,cteIOU.wTotSetAmt,
				cteIOU.wFxRate,cteIOU.wAmountHKD,cteIOU.wTotSetAmtHKD
	),
	cteTranInfoRollHdr AS ( 
		SELECT er.wTranNo, null as wIOURowID,  cast( null as datetime) as wIOUDateTime,  '' as wIOURefNo, er.wRefNoBPlay, er.wChipCode,  '' as wTranType, 0 as wAmount, 0 as wTotSetAmt,
				0 as wFxRate, 0 as wAmountHKD, 0 as wTotSetAmtHKD
		FROM dbo.eRollTran er
        INNER JOIN cteCustWinLoss tcw ON er.wTranNo = wRollTranNo        
		GROUP BY er.wTranNo, er.wRefNoBPlay,er.wChipCode				
	)	
    SELECT  
			ROW_NUMBER() OVER (
				ORDER BY wAgentCodeIn
				) AS RowID,
			cte.wRollTranNo,cte.wCustRowID,cte.wCName AS wCompName,cte.wDate,cte.wAgentCode_Display,cte.wAgentCode_Card,cte.wCustName,
			cte.wCapitalAmt,
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCapitalRemark,CHAR(13) + CHAR(10), ''),CHAR(61), ''),CHAR(45), ''),CHAR(32), ''), CHAR(9), ''),CHAR(10), ''), CHAR(13), '') AS wCapitalRemark ,
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wLeaveRemark, CHAR(13) + CHAR(10), ''), CHAR(61), ''),CHAR(45), ''),CHAR(32), ''), CHAR(9), ''),CHAR(10), ''), CHAR(13), '') AS wLeaveRemark ,
            REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(cte.wCustRemark,CHAR(13) + CHAR(10), ''),CHAR(61), ''),CHAR(45), ''),CHAR(32), ''), CHAR(9), ''),CHAR(10), ''), CHAR(13), '') AS wCustRemark ,
            cte.wStartTime,cte.wEndTime,cte.wCurrCode,cte.wWinLoss,cte.wPlayType,cte.wStatus,
			isnull(cte2.wRefNoBPlay, cteRoll.wRefNoBPlay) as wRefNoBPlay,
			cte.wChipCode,cte2.wIOURowID,cte2.wIOUDateTime,cte2.wIOURefNo,cte2.wTranType,cte2.wAmount,cte2.wTotSetAmt,cte2.wFxRate,cte2.wAmountHKD,cte2.wTotSetAmtHKD,
			cte.wAgentCode,cte.wCardCode,cte.wAgentName
	FROM    cteCustWinLoss cte
	LEFT JOIN 
		cteTranInfo cte2 ON  cte2.wTranNo = cte.wRollTranNo 
	LEFT JOIN 
		cteTranInfoRollHdr  cteRoll ON  cteRoll.wTranNo = cte.wRollTranNo 
			--WHERE wWinLoss = -580000 AND wRollTranNo = '1000276820'
END




GO
