SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitTranListDetail] (
	/*
	版面：iPad場面平面圖客人Detail

	EXEC [spq].[GetPitTranListDetail] 90000000010008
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
		AuthNameDisplay			NVARCHAR(50),
		InDateTime				DATETIME2(7),  --null
		OutDateTime				DATETIME2(7),  --null
		FollowBy				BIGINT,
		IsTableUp				CHAR(1) ,
		PitTranSeatUUID			VARCHAR(30) ,
		AdmissionID				BIGINT,
		PitDate					DATE,  -- added on 24/05/2019
		IsIsNextShiftCheckIn	CHAR(1),  -- added on 24/05/2019
		IsNextShiftCheckOut		CHAR(1),  -- added on 28/05/2019
		CheckOutPitDate			DATE, -- null, added on 28/05/2019
		AgentTypeDisplay		NVARCHAR(50)  代 / 玩
		
	)
	--*/
	
	CREATE TABLE #sPitTranSeat (
		PitTranRID				BIGINT,
		FollowBy				BIGINT,
		IsTableUp				CHAR(1) ,
		PitTranSeatUUID			VARCHAR(30) ,
	)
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
		OutDateTime				DATETIME2(7),
		ShowType				VARCHAR(3)
	)

	CREATE TABLE #sCustomerDetail(
		PitTranRID				BIGINT,
		IDType					VARCHAR(10),
		IDNo					VARCHAR(30),
		MemberCodeID			VARCHAR(50),
		-- CustRemark              nvarchar(500) -- unused with effect from 14/05/2019 as #sCustTypeList is used for getting CustRemark
	);

	CREATE TABLE #sCustTypeList(
		PitTranRID				BIGINT,
		CustType				VARCHAR(10)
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

	CREATE TABLE #sPitCustTmpList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		AuthName			NVARCHAR(50),
		AuthNickName		NVARCHAR(50),
		AuthNameDisplay		NVARCHAR(110),
		IsCust				CHAR(1)
	)

	CREATE TABLE #sPitCustList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		AuthNameDisplay		NVARCHAR(500),
		IsCust				CHAR(1),
		IsNotCustCount		INT
	)




	INSERT INTO #sPitTranSeat
	(	PitTranRID,
	    FollowBy,
	    IsTableUp,
	    PitTranSeatUUID
	)
	SELECT 
	PitTranRID,
	FollowBy,
	IsTableUp,
	UUID
	FROM dbo.PitTranSeat
	WHERE PitTranRID = @pPitTranRID AND RecStatus = 'A'

	INSERT INTO #sAgentPhoto (
		PitTranRID,
		Photo
	)
	SELECT TOP 1
		pt.RowID,
		ed.wFileData
	FROM RollsMary.dbo.mAgent ma	
	INNER JOIN dbo.PitTran pt ON pt.AgentCodeIn = ma.wAgentCodeIn 	
	LEFT JOIN RollsMary_Doc.dbo.eDocument ed
		ON ma.RowID = ed.wRefRID
		AND ed.wRefTable = 'mAgent'
		AND ed.wType = 'PHOTO'
		AND ed.wCategory = 'AGENT'
		AND ed.wStatus = 'A'
		AND ed.wSizeType = 'S'
	WHERE 	
		pt.RowID = @pPitTranRID		
		ORDER BY ed.wUpdBy desc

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

	;WITH ctePitTran AS(
	SELECT RollTranNo, PitAuthType FROM dbo.PitTran WHERE RowID = @pPitTranRID)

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
	    OutDateTime,
		ShowType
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
	cp.PitAuthType,
	ert.wInDateTime,
	ert.wOutDateTime,
	ert.wShowType
	FROM RollsMary.dbo.eRollTran ert
	INNER JOIN ctePitTran cp ON ert.wTranNo = cp.RollTranNo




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
	@sCustType varchar(10),
	@sAgentType VARCHAR(15),
	@sCustRemark NVARCHAR(500)
	select @sCustomerRID = c.RowID 
	FROM dbo.Customer c
	INNER JOIN dbo.PitTranCust ptc ON ptc.ReferRID = c.RowID
	WHERE ptc.PitTranRID = @pPitTranRID
	
	SELECT @sCustType = CustType FROM dbo.PitTranCust WHERE PitTranRID = @pPitTranRID

	INSERT INTO #sCustomerDetail
	(	PitTranRID,
	    IDType,
	    IDNo,
	    MemberCodeID
		-- CustRemark
	)
	SELECT 
		@pPitTranRID,
		cid.IDType,
		cid.IDNo,
		ISNULL(cmc.MemberCodeID, '')
		-- CASE WHEN @sCustType = '' THEN '' ELSE c.CustRemark END
	FROM dbo.Customer c
	INNER JOIN dbo.CustomerID cid 
		ON c.RowID = cid.CustomerRID
	LEFT JOIN dbo.CustomerMemberClub cmc 
		ON c.RowID = cmc.CustomerRID
	WHERE 
		c.RowID = @sCustomerRID

	-- get CustRemark according to agentType

	-- check AgentType
	SELECT @sAgentType = AgentType 
	FROM dbo.PitTran WHERE RowID = @pPitTranRID
	IF @sAgentType <> 'AGENT' 
	BEGIN
		SET @sCustRemark = N'';
	END
	ELSE BEGIN
		-- this block handles the case of non GAMBLERS, this means PitTranCust may have a CUST or WALkIN
		-- so we need to check if @sCustomerRID is NULL or not
		IF @sCustomerRID IS NOT NULL
		BEGIN
			-- FOR 'CUST' GET directly from dbo.Customer
			SELECT 
				@sCustRemark = c.CustRemark
			FROM dbo.Customer c
			WHERE 
				c.RowID = @sCustomerRID
		END
		ELSE
		BEGIN
			-- FOR 'WALKIN' GET directly from dbo.PitTranCust
			SELECT 
				@sCustRemark = ptc.CustRemark
			FROM dbo.PitTranCust ptc
			WHERE 
				ptc.PitTranRID = @pPitTranRID 
		END
	END



	
	INSERT INTO #sPitCustTmpList
	(
		PitTranRID,
		CustType,
		ReferRID,
		AuthName,
		AuthNickName,
		AuthNameDisplay,
		IsCust
	)
	SELECT 
		ptc.PitTranRID,
		ptc.CustType,
		ptc.ReferRID,
		ptc.CustName,
		ptc.NickName AS CustNickName,
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN	' (' + ptc.NickName + ')'	ELSE ''	END AS AuthNameDisplay,
		ptc.IsCust
	FROM dbo.PitTranCust ptc
	WHERE ptc.PitTranRID = @pPitTranRID AND ptc.CustType IN ( 'OWNER', 'BOSS', 'AUTH' );



	-- 拎戶主, 幕老, 伙記名
	UPDATE spctl
	SET spctl.AuthName = ma.wCName,
		spctl.AuthNickName = ma.wNickName,
		AuthNameDisplay = ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType IN ( 'OWNER', 'BOSS', 'AUTH' );

	
	INSERT INTO #sPitCustList
	(
		PitTranRID,
		CustType,
		AuthNameDisplay,
		IsCust,
		IsNotCustCount
	)
	SELECT 
		spctl.PitTranRID,
		spctl.CustType,
		STRING_AGG(spctl.AuthNameDisplay,  N'、 ') AS CustName_Display,
		spctl.IsCust,
		0
	FROM #sPitCustTmpList spctl
	GROUP BY 
		spctl.PitTranRID,
		spctl.CustType,
		spctl.IsCust

	;WITH ctePitTranCustIsCustList AS (
	SELECT 
	PitTranRID,
	COUNT(1) AS IsNotCustCount FROM #sPitCustTmpList
	WHERE IsCust = 'N'
	GROUP BY PitTranRID
	)

	UPDATE spct 
	SET spct.IsNotCustCount = cptcil.IsNotCustCount
	FROM #sPitCustList spct
	INNER JOIN ctePitTranCustIsCustList cptcil
	ON cptcil.PitTranRID = spct.PitTranRID

	

	-------------------
	-- 係PitPad修改先出
	-- 最上一次係IPAD 修改先出     ( X )
	-- 出最後IPAD 修改既人         ( O )
	;WITH 
	cteIPADTempTable AS (
		SELECT 
		ROW_NUMBER() OVER( ORDER BY pts.UpdDT DESC ) AS RowNum,
		pts.PitTranRID,
		mu.wCName AS PitPadStaffCName,
		pr.MachineName AS MachineName,
		pts.UpdDT AS PitPadUpdDT,
		'' AS PitPadStatus -- add later
		FROM dbo.PitTranSMS pts
		LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = pts.UpdBy
		LEFT JOIN dbo.PitRegister pr ON pr.MacAddress = pts.MacAddress
		WHERE 
		pts.InputType = 'PITPAD'
		AND 
		pts.PitTranRID = @pPitTranRID
	)
	,cteIPADDetail AS(
		SELECT 
		PitTranRID,
		PitPadStaffCName,
		MachineName,
		PitPadUpdDT,
		PitPadStatus
		FROM cteIPADTempTable ciptt
		WHERE ciptt.RowNum = 1
	)
	------------------
	SELECT
		pt.RowID AS PitTranRID,
		ISNULL(srtdtl.CapitalAmt, 0) AS CapitalAmt,
		ISNULL(srtd.WinLoss, 0) AS WinLoss,
		ISNULL(srtdtl.Rolling, 0) AS Rolling,
		ISNULL(srtd.AgentTranType, '') AS AgentTranType,
		ISNULL(srtd.TelBetSessionID, 0) AS TelBetSessionID,
		ISNULL(srtd.RefNoBPlay, '') AS RefNoBPlay,
		ISNULL(srtd.RefNoOperate, '') AS RefNoOperate,
		ISNULL(srtd.Ratio, 0) AS Ratio,
		ISNULL(srtd.RollTranStatus, '') AS RollTranStatus,   
	    ISNULL(scd.IDType, '') AS IDType,
		ISNULL(scd.IDNo, '') AS IDNo,
		ISNULL(scd.MemberCodeID, '') AS MemberCodeID,
	  	@sCustRemark AS CustRemark,
		ISNULL(srtd.PitAuthType, '') AS PitAuthType,
		ISNULL(cipadd.PitPadStaffCName, '') AS PitPadStaffCName,
		ISNULL(cipadd.MachineName, '') AS MachineName,
		ap.Photo,
		cipadd.PitPadUpdDT,
		'' AS PitPadStatus,
		ISNULL(spcl.AuthNameDisplay, '') AS AuthNameDisplay,
	    srtd.InDateTime,
	    srtd.OutDateTime,
		ISNULL(srtd.ShowType,'') AS ShowType,
		ISNULL(spts.FollowBy, 0) AS FollowBy,
		ISNULL(spts.IsTableUp, '') AS IsTableUp,
		ISNULL(spts.PitTranSeatUUID, '') AS PitTranSeatUUID,
		pt.AdmissionID,
		pt.PitDate,
		pt.IsNextShiftCheckIn,
		pt.IsNextShiftCheckOut,
		pt.CheckOutPitDate,
		ISNULL(mlu.wTitle, N'') AS AgentTypeDisplay
	FROM dbo.PitTran pt
	LEFT JOIN #sRollTranDetail srtd ON pt.RowID = srtd.PitTranRID
	LEFT JOIN #sCustomerDetail scd ON pt.RowID = scd.PitTranRID
	LEFT JOIN #sRollTranDtl srtdtl ON pt.RowID = srtdtl.PitTranRID
	LEFT JOIN cteIPADDetail cipadd ON cipadd.PitTranRID = srtd.PitTranRID 
	LEFT JOIN #sAgentPhoto ap ON pt.RowID = ap.PitTranRID
	LEFT JOIN #sPitCustList spcl ON pt.RowID = spcl.PitTranRID
	AND ((Iscust = 'N') OR (spcl.CustType IN ('BOSS', 'OWNER') AND Iscust = 'Y' AND spcl.IsNotCustCount = 0))
	LEFT JOIN #sPitTranSeat spts ON pt.RowID = spts.PitTranRID
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON pt.AgentType = mlu.wCode AND mlu.wType = 'ACCT_AGENTTYPE'
	 WHERE 
		--((pt.AgentType = 'AGENT' AND spcl.CustType IN ('CUST', 'WALKIN', 'AUTH'))
		--OR pt.AgentType = 'GAMBLERS' AND spcl.CustType IN ('OWNER', 'BOSS'))
		--AND 
		pt.RowID = @pPitTranRID 
	


	IF OBJECT_ID('tempdb..#sRollTranDetail') IS NOT NULL 
		DROP TABLE #sRollTranDetail
	IF OBJECT_ID('tempdb..#sCustomerDetail') IS NOT NULL 
		DROP TABLE #sCustomerDetail
	IF OBJECT_ID('tempdb..#sCustTypeList') IS NOT NULL 
			DROP TABLE #sCustTypeList
	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL 
		DROP TABLE #sRollTranDtl
	IF OBJECT_ID('tempdb..#sAgentPhoto') IS NOT NULL 
		DROP TABLE #sAgentPhoto
	IF OBJECT_ID('tempdb..#stmpRollTranDtl') IS NOT NULL 
		DROP TABLE #stmpRollTranDtl
	IF OBJECT_ID('tempdb..#sPitCustTmpList') IS NOT NULL 
		DROP TABLE #sPitCustTmpList
	IF OBJECT_ID('tempdb..#sPitCustList') IS NOT NULL 
		DROP TABLE #sPitCustList
	IF OBJECT_ID('tempdb..#sPitTranSeat') IS NOT NULL 
		DROP TABLE #sPitTranSeat
END

GO
