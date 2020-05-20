SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetPokerTranAgentLst]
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

	DECLARE @rtn TABLE(		
		PokerTranAgentRollRID BIGINT,
		PokerAgentRollRID BIGINT,
		TableRID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		RoomCName NVARCHAR(50),
		RoomEName NVARCHAR(50),
		TableCName NVARCHAR(30),
		TableEName NVARCHAR(40),
		PokerTranRID BIGINT,
		PokaiAppRID VARCHAR(36),
		AgentCodeIn VARCHAR(14),
		SeatID INT,
		SeatType varchar(5),
		AgentCode_Display NVARCHAR(30),
		Agent_CName NVARCHAR(50),
		Agent_NickName NVARCHAR(40),
		PokerNickName NVARCHAR(50),
		AuthAgentCodeIn VARCHAR(14),
		AuthAgentCode_Display NVARCHAR(30) ,
		AuthAgent_CName NVARCHAR(50),
		AuthAgent_NickName NVARCHAR(40),
	    CapitalAmt NUMERIC(18,4),
		ChipAmt  NUMERIC(18,4),
	    PendingAmount  NUMERIC(18,4),
		TableChipAmt NUMERIC(18,4),
	    WinLossAmt  NUMERIC(18,4),
	    SysRemark NVARCHAR(200),
		SMSRemark NVARCHAR(200),
		StartDT DATETIME2(7),
		EndDT  DATETIME2(7),
		PokerTranAgentRollStatus CHAR(1),				
		RecStage varchar(10),
		UpdBy bigint,
		UpdByCName NVARCHAR(30),
		UpdDT DATETIME2(7),
		CompCommRate  NUMERIC(18,4),
		AgentCommRate NUMERIC(18,4),
	    IsOwner CHAR(1),
		CrtTimestamp DATETIME2(7),
		CrtBy bigint,
		HasSendSMS CHAR(1),
		CurrCode VARCHAR(3),
		ChipCode VARCHAR(10),
		FxRate NUMERIC(12,6),
		RollingCentreBatchGuid  VARCHAR(30),
		RollingCentreRefNo  VARCHAR(30),
		CrtByCName NVARCHAR(30),
		AccountType VARCHAR(10),
		isReservePlayer CHAR(1),
		PokerReserveRID	 BIGINT,
		IsHighly_Valued VARCHAR(1),
		MthInterestAmt NUMERIC(18,6),
		StoreCashChip NUMERIC(18,6),
		AgentIdentity VARCHAR(20),
		CreateDate DATETIME2(7),
		MarketLevelType VARCHAR(10),
		MDContactsRefRID BIGINT,
		MDContactsRefTable VARCHAR(50),
		MDOnSiteContactBy BIGINT,
		MDFollowBy BIGINT,
		CardCode NVARCHAR(5),
		PlayType VARCHAR(10),
		CustType VARCHAR(10),
		CustRid BIGINT,
		CustCName NVARCHAR(50),
		CustNickName NVARCHAR(50),
		CustPhoto VARCHAR(50),
		PokerCentreRID  BIGINT,
		Tel  NVARCHAR(50)
	)
	
	IF @pShowLeavePlayer=1 BEGIN
		--for adminsite  rollsmary
		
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
								ptar. RecStatus,
					            ptar.PlayType,
					            ptar.CustType,
					            ptar.CustRid,
					            ptar.CustCName,
					            ptar.CustNickName 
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
					 AND (pt.PokaiAppRID=@pPokaiAppRID  OR ISNULL(@pPokaiAppRID,'')='')
					 AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)
					 AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)	
				GROUP BY pc.PokerAgentRollRID
			),
			cteAgentBal AS ( 
			    SELECT   mab.wAgentCodeIn ,
                         mab.wCurrCode ,
                         SUM(mab.wStoreCashChip) AS wStoreCashChip ,
                         SUM(mab.wMthInterestAmt) AS wMthInterestAmt
                FROM     RollsMary.dbo.mAgentBal AS mab
                                INNER JOIN RollsMary.dbo.mCompany AS mc ON mab.wCompNo = mc.wCompNo
               GROUP BY mab.wAgentCodeIn ,
                        mab.wCurrCode
             ),
			cteResult AS(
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
					 ISNULL(ma.wCName,'') + IIF(ISNULL(pa.PokerNickName,'') <> '','('+pa.PokerNickName + ')','') AS Agent_CName,
					 ma.wNickName AS Agent_NickName,
					 ISNULL(pa.PokerNickName,'') AS PokerNickName,	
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
					 mdcn.wOnSiteContactBy AS MDOnSiteContactBy,
					 mdcn.wFollowBy AS MDFollowBy,
					 par.CardCode,
					 ptar.PlayType,
					 ptar.CustType,
					 ptar.CustRid,
					 ptar.CustCName,
					 ptar.CustNickName,
					 pa.ProfilePic AS CustPhoto,					
					 0 AS PokerCentreRID,
					 pa.Tel 
			 FROM dbo.PokerTran pt	
			 INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID=pt.RowID	
			 INNER JOIN dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID = par.RowID  
			 LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=pt.CompNo
			 LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn
			 LEFT JOIN ctePokerTranCentrePending cptcp ON par.RowID = cptcp.PokerAgentRollRID	
			 LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=par.AgentCodeIn OR( CAST(pa.RowID AS VARCHAR(14)) = par.AgentCodeIn AND pa.AgentCodeIn='')
			 LEFT JOIN RollsMary.dbo.mAgent authma ON authma.wAgentCodeIn=par.AuthAgentCodeIn
			 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=par.UpdBy
			 LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
			 LEFT JOIN ctePokerTranAgentRoll ptar2 ON ptar2.RowID=ptar.RowID AND ptar2.RowNum=1 --AND ptar.RecStatus='A'
			 LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID=pt.TableRID
			 LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi1 ON par.AgentCodeIn = mi1.wAgentCodeIn AND mi1.wType = 'HIGHLY_VALUED' AND mi1.wValue = 'Y'
			 LEFT JOIN cteAgentBal AS cab ON cab.wAgentCodeIn = par.AgentCodeIn AND cab.wCurrCode = par.CurrCode
			 LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi ON par.AgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
			 LEFT JOIN RollsMary.dbo.eRollingCentre AS erc ON par.RollingCentreRefNo = erc.wRefNo AND par.RollingCentreRefNo<>''
			 LEFT JOIN RollsMary.dbo.eMDContactNotes AS mdcn ON mdcn.wRefRID = erc.RowID 
			  WHERE ((pt.TableRID=@pTableRID  AND pt.RecStage='OPEN' AND pt.RecStatus='A') OR ISNULL(@pTableRID,0)=0 )
					AND (pt.PokaiAppRID=@pPokaiAppRID  OR (ISNULL(@pPokaiAppRID,'')='' ))
					AND (pt.RowID=@pPokerTranRID OR (ISNULL(@pPokerTranRID,0)=0 ))		
					AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)
					AND (pt.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
					AND (ptar2.RowID IS NOT NULL OR @pShowLeavePlayer=1)
					AND( ptar.RecStatus<>'S' or @pShowLeavePlayer=1)
			UNION all		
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
					 ISNULL(ma.wCName,'') + IIF(ISNULL(pa.PokerNickName,'') <> '','('+pa.PokerNickName + ')','') AS Agent_CName,
					 ma.wNickName AS Agent_NickName,
					ISNULL(pa.PokerNickName,'') AS PokerNickName,	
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
					 pr.RowID AS PokerReserveRID,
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
					 mdcn.wOnSiteContactBy AS MDOnSiteContactBy,
					 mdcn.wFollowBy AS MDFollowBy,
					 par.CardCode,
					 ptar.PlayType,
					 ptar.CustType,
					 ptar.CustRid,
					 pr.CustName AS CustCName,
					 pr.CustNickName AS CustNickName,
				     CASE WHEN pr.CustNickName=pa.PokerNickName THEN pa.ProfilePic ELSE pr.CustPhoto END AS CustPhoto,				
					 pr.PokerCentreRID,
					 pa.Tel
			FROM PokerReserve pr
			LEFT JOIN ctePokerTranCentrePending cptcp ON pr.RowID = cptcp.PokerAgentRollRID
			LEFT JOIN dbo.PokerTran pt ON pt.RowID = pr.PokerTranRID
			LEFT JOIN dbo.PokerAgentRoll par ON par.RowID=pr.PokerAgentRollRID
			LEFT JOIN ctePokerTranAgentRoll ptar ON ptar.PokerAgentRollRID = par.RowID  AND ptar.RowNum=1 --AND ptar.RecStatus ='A'	
			LEFT JOIN RollsMary.dbo.mCompany mc ON pr.CompNo = mc.wCompNo
			LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID=pt.TableRID
			LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pr.AgentCodeIn
		    LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=pr.AgentCodeIn OR( CAST(pa.RowID AS VARCHAR(14)) = pr.AgentCodeIn AND pa.AgentCodeIn='')
			LEFT JOIN RollsMary.dbo.mAgent authma ON authma.wAgentCodeIn=par.AuthAgentCodeIn
			LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = par.UpdBy
			LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID=par.CrtBy
			LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi1 ON par.AgentCodeIn = mi1.wAgentCodeIn AND mi1.wType = 'HIGHLY_VALUED' AND mi1.wValue = 'Y'
			LEFT JOIN cteAgentBal AS cab ON cab.wAgentCodeIn = par.AgentCodeIn AND cab.wCurrCode = par.CurrCode
			LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi ON par.AgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
			LEFT JOIN RollsMary.dbo.eRollingCentre AS erc ON par.RollingCentreRefNo = erc.wRefNo AND par.RollingCentreRefNo<>''
		    LEFT JOIN RollsMary.dbo.eMDContactNotes AS mdcn ON mdcn.wRefRID = erc.RowID 
			 WHERE (pt.TableRID=@pTableRID   OR ISNULL(@pTableRID,0)=0 )
					AND (pt.PokaiAppRID=@pPokaiAppRID  OR (ISNULL(@pPokaiAppRID,'')='' ))
					AND (pt.RowID=@pPokerTranRID OR (ISNULL(@pPokerTranRID,0)=0 ))	
					AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)
					AND (pt.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
					AND @pShowReservePlayer=1 
					AND( pr.RecStatus='A' OR pr.RecStage='ACTIVE')
	 			)
					INSERT INTO @rtn									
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
						   ctes.MDFollowBy,
						   ctes.CardCode,
					       ctes.PlayType,
					       ctes.CustType,
					       ctes.CustRid,
					       ctes.CustCName,						
					       ctes.CustNickName,
						   ctes.CustPhoto,
						   ctes.PokerCentreRID,
						   ctes.Tel
					FROM cteResult ctes	
					ORDER BY (CASE  WHEN ctes.isReservePlayer='Y' THEN 6
							WHEN ctes.PokerTranAgentRollStatus = 'S' THEN 5
							WHEN ctes.RecStage='TERM' AND   ctes.PokerTranAgentRollStatus = 'T' THEN 4	
							WHEN ctes.RecStage='ACTIVE' AND   ctes.PokerTranAgentRollStatus = 'T' THEN 3
							WHEN   ctes.PokerTranAgentRollStatus = 'A' THEN 2			
							WHEN ISNULL(ctes.PokerTranAgentRollStatus,'A') = 'A' THEN 1 	
						  ELSE 7 END) ,ctes.StartDT ASC


	END 
	ELSE BEGIN
	-- for ipad , pokapp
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
									ptar. RecStatus,
         					        ptar.PlayType,
		                			 ptar.CustType,
					                ptar.CustRid,
					                ptar.CustCName,
					                ptar.CustNickName		 
					  FROM  dbo.PokerTranAgentRoll ptar	
					 WHERE ptar.RecStatus<>'S'
				),	
				ctePokerTranCentrePending AS (
					SELECT pc.PokerAgentRollRID, SUM(ISNULL(pc.Amount,0)) AS PendingAmount
					FROM dbo.PokerTran pt 
					INNER JOIN ctePokerTranAgentRoll ptar ON  pt.RowID=ptar.PokerTranRID	AND ptar.RowNum=1 
					INNER JOIN dbo.PokerAgentRoll pta ON ptar.PokerAgentRollRID = pta.RowID --AND pta.RecStatus = 'A'
					INNER JOIN dbo.PokerCentre AS pc ON pc.AgentCodeIn = pta.AgentCodeIn 	
					AND pc.PokerAgentRollRID = pta.RowID AND pc.RecStatus = 'A' AND pc.RecType = 'FUND_IN'
					WHERE (pt.TableRID=@pTableRID OR ISNULL(@pTableRID,0)=0)
						 AND (pt.PokaiAppRID=@pPokaiAppRID  OR ISNULL(@pPokaiAppRID,'')='')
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
						-- CASE WHEN ptar2.RowID IS NOT NULL then cptcp.PendingAmount ELSE NULL END AS PendingAmount,
						cptcp.PendingAmount AS  PendingAmount,
						 ISNULL(ptar.TableChipAmt,0) AS TableChipAmt,
						 ISNULL(ptar.WinLossAmt,0)  AS WinLossAmt,
						 par.SysRemark,
						 par.SMSRemark,
						 ptar.StartDT ,
						 ptar.EndDT,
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
						  mdcn.wFollowBy AS MDFollowBy,
						   par.CardCode,
					       ptar.PlayType,
					       ptar.CustType,
					       ptar.CustRid,
					       ptar.CustCName,						  
					       ptar.CustNickName,
						   pa.ProfilePic AS CustPhoto,
						   0 AS PokerCentreRID,
						   pa.Tel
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
				-- LEFT JOIN ctePokerTranAgentRoll ptar2 ON ptar2.RowID=ptar.RowID AND ptar2.RowNum=1 --AND ptar.RecStatus='A'
				  LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi1 ON par.AgentCodeIn = mi1.wAgentCodeIn AND mi1.wType = 'HIGHLY_VALUED' AND mi1.wValue = 'Y'
			      LEFT JOIN cteAgentBal AS cab ON cab.wAgentCodeIn = par.AgentCodeIn AND cab.wCurrCode = par.CurrCode
			      LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi ON par.AgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
				  LEFT JOIN RollsMary.dbo.eRollingCentre AS erc ON par.RollingCentreRefNo = erc.wRefNo AND par.RollingCentreRefNo<>'' 
				 LEFT JOIN RollsMary.dbo.eMDContactNotes AS mdcn ON mdcn.wRefRID = erc.RowID
				 WHERE ((pt.TableRID=@pTableRID  ) OR ISNULL(@pTableRID,0)=0 )
						AND (pt.PokaiAppRID=@pPokaiAppRID  OR (ISNULL(@pPokaiAppRID,'')='' ))
						AND (pt.RowID=@pPokerTranRID OR (ISNULL(@pPokerTranRID,0)=0 ))		
						AND ((pt.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)
						AND (pt.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
						--AND (ptar2.RowID IS NOT NULL OR @pShowLeavePlayer=1)
						AND( ptar.RecStatus<>'S' or @pShowLeavePlayer=1)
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
						 ptar.RecStatus AS PokerTranAgentRollStatus,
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
						  mdcn.wFollowBy AS MDFollowBy,
						  par.CardCode,
					      ptar.PlayType,
					      ptar.CustType,
					      ptar.CustRid,
					      ptar.CustCName,						  
					      ptar.CustNickName,
						  pa.ProfilePic AS CustPhoto,
						  0 AS PokerCentreRID,
						  pa.Tel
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
						AND (pt.PokaiAppRID=@pPokaiAppRID  OR ISNULL(@pPokaiAppRID,'')='')
						AND (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)		
						And ((par.CompNo=@pCompNo) OR ISNULL(@pCompNo,0)=0)
						AND (par.CageCodeIn=@pCageCodeIn  OR ISNULL(@pCageCodeIn,'')='')
						AND ptar.PokerAgentRollRID IS NULL 
						AND par.RecStage !='TERM' AND par.RecStatus='A'
				)
				INSERT INTO @rtn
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
					   ctes.MDFollowBy,
					   ctes.CardCode,
					   ctes.PlayType,
					   ctes.CustType,
					   ctes.CustRid,
					   ctes.CustCName,					   
					   ctes.CustNickName,
					   ctes.CustPhoto,
					   ctes.PokerCentreRID,
					   ctes.Tel
					   FROM cteSummary ctes	
				WHERE @pShowLeavePlayer=1 OR ISNULL(ctes.PokerTranAgentRollStatus,'A')<>'T'		
				ORDER BY (CASE  WHEN ctes.isReservePlayer='Y' THEN 6
								WHEN ctes.PokerTranAgentRollStatus = 'S' THEN 5
								WHEN ctes.RecStage='TERM' AND   ctes.PokerTranAgentRollStatus = 'T' THEN 4	
								WHEN ctes.RecStage='ACTIVE' AND   ctes.PokerTranAgentRollStatus = 'T' THEN 3
								WHEN   ctes.PokerTranAgentRollStatus = 'A' THEN 2			
								WHEN ISNULL(ctes.PokerTranAgentRollStatus,'A') = 'A' THEN 1 	
							  ELSE 7 END) ,ctes.StartDT ASC


	 END

	 SELECT ROW_NUMBER() OVER (	ORDER BY (CASE  WHEN isReservePlayer='Y' THEN 6
								WHEN PokerTranAgentRollStatus = 'S' THEN 5
								WHEN RecStage='TERM' AND   PokerTranAgentRollStatus = 'T' THEN 4	
								WHEN RecStage='ACTIVE' AND   PokerTranAgentRollStatus = 'T' THEN 3
								WHEN   PokerTranAgentRollStatus = 'A' THEN 2			
								WHEN ISNULL(PokerTranAgentRollStatus,'A') = 'A' THEN 1 	
							  ELSE 7 END) ,StartDT ASC) AS RowNum,
			PokerTranAgentRollRID,
            PokerAgentRollRID,
            TableRID,
            CompNo,
            CageCodeIn,
            RoomCName,
            RoomEName,
            TableCName,
            TableEName,
            PokerTranRID,
            PokaiAppRID,
            AgentCodeIn,
            SeatID,
            SeatType,
            AgentCode_Display,
            Agent_CName,
            Agent_NickName,
            PokerNickName,
            AuthAgentCodeIn,
            AuthAgentCode_Display,
            AuthAgent_CName,
            AuthAgent_NickName,
            CapitalAmt,
            ChipAmt,
            PendingAmount,
            TableChipAmt,
            WinLossAmt,
            SysRemark,
            SMSRemark,
            StartDT,
            EndDT,
            PokerTranAgentRollStatus,
            RecStage,
            UpdBy,
            UpdByCName,
            UpdDT,
            CompCommRate,
            AgentCommRate,
            IsOwner,
            CrtTimestamp,
            CrtBy,
            HasSendSMS,
            CurrCode,
            ChipCode,
            FxRate,
            RollingCentreBatchGuid,
            RollingCentreRefNo,
            CrtByCName,
            AccountType,
            isReservePlayer,
            PokerReserveRID,
            IsHighly_Valued,
            MthInterestAmt,
            StoreCashChip,
            AgentIdentity,
            CreateDate,
            MarketLevelType,
			MDContactsRefRID,
			MDContactsRefTable,
		    MDOnSiteContactBy,
		    MDFollowBy,
			CardCode,
		    PlayType,
			CustType,
		    CustRid,
			CustCName,			
		    CustNickName,
			CustPhoto,
			PokerCentreRID,
			Tel		
			FROM @rtn

    END;
			

















GO
