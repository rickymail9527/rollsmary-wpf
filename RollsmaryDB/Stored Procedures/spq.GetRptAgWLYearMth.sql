SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	EXEC [dbo].[spqGetAgWLYearMth] 'macau', 'mac01', 0, '', '201401', '' 
	EXEC [spq].[GetRptAgWLYearMth]  'macau', 'mac01', 0, '','', '201404', '' 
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
	@pLineGrp nvarchar(10)
 )
 AS
 BEGIN
	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	Declare @sAmtUnit NUMERIC(18,4) = 10000
	Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);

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
		wWAmt NUMERIC(18,4) null,
		wLAmt NUMERIC(18,4) null,
		wCurrCode NVARCHAR(10)
	)
	---

	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllCustWinLossTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wWinLoss, wStartTime, wCurrCode, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wWinLoss, wStartTime, wCurrCode, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArch = 'Y'
	)
	Insert into @taWL(wCompNo,wCageCodeIn, wAgentCodeIn, wWAmt, wLAmt,wCurrCode)
		SELECT a.wCompNo, a.wCageCodeIn, ag.wAgentCodeIn, sum(CASE WHEN a.wWinLoss >= 0 THEN a.wWinLoss ELSE 0 END),sum(CASE WHEN a.wWinLoss < 0 THEN a.wWinLoss ELSE 0 END), Isnull(a.wCurrCode,'') as wCurrCode
		FROM cteAllCustWinLossTran a 
			inner join mSettlePeriod p on p.wCompNo = a.wCompNo And a.wStartTime between p.wStartDate and p.wEndDate
			inner join cteAllRollTran r WITH (nolock) on  r.wTranNo = a.wRollTranNo
			inner join mAgent ag on r.wAgentCodeIn = ag.wAgentCodeIn
			left join mCompany mc on a.wCompNo = mc.wCompNo
			left join mCage cg on cg.wCageCodeIn = a.wCageCodeIn
		WHERE (@pCompNo = 0 or a.wCompNo = @pCompNo)
			and (@pCageCodeIn = '' or a.wCageCodeIn = @pCageCodeIn)
			and (@pAgentCodeIn = '' or ag.wAgentCodeIn = @pAgentCodeIn)
			and	(@pLineGrp = '' OR ag.wLineGrp = @pLineGrp OR ag.wViewGrp = @pLineGrp)
			and p.wYear = @sYear 
			and p.wMonth = @sMonth
			and ag.wType ='Agent'
			and (@pLocation='' or mc.wLocation = @pLocation)
			and (@pLocationGrp='' or mc.wLocationGrp = @pLocationGrp)
			AND ISNULL(r.wShowType,'') in ('','BX', 'E')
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
		union
		select 'S' as RecType, 0 as wCompNo, N'集團' as wCompName, '' as wCompNo, N'集團' as wCompName, 
				ag.wAgentCode, ag.wAgentCode_Display, ag.wCName as wAgentName, m.wAgentCodeIn, sum(m.wWAmt) as wWinAmt, sum(m.wLAmt) as wLosAmt, 
				sum(m.wWAmt+m.wLAmt) as wTotAmt, ag.wSort1, ag.wSort2, ag.wSort3,isnull(m.wCurrCode,'') AS wCurrCode
		from @taWL m
			inner join mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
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
		Order by ag.wSort1, ag.wSort2, ag.wSort3
	end
 END


GO
