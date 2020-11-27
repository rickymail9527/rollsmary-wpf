SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCustWinLossTranEditLog] (@pCustWinLossTranRID BIGINT)
AS
BEGIN
    SET NOCOUNT ON;

  -- for dbml
    DECLARE @sRtn TABLE (	   
	   wAgentCode_Old	NVARCHAR(20),	 
	   wCName			NVARCHAR(50),
	   wWinLossAmt		VARCHAR(20),
	   wUpdDt			DATETIME2(7),
	   wUpdByCName		NVARCHAR(30)
    );
	DECLARE @sCapitalAmt NUMERIC;

	SELECT	@sCapitalAmt = SUM(ptc.Amt)
	FROM dbo.PitTranCapital ptc
	INNER JOIN dbo.PitTran pt ON pt.RowID=ptc.PitTranRID
	WHERE ptc.RecType='CAPITAL' 		
		AND  (pt.RowID=@pCustWinLossTranRID  )	
		AND ptc.RecStatus = 'A'


--SELECT * FROM @sRtn AS sr;
--   RETURN;

--;WITH ctePitTranCapital AS (
--	SELECT	ptc.PitTranRID,
--			ptc.UpdDT,
--			ptc.RowID, 
--			ptc.RecType,			
--			ptc.CrtTimestamp,		
--			ptc.Amt
--			FROM dbo.PitTranCapital ptc
--			INNER JOIN dbo.PitTran pt ON pt.RowID=ptc.PitTranRID AND pt.CheckOutDT<ptc.UpdDT
--			WHERE ptc.RecType='CAPITAL' 		
--		    AND  (pt.RowID=@pCustWinLossTranRID  )	
--			AND ptc.RecStatus = 'A'		
--	 ),
	 
;WITH ctepitranLeave AS(
			SELECT ROW_NUMBER() OVER( PARTITION BY ptc.PitTranRID ORDER BY ptc.UpdDT asc ) AS rownumber,
			ptc.UpdDT,
			ptc.PitTranRID,
			ptc.RowID, 
			ptc.RecType,	
			ptc.Amt,
			u.wCName AS UpdByCName			
			FROM dbo.PitTranCapital ptc
			INNER JOIN dbo.PitTran pt ON pt.RowID=ptc.PitTranRID AND pt.CheckOutDT<ptc.UpdDT
			   LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID =  ptc.UpdBy
			WHERE ptc.RecType='LEAVE' AND  (pt.RowID=@pCustWinLossTranRID  )	
			AND ptc.RecStatus = 'A'		
	 )
	 INSERT INTO @sRtn    
	 SELECT  a.wAgentCode_Old,
			 a.wCName,
			 --CONVERT(VARCHAR(20),
				-- (
				--	 CAST(
				--	 (ISNULL(cteptlorg.Amt,0)-(SUM(cteptc.Amt) ))/10000 AS NUMERIC(18,1)
				--	 ) )) + '-->'+
			 --CONVERT(VARCHAR(20),
				-- (CAST(
				--		( ISNULL(cteptl.Amt,0) -SUM(cteptc.Amt)) /10000 AS NUMERIC(18,1)
				--	)
				-- )
			 --) AS wWinLossAmt,
		     CONCAT(
				CAST(IIF(SUM(cteptlorg.Amt) IS NULL, 0, (SUM(cteptlorg.Amt) - @sCapitalAmt) /10000) AS NUMERIC(18,1)),
				'-->', 
				CAST((ISNULL(SUM(cteptlorg.Amt), 0) + ISNULL(cteptl.Amt,0) - @sCapitalAmt) /10000 AS NUMERIC(18,1))
			) AS wWinLossAmt,
			 cteptl.UpdDT AS wUpdDt,		
			 cteptl.UpdByCName	AS wUpdByCName		
		FROM dbo.PitTran pt
		INNER JOIN dbo.PitTranCapital ptc  ON ptc.PitTranRID=pt.RowID
		INNER JOIN ctepitranLEAVE cteptl ON cteptl.RowID=ptc.RowID
		LEFT JOIN  ctepitranLEAVE cteptlorg ON cteptlorg.rownumber<cteptl.rownumber
        --LEFT JOIN ctePitTranCapital cteptc ON ptc.PitTranRID=cteptc.PitTranRID AND cteptc.CrtTimestamp <= ptc.CrtTimestamp
		INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = pt.AgentCodeIn
		WHERE ptc.RecType ='LEAVE' AND cteptl.UpdDT > pt.CheckOutDT   AND  (pt.RowID=@pCustWinLossTranRID  )
		AND ptc.RecStatus = 'A'
		AND pt.RecStatus <>'D'		
		GROUP BY  cteptl.rownumber ,
				  a.wAgentCode_Old, 
				  a.wCName,		
		     	  cteptl.UpdDT,
				  cteptl.UpdByCName,
				  --cteptlorg.Amt,
				  cteptl.Amt
		ORDER BY cteptl.rownumber ASC
        
					
			
					
			
			/*
	
	;WITH cteWinLossSummary AS(
	 SELECT ROW_NUMBER() OVER(PARTITION BY  pt.RowID ORDER BY  ptr.UpdDt ASC) AS Rownum,
		 pt.RowID ,
		 a.wAgentCode_Old,
		 a.wCName,	  
		 ptr.WinLoss AS wWinLossAmt,		  
		 ptr.UpdDt AS wUpdDt,
		 u.wCName AS wUpdByCName,
		 ptrorg.WinLoss AS wWinLossAmtorg,	 
		 ptrorg.UpdDT AS  wUpdDtOrg
    FROM dbo.PitTran pt
	INNER JOIN dbo.PitTranRoll ptrorg ON ptrorg.PitTranRID=pt.RowID AND ptrorg.IsShiftSum='N' AND ptrorg.RecStatus='A'
	INNER JOIN dbo.PitTranRoll ptr ON ptr.PitTranRID=pt.RowID AND ptr.UpdDT>ptrorg.UpdDT 
    INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = pt.AgentCodeIn
    LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID =  pt.UpdBy
    WHERE (pt.RowID=@pCustWinLossTranRID OR @pCustWinLossTranRID=0 )
	AND  pt.CheckOutDT IS NOT NULL
	 )
	 INSERT INTO @sRtn     
		SELECT -- wlsy.RowID,
				wlsy.wAgentCode_Old,
				wlsy.wCName,
				CASE WHEN wlsy.Rownum=1 THEN
				CONVERT(VARCHAR(20), cast(wlsy.wWinLossAmtorg/10000 as numeric(18,1)))+'-->'+ CONVERT(VARCHAR(20),cast(wlsy.wWinLossAmt/10000 as numeric(18,1))) ELSE 
				CONVERT(VARCHAR(20), cast(wlsy_change.wWinLossAmt/10000 as numeric(18,1))) +'-->' + CONVERT(VARCHAR(20),cast(wlsy.wWinLossAmt/10000 as numeric(18,1)))
				END AS wWinLossAmt
				,wlsy.wUpdDt,wlsy.wUpdByCName
		FROM  cteWinLossSummary wlsy  
		left JOIN cteWinLossSummary wlsy_change ON  wlsy_change.RowID = wlsy.RowID AND wlsy_change.Rownum = wlsy.Rownum-1
		 WHERE wlsy.RowID=@pCustWinLossTranRID OR @pCustWinLossTranRID=0 
		  
		    */
		  SELECT * FROM @sRtn
END;







GO
