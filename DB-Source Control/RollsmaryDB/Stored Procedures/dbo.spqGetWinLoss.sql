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
 DECLARE
 	@sLocation		VARCHAR(50) = @pLocation,
	@sLocationGrp 	varchar(15) = @pLocationGrp ,
	@sCompNo		INT = @pCompNo,
	@sAgentCode		NVARCHAR(20) =@pAgentCode ,
	@sFDate			DATE = @pFDate,
	@sTDate			DATE = @pTDate,
	@sAmt			NUMERIC(18,4) = @pAmt,
	@sLineGrp 		nvarchar(10) = @pLineGrp,
	@sIncludeOthLineGrp nvarchar(10) = @pIncludeOthLineGrp 

  	CREATE TABLE #sPitCapital (
		PitTranRID				BIGINT,
		CapitalDisplay			NVARCHAR(1000)
	)

	CREATE TABLE #sPitLeave (
		PitTranRID		BIGINT,		
		LeaveDisplay	NVARCHAR(2000)
	)

	CREATE TABLE #sPitWinLoss (
		PitTranRID			BIGINT,
		WinLoss				NUMERIC(18,4),
		IsShiftSum			CHAR(1)
	)


	CREATE TABLE #sResultLst (
	RowID BIGINT,
	rCompNo INT, 
	rCompName NVARCHAR(30),
	rDate DATE,
	rCustName NVARCHAR(30),
	rCapitalRemark NVARCHAR(1000),
	rLeaveRemark NVARCHAR(200),
	rLikeRemark NVARCHAR(200),
	rStartTime DATETIME2(7),
	rEndTime DATETIME2(7),
	rAgentCode NVARCHAR(20),
	rAgentCode_Display NVARCHAR(30),
	rAgentCodeIn VARCHAR(14),
	rAgentCode_Old  NVARCHAR(20),
	rName NVARCHAR(50),
	rWinLoss NUMERIC(18,4),
	rWinLossHKD numeric(24,10),
	rStatus CHAR(1),
	rCustRemark NVARCHAR(200),
	wCurrCode VARCHAR(3)

	)

	CREATE TABLE #sPitTranList
