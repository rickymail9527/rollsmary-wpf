SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSMSOperateShareTelLst]
(
	/*
		select * from eOperateTranDtl where wOperateTranRID In (select RowId from eOperateTran where wRefNo='YTA000077')
		exec [dbo].[spqGetSMSOperateShareTelLst] 92
		exec [dbo].[spqGetSMSOperateShareTelLst] 68
		exec [dbo].[spqGetSMSOperateShareTelLst] 173		
		exec [dbo].[spqGetSMSOperateShareTelLst] 174
		exec [dbo].[spqGetSMSOperateShareTelLst] 34281
		exec [dbo].[spqGetSMSOperateShareTelLst] 45749		
	*/
	@pRowID AS			BIGINT --OperateTranDtlRID - RowID
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @sOperateShareTelList Table (
	   rowID bigint,
	   wOperateCompRID bigint,
	   wCompCName nvarchar(50),
	   wType varchar(1),-- S is 股東 ,I is 交貨人
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(200),
	   wSMSLanguage varchar(50),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wCompPortionStr nvarchar(1000),
	   wOperateAgent nvarchar(100),
	   wCustomerCName nvarchar(30)
	)

	Declare @sOperateCompPortion Table (
	   wCompGrp varchar(15),
	   wOperateCompRID bigint,
	   wCompPortionStr nvarchar(300)
	)

	declare 
    	@pOperateTranDtlCurDateTime datetime,
		@pOperateTranRID bigint,
		@pOperateStatus varchar(5),
		@pSeqNo int,
        @sSendAgentSMS varchar(1),
		@sOperateAgentCodeIn varchar(14),
		@sOperateAgentCode_Display nvarchar(30),
		@sOperateAgentCName nvarchar(30),
		@sIntroAgentCodeIn varchar(14),
		@sIntroAgentCode_Display nvarchar(30),
		@sIntroAgentCName nvarchar(30),
		@sCustomerCName nvarchar(30),
		@sExternalAgentCodeName nvarchar(30),
		@sIsMainIntroduce varchar(1)
	
	select @pOperateStatus = d.wStatusOperate, @pSeqNo = d.wSeqNo, @pOperateTranDtlCurDateTime = d.wCurDateTime, 
			@sOperateAgentCodeIn = isnull(d.wAgentCodeIn, ''),
			@sOperateAgentCode_Display = isnull(m.wAgentCode_Display,''), @sOperateAgentCName = isnull(m.wCName, ''),
			@sIntroAgentCodeIn = isnull(m2.wAgentCodeIn, ''),
			@sIntroAgentCode_Display = isnull(m2.wAgentCode_Display,''), @sIntroAgentCName = isnull(m2.wCName, ''),
			@sCustomerCName = isnull(c.wCustCName, ''),
			@sExternalAgentCodeName = isnull(d.wExternalAgentCodeName,''),
			@sIsMainIntroduce = isnull(t.wIsMainIntroduce, 'N')
		From eOperateTranDtl d
		Left Join eOperateTran t on t.RowID = d.wOperateTranRID
		Left Join mCustomer c on c.RowID = t.wCustomerRID
		Left Join mAgent m on m.wAgentCodeIn = d.wAgentCodeIn
		Left Join mAgent m2 on m2.wAgentCodeIn = d.wIntroducer
		where d.RowId = @pRowID
	select @pOperateTranRID = wOperateTranRID, @sSendAgentSMS = wSendAgentSMS from eOperateTranDtl where RowId = @pRowID

	--print @pOperateTranRID 
	--print @pSeqNo
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	declare @cuCompRid bigint, @cuCompGrp varchar(15), @cuCompKey nvarchar(30)
	declare @cuCompName nvarchar(100)
	declare @cuRatio numeric(18,4)
	declare @cuCompCommRate numeric(18,4)
	declare @sCompPortionStr nvarchar(300), @sPrevRatio numeric(18,4), @sPrevCompCommRate numeric(18,4), @sPrevCompRid bigint, @sPrevCompGrp varchar(15)
	declare @sCompCount int, @sRecCount int
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion (include all company)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		Select tc.wOperateCompRID, c.wCName, wRatio, tc.wCommRate from eOperateTranComp tc 
			Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
		Where tc.wOperateTranRID = @pOperateTranRID And c.wStatus='O'
		group by tc.wOperateCompRID, c.wCName, wRatio, tc.wCommRate
		UNION ALL Select 999999, '', 999999, 999999
		Order by tc.wCommRate, wRatio, wCName
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	WHILE (@@FETCH_STATUS = 0)
	BEGIN			
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sCompPortionStr = @cuCompName
			SET @sPrevRatio = @cuRatio
			SET @sPrevCompCommRate = @cuCompCommRate
			SET @sCompCount =1;
		END
		ELSE BEGIN	-- Process
			IF (@sPrevRatio !=@cuRatio OR @sPrevCompCommRate != @cuCompCommRate) BEGIN
				SET @sCompPortionStr = @sCompPortionStr + (CASE WHEN @sCompCount > 1 THEN N'各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' + (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '/' ELSE '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10)) End)
																WHEN @sCompCount = 1 THEN ' ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' + (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '' ELSE '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10)) End) END) +
										(CASE WHEN @cuCompRid = 999999 THEN '' ELSE (CASE WHEN @sPrevCompCommRate = @cuCompCommRate THEN '/' ELSE  CHAR(13) + CHAR(10) END) + @cuCompName END) 				
				SET @sPrevRatio = @cuRatio;
				SET @sPrevCompCommRate = @cuCompCommRate;
				SET @sCompCount = 1;
			END
			ELSE BEGIN
				SET @sCompPortionStr = @sCompPortionStr + ', ' + @cuCompName
				SET @sCompCount +=1;
			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
	---
	Insert into @sOperateCompPortion (wCompGrp, wOperateCompRID, wCompPortionStr) 
		Select '', -1, @sCompPortionStr
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion By Comp Group (base on CompGroup)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		With cteCompMainGrp as (
			Select c.wCompGrp, cg.RowID as wOperateCompRID
				From eOperateTranComp tc
				Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
				Inner Join mOperateComp cg on cg.wCompGrp = c.wCompGrp And cg.wCompGrpMain = 1
			Where tc.wOperateTranRID = @pOperateTranRID And c.wStatus='O' And tc.wOperateCompRID = cg.RowID
		)
		,ctewCompGrp_WO_Main as (
			Select c.wCompGrp, Min((CASE WHEN cmg.wOperateCompRID is null THEN tc.wOperateCompRID ELSE cmg.wOperateCompRID END)) as wOperateCompRID
				From eOperateTranComp tc
				Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
				Left Join cteCompMainGrp cmg on cmg.wCompGrp = c.wCompGrp
			Where tc.wOperateTranRID = @pOperateTranRID And c.wStatus='O' And c.wCompGrp != ''
			Group by c.wCompGrp
		)
		Select c.wCompGrp, (CASE WHEN cg.wCompGrp is not null THEN cg.wOperateCompRID ELSE c.RowID END) as wOperateCompRID, c.wCName, wRatio, tc.wCommRate
			From eOperateTranComp tc 
				Inner Join mOperateComp c on c.RowID = tc.wOperateCompRID
				Left Join ctewCompGrp_WO_Main cg on cg.wCompGrp = c.wCompGrp
			Where tc.wOperateTranRID = @pOperateTranRID And c.wStatus='O'
			group by c.wCompGrp, (CASE WHEN cg.wCompGrp is not null THEN cg.wOperateCompRID ELSE c.RowID END), c.wCName, wRatio, tc.wCommRate
		---
		UNION ALL 
		Select 'ZZZZZZ', 999999, '', 999999, 999999
			Order by wCompGrp,tc.wCommRate, wRatio,  wCName
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuCompGrp, @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	WHILE (@@FETCH_STATUS = 0)
	BEGIN			
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sCompPortionStr = @cuCompName;
			SET @sPrevCompGrp = @cuCompGrp;
			SET @sPrevCompRid = @cuCompRid;
			SET @sPrevRatio = @cuRatio;
			SET @sPrevCompCommRate = @cuCompCommRate		
			SET @cuCompKey = @cuCompGrp + Convert(varchar(10), @cuCompRid);
			SET @sCompCount = 1;
		END
		ELSE BEGIN	-- Process
			IF (@cuCompKey != @cuCompGrp + Convert(varchar(10), @cuCompRid)) BEGIN
				-- Insert into company group table 
				SET @sCompPortionStr = @sCompPortionStr + (CASE WHEN @sCompCount > 1 THEN N'各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'+ '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10))
																WHEN @sCompCount = 1 THEN ' ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'+ '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10)) END) 
				Insert into @sOperateCompPortion (wCompGrp, wOperateCompRID, wCompPortionStr) 
					Select @sPrevCompGrp, @sPrevCompRid, @sCompPortionStr
				-- reset all key
				SET @sCompPortionStr = @cuCompName;
				SET @sPrevCompGrp = @cuCompGrp;
				SET @sPrevCompRid = @cuCompRid;
				SET @sPrevRatio = @cuRatio;
				SET @sPrevCompCommRate = @cuCompCommRate	
				SET @cuCompKey = @cuCompGrp + Convert(varchar(10), @cuCompRid);
				SET @sCompCount = 1;
			END
			ELSE BEGIN
				IF (@sPrevRatio !=@cuRatio) BEGIN
					SET @sCompPortionStr = @sCompPortionStr + (CASE WHEN @sCompCount > 1 THEN N'各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'+ '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10))
																	WHEN @sCompCount = 1 THEN ' ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'+ '/'+ CAST(convert(FLOAT, @sPrevCompCommRate*10) as varchar(10)) END) +
											(CASE WHEN @cuCompRid = 999999 THEN '' ELSE ', ' + @cuCompName END)					
					SET @sPrevCompGrp = @cuCompGrp;
					SET @sPrevCompRid = @cuCompRid;
					SET @sPrevRatio = @cuRatio;
					SET @sPrevCompCommRate = @cuCompCommRate	
					SET @sCompCount = 1;
				END
				ELSE BEGIN
					SET @sCompPortionStr = @sCompPortionStr + ', ' + @cuCompName
					SET @sCompCount +=1;
				END
			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuCompGrp, @cuCompRid, @cuCompName, @cuRatio, @cuCompCommRate
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
--Select * from @sOperateCompPortion;return;
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Telephone List
	;with OperateCompIncluded as (
		select c.wOperateCompRID, sum(wRatio) as wRatio 
			From eOperateTranComp c
			inner join @sOperateCompPortion cp on cp.wOperateCompRID = c.wOperateCompRID
		where wOperateTranRID = @pOperateTranRID group by c.wOperateCompRID
	)	
	-- select * from OperateCompIncluded (公司, 股東)
	--- Add Share Record -----------
	insert into @sOperateShareTelList
		select mcDtl.RowID, mc.RowID, mc.wCName, 'S', mcDtl.wAgentCodeIn, mcDtl.wCName,
				(CASE WHEN (substring(mcDtl.wTelSMS,1,1) != '+') THEN  '+' + mcDtl.wTelSMS ELSE mcDtl.wTelSMS END ) as wTelSMS,
					(CASE WHEN mcDtl.wAgentCodeIn = '' or mcDtl.wAgentCodeIn is null THEN 'HKG' 
							WHEN mg.wWrittenLang = '' or mg.wWrittenLang is null THEN 'HKG' ELSE mg.wWrittenLang END) as wSMSLanguage,
				wIsSMSShowAllRatio, wIsSMSShowAgent, wIsManagement,
				(CASE WHEN isnull(wIsSMSShowAllRatio,'') = 'Y' THEN cpAll.wCompPortionStr ELSE cp.wCompPortionStr END) as wCompPortionStr, 
				(CASE WHEN isnull(wIsSMSShowAgent, '') = 'Y' THEN 
					(CASE WHEN @sOperateAgentCodeIn = '' THEN @sExternalAgentCodeName ELSE  @sOperateAgentCode_Display + ' ' + @sOperateAgentCName END) +
					(CASE WHEN @sOperateAgentCodeIn !='' Or @sExternalAgentCodeName != '' THEN  CHAR(10) ELSE '' END) +
					'(' + @sIntroAgentCode_Display + ' ' + @sIntroAgentCName + ')'				
				ELSE '' END) as wOperateAgent, @sCustomerCName
			From OperateCompIncluded o 
				LEFT JOIN mOperateComp mc on mc.RowID = o.wOperateCompRID
				LEFT JOIN mOperateCompDtl mcDtl on mcDtl.wOperateCompRID = o.wOperateCompRID
				LEFT JOIN @sOperateCompPortion cp on cp.wOperateCompRID = o.wOperateCompRID
				LEFT JOIN @sOperateCompPortion cpAll on cpAll.wOperateCompRID = -1
				LEFT JOIN mAgent mg on mcDtl.wAgentCodeIn = mg.wAgentCodeIn
			WHERE isnull(mcDtl.wTelSMS,'') != '' 
				And convert(date, mcDtl.wCreateDateTime) <=  convert(date, @pOperateTranDtlCurDateTime)
				And (mcDtl.wTerminatedDatetime is null or convert(date,mcDtl.wTerminatedDatetime) >= convert(date, @pOperateTranDtlCurDateTime))

	--- Add Management Record -----------  (all Tran need to send to Management Tel)
	if (@sIsMainIntroduce = 'Y') BEGIN
		insert into @sOperateShareTelList
			select mcDtl.RowID, mc.RowID, mc.wCName, 'S', mcDtl.wAgentCodeIn, mcDtl.wCName,
					(CASE WHEN (substring(mcDtl.wTelSMS,1,1) != '+') THEN  '+' + mcDtl.wTelSMS ELSE mcDtl.wTelSMS END ) as wTelSMS,
					(CASE WHEN mcDtl.wAgentCodeIn = '' or mcDtl.wAgentCodeIn is null THEN 'HKG' 
							WHEN mg.wWrittenLang = '' or mg.wWrittenLang is null THEN 'HKG' ELSE mg.wWrittenLang END) as wSMSLanguage,
					wIsSMSShowAllRatio, wIsSMSShowAgent, wIsManagement,
					cpAll.wCompPortionStr as wCompPortionStr, 
					(CASE WHEN isnull(wIsSMSShowAgent, '') = 'Y' THEN 
						(CASE WHEN @sOperateAgentCodeIn = '' THEN @sExternalAgentCodeName ELSE  @sOperateAgentCode_Display + ' ' + @sOperateAgentCName END) +
						(CASE WHEN @sOperateAgentCodeIn !='' Or @sExternalAgentCodeName != '' THEN  CHAR(10) ELSE '' END) +
						'(' + @sIntroAgentCode_Display + ' ' + @sIntroAgentCName + ')'				
					ELSE '' END) as wOperateAgent, @sCustomerCName
				From mOperateCompDtl mcDtl
					LEFT JOIN mOperateComp mc on mc.RowID = mcDtl.wOperateCompRID
					LEFT JOIN @sOperateCompPortion cpAll on cpAll.wOperateCompRID = -1
					LEFT JOIN mAgent mg on mcDtl.wAgentCodeIn = mg.wAgentCodeIn
				WHERE mcDtl.wIsManagement = 'Y' And  isnull(mcDtl.wTelSMS,'') != '' 
					And convert(date, mcDtl.wCreateDateTime) <=  convert(date, @pOperateTranDtlCurDateTime)
					And (mcDtl.wTerminatedDatetime is null or convert(date,mcDtl.wTerminatedDatetime) >= convert(date, @pOperateTranDtlCurDateTime))
	END

	-- if Share Record exist, add last record to End the loop (For PopupSMSPreview.xaml - AddOperateSMS())
	IF (Select Count(*) From @sOperateShareTelList Where wType = 'S') > 0 BEGIN
		insert into @sOperateShareTelList
			select 999999 as rowID, 999999 as wOperateCompRID, '' as wCompCName, 'S' as wType, '' as wAgentCodeIn, '' as wShareCName, '' as wTelSMS, '' as wSMSLanguage,
				'N' as wIsSMSShowAllRatio, 'N' as wIsSMSShowAgent, 'N' as wIsManagement, '' as wCompPortionStr, 
				'' as wOperateAgent, '' as wCustomerCName			
	END 
--Select * from @sOperateShareTelList
	
	--- Add Introducer Record -----------
	/*  because introducer take the wTelSMS from mAgent Table (交貨人)
		Set OperateCompRID to 太股 if it is 太股Transaction and also is Share of 太股 otherwise zero, 
		if OperateCompRID not zero, sms will search mOperateCompDtl and get wTelSMS or Send to App, Otherwise use mAgent wTelSMS
	*/
	Declare @sMainOperateComp bigint
	Declare @sIntrodOperateCompRID bigint
	Declare @sIntroducer nvarchar(20)
	SET @sMainOperateComp = (Select RowID From mOperateComp Where wMain=1);
	SET @sIntrodOperateCompRID = 0;
	SET @sIntroducer = (Select wIntroducer From eOperateTranDtl Where RowID = @pRowID)
	IF (Select Count(*) from eOperateTranComp Where wOperateCompRID = @sMainOperateComp And wOperateTranRID = @pOperateTranRID) > 0 And 
	   (Select Count(*) from mOperateCompDtl Where wOperateCompRID = @sMainOperateComp And wAgentCodeIn = @sIntroducer) >0	 BEGIN
		SET @sIntrodOperateCompRID = @sMainOperateComp;	
	END
	---
	insert into @sOperateShareTelList
		select 0, @sIntrodOperateCompRID,'INTRODUCER','I', mcDtl.wIntroducer, mg.wCName,(CASE WHEN (substring(mg.wTelSMS,1,1) != '+') THEN  '+' + mg.wTelSMS ELSE mg.wTelSMS END),
				(CASE WHEN mg.wWrittenLang = '' or mg.wWrittenLang is null THEN 'HKG' ELSE mg.wWrittenLang END) as wSMSLanguage,
				'N' as wIsSMSShowAllRatio, 'Y' as wIsSMSShowAgent, 'N' as wIsManagement,
				'' as wCompPortionStr, 
					(CASE WHEN @sOperateAgentCodeIn = '' THEN @sExternalAgentCodeName ELSE  @sOperateAgentCode_Display + ' ' + @sOperateAgentCName END) +
					(CASE WHEN @sOperateAgentCodeIn !='' Or @sExternalAgentCodeName != '' THEN  CHAR(10) ELSE '' END) +
					'(' + @sIntroAgentCode_Display + ' ' + @sIntroAgentCName + ')' as wOperateAgent, @sCustomerCName
			From eOperateTranDtl mcDtl 
				LEFT JOIN mAgent mg on mcDtl.wIntroducer = mg.wAgentCodeIn 
			WHERE mcDtl.RowID = @pRowID

	--insert into @sOperateShareTelList
		--select -2,-2,'AGENT','A',mcDtl.wAgentCodeIn,mg.wCName,(CASE WHEN (substring(mg.wTelSMS,1,1) != '+') THEN  '+' + mg.wTelSMS ELSE mg.wTelSMS END ) 
		--From eOperateTranDtl mcDtl 
		--LEFT JOIN mAgent mg on mcDtl.wAgentCodeIn = mg.wAgentCodeIn
		--WHERE mcDtl.RowID = @pRowID

	--- Add 戶口 Record -----------
	-- 戶口
	--insert into @sOperateShareTelList
	--	select -1,-1,'CUSTOMER','C',mc.wAgentCodeIn, mg.wCName,(CASE WHEN (substring(mg.wTelSMS,1,1) != '+') THEN  '+' + mg.wTelSMS ELSE mg.wTelSMS END),
	--			'' as wCompPortionStr, '' as wOperateAgent
	--		From eOperateTran mc
	--		LEFT JOIN mAgent mg on mg.wAgentCodeIn = mc.wAgentCodeIn
	--		WHERE 
 --           	mc.RowID = @pOperateTranRID
 --           AND
 --           	@sSendAgentSMS = 'Y'

	select * from @sOperateShareTelList Order by wType, wOperateCompRID, wIsSMSShowAgent, wIsSMSShowAllRatio, wIsManagement
	---------------------------------------------------------------------------------------------------------------------------------------------------------


END




GO
