SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetSMSFBPlayShareTelLst]
(
	/*
		select * from eFBPlayTranDtl where wFBPlayTranRID In (select RowId from eFBPlayTran where wRefNo='FTA000007')
		exec  [dbo].[spqGetSMSFBPlayShareTelLst] 12
		exec  [dbo].[spqGetSMSFBPlayShareTelLst] 1
		exec  [dbo].[spqGetSMSFBPlayShareTelLst] 16		
		exec  [dbo].[spqGetSMSFBPlayShareTelLst] 10352
	*/
	@pRowID AS	BIGINT --wFBPlayTranRID - RowID
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @sFBPlayShareTelList Table (
	   rowID bigint,
	   wFBPlayTranRID bigint,
	   wAgentCName nvarchar(50),
	   wType varchar(5),  -- A-Agent, U-Upper Agent, S is Share (佔成)
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(1000),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wAgentPortionStr nvarchar(100),
	   wFBPlayAgent nvarchar(100),
	   wCustomerCName nvarchar(30)
	)
	/* For edmx
		Select * from @sFBPlayShareTelList
		return
	*/

	Declare @sFBPlayAgentPortion Table (
	   wAgentCodeIn varchar(14),
	   wType varchar(2),
	   wParticipantName nvarchar(40),
	   wParticipantType nvarchar(15),
	   wAgentPortionStr nvarchar(300)
	)

	declare 
    	@pFBPlayTranDtlCurDateTime datetime,		
		@pFBPlayTranRID bigint,
		@pFBPlayStatus varchar(5),
		@pSeqNo int,
        @sSendAgentSMS varchar(1),
		@sFBPlayAgentCodeIn VARCHAR(14),
		@sFBPlayAgentCode_Display nvarchar(30),
		@sFBPlayAgentCName nvarchar(30),
		@sIntroAgentCodeIn VARCHAR(14),
		@sIntroAgentCode_Display nvarchar(30),
		@sIntroAgentCName nvarchar(30),
		@sCustomerCName nvarchar(30),
		@sExternalAgentCodeName nvarchar(30),
		@sFBPlayCompNo int,
		@sFBPlayTranDate datetime,
		@sSettlePeriod varchar(6)

	select @pFBPlayStatus = d.wStatusFBPlay, @pSeqNo = d.wSeqNo, @pFBPlayTranDtlCurDateTime = d.wCurDateTime, 
			@sFBPlayAgentCodeIn = isnull(d.wAgentCodeIn, ''),
			@sFBPlayAgentCode_Display = isnull(m.wAgentCode_Display,''), @sFBPlayAgentCName = isnull(m.wCName, ''),
			@sCustomerCName = (CASE WHEN isnull(wCustomerRID, 0) =0 THEN wCustExtName ELSE isnull(c.wCustCName, '') END),
			@sExternalAgentCodeName = isnull(d.wExternalAgentCodeName,''),
			@sFBPlayCompNo = t.wCompNo,
			@sFBPlayTranDate = t.wDate
		From eFBPlayTranDtl d
		Left Join eFBPlayTran t on t.RowID = d.wFBPlayTranRID
		Left Join mCustomer c on c.RowID = t.wCustomerRID
		Left Join mAgent m on m.wAgentCodeIn = d.wAgentCodeIn
		where d.RowID = @pRowID
	select @pFBPlayTranRID = wFBPlayTranRID, @sSendAgentSMS = wSendAgentSMS from eFBPlayTranDtl where RowID = @pRowID
	select @sSettlePeriod = (Select wYear+wMonth from mSettlePeriod where wCompNo=@sFBPlayCompNo And @sFBPlayTranDate between wStartDate And wEndDate)

	--print @pFBPlayTranRID
	--print @pSeqNo
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	declare @cuAgentCodeIn VARCHAR(14)
	declare @cuAgentName nvarchar(100)
	declare @cuRatio numeric(18,4), @cuParticipantName nvarchar(40), @cuParticipantType varchar(15), @cuAgentCode_Display nvarchar(30)
	declare @sAgentPortionStr nvarchar(300), @sPrevRatio numeric(18,4), @sCompCount int, @sRecCount int
	declare @sPrevAgentCodeIn VARCHAR(14), @cuAgentKey nvarchar(18)
	declare @sBAgentPortionStr nvarchar(300)
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion (include all agentCode)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		Select tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, (wRatio + wShareRatio) AS wRatio 
		From eFBPlayTranAgent tc 
			left join mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wFBPlayTranRID = @pFBPlayTranRID
		group by tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, wRatio , wShareRatio
		UNION ALL 
		Select '9999999999', '', '', '', '', 999999
		Order by wRatio, wCName	
			
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sAgentPortionStr = (CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END)
			SET @sPrevRatio = @cuRatio
			SET @sCompCount = 1;
		END
		ELSE BEGIN	-- Process
			IF (@sPrevRatio !=@cuRatio) BEGIN

				SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN '- ' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%' END) +
										(CASE WHEN @cuAgentCodeIn = '9999999999' THEN '' ELSE ', ' + 
												(CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END) END)
				SET @sPrevRatio = @cuRatio;
				SET @sCompCount = 1;

				-- For keep agent ratio
				IF (@cuAgentCodeIn = @sFBPlayAgentCodeIn)
				BEGIN
					SET @sBAgentPortionStr = @cuAgentCode_Display + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN '- ' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%' END)
				END

			END
			ELSE BEGIN
				SET @sAgentPortionStr = @sAgentPortionStr + ', ' + (CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END)
				SET @sCompCount = @sCompCount + 1;
			END
		END
		SET @sRecCount = @sRecCount + 1;
		FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
	---
 --print @pAgentPortionStr

	Insert into @sFBPlayAgentPortion 
			(wAgentCodeIn, wType, wParticipantName, wParticipantType, wAgentPortionStr) 
		Select '', '', N'管理層', 'MANAGE', @sAgentPortionStr
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion By Comp Group (base on AgentCodeIn)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only
	FOR 
		Select tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, (wRatio + wShareRatio) AS wRatio  
		From eFBPlayTranAgent tc 
			 inner join mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wFBPlayTranRID = @pFBPlayTranRID
		group by tc.wAgentCodeIn, tc.wFBPlayTranRID, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, wRatio , wShareRatio
		UNION ALL 
		Select '9999999999', '', '', '', '', 999999
		Order by wAgentCodeIn, wRatio, wCName	

	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sAgentPortionStr = @cuAgentCode_Display;
			SET @sPrevAgentCodeIn = @cuAgentCodeIn;
			SET @sPrevRatio = @cuRatio;			
			SET @cuAgentKey = @cuAgentCodeIn;
			SET @sCompCount = 1;
						
		END
		ELSE BEGIN	-- Process
			IF (@cuAgentKey != @cuAgentCodeIn) BEGIN
				-- Insert into company group table 
				SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN '- ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' END) 
														  --For agent ratio
														  + (CASE WHEN @sPrevAgentCodeIn != @sFBPlayAgentCodeIn THEN ', ' + @sBAgentPortionStr ELSE '' END)
				Insert into @sFBPlayAgentPortion 
						(wAgentCodeIn, wType, wParticipantName, wParticipantType, wAgentPortionStr) 
					Select @sPrevAgentCodeIn, 'S', @cuParticipantName, @cuParticipantType, @sAgentPortionStr

				-- reset all key
				SET @sAgentPortionStr = @cuAgentCode_Display;
				SET @sPrevAgentCodeIn = @cuAgentCodeIn;
				SET @sPrevRatio = @cuRatio;			
				SET @cuAgentKey = @cuAgentCodeIn;
				SET @sCompCount = 1;

			END
			ELSE BEGIN
				IF (@sPrevRatio !=@cuRatio) BEGIN
					SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'
																	WHEN @sCompCount = 1 THEN '- ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' END) +
											(CASE WHEN @cuAgentCodeIn = '9999999999' THEN '' ELSE ', ' + @cuAgentCode_Display END)
					SET @sPrevAgentCodeIn = @cuAgentCodeIn;
					SET @sPrevRatio = @cuRatio;	
					SET @sCompCount = 1;
				END
				ELSE BEGIN
				--select @cuAgentCode_Display
					SET @sAgentPortionStr = @sAgentPortionStr + ', ' + @cuAgentCode_Display
					SET @sCompCount +=1;
				END

			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion

