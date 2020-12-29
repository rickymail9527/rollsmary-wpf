SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitRollTranListDetail] (
	/*

	EXEC [spq].[GetPitRollTranListDetail] 70000000114886
	*/
	@pRollTranNo			varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;



	DECLARE 	@sRollTranNo VARCHAR(14) = @pRollTranNo
		/*
	DECLARE @sResult TABLE (
	RollTranNo				varchar(14),
	CapitalAmt				NUMERIC(18,4),
	WinLoss					NUMERIC(18,4),
	Rolling					NUMERIC(18,4),
	AgentTranType			VARCHAR(1), 
	TelBetSessionID			BIGINT,	
	RefNoBPlay				VARCHAR(200),
	RefNoOperate			VARCHAR(200),
	Ratio					NUMERIC(18,4),
	RollTranStatus			CHAR(1),
	CurrCode				VARCHAR(3),	
	AgentStaffName			nvarchar(50),
	ChipCode				varchar(10),
	PlayType				varchar(10),
	FxRate					numeric(12, 6)
	InDateTime				DATETIME2(7),  --null
	OutDateTime				DATETIME2(7),  --null
	DefaultCheckInDateTime		DATETIME2(7)
)
	--*/

	
	CREATE TABLE #sRollTranDetail (		
		RollTranNo				varchar(14),
		AgentCodeIn				VARCHAR(14),
		RefNoBPlay				VARCHAR(200),
		RefNoOperate			VARCHAR(200),
		Ratio					NUMERIC(18,4),
		RollTranStatus			CHAR(1),
		AgentTranType			VARCHAR(1),
		TelBetSessionID			BIGINT,	
		WinLoss					NUMERIC(18,4),
		CurrCode				VARCHAR(3),
		AgentStaffName			nvarchar(50),
		ChipCode				varchar(10),
		PlayType				varchar(10),
		FxRate					numeric(12, 6),
		InDateTime				DATETIME2(7),
		OutDateTime				DATETIME2(7)
	)

	
	CREATE TABLE #sRollTranDtl(
		RollTranNo				varchar(14),
		CapitalAmt				NUMERIC(18,4),
		Rolling					NUMERIC(18,4)
	);

	CREATE TABLE #stmpRollTranDtl(
		RollTranNo				varchar(14),
		SetType					VARCHAR(5),
		Rolling					NUMERIC(18,4)
	);

		

	INSERT INTO #stmpRollTranDtl (
		RollTranNo,
		SetType,
		Rolling
	) 
	SELECT ertd.wTranNo, ertd.wSetType,SUM(ertd.wRolling) AS Rolling
	FROM RollsMary.dbo.eRollTranDtl ertd
	WHERE ertd.wTranNo = @sRollTranNo
	GROUP BY ertd.wTranNo , ertd.wSetType


	;WITH cteRolling AS (
		SELECT SUM(Rolling) AS Rolling, RollTranNo 
		FROM #stmpRollTranDtl 
		GROUP BY RollTranNo
	)	
	INSERT INTO #sRollTranDtl (
		RollTranNo,
		CapitalAmt,
		Rolling
	) 
	SELECT 
		cr.RollTranNo,
		strd.Rolling,
		cr.Rolling
	FROM #stmpRollTranDtl strd
	INNER JOIN cteRolling cr 
		ON STRD.RollTranNo = CR.RollTranNo
	WHERE strd.SetType = 'KEY'


	INSERT INTO #sRollTranDetail
	(	RollTranNo,
		AgentCodeIn,
	    RefNoBPlay,
		RefNoOperate,
	    Ratio,
	    RollTranStatus,
	    AgentTranType,
	    TelBetSessionID,
		WinLoss,
		CurrCode,
		AgentStaffName,
		ChipCode,
		PlayType,
		FxRate,
	    InDateTime,
	    OutDateTime
	)
	SELECT
		ert.wTranNo,
		ert.wAgentCodeIn,
		ISNULL(ert.wRefNoBPlay, ''),
		ISNULL(ert.wRefNoOperate, ''),
		0 ,
		ert.wStatus,
		CASE WHEN ISNULL(ert.wRefNoOperate,'') <> '' THEN 'Y' WHEN ISNULL(ert.wRefNoBPlay,'') <> '' THEN 'B' WHEN ISNULL(ert.wCurrCode,'') = 'CNY' THEN 'R' ELSE '' END ,
		CASE WHEN ert.wTelbSessionID IS NULL THEN 0 ELSE ert.wTelbSessionID END,
		ert.wWinLoss,
		ert.wCurrCode,
		ert.wAgentStaffName,
		ert.wChipCode, 
		ert.wPlayType,
		ert.wFxRate,
		ert.wInDateTime,
		ert.wOutDateTime
	FROM RollsMary.dbo.eRollTran ert
	WHERE ert.wTranNo = @sRollTranNo

	;WITH cteBplayDetail AS (
		SELECT 
			ebpt.wRefNo,
			SUM(ebpta.wRatio) AS wRatio
		FROM RollsMary.dbo.eBPlayTran ebpt	
		INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta
			ON ebpta.wBPlayTranRID = ebpt.RowID
		INNER JOIN #sRollTranDetail srtd 
			ON srtd.RefNoBPlay = ebpt.wRefNo
			AND ebpta.wAgentCodeIn = srtd.AgentCodeIn
		WHERE 
			ebpta.wRatio > 0
		GROUP BY ebpt.wRefNo
	)
	UPDATE srtd 
	SET srtd.Ratio = cbd.wRatio 
	FROM #sRollTranDetail srtd
	INNER join cteBplayDetail cbd 
		ON cbd.wRefNo = srtd.RefNoBPlay

	---- find default CheckInDateTime
	;WITH cteMaxSectionRollTran AS(
	SELECT ROW_NUMBER() OVER(PARTITION BY wSection ORDER BY ertd.wSeqNo ) AS RowNum,
	ertd.RowID,
	ertd.wTranNo, 
	ertd.wRollDateTime,  
	MAX(ertd.wSection) OVER (PARTITION BY ertd.wTranNo) AS MaxSection ,
	ertd.wSection
	FROM Rollsmary.dbo.eRollTranDtl ertd 
	WHERE ertd.wTranNo = @sRollTranNo
	)

	SELECT 
		srtd.RollTranNo,
		srtdtl.CapitalAmt,
		srtd.WinLoss,
		srtdtl.Rolling,
		srtd.AgentTranType,
		srtd.TelBetSessionID,
        srtd.RefNoBPlay,
        srtd.RefNoOperate,
        srtd.Ratio,
        srtd.RollTranStatus,      
        srtd.CurrCode,
		ISNULL(srtd.AgentStaffName ,'') AS AgentStaffName,
		ISNULL(srtd.ChipCode ,'') AS ChipCode,
		ISNULL(srtd.PlayType ,'') AS PlayType,
		ISNULL(srtd.FxRate ,0) AS FxRate,
        srtd.InDateTime,
        srtd.OutDateTime,
		cmsrt.wRollDateTime AS DefaultCheckInDateTime
	FROM #sRollTranDetail srtd
	INNER JOIN #sRollTranDtl srtdtl 
		ON srtdtl.RollTranNo = srtd.RollTranNo
	LEFT JOIN cteMaxSectionRollTran cmsrt
		ON cmsrt.wTranNo = srtd.RollTranNo AND cmsrt.MaxSection = cmsrt.wSection AND cmsrt.RowNum = 1


	
	IF OBJECT_ID('tempdb..#sRollTranDetail') IS NOT NULL 
		DROP TABLE #sRollTranDetail

	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL 
		DROP TABLE #sRollTranDtl

	IF OBJECT_ID('tempdb..#stmpRollTranDtl') IS NOT NULL 
		DROP TABLE #stmpRollTranDtl


END
	




GO