(
    RowID BIGINT,
	rAgentCode NVARCHAR(20),
	rAgentCode_Display NVARCHAR(30),
	rAgentCode_Old  NVARCHAR(20),
	rAgentCodeIn VARCHAR(14),
	rCompName NVARCHAR(30),
	rDate DATE,
	rStatus CHAR(1),
	rStartTime DATETIME2(7),
	rEndTime DATETIME2(7),
	wCurrCode VARCHAR(3),
	rCompNo INT, 
	rFxRate numeric(12, 6)
); 

    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
    --------------------------------------------------------------------------------------
	declare @sYearMth varchar(6)
	Set @sCompNo = (CASE WHEN @sCompNo = 0 then 10 ELSE @sCompNo END)
	Select @sYearMth=wYear+wMonth From mSettlePeriod Where wCompNo =@sCompNo And @pTDate between wStartDate and wEndDate;	
	--------------------------------------------------------------------------------------
    -- Get Line Group Info
	Declare @sInclude smallint
	---
	IF (@sLineGrp = '' AND @sIncludeOthLineGrp = 'N')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
	END
	ELSE IF (@sLineGrp = '' AND @sIncludeOthLineGrp = 'Y')
	BEGIN
		SET @sInclude = 0;
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @sLineGrp
	END
	--SELECT * from @sLineGrpLst; return;
	--------------------------------------------------------------------------------------


	SET @sAmt = @sAmt * 10000 

	INSERT INTO #sPitTranList
	(
	    RowID,
	    rAgentCode,
	    rAgentCode_Display,
	    rAgentCode_Old,
		rAgentCodeIn,
	    rCompName,
	    rDate,
	    rStatus,
	    rStartTime,
	    rEndTime,
	    wCurrCode,
	    rCompNo,
		rFxRate
	)
	SELECT pt.RowID, ag.wAgentCode, ag.wAgentCode_Display, ag.wAgentCode_Old, r.wAgentCodeIn, c.wCName, pt.PitDate, pt.RecStatus, pt.CheckInDT, pt.CheckOutDT, pt.CurrCode, pt.CompNo, pt.FxRate FROM SUNERP.dbo.PitTran pt
	inner JOIN eRollTran r ON pt.RollTranNo = r.wTranNo 
	inner JOIN mAgent ag ON r.wAgentCodeIn = ag.wAgentCodeIn   
	inner JOIN mCompany c ON pt.CompNo = c.wCompNo 
	Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp, ag.wViewGrp)
	WHERE (@sCompNo = 0 or pt.CompNo=@sCompNo) 
	AND pt.RecStatus IN ('A', 'T')
	AND (@sAgentCode = '' or ag.wAgentCode = @sAgentCode or ag.wAgentCode_Old = @sAgentCode)
	AND pt.PitDate BETWEEN @sFDate AND @sTDate --or (pt.wEndTime is not null and pt.wEndTime between @sFDate AND @sTDate) )
	And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
	And (@sLocation = '' or c.wLocation = @sLocation)
	And (@sLocationGrp = '' or c.wLocationGrp = @sLocationGrp)
	AND ISNULL(r.wShowType,'') in ('','BX','E')	

		-- 拎最新既WinLoss			
	;WITH cteTmpPitTranRoll AS (
		SELECT 
			ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
			ptr.PitTranRID, 
			ptr.WinLoss,
			ptr.IsShiftSum
		FROM sunerp.dbo.PitTranRoll ptr	
		INNER JOIN #sPitTranList spt
			ON spt.RowID = ptr.PitTranRID
		WHERE ptr.RecStatus = 'A'
	)
	INSERT INTO #sPitWinLoss
	(
		PitTranRID,
		WinLoss,
		IsShiftSum
	)
	SELECT 
		ptr.PitTranRID,
		ptr.WinLoss,
		ptr.IsShiftSum
	FROM cteTmpPitTranRoll ptr
	WHERE 
		ptr.RowNum = 1 

	
	 INSERT INTO #sResultLst
	(
	    RowID,
	    rCompNo,
	    rCompName,
	    rDate,
	    rCustName,
	    rCapitalRemark,
	    rLeaveRemark,
	    rLikeRemark,
	    rStartTime,
	    rEndTime,
	    rAgentCode,
	    rAgentCode_Display,
	    rAgentCodeIn,
	    rAgentCode_Old,
	    rName,
	    rWinLoss,
	    rWinLossHKD,
	    rStatus,
	    rCustRemark,
	    wCurrCode
	)
	SELECT spt.RowID,
		   spt.rCompNo,
		   spt.rCompName,
		   spt.rDate,
		   ISNULL(ptc.CustName, ''),
		   '',
		   '',
		   '',
		   spt.rStartTime, 
		   spt.rEndTime,
           spt.rAgentCode,
           spt.rAgentCode_Display,
		   spt.rAgentCodeIn,
           spt.rAgentCode_Old,
		   ptc.CustName,
		   ISNULL(spwl.WinLoss,0),
		   cast((ISNULL(spwl.WinLoss, 0)*spt.rFxRate)/10000 as numeric(24,10)),     
           spt.rStatus,
		   ptc.CustRemark,
		   spt.wCurrCode   
           FROM #sPitTranList spt
		   LEFT JOIN #sPitWinLoss spwl ON spwl.PitTranRID = spt.RowID
		   LEFT JOIN sunerp.dbo.PitTranCust ptc ON ptc.PitTranRID = spt.RowID AND ptc.CustType = 'CUST'
		   WHERE ABS(ISNULL(spwl.WinLoss,0)) >= @sAmt
		
	

	;WITH cteCapitalRemark AS (		
		SELECT
			ptc.PitTranRID,
			CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '')  AS AmtDisplay
		FROM SUNERP.dbo.PitTranCapital ptc
		INNER JOIN #sResultLst srl
			ON srl.RowID = ptc.PitTranRID
		LEFT JOIN SUNERP.dbo.LookUpItem lui
			ON lui.RecCode = ptc.AmtType
			AND lui.RecType = 'PIT_CAPITAL_TYPE'
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'CAPITAL'
	)			
	INSERT INTO #sPitCapital
	(
		PitTranRID,
		CapitalDisplay
	)
	SELECT 
		clr.PitTranRID,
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
			ISNULL(lui.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui2.Title, '')  AS AmtDisplay
		FROM SUNERP.dbo.PitTranCapital ptc
		INNER JOIN #sResultLst srl
			ON srl.RowID = ptc.PitTranRID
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
	    LeaveDisplay
	)
	SELECT 
		clr.PitTranRID,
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

	UPDATE srl SET srl.rCapitalRemark = ISNULL(spc.CapitalDisplay, ''), 
	srl.rLeaveRemark = ISNULL(spl.LeaveDisplay, '')
	from #sResultLst srl
	LEFT JOIN #sPitCapital spc ON srl.RowID = spc.PitTranRID
	LEFT JOIN #sPitLeave spl ON srl.RowID = spl.PitTranRID


	SELECT RowID,
           rCompNo,
           rCompName,
           rDate,
           rCustName,
           rCapitalRemark,
           rLeaveRemark,
           rLikeRemark,
           rStartTime,
           rEndTime,
           rAgentCode,
           rAgentCode_Display,
           rAgentCodeIn,
           rAgentCode_Old,
           rName,
           rWinLoss,
           rWinLossHKD,
           rStatus,
           rCustRemark,
           wCurrCode FROM #sResultLst
		   ORDER BY rAgentCode, rStartTime

	   	IF OBJECT_ID('tempdb..#sResultLst') IS NOT NULL 
		DROP TABLE #sResultLst	

		IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital	

		IF OBJECT_ID('tempdb..#sPitLeave') IS NOT NULL 
		DROP TABLE #sPitLeave	
		
		IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
		DROP TABLE #sPitTranList	

		IF OBJECT_ID('tempdb..#sPitWinLoss') IS NOT NULL 
		DROP TABLE #sPitWinLoss	

		
 END


GO
