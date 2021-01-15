SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	上下數報表
*/
 CREATE PROCEDURE [dbo].[spqGetWinLoss]
 (
	-- exec spqGetWinLoss 'macau','mac01', 16, '', '09/01/2012', '09/10/2012', 0, 'V', 'N'
	-- exec spqGetWinLoss 16, '', '09/01/2012', '09/10/2012', 0, '', 'N'
	-- exec spqGetWinLoss 'macau','mac01', 16, '', '09/01/2012', '09/10/2012', 0, '', 'Y'
	-- exec spqGetWinLoss '','', 0, '', '06/01/2014', '07/01/2014', 0, '', 'N'
	--ZU
	-- exec spqGetWinLoss 'macau','mac01', 21, '', '04/01/2014', '04/29/2014', 0, 'ZU', 'N'
	

	@pLocation		VARCHAR(50),
	@pLocationGrp 	varchar(15),
	@pCompNo		INT,
	@pAgentCode		NVARCHAR(20),
	@pFDate			DATE,
	@pTDate			DATE,
	@pAmt			NUMERIC(18,4),
	@pLineGrp 		nvarchar(10),
	@pIncludeOthLineGrp nvarchar(10)
 )
 AS
 BEGIN
    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );

	CREATE TABLE #sPitTran (
		PitTranRID			BIGINT,
		CompNo				INT,     
		PitDate				DATE,    
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		CurrCode			VARCHAR(3),   
		FxRate				NUMERIC(9,6),     
		Remark				NVARCHAR(500),     
		RecStatus			CHAR(1),
		CustName			NVARCHAR(50),
		AgentCode			NVARCHAR(20),
		AgentCode_Display	NVARCHAR(30),
		AgentCode_Old		NVARCHAR(20),
		AgentCName			NVARCHAR(50)
	)

	CREATE TABLE #sPitCapital (
		PitTranRID		BIGINT,		
		CapitalAmt		NUMERIC(22,4),
		CapitalDisplay	NVARCHAR(2000)
	)

	CREATE TABLE #sPitLeave (
		PitTranRID		BIGINT,
		LeaveAmt		NUMERIC(22,4),
		LeaveDisplay	NVARCHAR(2000)
	)

    --------------------------------------------------------------------------------------
	declare @sYearMth varchar(6), @sCompNo int
	Set @sCompNo = (CASE WHEN @pCompNo = 0 then 10 ELSE @pCompNo END)
	Select @sYearMth=wYear+wMonth From mSettlePeriod Where wCompNo =@sCompNo And @pTDate between wStartDate and wEndDate;	
	--------------------------------------------------------------------------------------
    -- Get Line Group Info
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '' AND @pIncludeOthLineGrp = 'N')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
	END
	ELSE IF (@pLineGrp = '' AND @pIncludeOthLineGrp = 'Y')
	BEGIN
		SET @sInclude = 0;
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
	--SELECT * from @sLineGrpLst; return;
	--------------------------------------------------------------------------------------

	INSERT INTO #sPitTran
	(
	    PitTranRID,
	    CompNo,
	    PitDate,
	    CheckInDT,
	    CheckOutDT,
	    AgentCodeIn,
	    RollTranNo,
	    CurrCode,
	    FxRate,
	    Remark,
	    RecStatus,
		CustName,
		AgentCode,
		AgentCode_Display,
		AgentCode_Old,
		AgentCName
	)
	SELECT 
		pt.RowID,
        pt.CompNo,       
        pt.PitDate,        
        pt.CheckInDT,
        pt.CheckOutDT,
        pt.AgentCodeIn,
        pt.RollTranNo,
        pt.CurrCode,        
        pt.FxRate,        
        pt.Remark,        
        CASE WHEN pt.RecStatus = 'A' THEN 'O' ELSE 'C' END, -- 轉返跟舊既Status
		ptc.CustName,
		ag.wAgentCode,
		ag.wAgentCode_Display,
		ag.wAgentCode_Old,
		ag.wCName
	FROM SUNERP.dbo.PitTran pt
	INNER JOIN eRollTran r 
		ON pt.RollTranNo = r.wTranNo 
	INNER JOIN mAgent ag 
		ON pt.AgentCodeIn = ag.wAgentCodeIn
	Left Join @sLineGrpLst g 
		ON g.wLineGrp in (ag.wLineGrp, ag.wViewGrp)
	LEFT JOIN SUNERP.dbo.PitTranCust ptc
		ON ptc.PitTranRID = pt.RowID
		AND ((pt.AgentType = 'AGENT' AND ptc.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
			OR pt.AgentType = 'GAMBLERS' AND ptc.CustType IN ('OWNER', 'BOSS', 'TELBCUST')) 
	WHERE 
		(@pCompNo = 0 or pt.CompNo=@pCompNo) 
		AND pt.PitDate BETWEEN @pFDate AND @pTDate
		AND pt.RecStatus <> 'D'
		AND (@pAgentCode = '' or ag.wAgentCode = @pAgentCode or ag.wAgentCode_Old = @pAgentCode)
		AND ISNULL(r.wShowType,'') in ('','BX','E')	
		AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))

	;WITH cteCapitalRemark AS (
		SELECT
			ptc.PitTranRID,
			ptc.Amt,
			CAST(CONVERT(DOUBLE PRECISION, ptc.Amt / 10000) AS VARCHAR(10)) + ISNULL(lui.Title, '') AS AmtDisplay
		FROM SUNERP.dbo.PitTranCapital ptc
		INNER JOIN #sPitTran sptl
			ON sptl.PitTranRID = ptc.PitTranRID
		LEFT JOIN SUNERP.dbo.LookUpItem lui
			ON lui.RecCode = ptc.AmtType
			AND lui.RecType = 'PIT_CAPITAL_TYPE'
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'Capital'
	)
	INSERT INTO #sPitCapital
	(
	    PitTranRID,
		CapitalAmt,
	    CapitalDisplay
	)
	SELECT 
		clr.PitTranRID,
		SUM(clr.Amt),
		STUFF(
			(SELECT 
				clr2.AmtDisplay + N' + '
				FROM cteCapitalRemark clr2
				WHERE 
					clr2.PitTranRID = clr.PitTranRID
				FOR XML PATH (''))
				, 1, 0, '')  AS CustName_Display
	FROM cteCapitalRemark clr
	GROUP BY clr.PitTranRID

	UPDATE srll SET srll.CapitalDisplay = LEFT(srll.CapitalDisplay, LEN(srll.CapitalDisplay)-1)
	FROM #sPitCapital srll
	WHERE LEN(srll.CapitalDisplay) > 2

		
	;WITH cteLeaveRemark AS (
		SELECT
			ptc.PitTranRID,
			ptc.Amt,
			ISNULL(lui.Title, '') + CAST(CONVERT(DOUBLE PRECISION, ptc.Amt / 10000) AS VARCHAR(10)) + ISNULL(lui2.Title, '') AS AmtDisplay
		FROM SUNERP.dbo.PitTranCapital ptc
		INNER JOIN #sPitTran sptl
			ON sptl.PitTranRID = ptc.PitTranRID
		LEFT JOIN SUNERP.dbo.LookUpItem lui
			ON lui.RecCode = ptc.LeaveAction
			AND lui.RecType = 'PIT_LEAVE_ACTION'
		LEFT JOIN SUNERP.dbo.LookUpItem lui2
			ON lui2.RecCode = ptc.AmtType
			AND lui2.RecType = 'PIT_LEAVE_TYPE'
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'LEAVE'
	)
	INSERT INTO #sPitLeave
	(
	    PitTranRID,
		LeaveAmt,
	    LeaveDisplay
	)
	SELECT 
		clr.PitTranRID,
		SUM(clr.Amt),
		STUFF(
			(SELECT 
				clr2.AmtDisplay + N' + '
				FROM cteLeaveRemark clr2
				WHERE 
					clr2.PitTranRID = clr.PitTranRID
				FOR XML PATH (''))
				, 1, 0, '')  AS CustName_Display
	FROM cteLeaveRemark clr
	GROUP BY clr.PitTranRID

	UPDATE srll SET srll.LeaveDisplay = LEFT(srll.LeaveDisplay, LEN(srll.LeaveDisplay)-1)
	FROM #sPitLeave srll
	WHERE LEN(srll.LeaveDisplay) > 2


	SET @pAmt = @pAmt * 10000 
	SELECT a.PitTranRID AS RowID, a.CompNo AS rCompNo, c.wCName AS rCompName,
		a.PitDate AS rDate,isnull(a.CustName,'') AS rCustName, ISNULL(spc.CapitalDisplay, '') AS rCapitalRemark,
			ISNULL(spl.LeaveDisplay, '') AS rLeaveRemark, '' AS rLikeRemark, CheckInDT AS rStartTime, 
			ISNULL(a.CheckOutDT,GETDATE()) AS rEndTime, a.AgentCode AS rAgentCode, a.AgentCode_Display AS rAgentCode_Display, a.AgentCodeIn AS rAgentCodeIn,
			a.AgentCode_Old as rAgentCode_Old,
			a.AgentCName  AS rName,
			(ISNULL(spl.LeaveAmt, 0) - ISNULL(spc.CapitalAmt, 0))/10000 AS rWinLoss, cast(((ISNULL(spl.LeaveAmt, 0) - ISNULL(spc.CapitalAmt, 0))*a.FxRate)/10000 as numeric(24,10)) AS rWinLossHKD, 
			a.RecStatus AS rStatus, a.Remark AS rCustRemark,a.CurrCode AS wCurrCode
	FROM #sPitTran a 	   
	inner JOIN mCompany c ON a.CompNo = c.wCompNo 
	LEFT JOIN #sPitCapital spc ON spc.PitTranRID = a.PitTranRID
	LEFT JOIN #sPitLeave spl ON spl.PitTranRID = a.PitTranRID
	WHERE 
		abs((ISNULL(spl.LeaveAmt, 0) - ISNULL(spc.CapitalAmt, 0))) >= @pAmt 		
		AND (@pLocation = '' or c.wLocation = @pLocation)
		AND (@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)
	order by a.AgentCode, a.CheckInDT 

	IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL 
		DROP TABLE #sPitTran

	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital

	IF OBJECT_ID('tempdb..#sPitLeave') IS NOT NULL 
		DROP TABLE #sPitLeave
end
GO
