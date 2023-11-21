SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/* 
	EXEC [dbo].[spqGetAgWLYearMth] 'macau', 'mac01', 0, '', '201401', '' 
	EXEC [dbo].[spqGetAgWLYearMth] 'macau', 'mac01', 0, '', '201404', 'ZU' 
*/

 /*上下數月結總表*/
 CREATE PROCEDURE [dbo].[spqGetAgWLYearMth]
 (
	@pLocation		VARCHAR(50)='macau',
	@pLocationGrp	VARCHAR(15)='mac01',
	@pCompNo		INT,
	@pAgentCode		NVARCHAR(20),
	@pYearMth		VARCHAR(6),
	@pLineGrp		NVARCHAR(10)
 )
 AS
 BEGIN
	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14),
	@sDateTime VARCHAR(20); -- added on 14/06/2019

	-- added on 14/06/2019
	-- to narrow down the scope, first get the agentcodein in PitTran confined by @pCompNo,  @pCageCodeIn , @pAgentCodeIn
	CREATE TABLE #sPitTran(
		RowID			BIGINT,
		CompNo			INT,
		CageCodeIn		VARCHAR(14), 
		AgentCodeIn		VARCHAR(14),
		CheckOutPitDate	DATE,
		RollTranNo		VARCHAR(14),
		CurrCode		VARCHAR(3)
	);
	-- this is a temp table for PitTranRoll with Arch records (if any)
	CREATE TABLE #sPitWinLoss(
		RowID		BIGINT, 
		wCompNo		INT,
		wCageCodeIn	VARCHAR(14), 
		wWinLoss	NUMERIC(18,4), 
		-- wStartTime	DATETIME2(7), -- crtTimeStamp
		wCurrCode	VARCHAR(3),
		wRollTranNo	VARCHAR(14)
	);

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	--------------------------------

	-- logic reference from 
	SET @sDateTime = CONCAT(@pYearMth, '01'); -- added on 11/06/2019

	-- added on 11/06/2019
	DECLARE
	@sLastDayOfMonth DATE =  EOMONTH ( @sDateTime),
	@sLastDayOfPrevMonth DATE =  EOMONTH ( @sDateTime , -1);

	--Declare @sAmtUnit NUMERIC(18,4) = 10000
	--Declare @sYear varchar(4), @sMonth varchar(2)
 --   Set @sYear = left(@pYearMth,4);
 --   Set @sMonth = substring(@pYearMth,5,2);

	declare @exAgentList table (rAgentCodeIn varchar(14))
	--- add exclude counter linegrp agent
	INSERT INTO @exAgentList(rAgentCodeIn)	
		SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn)

	-- added on 11/06/2019
	-- Notice the @pCageCodeIn filter is not here in this SP
	---------------NEW LOGIC HERE------------------
	INSERT INTO #sPitTran
	(
		RowID,
		CompNo,
		CageCodeIn,
	    AgentCodeIn,
	    CheckOutPitDate,
		RollTranNo,
		CurrCode
	)
	SELECT
		pt.RowID,
		pt.CompNo,
		pt.CageCodeIn,
		pt.AgentCodeIn,
	    pt.CheckOutPitDate,
		pt.RollTranNo,	-- this is needed to join dbo.eRollTran
		pt.CurrCode
	FROM SUNERP.dbo.PitTran pt
	WHERE
		(@pCompNo = 0 or pt.CompNo = @pCompNo)
	AND pt.CheckOutPitDate > @sLastDayOfPrevMonth AND pt.CheckOutPitDate <= @sLastDayOfMonth
	AND pt.RecStatus <> 'D'

	;WITH ctePitWinLoss AS(
		SELECT 
			ptc.PitTranRID AS RowID,
			SUM(ptc.Amt * CASE WHEN ptc.RecType = 'CAPITAL' THEN -1 ELSE 1 END) AS Winloss
		FROM #sPitTran spt 
		INNER JOIN SUNERP.dbo.PitTranCapital ptc ON ptc.PitTranRID = spt.RowID
		WHERE 
		ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	)
	INSERT INTO #sPitWinLoss
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
	    wWinLoss,
	    wCurrCode,
	    wRollTranNo
	)
	SELECT 
	spt.RowID, 
	spt.CompNo AS wCompNo, 
	spt.CageCodeIn AS wCageCodeIn,
	cpwl.WinLoss AS wWinLoss,
	spt.CurrCode AS wCurrCode,
	spt.RollTranNo AS wRollTranNo
	FROM #sPitTran spt
	INNER JOIN 
	ctePitWinLoss cpwl ON spt.RowID = cpwl.RowID 
	------------------- END OF NEW LOGIC



	--- add win/loss transaction
	declare @taWL table
	(
		wRowId bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wAgentCodeIn varchar(14),
		wWAmt NUMERIC(18,4) null,
		wLAmt NUMERIC(18,4) null,
		wCurrCode varchar(3)
	)
	---
	Insert into @taWL(wCompNo, wAgentCodeIn, wWAmt, wLAmt,wCurrCode)
		SELECT a.wCompNo, ag.wAgentCodeIn, sum(CASE WHEN a.wWinLoss >= 0 THEN a.wWinLoss ELSE 0 END),sum(CASE WHEN a.wWinLoss < 0 THEN a.wWinLoss ELSE 0 END),a.wCurrCode
		FROM #sPitWinLoss a  -- old TABLE: eCustWinLossTran a 
			--inner join mSettlePeriod p on p.wCompNo = a.wCompNo And a.wStartTime between p.wStartDate and p.wEndDate
			inner join eRollTran r on  r.wTranNo = a.wRollTranNo
			inner join mAgent ag on r.wAgentCodeIn = ag.wAgentCodeIn
			left join mCompany mc on a.wCompNo = mc.wCompNo
		WHERE 
			--(@pCompNo = 0 or a.wCompNo = @pCompNo) -- old filter
			--and (@pAgentCode = '' or ag.wAgentCode = @pAgentCode) -- old filter
			--and	
			(@pLineGrp = '' OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
			--and p.wYear = @sYear  -- old filter
			--and p.wMonth = @sMonth -- old filter
			and ag.wType ='Agent'
			and (@pLocation='' or mc.wLocation = @pLocation)
			and (@pLocationGrp='' or mc.wLocationGrp = @pLocationGrp)
			AND ISNULL(r.wShowType,'') in ('','BX','E')
		Group by a.wCompNo, ag.wAgentCodeIn,a.wCurrCode

	--- delete exclude line group agent
	if @pLineGrp = '' begin
		delete from @taWL 
			from @taWL m 
			where m.wAgentCodeIn in (SELECT rAgentCodeIn FROM @exAgentList)
	end
	else begin
		delete from @taWL 
			from @taWL m inner join mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
			where wLineGrp <> ag.wLineGrp 
	end

	--- Show result
	if @pCompNo = 0 begin
		select 'D' as RecType, m.wCompNo, c.wCName as wCompName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentName, m.wAgentCodeIn, m.wWAmt as wWinAmt, m.wLAmt as wLosAmt, 
				(m.wWAmt+m.wLAmt) as wTotAmt, ag.wSort1, ag.wSort2, ag.wSort3,m.wCurrCode
		from @taWL m
			inner join mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
			inner join mCompany c on m.wCompNo = c.wCompNo
		union
		select 'S' as RecType, 0 as wCompNo, N'集團' as wCompName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentName, m.wAgentCodeIn, sum(m.wWAmt) as wWinAmt, sum(m.wLAmt) as wLosAmt, 
				sum(m.wWAmt+m.wLAmt) as wTotAmt, ag.wSort1, ag.wSort2, ag.wSort3,m.wCurrCode
		from @taWL m
			inner join mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
		group by ag.wAgentCode, ag.wAgentCode_Display, ag.wCName, m.wAgentCodeIn, ag.wSort1, ag.wSort2, ag.wSort3,m.wCurrCode
			--inner join mCompany c on m.wCompNo = c.wCompNo
		Order by RecType, m.wCompNo, wSort1, wSort2, wSort3
	end
	else begin
		select 'D' as RecType, m.wCompNo, c.wCName as wCompName, ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentName, m.wAgentCodeIn, m.wWAmt as wWinAmt, m.wLAmt as wLosAmt, (m.wWAmt+m.wLAmt) as wTotAmt,m.wCurrCode AS wCurrCode
		from @taWL m
			inner join mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
			inner join mCompany c on m.wCompNo = c.wCompNo
		Order by ag.wSort1, ag.wSort2, ag.wSort3
	end
 END
 
 





GO
