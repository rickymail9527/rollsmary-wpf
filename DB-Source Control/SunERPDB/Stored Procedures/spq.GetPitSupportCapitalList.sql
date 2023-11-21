SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitSupportCapitalList]
(
	/*
		[PitSupport - 場面V3] 改本金功能 main list
		exec [spq].[GetPitSupportCapitalList]
		@pFilterJson = N'
		{
			"CompNo": 10,
			"PitDate": "2019-03-28",
			"AgentCodeIn": "1000010180"
		}'
	*/
	@pFilterJson					NVARCHAR(MAX)	= ''				-- 普通Filter Json			
)
AS
BEGIN 
	SET NOCOUNT ON;

--DECLARE @pFilterJson NVARCHAR(MAX) = N'
--		{
--			"CompNo": 10,
--			"PitDate": "2019-03-28",
--			"AgentCodeIn": "1000010180"
--		}'

	/*
		DECLARE @RtnResult TABLE  (
		RowID				BIGINT,
		SeatDisplay			NVARCHAR(50),
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),		
		AgentNameDisplay	NVARCHAR(100),
		CheckInDT			DATETIME2(7),
		RollTranCheckOutDT	DATETIME2(7), -- nullable
		Remark				NVARCHAR(500),
		CapitalAmtDisplay	NVARCHAR(1000),
		LeaveAmtDisplay	NVARCHAR(1000),
		PitStatus			CHAR(1)
		)
	*/
	CREATE TABLE #sTmpResult (
	RowID				BIGINT,
	SeatDisplay			NVARCHAR(50),
	AgentCodeIn			VARCHAR(14),
	AgentCodeDisplay	NVARCHAR(30),		
	AgentNameDisplay	NVARCHAR(100),
	CheckInDT			DATETIME2(7),
	RollTranCheckOutDT	DATETIME2(7),
	Remark				NVARCHAR(500),
	CapitalAmtDisplay	NVARCHAR(1000),
	PitStatus			CHAR(1)
	
	)
	
	DECLARE
		@sFilterJson					NVARCHAR(MAX)	= ISNULL(@pFilterJson, ''),		-- Filter

		-- Filter
		@sAgentCodeIn				VARCHAR(14) = '',-- 戶口號碼
		@sCompNo					INT = 0,		-- 部門
		@sPitDate					DATE = ''		-- 更期
	



	IF (@sFilterJson <> '') BEGIN
		SELECT 
			-- ***基本
			@sAgentCodeIn = ISNULL(AgentCodeIn, ''), --
			@sCompNo = ISNULL(CompNo, 0), --
			@sPitDate = ISNULL(PitDate, '')
		FROM OPENJSON(@sFilterJson) 
		WITH (			 	  
			-- ***基本
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
			CompNo					INT				'$.CompNo', 	
			PitDate					DATE			'$.PitDate'
		);
	END

	INSERT INTO #sTmpResult
	(
	    RowID,
	    SeatDisplay,
	    AgentCodeIn,
	    AgentCodeDisplay,
	    AgentNameDisplay,
	    CheckInDT,
	    RollTranCheckOutDT,
	    Remark,
	    CapitalAmtDisplay,
	    PitStatus
	)
	
	SELECT pt.RowID, 
	mt.wTableCName + ' (' + CASE WHEN pts.SeatType = 'SIT' THEN CAST(pts.SeatID AS VARCHAR(1)) ELSE N'企' END + ')' AS Seat_Display,
	pt.AgentCodeIn,
	ma.wAgentCode_Display AS AgentCodeDisplay,
	ma.wCName + ' ' + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END ,
	pt.CheckInDT, 
	ert.wOutDateTime AS RollTranCheckOutDT, 
	pt.Remark , 
	'' ,
	pt.RecStatus
	FROM dbo.PitTran AS pt 
	INNER JOIN RollsMary.dbo.mAgent AS ma
	ON ma.wAgentCodeIn = pt.AgentCodeIn
	inner JOIN dbo.PitTranSeat AS pts
	ON pt.RowID = pts.PitTranRID
	INNER JOIN RollsMary.dbo.mTable AS mt
	ON mt.RowID = pts.TableRID
	AND mt.wStatus = 'O'
	LEFT JOIN RollsMary.dbo.eRollTran AS ert
	ON pt.RollTranNo = ert.wTranNo
	WHERE (pt.CompNo = @sCompNo)
	AND (pt.AgentCodeIn = @sAgentCodeIn OR @sAgentCodeIn = '')
	AND (pt.PitDate = @sPitDate)	
	AND pt.RecStatus != 'D'
	AND pts.RecStatus = 'A'
	
	;WITH cteCapitalList AS (
		SELECT ptc.PitTranRID, ptc.Amt, ptc.AmtType, ptc.RecType, ptc.LeaveAction FROM dbo.PitTranCapital AS ptc
		INNER JOIN #sTmpResult AS st 
		ON ptc.PitTranRID = st.RowID
		WHERE ptc.RecStatus = 'A'
		--AND ptc.RecType = 'CAPITAL'
	),
	cteCapitalDisplayList AS (
		SELECT
		ccl.PitTranRID,
		ccl.Amt,
		CASE WHEN ccl.RecType = 'CAPITAL' THEN CAST(FORMAT(ccl.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '') ELSE 
			ISNULL(lui2.Title, '') + CAST(FORMAT(ccl.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui3.Title, '')
		END AS AmtDisplay,
		ccl.RecType
	FROM cteCapitalList ccl
	LEFT JOIN dbo.LookUpItem lui
		ON lui.RecCode = ccl.AmtType
		AND lui.RecType = 'PIT_CAPITAL_TYPE'
	LEFT JOIN dbo.LookUpItem lui2
		ON lui2.RecCode = ccl.LeaveAction
		AND lui2.RecType = 'PIT_LEAVE_ACTION'
	LEFT JOIN dbo.LookUpItem lui3
		ON lui3.RecCode = ccl.AmtType
		AND lui3.RecType = 'PIT_LEAVE_TYPE'
	)
	,cteCapitalDisplay AS(
	SELECT 
		ccdl.PitTranRID,
		ccdl.RecType,
		STRING_AGG(ccdl.AmtDisplay, ' + ') AS CapitalAmtDisplay
	FROM cteCapitalDisplayList ccdl
	GROUP BY ccdl.PitTranRID, ccdl.RecType
	)

	SELECT st.RowID,
		   st.SeatDisplay,
           st.AgentCodeIn,
           st.AgentCodeDisplay,
		   st.AgentNameDisplay,
           st.CheckInDT,
           st.RollTranCheckOutDT,
           st.Remark,
		   -- ccd.RecType,
           ISNULL(ccd.CapitalAmtDisplay, N'') AS CapitalAmtDisplay,
		   ISNULL(ccdl.CapitalAmtDisplay, N'') AS LeaveAmtDisplay,
		   st.PitStatus
		   FROM #sTmpResult AS st 
	LEFT JOIN cteCapitalDisplay ccd 
		ON st.RowID = ccd.PitTranRID AND ccd.RecType = 'CAPITAL'
	LEFT JOIN cteCapitalDisplay ccdl 
		ON st.RowID = ccdl.PitTranRID AND ccdl.RecType = 'LEAVE'
	ORDER BY st.PitStatus, st.CheckInDT DESC
	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL 
		DROP TABLE #sTmpResult		
		

END
GO
