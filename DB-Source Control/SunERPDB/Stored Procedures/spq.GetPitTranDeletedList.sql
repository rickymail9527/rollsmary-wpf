SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranDeletedList]
/*
	Description:
	************
	場面V3 操作新增  查看刪除記錄 popup
	只顯示場面日期為當天的數。


	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetPitTranDeletedList] 18, '1800000001', '' , ''

	*/
    @pCompNo			INT,
	@pCageCodeIn		VARCHAR(14),
	@pPitDate			DATE,
	@pAgentCodeIn		VARCHAR(14) = ''
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		PitTranRID			BIGINT, 
		AgentCodeDisplay	NVARCHAR(500), -- 戶口
		AgentCName			NVARCHAR(50), -- 戶口名稱
		AuthName			NVARCHAR(500), -- 操作人
		RollTranNo			VARCHAR(14), -- for frontend to call api -- added on 24/02/2020
		CustomerRID			BIGINT, -- for frontend to call api -- added on 24/02/2020
		PitDate				DATE,  -- for frontend to call api -- added on 24/02/2020
		CheckInDT			DATETIME2(7), -- 入場時間
		DeleteDT			DATETIME2(7), -- 刪除時間 (UpdDT)
		UpdByCName			NVARCHAR(30), -- 場面操作人

	)
	*/
	DECLARE 
		@sCompNo				INT				= @pCompNo,
        @sCageCodeIn			VARCHAR(14)		= @pCageCodeIn,
        @sPitDate				DATE			= ISNULL(@pPitDate,''),
		@sAgentCodeIn			VARCHAR(14)		= @pAgentCodeIn,
		@sCurShiftEndDT			DATETIME2(7)

	SET @sCurShiftEndDT = dbo.fnShiftCurrEndDT()

	--如果冇入@pPitDate, 拎現更 (preload setting)
	IF @sPitDate = ''
	BEGIN
		SELECT 
			@sPitDate = ps.PitDate
		FROM dbo.PitShift ps
		WHERE 
			ps.CompNo = @sCompNo
			AND ps.CageCodeIn = @sCageCodeIn
			AND ((ps.EndDT = @sCurShiftEndDT)
			OR (ps.PitDate = @sPitDate AND @sPitDate <> ''))
	END

	CREATE TABLE #sTmpResult (
		PitTranRID			BIGINT, 
		RollTranNo			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(500), -- 戶口
		AgentCName			NVARCHAR(50), -- 戶口名稱
		AuthName			NVARCHAR(500), -- 操作人
		PitDate				DATE, -- added on 24/02/2020
		CheckInDT			DATETIME2(7), -- 入場時間
		DeleteDT			DATETIME2(7), -- 刪除時間 (UpdDT)
		UpdByCName			NVARCHAR(30), -- 場面操作人
	);


	CREATE TABLE #sPitAuthNameList (
		PitTranRID			BIGINT,
		AuthName	NVARCHAR(500),
	)


	INSERT INTO #sTmpResult
	(
	    PitTranRID,
		RollTranNo,
	    AgentCodeDisplay,
	    AgentCName,
	    AuthName,
		PitDate,
	    CheckInDT,
	    DeleteDT,
	    UpdByCName
	)
	SELECT
	pt.RowID AS PitTranRID,
	pt.RollTranNo,
	ma.wAgentCode_Display  AS AgentCodeDisplay,
	ma.wCName AS AgentCName,
	N'' AS AuthName,
	pt.PitDate, -- added on 24/02/2020
	pt.CheckInDT,
	pt.UpdDT AS DeleteDT,
	mu.wCName AS UpdByCName
	FROM dbo.PitTran pt
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = pt.AgentCodeIn
	INNER JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = pt.UpdBy
	WHERE
	pt.CompNo = @sCompNo
	AND
    pt.CageCodeIn = @sCageCodeIn
	AND 
	pt.PitDate = @sPitDate
	AND
	(@sAgentCodeIn = '' OR pt.AgentCodeIn = @sAgentCodeIn)
	AND 
	pt.RecStatus = 'D'



	;WITH ctetmpAgentName AS (
		SELECT 
		ptc.PitTranRID,
		ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END AS AuthName,
		ptc.IsCust
		FROM dbo.PitTranCust ptc
		INNER JOIN #sTmpResult sstr
			ON ptc.PitTranRID = sstr.PitTranRID
		INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.RowID = ptc.ReferRID
		WHERE 
			ptc.CustType IN ( 'OWNER', 'BOSS', 'AUTH' )
	),
	ctePitTranCustIsCustList AS (
	SELECT 
	PitTranRID,
	COUNT(1) AS IsNotCustCount 
	FROM ctetmpAgentName
	WHERE IsCust = 'N'
	GROUP BY PitTranRID
	)
	INSERT INTO #sPitAuthNameList
	(
	    PitTranRID,
	    AuthName
	)
	SELECT 
	ctan.PitTranRID,
	STRING_AGG(ctan.AuthName,  N'、 ') AS AuthName
	FROM ctetmpAgentName ctan
	LEFT JOIN ctePitTranCustIsCustList cptcil
	ON ctan.PitTranRID = cptcil.PitTranRID
	WHERE ( ctan.IsCust = 'N' OR (ctan.IsCust = 'Y' AND cptcil.PitTranRID IS NULL))
	GROUP BY ctan.PitTranRID


	;WITH cteAgentRollData AS (
		SELECT DISTINCT
		PitTranRID,
		ISNULL(ertd.wSection, 1) AS Section,
		ISNULL(ert.wCardCode, '') AS CardCode
		FROM RollsMary.dbo.eRollTran ert
		LEFT JOIN RollsMary.dbo.eRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		INNER JOIN #sTmpResult sstr
			ON ert.wTranNo = sstr.RollTranNo
	)
	SELECT
    sstr.PitTranRID,
	sstr.AgentCodeDisplay + cteard.CardCode + CASE WHEN ISNULL(cteard.Section, 0) != 0 THEN ' (' + CAST(cteard.Section AS VARCHAR(3)) + ')' ELSE '' END AS AgentCodeDisplay,
	sstr.AgentCName,
	ISNULL(spanl.AuthName, N'') AS AuthName,
	sstr.RollTranNo, -- added on 24/02/2020
	ISNULL(ptc.ReferRID, 0 ) AS CustomerRID, -- added on 24/02/2020
	sstr.PitDate, -- added on 24/02/2020
	sstr.CheckInDT,
	sstr.DeleteDT,
	sstr.UpdByCName
	FROM #sTmpResult sstr
	LEFT JOIN cteAgentRollData cteard 
		ON  cteard.PitTranRID = sstr.PitTranRID
	LEFT JOIN #sPitAuthNameList spanl
		ON spanl.PitTranRID = sstr.PitTranRID
	LEFT JOIN dbo.PitTranCust ptc
		ON ptc.PitTranRID = sstr.PitTranRID AND ptc.CustType = 'CUST'
	ORDER BY sstr.CheckInDT DESC

		
	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL 
		DROP TABLE #sTmpResult	

	IF OBJECT_ID('tempdb..#sPitAuthNameList') IS NOT NULL 
		DROP TABLE #sPitAuthNameList	
END
GO
