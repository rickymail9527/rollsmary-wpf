SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetPitTranListDetail] (
	/*
	版面：iPad場面平面圖客人Detail

	EXEC [test].[GetPitTranListDetail] 80000000010021
	*/
	@pPitTranRID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

		/*
	DECLARE @sResult TABLE (
		PitTranRID				BIGINT,
		CapitalAmt				NUMERIC(18,4),
		WinLoss					NUMERIC(18,4),
		Rolling					NUMERIC(18,4),
		AgentTranType			VARCHAR(1),
		TelBetSessionID			BIGINT,		
		RefNoBPlay				VARCHAR(200),
		RefNoOperate			VARCHAR(200),
		Ratio					NUMERIC(18,4),
		RollTranStatus			CHAR(1),
		IDType					VARCHAR(10),
		IDNo					VARCHAR(30),
		MemberCodeID			VARCHAR(50),
		CustRemark              nvarchar(500),
		PitAuthType				VARCHAR(10),
		PitPadStaffCName		NVARCHAR(30),
		MachineName				nvarchar(100),
		Photo					VARBINARY(MAX)  --null
		PitPadUpdDT				DATETIME2(7),
		PitPadStatus			CHAR(1),
		InDateTime				DATETIME2(7),
		OutDateTime				DATETIME2(7),  --null
	)
	--*/

	
	CREATE TABLE #sRollTranDetail (		
		PitTranRID				BIGINT,
		RefNoBPlay				VARCHAR(200),
		RefNoOperate			VARCHAR(200),
		Ratio					NUMERIC(18,4),
		RollTranStatus			CHAR(1),
		AgentTranType			VARCHAR(1),
		TelBetSessionID			BIGINT,	
		WinLoss					NUMERIC(18,4),
		PitAuthType				VARCHAR(10),
		InDateTime				DATETIME2(7),
		OutDateTime				DATETIME2(7)
	)

	CREATE TABLE #sCustomerDetail(
		PitTranRID				BIGINT,
		IDType					VARCHAR(10),
		IDNo					VARCHAR(30),
		MemberCodeID			VARCHAR(50),
		CustRemark              nvarchar(500)
	);

	CREATE TABLE #sRollTranDtl(
		PitTranRID				BIGINT,
		CapitalAmt				NUMERIC(18,4),
		Rolling					NUMERIC(18,4)
	);

	CREATE TABLE #stmpRollTranDtl(
		TranNo					BIGINT,
		SetType					VARCHAR(5),
		Rolling					NUMERIC(18,4)
	);

	CREATE TABLE #sAgentPhoto (
	PitTranRID			BIGINT,
	Photo			VARBINARY(MAX)
	)

	INSERT INTO #sAgentPhoto (
		PitTranRID,
		Photo
	)
	SELECT 
		ma.RowID,
		ed.wFileData
		FROM RollsMary.dbo.mAgent ma	
		INNER JOIN dbo.PitTran pt ON pt.AgentCodeIn = ma.wUpLvlAgentCodeIn 	
		LEFT JOIN RollsMary_Doc.dbo.eDocument ed
			ON ma.RowID = ed.wRefRID
			AND ed.wRefTable = 'mAgent'
			AND ed.wType = 'PHOTO'
			AND ed.wCategory = 'AGENT'
			AND ed.wStatus = 'A'
			AND ed.wSizeType = 'S'
		WHERE 	
			pt.RowID = @pPitTranRID		
			AND ma.wType = 'AUTH'
			AND 
				(
					(ma.wAuthIdentity = 'STAFF') OR 
					(ma.wAuthIdentity = 'BOSS' ) OR 
					(ma.wAuthIdentity NOT IN ('STAFF', 'BOSS'))) 

	INSERT INTO #stmpRollTranDtl (
		TranNo,
		SetType,
		Rolling) 
	SELECT ertd.wTranNo, ertd.wSetType,SUM(ertd.wRolling) AS Rolling
	FROM RollsMary.dbo.eRollTranDtl ertd
	INNER JOIN dbo.pittran pt ON ertd.wTranNo = pt.RollTranNo
	WHERE  pt.RowID = @pPitTranRID
	GROUP BY ertd.wTranNo , ertd.wSetType
	

	;WITH cteRolling AS (
	SELECT SUM(Rolling) AS Rolling, TranNo FROM #stmpRollTranDtl 
	GROUP BY TranNo)
	
	INSERT INTO #sRollTranDtl (
		PitTranRID,
		CapitalAmt,
		Rolling
	) 
	SELECT 
		@pPitTranRID,
		strd.Rolling,
		cr.Rolling
	FROM #stmpRollTranDtl strd
	INNER JOIN cteRolling cr ON 1 = 1
	WHERE strd.SetType = 'KEY'


	INSERT INTO #sRollTranDetail
	(	PitTranRID,
	    RefNoBPlay,
		RefNoOperate,
	    Ratio,
	    RollTranStatus,
	    AgentTranType,
	    TelBetSessionID,
		WinLoss,
		PitAuthType,
	    InDateTime,
	    OutDateTime
	)
	SELECT
	@pPitTranRID,
	ISNULL(ert.wRefNoBPlay, ''),
	ISNULL(ert.wRefNoOperate, ''),
	0 ,
	ert.wStatus,
	CASE WHEN ISNULL(ert.wRefNoOperate,'') <> '' THEN 'Y' WHEN ISNULL(ert.wRefNoBPlay,'') <> '' THEN 'B' WHEN ISNULL(ert.wCurrCode,'') = 'CNY' THEN 'R' ELSE '' END ,
	CASE WHEN ert.wTelbSessionID IS NULL THEN 0 ELSE ert.wTelbSessionID END,
	ert.wWinLoss,
	pt.PitAuthType,
	ert.wInDateTime,
	ert.wOutDateTime
	FROM RollsMary.dbo.eRollTran ert
	INNER JOIN dbo.pittran pt ON ert.wTranNo = pt.RollTranNo
	WHERE pt.RowID = @pPitTranRID

	;WITH cteBplayDetail AS (
		SELECT 
		ebpt.wRefNo,
		SUM(ebpta.wRatio) AS wRatio
		FROM RollsMary.dbo.eBPlayTran ebpt
		INNER JOIN #sRollTranDetail srtd ON srtd.RefNoBPlay = ebpt.wRefNo
		INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta
			ON ebpta.wBPlayTranRID = ebpt.RowID
		WHERE ebpta.wRatio > 0
		GROUP BY ebpt.wRefNo
	)
	UPDATE srtd 
	SET srtd.Ratio = cbd.wRatio FROM #sRollTranDetail srtd
	INNER join cteBplayDetail cbd ON cbd.wRefNo = srtd.RefNoBPlay

	DECLARE @sCustomerRID BIGINT,
	@sCustType varchar(10)
	select @sCustomerRID = c.RowID 
	FROM dbo.Customer c
	INNER JOIN dbo.PitTranCust ptc ON ptc.ReferRID = c.RowID
	WHERE ptc.PitTranRID = @pPitTranRID
	
	SELECT @sCustType = CustType FROM dbo.PitTranCust WHERE PitTranRID = @pPitTranRID

	INSERT INTO #sCustomerDetail
	(	PitTranRID,
	    IDType,
	    IDNo,
	    MemberCodeID,
		CustRemark
	)
	SELECT 
	pts.PitTranRID,
	cid.IDType,
	cid.IDNo,
	cmc.MemberCodeID,
	CASE WHEN @sCustType = '' THEN '' ELSE c.CustRemark END
	FROM dbo.CustomerID cid
	INNER JOIN dbo.CustomerMemberClub cmc ON cid.CustomerRID = cmc.CustomerRID
	INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID = @pPitTranRID
	INNER JOIN dbo.Customer c ON c.RowID = @sCustomerRID
	WHERE cid.CustomerRID = @sCustomerRID
	AND pts.RecStatus = 'A'


	;WITH cteIPADDetail AS(
	SELECT pts.PitTranRID,
	mu.wCName AS PitPadStaffCName,
	pr.MachineName AS MachineName,
	pts.UpdDT AS PitPadUpdDT,
	'' AS PitPadStatus -- add later
	FROM dbo.PitTranSMS pts
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = pts.UpdBy
	LEFT JOIN dbo.PitRegister pr ON pr.MacAddress = pts.MacAddress
	WHERE 
	pts.RecStatus = 'A' 
	AND 
	pts.InputType = 'PITPAD'
	AND 
	pts.PitTranRID = @pPitTranRID
	)


	SELECT
		srtd.PitTranRID,
		srtdtl.CapitalAmt,
		srtd.WinLoss,
		srtdtl.Rolling,
		srtd.AgentTranType,
	    srtd.TelBetSessionID,
	    srtd.RefNoBPlay,
		srtd.RefNoOperate,
	    srtd.Ratio,
	    srtd.RollTranStatus,	    
	    ISNULL(scd.IDType, '') AS IDType,
		ISNULL(scd.IDNo, '') AS IDNo,
		ISNULL(scd.MemberCodeID, '') AS MemberCodeID,
	  	ISNULL(scd.CustRemark, '') AS CustRemark,
		ISNULL(srtd.PitAuthType, '') AS PitAuthType,
		ISNULL(cipadd.PitPadStaffCName, '') AS PitPadStaffCName,
		ISNULL(cipadd.MachineName, '') AS MachineName,
		ap.Photo,
		cipadd.PitPadUpdDT,
		cipadd.PitPadStatus,
	    srtd.InDateTime,
	    srtd.OutDateTime
	FROM #sRollTranDetail srtd
	LEFT JOIN #sCustomerDetail scd ON scd.PitTranRID = srtd.PitTranRID
	LEFT JOIN #sRollTranDtl srtdtl ON srtdtl.PitTranRID = srtd.PitTranRID  
	LEFT JOIN cteIPADDetail cipadd ON cipadd.PitTranRID = srtd.PitTranRID 
	LEFT JOIN #sAgentPhoto ap ON ap.PitTranRID = srtd.PitTranRID

	IF OBJECT_ID('tempdb..#sRollTranDetail') IS NOT NULL 
	DROP TABLE #sRollTranDetail
	IF OBJECT_ID('tempdb..#sCustomerDetail') IS NOT NULL 
	DROP TABLE #sCustomerDetail
	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL 
	DROP TABLE #sRollTranDtl
	IF OBJECT_ID('tempdb..#sAgentPhoto') IS NOT NULL 
	DROP TABLE #sAgentPhoto
	IF OBJECT_ID('tempdb..#stmpRollTranDtl') IS NOT NULL 
	DROP TABLE #stmpRollTranDtl
END
	

GO