--select * from @sFBPlayAgentPortion return; 
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	--Only Send 佔成agent 
	-- Create Company Rate Portion (base on AgentLevel)　（Play agent and upper agent)
	--Declare @cuLvlAgentCodeIn VARCHAR(18), @sAgentLevelCount int, @sAgentPortionStr_CurLevel nvarchar(300), @sAgentPortionStr_AccumLevel nvarchar(300)
	--Set @sAgentLevelCount = 0;
	--SET @sAgentPortionStr_AccumLevel ='';
	--DECLARE cuCompPortion CURSOR local static read_only		
	--FOR 
	--	Select wLvlAgentCodeIn
	--	From mAgentLevel
	--	Where wAgentCodeIn = @sFBPlayAgentCodeIn And 
	--		  (wEffectYearMth <= @sSettlePeriod And (wExpireYearMth = '' OR wExpireYearMth >= @sSettlePeriod))
	--	Order by wAgentLevel desc

	--OPEN cuCompPortion
	--FETCH NEXT FROM cuCompPortion INTO @cuLvlAgentCodeIn
	--WHILE (@@FETCH_STATUS = 0)
	--BEGIN			
	--	SET @sAgentPortionStr_CurLevel = isnull((Select wAgentPortionStr from @sFBPlayAgentPortion Where wAgentCodeIn = @cuLvlAgentCodeIn),'')
	--	SET @sAgentPortionStr_AccumLevel = @sAgentPortionStr_AccumLevel + 
	--									   (CASE WHEN @sAgentPortionStr_AccumLevel != '' And @sAgentPortionStr_CurLevel != '' THEN ',' ELSE '' END) + @sAgentPortionStr_CurLevel
	--	---
	--	Insert into @sFBPlayAgentPortion 
	--			(wAgentCodeIn, wType, wParticipantName, wParticipantType, wAgentPortionStr) 
	--		Select @cuLvlAgentCodeIn, (CASE WHEN @cuLvlAgentCodeIn = @sFBPlayAgentCodeIn THEN 'A' ELSE 'AU' END), '', '', @sAgentPortionStr_AccumLevel
	--	---
	--	SET @sAgentLevelCount = @sAgentLevelCount + 1;
	--	FETCH NEXT FROM cuCompPortion INTO @cuLvlAgentCodeIn

	--END
	--CLOSE cuCompPortion
	--DEALLOCATE cuCompPortion

	-- --if the 佔成agent is Play Agent or Upper Agent, then  delete it
	--Delete s from @sFBPlayAgentPortion s
	--	Where s.wType = 'S' And s.wAgentCodeIn In (Select wAgentCodeIn From @sFBPlayAgentPortion Where wType In ('A', 'AU'))

	Update @sFBPlayAgentPortion Set wType = 'A'
		Where wType = 'S' And wAgentCodeIn = @sFBPlayAgentCodeIn

	--Update @sFBPlayAgentPortion Set wType = 'AU'
	--	Where wType = 'S' And wAgentCodeIn != @sFBPlayAgentCodeIn

	-- update empty agentportionstr to '-'
	Update @sFBPlayAgentPortion Set wAgentPortionStr='---' Where wAgentPortionStr =''

