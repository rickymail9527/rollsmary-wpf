SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	EXEC [dbo].[spqGetAgWLYearMth] 'macau', 'mac01', 0, '', '201401', '','N' 
	EXEC [spq].[GetRptAgWLYearMth]  'macau', 'mac01', 0, '','', '201404', '','N' 
*/
 /*上下數月結總表*/
 CREATE PROCEDURE [spq].[GetRptAgWLYearMth]
 (
	@pLocation		VARCHAR(50)='macau',
	@pLocationGrp varchar(15)='mac01',
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pAgentCodeIn		VARCHAR(14) = '',
	@pYearMth varchar(6),
	@pLineGrp nvarchar(10),
	@pIncludeInactiveAccount AS			VARCHAR(1),
	@pWithHiddenPlay VARCHAR(1) = 'M'	--OP#44929,保密玩
 )
 AS
 BEGIN
       --for dbml
   /* 
   DECLARE @sResult table(
		RecType VarChar(1) NOT NULL,
		wCompNo Int,
		wCompName NVarChar(30) NOT NULL,
		wCageCodeIn VarChar(14) , 
		wCageCName	NVarChar(30) NOT NULL,
		wAgentCode NVarChar(20) NOT NULL,
		wAgentCode_Display NVarChar(30),
		wAgentName NVARCHAR(30),
		wAgentCodeIn VarChar(14),
		wWinAmt Decimal(38,4) , 
		wLosAmt Decimal(38,4) , 
		wTotAmt Decimal(38,4) , 
		wSort1 NVarChar(20) , 
		wSort2 nvarchar(20) , 
		wSort3 NVarChar(20) ,
		wCurrCode NVarChar(10)
	);
	  Select * from @sResult --*/
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		--SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		--EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		--                    @pDateTime = @sDateTime,	 -- varchar(20)
		--					@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	Declare @sAmtUnit NUMERIC(18,4) = 10000
	Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);

	-- added on 11/06/2019
	DECLARE
	@sLastDayOfMonth DATE =  EOMONTH ( @sDateTime),
	@sLastDayOfPrevMonth DATE =  EOMONTH ( @sDateTime , -1);

	-- added on 11/06/2019
	-- temp tables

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

	CREATE TABLE #sAllRollTran(
		RowID			BIGINT, 
		wAgentCodeIn	VARCHAR(14), 
		wTranNo			VARCHAR(14), 
		wShowType		VARCHAR(3),
		wIsHiddenPlay	CHAR(1)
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
	AND (@pCageCodeIn = '' or pt.CageCodeIn = @pCageCodeIn)
	AND (@pAgentCodeIn = '' or pt.AgentCodeIn = @pAgentCodeIn)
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
	    -- wStartTime,
	    wCurrCode,
	    wRollTranNo
	)
	SELECT 
	spt.RowID, 
	spt.CompNo AS wCompNo, 
	spt.CageCodeIn AS wCageCodeIn,
	cpwl.WinLoss AS wWinLoss,
	-- ptr.CrtTimestamp AS wStartTime,
	spt.CurrCode AS wCurrCode,
	spt.RollTranNo AS wRollTranNo
	FROM #sPitTran AS spt WITH (nolock)
	INNER JOIN 
	ctePitWinLoss cpwl ON spt.RowID = cpwl.RowID 
	--UNION ALL
	--SELECT vcwlt.RowID, wCompNo, wCageCodeIn, wWinLoss, wStartTime, wCurrCode, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	--INNER JOIN 
	--#sPitTran spt ON spt.RollTranNo = vcwlt.wRollTranNo 
	--WHERE @sUseArchCustWinLossTran = 'Y'
	



	-- get RollTran based on #sPitWinLoss
	INSERT INTO	#sAllRollTran
	(
	    RowID,
	    wAgentCodeIn,
	    wTranNo,
	    wShowType,
		wIsHiddenPlay --OP#44929,保密玩
	)
	Select vwrt.RowID, vwrt.wAgentCodeIn, vwrt.wTranNo, vwrt.wShowType, vwrt.wIsHiddenPlay from arch.vwRollTran AS vwrt WITH (nolock) 
	INNER JOIN #sPitTran spt ON vwrt.wTranNo = spt.RollTranNo
	WHERE @sUseArchRollTran = 'Y'
	UNION ALL
	Select DISTINCT 
	ert.RowID, ert.wAgentCodeIn, ert.wTranNo, ert.wShowType, ert.wIsHiddenPlay from dbo.eRollTran AS ert WITH (nolock)
	INNER JOIN #sPitWinLoss spwl ON ert.wTranNo = spwl.wRollTranNo







	----------------------------------------------------------

	 --For DBML/EDMX
	
	--- temp getting CageCodeIn
	--DECLARE @sCageCodeIn VARCHAR(14)

	--SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	--FROM dbo.mCage mc
	--WHERE mc.wCompNo = @pCompNo 


	declare @exAgentList table (rAgentCodeIn varchar(14))
	--- add exclude counter linegrp agent
	INSERT INTO @exAgentList(rAgentCodeIn)	
		SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @pCageCodeIn)
		


	--- add win/loss transaction
	declare @taWL table
	(
		wRowId bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wCageCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wWAmt NUMERIC(22,4) null,
		wLAmt NUMERIC(22,4) null,
		wCurrCode VARCHAR(3)
	)
	--- old logic
	--;With cteAllRollTran AS
	--(
	--	Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
	--	UNION ALL
	--	Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	--), cteAllCustWinLossTran AS (
	--	SELECT RowID, wCompNo, wCageCodeIn, wWinLoss, wStartTime, wCurrCode, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wCompNo, wCageCodeIn, wWinLoss, wStartTime, wCurrCode, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
	--)
	--Insert into @taWL(wCompNo,wCageCodeIn, wAgentCodeIn, wWAmt, wLAmt,wCurrCode)
	--	SELECT a.wCompNo, a.wCageCodeIn, ag.wAgentCodeIn, sum(CASE WHEN a.wWinLoss >= 0 THEN a.wWinLoss ELSE 0 END),sum(CASE WHEN a.wWinLoss < 0 THEN a.wWinLoss ELSE 0 END), Isnull(a.wCurrCode,'') as wCurrCode
	--	FROM cteAllCustWinLossTran a 
	--		inner join mSettlePeriod p on p.wCompNo = a.wCompNo And a.wStartTime between p.wStartDate and p.wEndDate
	--		inner join cteAllRollTran r WITH (nolock) on  r.wTranNo = a.wRollTranNo
	--		inner join mAgent ag on r.wAgentCodeIn = ag.wAgentCodeIn
	--		left join mCompany mc on a.wCompNo = mc.wCompNo
	--		left join mCage cg on cg.wCageCodeIn = a.wCageCodeIn
	--	WHERE (@pCompNo = 0 or a.wCompNo = @pCompNo)
	--		and (@pCageCodeIn = '' or a.wCageCodeIn = @pCageCodeIn)
	--		and (@pAgentCodeIn = '' or ag.wAgentCodeIn = @pAgentCodeIn)
	--		and	(@pLineGrp = '' OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
	--		and p.wYear = @sYear 
	--		and p.wMonth = @sMonth
	--		and ag.wType ='Agent'
	--		and (@pLocation='' or mc.wLocation = @pLocation)
	--		and (@pLocationGrp='' or mc.wLocationGrp = @pLocationGrp)
	--		AND ISNULL(r.wShowType,'') in ('','BX', 'E')
	--	Group by a.wCompNo, a.wCageCodeIn, ag.wAgentCodeIn,a.wCurrCode
	------------------------------------------------------------------------------------------------- end of old logic

	-- NEW Logic 
	Insert into @taWL
	(
		wCompNo,
		wCageCodeIn,
		wAgentCodeIn,
		wWAmt,
		wLAmt,
		wCurrCode
	)
		SELECT a.wCompNo, a.wCageCodeIn, ag.wAgentCodeIn, 
			SUM(CASE WHEN a.wWinLoss >= 0 THEN a.wWinLoss ELSE 0 END),
			SUM(CASE WHEN a.wWinLoss < 0 THEN a.wWinLoss ELSE 0 END), 
			ISNULL(a.wCurrCode,'') as wCurrCode
		FROM #sPitWinLoss a 
			inner join #sAllRollTran r WITH (nolock) on  r.wTranNo = a.wRollTranNo
			--INNER JOIN #sPitAgentTimePeriod spatp ON  spatp.wAgentCodeIn = r.wAgentCodeIn -- already filtered by @pCompNo, @pCageCodeIn,  @pAgentCodeIn, @sDateTime in #sPitAgentTimePeriod
			inner join mAgent ag on r.wAgentCodeIn = ag.wAgentCodeIn
			left join mCompany mc on a.wCompNo = mc.wCompNo
			left join mCage cg on cg.wCageCodeIn = a.wCageCodeIn
		WHERE 
			(@pLineGrp = '' OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
			and ag.wType ='Agent'
			-- AND (a.wStartTime BETWEEN spatp.StartDT AND spatp.EndDT OR a.wStartTime = spatp.StartDT) -- added on 11/06/2019
			and (@pLocation='' or mc.wLocation = @pLocation)
			and (@pLocationGrp='' or mc.wLocationGrp = @pLocationGrp)
			AND ISNULL(r.wShowType,'') in ('','BX', 'E')
			AND (r.wIsHiddenPlay = 'N' OR @pWithHiddenPlay = 'Y') --OP#44929,保密玩
		Group by a.wCompNo, a.wCageCodeIn, ag.wAgentCodeIn,a.wCurrCode
     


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
	if @pCompNo = 0 AND @pCageCodeIn = '' begin
		select 'D' as RecType, m.wCompNo, c.wCName as wCompName, m.wCageCodeIn, cg.wCName as wCageCName,
				ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentName, m.wAgentCodeIn, m.wWAmt as wWinAmt, m.wLAmt as wLosAmt, 
				(m.wWAmt+m.wLAmt) as wTotAmt, ag.wSort1, ag.wSort2, ag.wSort3, isnull( m.wCurrCode,'') AS wCurrCode
		from @taWL m
			inner join mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
			inner join mCompany c on m.wCompNo = c.wCompNo
			inner join mCage cg on cg.wCageCodeIn = m.wCageCodeIn
	    WHERE (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
		union
		select 'S' as RecType, 0 as wCompNo, N'集團' as wCompName, '' as wCompNo, N'集團' as wCompName, 
				ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentName, m.wAgentCodeIn, sum(m.wWAmt) as wWinAmt, sum(m.wLAmt) as wLosAmt, 
				sum(m.wWAmt+m.wLAmt) as wTotAmt, ag.wSort1, ag.wSort2, ag.wSort3,isnull(m.wCurrCode,'') AS wCurrCode
		from @taWL m
			inner join mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
		WHERE (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
		group by ag.wAgentCode, ag.wAgentCode_Display, ag.wCName, m.wAgentCodeIn, ag.wSort1, ag.wSort2, ag.wSort3,m.wCurrCode
			--inner join mCompany c on m.wCompNo = c.wCompNo
		Order by RecType, m.wCompNo, wSort1, wSort2, wSort3

		
	end
	else begin
		select 'D' as RecType, m.wCompNo, c.wCName as wCompName, m.wCageCodeIn, cg.wCName as wCageCName,
		ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentName, m.wAgentCodeIn, m.wWAmt as wWinAmt, m.wLAmt as wLosAmt, (m.wWAmt+m.wLAmt) as wTotAmt, isnull(m.wCurrCode,'') AS wCurrCode
		from @taWL m
			inner join mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
			inner join mCompany c on m.wCompNo = c.wCompNo
			inner join mCage cg on m.wCageCodeIn = cg.wCageCodeIn
		WHERE (ag.wStatus='A' OR @pIncludeInactiveAccount='Y')
		Order by ag.wSort1, ag.wSort2, ag.wSort3

	END


	IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL 
		DROP TABLE #sPitTran
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL 
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sPitWinLoss') IS NOT NULL 
		DROP TABLE #sPitWinLoss


 END



GO
