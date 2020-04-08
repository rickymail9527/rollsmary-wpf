SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerTranAgentLst_test]
    (	
		@pPokaiAppRID VARCHAR(36)='',
		@pPokerTranRID BIGINT=0,		
		@pTableRID  BIGINT=0,
		@pCompNo INT=0,
		@pCageCodeIn VARCHAR(14)='',
		@pShowLeavePlayer BIT=1, --true:show all場面數  false:只Show最後一條條場面數 
		@pShowReservePlayer BIT=0
    )
AS 
    BEGIN

	


	;WITH ctePokerTranAgentRoll AS (
		 SELECT ROW_NUMBER() OVER (PARTITION BY PokerAgentRollRID ORDER BY StartDT ) AS RowNum,
						RowID,
						PokerTranRID,
						PokerAgentRollRID,
						AgentCodeIn,
						ptar.SeatID,
						ptar.SeatType,
						ptar.StartDT,
						ptar.EndDT,
					    RecStatus		 
		  FROM  dbo.PokerTranAgentRoll ptar
	),ctePokerTranAgentRollV2 AS (
		 SELECT ROW_NUMBER() OVER (PARTITION BY ptar.PokerAgentRollRID ORDER BY ptar.StartDT DESC) AS RowNum,
						ptar.RowID,
						ptar.PokerTranRID,
						ptar.PokerAgentRollRID,
						ptar.AgentCodeIn,
						ptar.SeatID,
						ptar.SeatType,
						cteptar.StartDT,
						ptar.EndDT,
					    ptar. RecStatus		 
		  FROM  dbo.PokerTranAgentRoll ptar
		  LEFT JOIN ctePokerTranAgentRoll cteptar ON cteptar.PokerAgentRollRID = ptar.PokerAgentRollRID AND cteptar.RowNum=1 
	),	
	ctePokerTranCentrePending AS (
		SELECT pc.PokerAgentRollRID, SUM(pc.Amount) AS PendingAmount
		FROM dbo.PokerTran pt 
		INNER JOIN ctePokerTranAgentRollV2 ptar ON  pt.RowID=ptar.PokerTranRID	AND ptar.RowNum=1 
		INNER JOIN dbo.PokerAgentRoll pta ON ptar.PokerAgentRollRID = pta.RowID --AND pta.RecStatus = 'A'
		INNER JOIN dbo.PokerCentre AS pc ON pc.AgentCodeIn = pta.AgentCodeIn 	
		AND pc.PokerAgentRollRID = pta.RowID AND pc.RecStatus = 'A' AND pc.RecType = 'FUND_IN'
	    WHERE (pt.TableRID=@pTableRID OR ISNULL(@pTableRID,0)=0)
			 AND (pt.PokaiAppRID=@pPokaiAppRID  OR ISNULL(@pPokaiAppRID,'')='')
			 AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)
			 AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)				 
		GROUP BY pc.PokerAgentRollRID
	),cteSummary AS(
	--在場 PokerTran Active
    SELECT   ptar.RowID AS PokerTranAgentRollRID,	
	         par.RowID AS PokerAgentRollRID,
			 pt.TableRID,
			 pt.CompNo,
			 pt.CageCodeIn,
			 mt.wRoomCName AS RoomCName,
			 mt.wRoomEName AS RoomEName,
			 mt.wTableCName AS TableCName,
			 mt.wTableEName AS TableEName,				
			 ptar.PokerTranRID,
			 pt.PokaiAppRID,
			 par.AgentCodeIn,
			 ptar.SeatID,
			 ptar.SeatType,		
			 ma.wAgentCode_Display AS AgentCode_Display ,
			 ma.wCName AS Agent_CName,
			 ma.wNickName AS Agent_NickName,
			 mae.wPokerNickName AS PokerNickName,	
			 par.AuthAgentCodeIn AS AuthAgentCodeIn,
			 authma.wAgentCode_Display AS AuthAgentCode_Display ,
			 authma.wCName AS  AuthAgent_CName,
			 authma.wNickName AS  AuthAgent_NickName,
			 par.CapitalAmt,
			 ISNULL(ptar.ChipAmt,0) AS ChipAmt,
			 CASE WHEN ptar2.RowID IS NOT NULL then cptcp.PendingAmount ELSE NULL END AS PendingAmount,
			 ISNULL(ptar.TableChipAmt,0) AS TableChipAmt,
			 ISNULL(ptar.WinLossAmt,0)  AS WinLossAmt,
			 par.SysRemark,
			 par.SMSRemark,
			 ptar.StartDT ,
			 ptar.EndDT ,
			 ptar.RecStatus AS PokerTranAgentRollStatus,
			 --CASE WHEN ptar.RecStatus='A' THEN 'ACTIVE' ELSE 'TERM' END AS RecStage,
			 par.RecStage,
			 par.UpdBy,
			 mu.wCName AS UpdByCName,
			 par.UpdDT,
			 par.CompCommRate,
			 par.AgentCommRate,
			 par.IsOwner,
			 par.CrtTimestamp,
			 par.CrtBy,
			 par.HasSendSMS,
			 par.CurrCode,
			 par.ChipCode,
			 par.FxRate,
			 par.RollingCentreBatchGuid,
			 par.RollingCentreRefNo,
			 mu2.wCName AS CrtByCName,
			 ma.wAccountType AS AccountType,
			 'N' AS isReservePlayer,
			 0 AS PokerReserveRID
	 FROM PokerTran pt
	 LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID=pt.TableRID
     INNER JOIN dbo.PokerTranAgentRoll ptar ON  pt.RowID=ptar.PokerTranRID	
	 INNER JOIN dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID = par.RowID  --AND par.RecStatus ='A'
	-- INNER JOIN ctePokerTranAgentRollV2 ptar2 ON ptar2.PokerAgentRollRID = ptar.PokerAgentRollRID AND ptar.RowNum=1
	 LEFT JOIN ctePokerTranCentrePending cptcp ON par.RowID = cptcp.PokerAgentRollRID
	 --LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pt.CompNo
	 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn
	 LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn=ma.wAgentCodeIn
	 LEFT JOIN RollsMary.dbo.mAgent authma ON authma.wAgentCodeIn=par.AuthAgentCodeIn
	 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=par.UpdBy
	 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
	 LEFT JOIN ctePokerTranAgentRollV2 ptar2 ON ptar2.RowID=ptar.RowID AND ptar2.RowNum=1 --AND ptar.RecStatus='A'
	 WHERE ((pt.TableRID=@pTableRID  AND pt.RecStage='OPEN' AND pt.RecStatus='A') OR ISNULL(@pTableRID,0)=0 )
			AND (pt.PokaiAppRID=@pPokaiAppRID  OR (ISNULL(@pPokaiAppRID,'')='' AND pt.RecStage='OPEN' AND pt.RecStatus='A'))
			AND (pt.RowID=@pPokerTranRID OR (ISNULL(@pPokerTranRID,0)=0 AND pt.RecStage='OPEN' AND pt.RecStatus='A'))		
		    AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)
			AND (pt.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
			AND (ptar2.RowID IS NOT NULL OR @pShowLeavePlayer=1)
			AND ptar.RecStatus<>'S'
			--AND (par.RecStage !='TERM'  AND par.RecStatus='A' OR @pShowLeavePlayer=1 )
	UNION ALL
	-- 沒有入過枱 但在場
    SELECT   ptar.RowID AS PokerTranAgentRollRID,	
	         par.RowID AS PokerAgentRollRID,
			 0 AS TableRID,
			 pt.CompNo,
			 pt.CageCodeIn,
			'' AS RoomCName,
			 '' AS RoomEName,
			 '' AS TableCName,
			 '' AS TableEName,				
			 0 AS PokerTranRID,
			 '' AS PokaiAppRID,
			 par.AgentCodeIn,
			 ptar.SeatID,
			 ptar.SeatType,		
			 ma.wAgentCode_Display AS AgentCode_Display ,
			 ma.wCName AS Agent_CName,
			 ma.wNickName AS Agent_NickName,
			 mae.wPokerNickName AS PokerNickName,	
			 par.AuthAgentCodeIn AS AuthAgentCodeIn,
			 authma.wAgentCode_Display AS AuthAgentCode_Display ,
			 authma.wCName AS  AuthAgent_CName,
			 authma.wNickName AS  AuthAgent_NickName,
			 par.CapitalAmt,
			 ISNULL(ptar.ChipAmt,0) AS ChipAmt,
			 cptcp.PendingAmount,
			 ISNULL(ptar.TableChipAmt,0) AS TableChipAmt,
			 ISNULL(ptar.WinLossAmt,0)  AS WinLossAmt,
			 par.SysRemark,
			 par.SMSRemark,
			 ptar.StartDT ,
			 ptar.EndDT ,
			 ptar.RecStatus AS PokerTranAgentRollStatus,
			 'ACTIVE' AS RecStage,
			 par.UpdBy,
			 mu.wCName AS UpdByCName,
			 par.UpdDT,
			 par.CompCommRate,
			 par.AgentCommRate,
			 par.IsOwner,
			 par.CrtTimestamp,
			 par.CrtBy,
			 par.HasSendSMS,
			 par.CurrCode,
			 par.ChipCode,
			 par.FxRate,
			 par.RollingCentreBatchGuid,
			 par.RollingCentreRefNo,
			 mu2.wCName AS CrtByCName,
			 ma.wAccountType AS AccountType,
			 'N' AS isReservePlayer,
			 0 AS PokerReserveRID
	 FROM  PokerAgentRoll par
	 LEFT JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerAgentRollRID=par.RowID 
	 LEFT JOIN dbo.PokerTran pt ON ptar.PokerTranRID=pt.RowID
	 --	 INNER JOIN ctePokerTranAgentRollV2 ptar2 ON ptar2.PokerAgentRollRID = ptar.PokerAgentRollRID AND ptar.RowNum=1
	 LEFT JOIN ctePokerTranCentrePending cptcp ON par.RowID = cptcp.PokerAgentRollRID
	 --LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pt.CompNo
	 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn
	 LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn=ma.wAgentCodeIn
	 LEFT JOIN RollsMary.dbo.mAgent authma ON authma.wAgentCodeIn=par.AuthAgentCodeIn
	 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=par.UpdBy
	 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
	 WHERE ((pt.TableRID=@pTableRID  AND pt.RecStage='OPEN' AND pt.RecStatus='A') OR ISNULL(@pTableRID,0)=0 )
			AND (pt.PokaiAppRID=@pPokaiAppRID  OR ISNULL(@pPokaiAppRID,'')='')
			AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)		
		    And ((par.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)
			AND (par.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
			AND ptar.PokerAgentRollRID IS NULL 
			AND par.RecStage !='TERM' AND par.RecStatus='A'	
	UNION ALL
	
	/* 

	--曾經在枱 沒有離場 但PokerTran完結
	SELECT   ptar.RowID AS PokerTranAgentRollRID,	
	         par.RowID AS PokerAgentRollRID,
			 pt.TableRID,
			 pt.CompNo,
			 pt.CageCodeIn,
			 mt.wRoomCName AS RoomCName,
			 mt.wRoomEName AS RoomEName,
			 mt.wTableCName AS TableCName,
			 mt.wTableEName AS TableEName,				
			 ptar.PokerTranRID,
			 pt.PokaiAppRID,
			 par.AgentCodeIn,
			 ptar.SeatID,
			 ptar.SeatType,		
			 ma.wAgentCode_Display AS AgentCode_Display ,
			 ma.wCName AS Agent_CName,
			 ma.wNickName AS Agent_NickName,
			 mae.wPokerNickName AS PokerNickName,	
			 par.AuthAgentCodeIn AS AuthAgentCodeIn,
			 authma.wAgentCode_Display AS AuthAgentCode_Display ,
			 authma.wCName AS  AuthAgent_CName,
			 authma.wNickName AS  AuthAgent_NickName,
			 par.CapitalAmt,
			 ISNULL(ptar2.ChipAmt,0) AS ChipAmt,
			 cptcp.PendingAmount,
			 ISNULL(ptar2.TableChipAmt,0) AS TableChipAmt,
			 ISNULL(ptar2.WinLossAmt,0)  AS WinLossAmt,
			 par.SysRemark,
			 par.SMSRemark,
			 ptar.StartDT AS StartDT ,
			 ptar.EndDT ,
			 ptar.RecStatus AS PokerTranAgentRollStatus,
			 'ACTIVE' AS RecStage,
			 par.UpdBy,
			 mu.wCName AS UpdByCName,
			 par.UpdDT,
			 par.CompCommRate,
			 par.AgentCommRate,
			 par.IsOwner,
			 par.CrtTimestamp,
			 par.CrtBy,
			 par.HasSendSMS,
			 par.CurrCode,
			 par.ChipCode,
			 par.FxRate,
			 par.RollingCentreBatchGuid,
			 par.RollingCentreRefNo,
			 mu2.wCName AS CrtByCName,
			 ma.wAccountType AS AccountType,
			 'N' AS isReservePlayer,
			 0 AS PokerReserveRID
	 FROM PokerTran pt
	 LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID=pt.TableRID
	 INNER JOIN ctePokerTranAgentRollV2 ptar ON ptar.PokerTranRID = pt.RowID AND ptar.RowNum=1 --AND ptar.RecStatus ='A'
	 INNER JOIN dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID = par.RowID  --AND par.RecStatus ='A'
	-- INNER JOIN ctePokerTranAgentRollV2 ptar2 ON ptar2.PokerAgentRollRID = ptar.PokerAgentRollRID AND ptar.RowNum=1
	 LEFT JOIN ctePokerTranCentrePending cptcp ON par.RowID = cptcp.PokerAgentRollRID
	 --LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pt.CompNo
	 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn
	 LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn=ma.wAgentCodeIn
	 LEFT JOIN RollsMary.dbo.mAgent authma ON authma.wAgentCodeIn=par.AuthAgentCodeIn
	 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=par.UpdBy
	 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
	 LEFT JOIN dbo.PokerTranAgentRoll ptar2 ON ptar2.RowID=ptar.RowID
	 WHERE ((pt.TableRID=@pTableRID   OR ISNULL(@pTableRID,0)=0 ))
			AND ((pt.PokaiAppRID=@pPokaiAppRID  OR (ISNULL(@pPokaiAppRID,'')='' ))
			AND (pt.RowID=@pPokerTranRID OR (ISNULL(@pPokerTranRID,0)=0))	
		    AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0))
			AND (pt.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
			--AND (par.RecStage !='TERM' AND par.RecStatus='A' OR @pShowLeavePlayer=1)
			AND pt.RecStage='FINISHED' 
			AND ptar2.RecStatus<>'S'
	UNION ALL
		
	*/
	--- Reserve Player Lst
    SELECT   0 AS PokerTranAgentRollRID,	
	         ISNULL(pr.PokerAgentRollRID,0) AS PokerAgentRollRID,
			 pt.TableRID,
			 pt.CompNo,
			 pt.CageCodeIn,
			 mt.wRoomCName AS RoomCName,
			 mt.wRoomEName AS RoomEName,
			 mt.wTableCName AS TableCName,
			 mt.wTableEName AS TableEName,				
			 pt.RowID AS PokerTranRID,
			 pt.PokaiAppRID,
			 pr.AgentCodeIn,
			 0 AS SeatID,
			 '' AS SeatType,		
			 ma.wAgentCode_Display AS AgentCode_Display ,
			 ma.wCName AS Agent_CName,
			 ma.wNickName AS Agent_NickName,
			 mae.wPokerNickName AS PokerNickName,	
			 par.AuthAgentCodeIn AS AuthAgentCodeIn,
			 authma.wAgentCode_Display AS AuthAgentCode_Display ,
			 authma.wCName AS  AuthAgent_CName,
			 authma.wNickName AS  AuthAgent_NickName,
			 par.CapitalAmt,
			 par.ChipAmt,
			 cptcp.PendingAmount,
			 par.TableChipAmt,
			 par.WinLossAmt,
			 par.SysRemark,
			 par.SMSRemark,
			 ptar.StartDT AS StartDT ,
			 NULL AS EndDT ,
			 ptar.RecStatus AS PokerTranAgentRollStatus,
			 pr.RecStage AS RecStage,
			 par.UpdBy,
			 mu.wCName AS UpdByCName,
			 par.UpdDT,
			 par.CompCommRate,
			 par.AgentCommRate,
			 ISNULL(par.IsOwner,'N'),
			 par.CrtTimestamp,
			 par.CrtBy,
			 par.HasSendSMS,
			 par.CurrCode,
			 par.ChipCode,
			 par.FxRate,
			 par.RollingCentreBatchGuid,
			 par.RollingCentreRefNo,
			 mu2.wCName AS CrtByCName,
			 ma.wAccountType AS AccountType,
			 'Y' AS isReservePlayer,
			 pr.RowID AS PokerReserveRID
	FROM PokerReserve pr
	LEFT JOIN ctePokerTranAgentRollV2 ptar ON ptar.PokerTranRID = pr.RowID  AND ptar.RowNum=1 --AND ptar.RecStatus ='A'
	LEFT JOIN ctePokerTranCentrePending cptcp ON pr.RowID = cptcp.PokerAgentRollRID
	LEFT JOIN dbo.PokerTran pt ON pt.RowID = pr.PokerTranRID
	LEFT JOIN dbo.PokerAgentRoll par ON par.RowID=pr.PokerAgentRollRID
	LEFT JOIN RollsMary.dbo.mCompany mc ON pr.CompNo = mc.wCompNo
	LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID=pt.TableRID
	LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pr.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn=ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent authma ON authma.wAgentCodeIn=par.AuthAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = par.UpdBy
	LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
	 WHERE (pt.TableRID=@pTableRID   OR ISNULL(@pTableRID,0)=0 )
			AND (pt.PokaiAppRID=@pPokaiAppRID  OR (ISNULL(@pPokaiAppRID,'')='' ))
			AND (pt.RowID=@pPokerTranRID OR (ISNULL(@pPokerTranRID,0)=0 ))	
		    AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)
			AND (pt.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
			AND @pShowReservePlayer=1 AND pr.RecStatus='A'	
	)
	SELECT * FROM cteSummary ctes	
	WHERE @pShowLeavePlayer=1 OR ISNULL(ctes.PokerTranAgentRollStatus,'A')<>'T'		
	ORDER BY (CASE  WHEN ctes.isReservePlayer='Y' THEN 5
					WHEN ctes.RecStage='TERM' AND   ctes.PokerTranAgentRollStatus = 'T' THEN 4	
					WHEN ctes.RecStage='ACTIVE' AND   ctes.PokerTranAgentRollStatus = 'T' THEN 3
					WHEN   ctes.PokerTranAgentRollStatus = 'A' THEN 2			
					WHEN ISNULL(ctes.PokerTranAgentRollStatus,'A') = 'A' THEN 1 	
				  ELSE 6 END) ,ctes.StartDT ASC




    END;
			









GO
