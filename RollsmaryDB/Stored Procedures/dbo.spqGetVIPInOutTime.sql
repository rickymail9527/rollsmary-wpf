SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetVIPInOutTime]

	/*
		EXEC [dbo].[spqGetVIPInOutTime] 0, '', 'AA9707', NULL, NULL, 1, 1, 1
		EXEC [dbo].[spqGetVIPInOutTime] 21, 'ZU', '', NULL, NULL, 1, 1, 1
	*/
(
	@pCompNo	INT,
	@pLineGrp 	nvarchar(10) = null,
	@pAgentCode NVARCHAR(20) = null,
	@pFromDate	DATETIME = NULL,
	@pToDate	DATETIME = NULL,
	@pVIP		int = 0,
	@pVVIP		int = 0,
	@pHolder	int = 0
)
AS
BEGIN
 	
	declare @sToday datetime = getdate()
	declare @taAgtTimeSummary table
	(
		rAgentCodeIn varchar(14),
		rInDate datetime, 
		rOutDate datetime,
		rVIP int, rVVIP int , rHolder int,
		wCompNo int
	)

	declare @taVIPList table(rAgentCodeIn varchar(14) , rCompNo int )
	declare @taVVIPList table(rAgentCodeIn varchar(14) , rCompNo int )
	declare @taHolderList table(rAgentCodeIn varchar(14) , rCompNo int )
	declare @taAgtList table(rRowNo int IDENTITY (1, 1) NOT NULL, rAgentCodeIn varchar(14) , rCompNo int)
	declare @taUserList table(rAgentCodeIn varchar(14) , rCompNo int)

	If @pVIP = 1 begin
		-- init. VIP User List
		insert into @taVIPList(rAgentCodeIn,rCompNo)
		select wAgentCodeIn,wCompNo from mAgent
		where  (@pLineGrp = '' or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCode = '' or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
			and (wAccountType IN ('VIP', '3', '4'))

		insert into @taAgtList(rAgentCodeIn,rCompNo)
		select rAgentCodeIn,rCompNo from @taVIPList
	end 

	--select * from @taVIPList
	

	If @pVVIP = 1 begin
		-- init. VVIP User List
		insert into @taVVIPList(rAgentCodeIn,rCompNo)
		select wAgentCodeIn,wCompNo from mAgent
		--where	(@pCompNo = 0 or wCompNo = @pCompNo)
		--	and (@pLineGrp = '' or wLineGrp = @pLineGrp)
		--	and (@pAgentCode = '' or wAgentCode = @pAgentCode)
		--	and (wAccountType ='VVIP')
		where (@pLineGrp = '' or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCode = '' or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
			and (wAccountType IN ('VVIP', '5', '6', '7'))

		insert into @taAgtList(rAgentCodeIn,rCompNo)
		select rAgentCodeIn,rCompNo from @taVVIPList
	end 

	--select * from @taVVIPList

	
	if @pHolder = 1 begin
		insert into @taHolderList(rAgentCodeIn,rCompNo)
		select distinct c.wAgentCodeIn ,c.wCompNo
		from eCreditTran c inner join mAgent m on c.wAgentCodeIn=m.wAgentCodeIn
		where	c.wCapitalAmt <> 0
			and (@pLineGrp = '' or wLineGrp = @pLineGrp or wViewGrp = @pLineGrp)
			and (@pAgentCode = '' or wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode)
			and (@pAgentCode is null or m.wAgentCode = @pAgentCode or m.wAgentCode_Old = @pAgentCode)

		insert into @taAgtList(rAgentCodeIn,rCompNo)
		select rAgentCodeIn,rCompNo from @taHolderList
	end

	--select * from @taAgtList
	
	

	insert into @taUserList(rAgentCodeIn,rCompNo)
	select distinct rAgentCodeIn,rCompNo from @taAgtList

	--select * from @taUserList

	Insert into @taAgtTimeSummary (rAgentCodeIn, rInDate, rOutDate,wCompNo)
	select m.wAgentCodeIn, m.wInDateTime, m.wOutDateTime,m.wCompNo
		from eRollTran m
			inner join @taUserList usr on usr.rAgentCodeIn = m.wAgentCodeIn
		where (@pFromDate is null or wInDateTime > @pFromDate)
			and (@pToDate is null or wInDateTime < @pToDate) and (m.wCompNo = @pCompNo or @pCompNo = 0)
			AND ISNULL(m.wShowType,'') in ('','BX','E')
   --select * from @taAgtTimeSummary

	Update @taAgtTimeSummary set rVIP = 0, rVVIP = 0, rHolder = 0
	Update @taAgtTimeSummary set rVIP = 1 where rAgentCodeIn in (select rAgentCodeIn from @taVIPList)
	Update @taAgtTimeSummary set rVVIP = 1 where rAgentCodeIn in (select rAgentCodeIn from @taVVIPList)
	Update @taAgtTimeSummary set rHolder = 1 where rAgentCodeIn in (select rAgentCodeIn from @taHolderList)

	 --select * from @taAgtTimeSummary

	select rAgentCodeIn, s.rInDate, s.rOutDate,
		m.wAgentCode, m.wAgentCode_Display, m.wCName, s.wCompNo, m.wLineGrp, s.rVIP, s.rVVIP, s.rHolder, c.wCName as wCompName
	from @taAgtTimeSummary s 
	inner join mAgent m on s.rAgentCodeIn=m.wAgentCodeIn
	inner join mCompany c on c.wCompNo = s.wCompNo
	Order by wAgentCode_Display, wAgentCode, rInDate Desc
	
END
SET ANSI_NULLS ON




GO