--select * from @sFBPlayAgentPortion; return;
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	--- Add Share Record -----------
	insert into @sFBPlayShareTelList
		select  
				mc.rowId, @pFBPlayTranRID as wFBPlayTranRID, mc.wCName, cpAll.wType, mc.wAgentCodeIn, mc.wCName,
				(CASE WHEN (substring(mc.wTelSMS,1,1) != '+') THEN  '+' + mc.wTelSMS ELSE mc.wTelSMS END ) as wTelSMS,
				'N', 'Y', 'N',
				 cpAll.wAgentPortionStr  as wAgentPortionStr, 
				 @sFBPlayAgentCode_Display + ' ' + @sFBPlayAgentCName  as wFBPlayAgent, @sCustomerCName
			From @sFBPlayAgentPortion cpAll
				 Left Join eFBPlayTranAgent fta on fta.wAgentCodeIn = cpAll.wAgentCodeIn And fta.wParticipantType = cpAll.wParticipantType And fta.wFBPlayTranRID = @pFBPlayTranRID 
				 LEFT JOIN mAgent mc on mc.wAgentCodeIn = cpAll.wAgentCodeIn
			WHERE cpAll.wAgentCodeIn != @sFBPlayAgentCodeIn And cpAll.wType != ''
				  -- And isnull(mc.wTelSMS,'') != ''
		UNION ALL
		select 
				mc.rowId, @pFBPlayTranRID, mc.wCName, cpAll.wType, mc.wAgentCodeIn, mc.wCName,
				--(CASE WHEN isnull(wTelSMS_Foreign,'') != '' THEN (CASE WHEN (substring(wTelSMS_Foreign,1,1) != '+') THEN  '+' + wTelSMS_Foreign ELSE wTelSMS_Foreign END) ELSE 
				--(CASE WHEN (substring(wTelSMS,1,1) != '+') THEN  '+' + wTelSMS ELSE wTelSMS END ) END) as wTelSMS,
				(CASE WHEN (substring(wTelSMS,1,1) != '+') THEN  '+' + wTelSMS ELSE wTelSMS END ) as wTelSMS,
				'N', 'Y', 'N',
				 cpAll.wAgentPortionStr  as wAgentPortionStr, 
				 @sFBPlayAgentCode_Display + ' ' + @sFBPlayAgentCName  as wFBPlayAgent, @sCustomerCName
			FROM mAgent mc
				 inner JOIN @sFBPlayAgentPortion cpAll on cpAll.wAgentCodeIn = mc.wAgentCodeIn
			WHERE mc.wAgentCodeIn = @sFBPlayAgentCodeIn

	--- Add Management Record -----------  (all Tran need to send to Management Tel)
	Declare @sManageTelNo nvarchar(1000)
	--SET @sManageTelNo = isnull((Select wValue From mSysTable Where wItemCode='OVERSEA_MANAGE_TOURSMS'), '')
	--insert into @sFBPlayShareTelList
	--	select 
	--		-1, @pFBPlayTranRID, cpAll.wParticipantName, 'S', '', cpAll.wParticipantName, @sManageTelNo as wTelSMS,
	--		'Y', 'Y', 'Y',
	--		cpAll.wAgentPortionStr  as wAgentPortionStr, 
	--		@sFBPlayAgentCode_Display + ' ' + @sFBPlayAgentCName  as wFBPlayAgent, @sCustomerCName
	--	FROM @sFBPlayAgentPortion cpAll
	--	WHERE cpAll.wParticipantType = 'MANAGE'

