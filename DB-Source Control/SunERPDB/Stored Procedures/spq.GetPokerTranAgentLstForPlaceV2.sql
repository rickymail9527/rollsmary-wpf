SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE PROCEDURE [spq].[GetPokerTranAgentLstForPlaceV2]
    (	
		@pPokerTranRID BIGINT=0,		
		@pTableRID  BIGINT=0,
		@pCompNo INT=0,
		@pCageCodeIn VARCHAR(14)='',
		@pPokerDate DATE
     )
AS 
    BEGIN

	
				;WITH ctePokerTranAgentRoll AS (
					 SELECT ROW_NUMBER() OVER (PARTITION BY ptar.PokerAgentRollRID ORDER BY ptar.StartDT DESC) AS RowNum,
									ptar.RowID,
									ptar.PokerTranRID,
									ptar.PokerAgentRollRID,
									ptar.AgentCodeIn,
									ptar.SeatID,
									ptar.SeatType,
									ptar.StartDT,
									ptar.EndDT,
									ptar. RecStatus		 
					  FROM  dbo.PokerTranAgentRoll ptar	
					 WHERE ptar.RecStatus<>'S'
				),	
				ctePokerTranCentrePending AS (
					SELECT pc.PokerAgentRollRID, SUM(pc.Amount) AS PendingAmount
					FROM dbo.PokerTran pt 
					INNER JOIN ctePokerTranAgentRoll ptar ON  pt.RowID=ptar.PokerTranRID	AND ptar.RowNum=1 
					INNER JOIN dbo.PokerAgentRoll pta ON ptar.PokerAgentRollRID = pta.RowID --AND pta.RecStatus = 'A'
					INNER JOIN dbo.PokerCentre AS pc ON pc.AgentCodeIn = pta.AgentCodeIn 	
					AND pc.PokerAgentRollRID = pta.RowID AND pc.RecStatus = 'A' AND pc.RecType = 'FUND_IN'
					WHERE (pt.TableRID=@pTableRID OR ISNULL(@pTableRID,0)=0)
						 AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)
						 AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)	
					GROUP BY pc.PokerAgentRollRID
				),cteAgentBal AS ( 
					SELECT   mab.wAgentCodeIn ,
							 mab.wCurrCode ,
							 SUM(mab.wStoreCashChip) AS wStoreCashChip ,
							 SUM(mab.wMthInterestAmt) AS wMthInterestAmt
					FROM     RollsMary.dbo.mAgentBal AS mab
					INNER JOIN RollsMary.dbo.mCompany AS mc ON mab.wCompNo = mc.wCompNo
				   GROUP BY mab.wAgentCodeIn ,
							mab.wCurrCode
                  ),cteSummary AS(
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
						ISNULL(pa.PokerNickName,'') AS PokerNickName,	
						 par.AuthAgentCodeIn AS AuthAgentCodeIn,
						 authma.wAgentCode_Display AS AuthAgentCode_Display ,
						 authma.wCName AS  AuthAgent_CName,
						 authma.wNickName AS  AuthAgent_NickName,
						 par.CapitalAmt,
						 ISNULL(ptar.ChipAmt,0) AS ChipAmt,
						 CASE WHEN ptar2.RowID IS NOT NULL THEN cptcp.PendingAmount ELSE NULL END AS PendingAmount,
						 ISNULL(ptar.TableChipAmt,0) AS TableChipAmt,
						 ISNULL(ptar.WinLossAmt,0)  AS WinLossAmt,
						 par.SysRemark,
						 par.SMSRemark,
						 ptar.StartDT ,
						 ptar.EndDT,
						 ISNULL(ptar.RecStatus,'') AS PokerTranAgentRollStatus,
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
						 0 AS PokerReserveRID,
						(CASE WHEN mi1.RowID IS NOT NULL THEN 'Y' ELSE 'N' END ) AS IsHighly_Valued,
					     ISNULL(cab.wMthInterestAmt, 0) AS MthInterestAmt ,
					     ISNULL(cab.wStoreCashChip, 0) AS StoreCashChip ,
					     ( SELECT    ai.wAgentIdentity
                           FROM      RollsMary.dbo.fnGetAgentIdentity(par.AgentCodeIn) ai
                         ) AS AgentIdentity,
					     ma.wCreateDate AS CreateDate,
					     CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END AS MarketLevelType,
						  erc.RowID AS MDContactsRefRID,
					      'PokerAgentRoll' AS MDContactsRefTable,
						  mdcn.wOnSiteContactBy	AS MDOnSiteContactBy,
						  mdcn.wFollowBy AS MDFollowBy 

				 FROM PokerTran pt
				 LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID=pt.TableRID
				 INNER JOIN dbo.PokerTranAgentRoll ptar ON  pt.RowID=ptar.PokerTranRID	
				 INNER JOIN dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID = par.RowID  --AND par.RecStatus ='A'
				-- INNER JOIN ctePokerTranAgentRollV2 ptar2 ON ptar2.PokerAgentRollRID = ptar.PokerAgentRollRID AND ptar.RowNum=1
				 LEFT JOIN ctePokerTranCentrePending cptcp ON par.RowID = cptcp.PokerAgentRollRID
				 --LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pt.CompNo
				 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn
				 LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=ma.wAgentCodeIn
				 LEFT JOIN RollsMary.dbo.mAgent authma ON authma.wAgentCodeIn=par.AuthAgentCodeIn
				 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=par.UpdBy
				 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
				 LEFT JOIN ctePokerTranAgentRoll ptar2 ON ptar2.RowID=ptar.RowID AND ptar2.RowNum=1 --AND ptar.RecStatus='A'
				  LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi1 ON par.AgentCodeIn = mi1.wAgentCodeIn AND mi1.wType = 'HIGHLY_VALUED' AND mi1.wValue = 'Y'
			      LEFT JOIN cteAgentBal AS cab ON cab.wAgentCodeIn = par.AgentCodeIn AND cab.wCurrCode = par.CurrCode
			      LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi ON par.AgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
				  LEFT JOIN RollsMary.dbo.eRollingCentre AS erc ON par.RollingCentreRefNo = erc.wRefNo AND par.RollingCentreRefNo<>'' 
				 LEFT JOIN RollsMary.dbo.eMDContactNotes AS mdcn ON mdcn.wRefRID = erc.RowID
				 WHERE ((pt.TableRID=@pTableRID  ) OR ISNULL(@pTableRID,0)=0 )
						--AND (pt.RowID=@pPokerTranRID OR (ISNULL(@pPokerTranRID,0)=0 ))		
						AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)
						AND (pt.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
						AND (ptar2.RowID IS NOT NULL)
						AND( ptar.RecStatus<>'S')
						AND (@pPokerDate IS NULL OR pt.PokerDate = @pPokerDate)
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
						 ISNULL(pa.PokerNickName,'') AS PokerNickName,	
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
						 ISNULL(ptar.RecStatus,'N') AS PokerTranAgentRollStatus,
						 ISNULL(par.RecStage, 'ACTIVE') AS RecStage,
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
						 0 AS PokerReserveRID,
						 (CASE WHEN mi1.RowID IS NOT NULL THEN 'Y' ELSE 'N' END ) AS IsHighly_Valued,
					     ISNULL(cab.wMthInterestAmt, 0) AS MthInterestAmt ,
					     ISNULL(cab.wStoreCashChip, 0) AS StoreCashChip ,
					     ( SELECT    ai.wAgentIdentity
                           FROM      RollsMary.dbo.fnGetAgentIdentity(par.AgentCodeIn) ai
                         ) AS AgentIdentity,
					     ma.wCreateDate AS CreateDate,
					     CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END AS MarketLevelType,
						 erc.RowID AS MDContactsRefRID,
					     'PokerAgentRoll' AS MDContactsRefTable,
						  mdcn.wOnSiteContactBy	AS MDOnSiteContactBy,
						  mdcn.wFollowBy AS MDFollowBy   
				 FROM  PokerAgentRoll par
				 LEFT JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerAgentRollRID=par.RowID 
				 LEFT JOIN dbo.PokerTran pt ON ptar.PokerTranRID=pt.RowID
				 --	 INNER JOIN ctePokerTranAgentRollV2 ptar2 ON ptar2.PokerAgentRollRID = ptar.PokerAgentRollRID AND ptar.RowNum=1
				 LEFT JOIN ctePokerTranCentrePending cptcp ON par.RowID = cptcp.PokerAgentRollRID
				 --LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pt.CompNo
				 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn
				 LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=ma.wAgentCodeIn
				 LEFT JOIN RollsMary.dbo.mAgent authma ON authma.wAgentCodeIn=par.AuthAgentCodeIn
				 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=par.UpdBy
				 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
				 LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi1 ON par.AgentCodeIn = mi1.wAgentCodeIn AND mi1.wType = 'HIGHLY_VALUED' AND mi1.wValue = 'Y'
			     LEFT JOIN cteAgentBal AS cab ON cab.wAgentCodeIn = par.AgentCodeIn AND cab.wCurrCode = par.CurrCode
			     LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi ON par.AgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
				 LEFT JOIN RollsMary.dbo.eRollingCentre AS erc ON par.RollingCentreRefNo = erc.wRefNo AND par.RollingCentreRefNo<>''
				 LEFT JOIN RollsMary.dbo.eMDContactNotes AS mdcn ON mdcn.wRefRID = erc.RowID 
				 WHERE ((pt.TableRID=@pTableRID  AND pt.RecStage='OPEN' AND pt.RecStatus='A') OR ISNULL(@pTableRID,0)=0 )
						AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)		
						AND ((par.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)
						AND (par.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
						AND ptar.PokerAgentRollRID IS NULL 
						AND par.RecStage !='TERM' AND par.RecStatus='A'
						AND (@pPokerDate IS NULL OR pt.PokerDate = @pPokerDate)
				)
			
				SELECT ctes.PokerTranAgentRollRID,
                       ctes.PokerAgentRollRID,
                       ctes.TableRID,
                       ctes.CompNo,
                       ctes.CageCodeIn,
                       ctes.RoomCName,
                       ctes.RoomEName,
                       ctes.TableCName,
                       ctes.TableEName,
                       ctes.PokerTranRID,
                       ctes.PokaiAppRID,
                       ctes.AgentCodeIn,
                       ctes.SeatID,
                       ctes.SeatType,
                       ctes.AgentCode_Display,
                       ctes.Agent_CName,
                       ctes.Agent_NickName,
                       ctes.PokerNickName,
                       ctes.AuthAgentCodeIn,
                       ctes.AuthAgentCode_Display,
                       ctes.AuthAgent_CName,
                       ctes.AuthAgent_NickName,
                       ctes.CapitalAmt,
                       ctes.ChipAmt,
                       ctes.PendingAmount,
                       ctes.TableChipAmt,
                       ctes.WinLossAmt,
                       ctes.SysRemark,
                       ctes.SMSRemark,
                       ctes.StartDT,
                       ctes.EndDT,
                       ctes.PokerTranAgentRollStatus,
                       ctes.RecStage,
                       ctes.UpdBy,
                       ctes.UpdByCName,
                       ctes.UpdDT,
                       ctes.CompCommRate,
                       ctes.AgentCommRate,
                       ctes.IsOwner,
                       ctes.CrtTimestamp,
                       ctes.CrtBy,
                       ctes.HasSendSMS,
                       ctes.CurrCode,
                       ctes.ChipCode,
                       ctes.FxRate,
                       ctes.RollingCentreBatchGuid,
                       ctes.RollingCentreRefNo,
                       ctes.CrtByCName,
                       ctes.AccountType,
                       ctes.isReservePlayer,
                       ctes.PokerReserveRID,
                       ctes.IsHighly_Valued,
                       ctes.MthInterestAmt,
                       ctes.StoreCashChip,
                       ctes.AgentIdentity,
                       ctes.CreateDate,
                       ctes.MarketLevelType,
					   ctes.MDContactsRefRID,
					   ctes.MDContactsRefTable,
					   ctes.MDOnSiteContactBy,
					   ctes.MDFollowBy

					   FROM cteSummary ctes	
		
				ORDER BY (CASE  WHEN ctes.isReservePlayer='Y' THEN 6
								WHEN ctes.PokerTranAgentRollStatus = 'S' THEN 5
								WHEN ctes.RecStage='TERM' AND   ctes.PokerTranAgentRollStatus = 'T' THEN 4	
								WHEN ctes.RecStage='ACTIVE' AND   ctes.PokerTranAgentRollStatus = 'T' THEN 3
								WHEN   ctes.PokerTranAgentRollStatus = 'A' THEN 2			
								WHEN  ctes.PokerTranAgentRollStatus = 'N' THEN 1 	
							  ELSE 7 END) ,ctes.StartDT ASC
    END;
			

















GO
