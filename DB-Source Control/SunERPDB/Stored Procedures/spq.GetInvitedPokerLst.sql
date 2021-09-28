SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetInvitedPokerLst]
    (
		--@pSessID BIGINT,
		@pPokerAgentRID BIGINT,
		@pLanguage VARCHAR(10)=''
    )
AS
    BEGIN
		DECLARE @sAgentCodeIn VARCHAR(14)
		
		/*
		SELECT  @sAgentCodeIn = AgentCodeIn
		FROM dbo.PokerSession pokerSess
		WHERE pokerSess.RowID = @pSessID
		*/

		SELECT @sAgentCodeIn = (CASE WHEN IsActivateAgent='Y' THEN AgentCodeIn ELSE RowID END)
		FROM dbo.PokerAgent
		WHERE RowID=@pPokerAgentRID

		;WITH ctePokerTranAgentRoll AS (
			SELECT	DISTINCT ptar.PokerTranRID,
					ptar.PokerAgentRollRID,
					par.RecStage,
					ptar.RecStatus AS PokerTranAgentRollStatus,
					ptar.UpdDT,
					ptar.AgentCodeIn
			FROM	dbo.PokerTranAgentRoll ptar
			LEFT JOIN dbo.PokerAgentRoll par ON par.RowID = ptar.PokerAgentRollRID 
			WHERE	(ptar.AgentCodeIn = @sAgentCodeIn or ptar.AgentCodeIn = CAST(@pPokerAgentRID AS VARCHAR(max)) ) AND 
					ptar.RecStatus <> 'T'
		), ctePokerReserve AS (
			SELECT	DISTINCT pr.PokerTranRID,
					pr.PokerAgentRollRID,
					ISNULL(par.RecStage, pr.RecStage) AS RecStage,
					'' AS PokerTranAgentRollStatus,
					pr.UpdDT,
					pr.AgentCodeIn
			FROM	dbo.PokerReserve pr
			LEFT JOIN dbo.PokerAgentRoll par ON par.RowID = pr.PokerAgentRollRID
			WHERE	(pr.AgentCodeIn = @sAgentCodeIn or pr.AgentCodeIn = CAST(@pPokerAgentRID AS VARCHAR(max)) ) AND 
					pr.RecStatus <> 'T'
		), cteGroupPoker AS (
			SELECT	cptar.PokerTranRID,
					cptar.PokerAgentRollRID,
					cptar.RecStage,
					cptar.PokerTranAgentRollStatus,
					cptar.UpdDT,
					cptar.AgentCodeIn
			FROM	ctePokerTranAgentRoll cptar
			INNER JOIN dbo.PokerAgentRoll par ON par.RowID = cptar.PokerAgentRollRID
			WHERE par.IsOwner = 'Y'
			UNION
			SELECT	cpr.PokerTranRID,
					cpr.PokerAgentRollRID,
					cpr.RecStage,
					cpr.PokerTranAgentRollStatus,
					cpr.UpdDT,
					cpr.AgentCodeIn
			FROM	ctePokerReserve cpr
			WHERE cpr.RecStage = 'INVITE'
		), cteLastedGroupPoker AS (
			SELECT	gp.PokerTranRID,
					MAX(gp.UpdDT) AS UpdDT
			FROM	cteGroupPoker gp
			GROUP BY	gp.PokerTranRID
		), cteJoinedPoker AS (
			SELECT	gp.*
			FROM	cteGroupPoker gp 
			INNER JOIN cteLastedGroupPoker lgp ON lgp.PokerTranRID = gp.PokerTranRID AND lgp.UpdDT = gp.UpdDT
		)

		SELECT	pt.RowID AS PokerTranRID,
				pt.RefNo,
				pt.PokaiAppRID,
				pt.GameType,
				pt.CompetitionRID,
				pt.CompNo,
				mul.wTitle AS CompName,
				mCage.wCName AS CompCName,
				mCage.wEName AS CompEName,
				pt.CageCodeIn,
				pt.TableRID,
				mt.wTableCName AS TableCName,
				pt.CurrCode,
				pt.PokerDate,
				pt.StartDT,
				pt.EndDT,
				pt.BigBlind,
				pt.SmallBlind,
				pt.MinCapital,
				pt.EntryFee,
				pt.RecStage,
				pt.MinPlayer,
				pt.MaxPlayer,
				pt.PrivacyJoin,
				pt.PrivacyView,
				pt.Remark,
				pt.CrtBy,
				mu2.wCName AS CrtByCName,
				pt.CrtTimestamp,
				pt.UpdBy,
				pt.UpdDT,
				mu.wCName AS UpdByCName,
				mc.wLocation AS Location,
				8 AS TimeZone,
				@sAgentCodeIn AS AgentCodeIn,
				jp.RecStage AS AgentRecStage,
				jp.PokerTranAgentRollStatus,
				(CASE WHEN pt.OwnerAgentCodeIn=jp.AgentCodeIn THEN 'Y' ELSE 'N' END) AS IsOwner
		FROM cteJoinedPoker jp
		INNER JOIN dbo.PokerTran pt ON pt.RowID = jp.PokerTranRID
		INNER JOIN RollsMary.dbo.mTable mt ON mt.RowID = pt.TableRID
		INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = pt.CompNo
		INNER JOIN RollsMary.dbo.mCage mCage ON mCage.wCageCodeIn = pt.CageCodeIn
		LEFT JOIN dbo.PokerAgentRoll par ON par.RowID = jp.PokerAgentRollRID
		LEFT JOIN RollsMary.dbo.mLookUpLang mul ON mul.wCode=mc.wCompNo AND  mul.wType='TT_COMPANY' AND  mul.wLang= ISNULL(@pLanguage,'zh-TW')
		LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = pt.UpdBy
		LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID = pt.CrtBy
		ORDER BY (CASE WHEN pt.RecStage = 'OPEN' THEN 1 
				  WHEN pt.RecStage = 'PENDING' THEN 2
				  WHEN pt.RecStage = 'FINISHED' THEN 3
				  ELSE 4 END),pt.StartDT DESC, pt.RefNo desc
    END;
GO