--Select * from @sFBPlayShareTelList;return;
				
	-- if Share Record exist, add last record to End the loop (For PopupSMSPreview.xaml - AddOperateSMS())
	IF (Select Count(*) From @sFBPlayShareTelList Where wType = 'S' or wType = 'A') > 0 BEGIN
		insert into @sFBPlayShareTelList
			select 9999999999 as rowID, 999999 as wOperateCompRID, '' as wCompCName, 'S' as wType, '9999999999' as wAgentCodeIn, '' as wShareCName, '' as wTelSMS,
				'N' as wIsSMSShowAllRatio, 'N' as wIsSMSShowAgent, 'N' as wIsManagement, '' as wCompPortionStr, 
				'' as wOperateAgent, '' as wCustomerCName			
	END 
--Select * from @sOperateShareTelList

	Declare @sMainOperateComp bigint
	Declare @sIntrodOperateCompRID bigint
	Declare @sIntroducer nvarchar(20)
	SET @sMainOperateComp = (Select RowID From mOperateComp Where wMain=1);
	SET @sIntrodOperateCompRID = 0;

	select * from @sFBPlayShareTelList Order by wType, wFBPlayTranRID, wIsSMSShowAgent, wIsSMSShowAllRatio, wIsManagement
	---------------------------------------------------------------------------------------------------------------------------------------------------------


END





GO
