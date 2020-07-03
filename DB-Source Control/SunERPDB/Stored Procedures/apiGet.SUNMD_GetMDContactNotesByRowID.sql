SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetMDContactNotesByRowID] (
/*
	exec [apiGet].[SUNMD_GetMDContactNotesByRowID] 10000000010969,0
	
*/
	@pRollTranNo    VARCHAR(14),
	@pRowID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	IF (ISNULL(@pRowID, 0) <> 0)
	BEGIN 

		;WITH cteRollingSum
		AS (
			SELECT rd.wCompNo,
				rd.wTranNo,
				SUM(rd.wRollingHKD) AS wTotalRolling
			FROM RollsMary.dbo.eRollTranDtl rd
			WHERE wTranNo = @pRollTranNo
			GROUP BY rd.wCompNo,
				rd.wTranNo
			),
        ctePitTranSummary AS (
		    SELECT pt.RowID, ptr.WinLoss, ptr.Rolling
		    FROM dbo.PitTran pt WITH (NOLOCK)
		    LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
	       ),
		cteWinLossSum
		AS (
			SELECT pt.RollTranNo AS wRollTranNo,
				SUM(ptsy.WinLoss * pt.FxRate) AS wWinLoss
			FROM PitTran pt
			INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
			GROUP BY pt.RollTranNo
			)
		SELECT 
			md.RowID,
			ert.wAgentCodeIn,
			md.wRollTranNo,
			ert.wInDateTime,
			ert.wOutDateTime,
			ert.wCompNo,
			c.wCName AS wCompCName,
			ert.wRollingKey,
			rd.wTotalRolling,
			ISNULL(wls.wWinLoss, 0) AS wWinLoss,

			md.wAgentType,
			md.wAuthIdentity,
			md.wContactRemark,
			md.wOnSiteContactBy,
			mu.wCName AS wOnSiteContactByCName,
			md.wFollowBy,
			mu2.wCName AS wFollowByCName,
			md.wUpdBy,
			mu3.wCName AS wUpdByCName,
			md.wUpdDt,
			md.wOnSiteRemark,
			md.wMDAgentType,
			ag.wNickName, 
			mdag.wAgentCodeIn AS wMDAgentCodeIn,
			mdag.wNickName AS wMDNickName

		FROM RollsMary.dbo.eMDContactNotes AS md
		INNER JOIN RollsMary.dbo.eRollTran ert
			ON ert.wTranNo = md.wRollTranNo
		LEFT JOIN cteRollingSum rd
			ON ert.wTranNo = rd.wTranNo
		LEFT JOIN cteWinLossSum wls
			ON wls.wRollTranNo = ert.wTranNo
		LEFT JOIN RollsMary.dbo.mCompany c
			ON c.wCompNo = ert.wCompNo
		LEFT OUTER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = md.wOnSiteContactBy
		LEFT OUTER JOIN RollsMary.dbo.mUsr mu2
			ON mu2.RowID = md.wFollowBy
		LEFT OUTER JOIN RollsMary.dbo.mUsr mu3
			ON mu3.RowID = md.wUpdBy
		INNER JOIN RollsMary.dbo.mAgent ag
		ON ag.wAgentCodeIn = ert.wAgentCodeIn AND ag.wType = 'AGENT'
		LEFT JOIN RollsMary.dbo.mAgent mdag
		ON mdag.wUpLvlAgentCodeIn = ert.wAgentCodeIn AND mdag.wType = 'AUTH' AND mdag.wStatus = 'A' AND mdag.wAuthIdentity ='MDBOSS'
		WHERE md.RowID = @pRowID
		
	END
	ELSE
    BEGIN
		;WITH cteRollingSum
		AS (
			SELECT rd.wCompNo,
				rd.wTranNo,
				SUM(rd.wRollingHKD) AS wTotalRolling
			FROM RollsMary.dbo.eRollTranDtl rd
			GROUP BY rd.wCompNo,
				rd.wTranNo
			),
		cteWinLossSum
		AS (
			SELECT pt.RollTranNo AS wRollTranNo,
				SUM(ptr.WinLoss * pt.FxRate) AS wWinLoss
			FROM PitTran pt
			INNER JOIN dbo.PitTranRoll ptr ON ptr.PitTranRID=pt.RowID
			GROUP BY pt.RollTranNo
			)
		SELECT 
			ISNULL(md.RowID,0) AS RowID,
			ert.wAgentCodeIn,
			ert.wTranNo AS wRollTranNo,
			ert.wInDateTime,
			ert.wOutDateTime,
			ert.wCompNo,
			c.wCName AS wCompCName,
			ert.wRollingKey,
			rd.wTotalRolling,
			ISNULL(wls.wWinLoss, 0) AS wWinLoss,

			ISNULL(md.wAgentType,'') AS wAgentType,
			ISNULL(md.wAuthIdentity,'') AS wAuthIdentity,
			ISNULL(md.wContactRemark,'') AS wContactRemark,
			ISNULL(md.wOnSiteContactBy,0) AS wOnSiteContactBy,
			ISNULL(mu.wCName,'') AS wOnSiteContactByCName,
			ISNULL(md.wFollowBy,0) AS wFollowBy,
			ISNULL(mu2.wCName,'') AS wFollowByCName,
			ISNULL(md.wUpdBy,0) AS wUpdBy,
			ISNULL(mu3.wCName,'') AS wUpdByCName,
			ISNULL(md.wUpdDt,'') AS wUpdDt,
			ISNULL(md.wOnSiteRemark,'') AS wOnSiteRemark,
			ISNULL(md.wMDAgentType,'') AS wMDAgentType,
			ag.wNickName, 
			mdag.wAgentCodeIn AS wMDAgentCodeIn,
			mdag.wNickName AS wMDNickName

		FROM RollsMary.dbo.eRollTran ert
		LEFT JOIN RollsMary.dbo.eMDContactNotes AS md
			ON ert.wTranNo = md.wRollTranNo
		LEFT JOIN cteRollingSum rd
			ON ert.wTranNo = rd.wTranNo
		LEFT JOIN cteWinLossSum wls
			ON wls.wRollTranNo = ert.wTranNo
		LEFT JOIN RollsMary.dbo.mCompany c
			ON c.wCompNo = ert.wCompNo
		LEFT OUTER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = md.wOnSiteContactBy
		LEFT OUTER JOIN RollsMary.dbo.mUsr mu2
			ON mu2.RowID = md.wFollowBy
		LEFT OUTER JOIN RollsMary.dbo.mUsr mu3
			ON mu3.RowID = md.wUpdBy
		INNER JOIN RollsMary.dbo.mAgent ag
		ON ag.wAgentCodeIn = ert.wAgentCodeIn AND ag.wType = 'AGENT'
		LEFT JOIN RollsMary.dbo.mAgent mdag
		ON mdag.wUpLvlAgentCodeIn = ert.wAgentCodeIn AND mdag.wType = 'AUTH' AND mdag.wStatus = 'A' AND mdag.wAuthIdentity ='MDBOSS'
		WHERE ert.wTranNo = @pRollTranNo
	END

END











GO
