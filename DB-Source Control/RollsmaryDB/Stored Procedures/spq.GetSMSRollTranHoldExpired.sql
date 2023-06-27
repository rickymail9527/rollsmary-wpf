SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSRollTranHoldExpired] (
/*場面開場, 離場SMS*/
	/*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '1000021365'
		*/
	@pRowID AS BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;
	-- For dbml 
	
	/*
	DECLARE @rtnTable TABLE (
	wAgentCode_Display NVARCHAR(30),
	wAgentCodeIn	VARCHAR(14),
	wCName NVARCHAR(50),
	wNickName	NVARCHAR(40),
	wAccountType VARCHAR(10),
	wLevelType   NVARCHAR(50),
	wCRMAgentIdentity VARCHAR(20),
	wOutDateTime	DATETIME2(7),
	wCurrCode	VARCHAR(3),
	wChipCode	VARCHAR(10),
	wRollingKey	NUMERIC(22,4),
	wRolling	NUMERIC(22,4),
	wWinLoss	NUMERIC(22,4),
	wLineGrpCompCName NVARCHAR(40),
	wLineGrpCompEName NVARCHAR(50),
	wRollTranDtlCount INT	
	)	
	SELECT 	wAgentCode_Display,
			wAgentCodeIn,
			wCName ,
			wNickName	,
			wAccountType,
			wLevelType  ,
			wCRMAgentIdentity ,
			wOutDateTime	,
			wCurrCode	,
			wChipCode	,
			wRollingKey,
			wRolling	,
			wWinLoss	,
			wLineGrpCompCName,
			wLineGrpCompEName ,
			wRollTranDtlCount  
			FROM @rtnTable
	*/


	DECLARE @sAgentCodeIn VARCHAR(14),@sAgentType NVARCHAR(50),@sRollTranDtlCount INT;

	SELECT @sAgentCodeIn = ert.wAgentCodeIn FROM dbo.eRollTran ert WHERE ert.RowID = @pRowID

	SELECT @sAgentCodeIn AS wAgentCodeIn, ai.wIsCapital, ai.wDirectCredit, ai.wIsCredit, ai.wAgentType, ai.wAgentIdentity
	INTO #tmpAgentIdentity
	FROM dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai

	SELECT @sRollTranDtlCount=COUNT(ertd.rowid)  FROM dbo.eRollTran ert inner JOIN dbo.eRollTranDtl ertd ON ertd.wTranNo =ert.RowID
	WHERE ert.RowID=@pRowID

	;WITH cteHoldSMS AS (
		SELECT ert.RowID AS wTableRowID
		FROM dbo.eRollTran            AS ert
		LEFT JOIN dbo.eMDContactNotes AS emcn
			ON ert.wTranNo = emcn.wRollTranNo
		WHERE ert.RowID = @pRowID
			  AND ISNULL(emcn.wOnSiteContactBy, 0) = 0
			  AND ISNULL(emcn.wFollowBy, 0) = 0
		GROUP BY ert.RowID
	), cteRollSumWinLoss AS (
		SELECT ert.RowID, SUM(CASE WHEN ptc.RecType = 'LEAVE' THEN ptc.Amt ELSE 0 END) - SUM(CASE WHEN ptc.RecType = 'CAPITAL' THEN ptc.Amt ELSE 0 END) AS wPitWinLoss
		FROM eRollTran ert 
		INNER JOIN SUNERP.dbo.PitTran AS pt ON pt.RollTranNo = ert.wTranNo
		INNER JOIN SUNERP.dbo.PitTranCapital AS ptc ON pt.RowID = ptc.PitTranRID AND ptc.RecStatus = 'A'
		GROUP BY ert.RowID
	)
	SELECT ma.wAgentCode_Display, ert.wAgentCodeIn, ma.wCName, ma.wNickName, ma.wAccountType, ISNULL(mla.wTitle, '') AS wLevelType, tai.wAgentIdentity AS wCRMAgentIdentity, ert.wOutDateTime,
		ert.wCurrCode, ert.wChipCode, ert.wRollingKey, ert.wRolling, ISNULL(rswl.wPitWinLoss,0) AS wWinLoss, mclg.wLineGrpCompCName, mclg.wLineGrpCompEName,@sRollTranDtlCount AS wRollTranDtlCount
	FROM dbo.eRollTran AS ert
	INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
	INNER JOIN dbo.mCompanyLineGrp AS mclg ON mclg.wCageCodeIn = ert.wCageCodeIn AND mclg.wExpireYearMth = '' AND mclg.wLineGrp = ''
	INNER JOIN cteHoldSMS AS ct ON ct.wTableRowID = ert.RowID
	LEFT JOIN #tmpAgentIdentity AS tai ON tai.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN cteRollSumWinLoss AS rswl ON rswl.RowID = ert.RowID
	--LEFT JOIN dbo.fnGetAgentIdentity(@sAgentCodeIn) AS tai ON ma.wAgentCodeIn = @sAgentCodeIn
	LEFT JOIN dbo.mLookUp mla
		ON ma.wLevelType = mla.wCode
			AND mla.wType = 'AGENTLEVEL'
	WHERE ert.RowID = @pRowID;

	IF OBJECT_ID('tempdb..#tmpAgentIdentity') IS NOT NULL
		DROP TABLE #tmpAgentIdentity

END

GO
