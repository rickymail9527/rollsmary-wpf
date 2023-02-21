SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSMSBPlayShareTelLst]
(
	/*
		select * from eBPlayTranDtl where wBPlayTranRID In (select RowId from eBPlayTran where wRefNo='FTA000007')
		exec  [dbo].[spqGetSMSBPlayShareTelLst] 12
		exec  [dbo].[spqGetSMSBPlayShareTelLst] 1
		exec  [dbo].[spqGetSMSBPlayShareTelLst] 16		
		exec  [dbo].[spqGetSMSBPlayShareTelLst] 270
	*/
	@pRowID AS	BIGINT --wBPlayTranRID - RowID
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @sBPlayShareTelList Table (
	   rowID bigint,
	   wBPlayTranRID bigint,
	   wAgentCName nvarchar(50),
	   wType varchar(5),  -- A-Agent, U-Upper Agent, S is Share (佔成)
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(1300),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wAgentPortionStr nvarchar(100),
	   wBPlayAgent nvarchar(100),
	   wCustomerCName nvarchar(30)
	)
	/*
	 -- For edmx
		Select 
			rowID,
			wBPlayTranRID,
			wAgentCName,
			wType,
			wAgentCodeIn,
			wShareCName,
			wTelSMS,
			wIsSMSShowAllRatio,
			wIsSMSShowAgent,
			wIsManagement,
			wAgentPortionStr,
			wBPlayAgent,
			wCustomerCName
		 from @sBPlayShareTelList
		return
	*/

	Declare @sBPlayAgentPortion Table (
	   wAgentCodeIn varchar(14),
	   wType varchar(2),
	   wParticipantName nvarchar(40),
	   wParticipantType nvarchar(15),
	   wAgentPortionStr nvarchar(300)
	)

	declare 
    	@pBPlayTranDtlCurDateTime datetime,		
		@pBPlayTranRID bigint,
		@pBPlayStatus varchar(5),
		@pSeqNo int,
        @sSendAgentSMS varchar(1),
		@sBPlayAgentCodeIn VARCHAR(14),
		@sBPlayAgentCode_Display nvarchar(30),
		@sBPlayAgentCName nvarchar(30),
		@sIntroAgentCodeIn VARCHAR(14),
		@sIntroAgentCode_Display nvarchar(30),
		@sIntroAgentCName nvarchar(30),
		@sCustomerCName nvarchar(30),
		@sExternalAgentCodeName nvarchar(30),
		@sBPlayCompNo int,
		@sBPlayTranDate datetime,
		@sSettlePeriod varchar(6)

	select @pBPlayStatus = d.wStatusBPlay, @pSeqNo = d.wSeqNo, @pBPlayTranDtlCurDateTime = d.wCurDateTime, 
			@sBPlayAgentCodeIn = isnull(d.wAgentCodeIn, ''),
			@sBPlayAgentCode_Display = isnull(m.wAgentCode_Display,''), @sBPlayAgentCName = isnull(m.wCName, ''),
			@sCustomerCName = (CASE WHEN isnull(wCustomerRID, 0) =0 THEN wCustExtName ELSE isnull(c.wCustCName, '') END),
			@sExternalAgentCodeName = isnull(d.wExternalAgentCodeName,''),
			@sBPlayCompNo = t.wCompNo,
			@sBPlayTranDate = t.wDate
		From eBPlayTranDtl d
		Left Join eBPlayTran t on t.RowID = d.wBPlayTranRID
		Left Join mCustomer c on c.RowID = t.wCustomerRID
		Left Join mAgent m on m.wAgentCodeIn = d.wAgentCodeIn
		where d.RowID = @pRowID
	select @pBPlayTranRID = wBPlayTranRID, @sSendAgentSMS = wSendAgentSMS from eBPlayTranDtl where RowID = @pRowID
	select @sSettlePeriod = (SELECT TOP 1 wYear+wMonth from mSettlePeriod where wCompNo=@sBPlayCompNo And @sBPlayTranDate between wStartDate And wEndDate)
	--PRINT @sBPlayTranDate 

	--print @pBPlayTranRID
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
		From eBPlayTranAgent tc 
			left join mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wBPlayTranRID = @pBPlayTranRID
		AND (wRatio + wShareRatio) > 0 --FOR CHECKING 偷食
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
				IF (@cuAgentCodeIn = @sBPlayAgentCodeIn)
				BEGIN
					SET @sBAgentPortionStr = @cuAgentCode_Display + (CASE WHEN @sCompCount > 1 THEN N'-各' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN '- ' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%' END)
				END

			END
			ELSE BEGIN
				SET @sAgentPortionStr = @sAgentPortionStr + ', ' + (CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END)
				SET @sCompCount += 1;
			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
	---
 --print @pAgentPortionStr

	Insert into @sBPlayAgentPortion 
			(wAgentCodeIn, wType, wParticipantName, wParticipantType, wAgentPortionStr) 
		Select '', '', N'管理層', 'MANAGE', @sAgentPortionStr
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion By Comp Group (base on AgentCodeIn)
	SET @sCompCount = 0
	SET @sRecCount = 0
	
	DECLARE cuCompPortion CURSOR local static read_only
	FOR 
		Select tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, (wRatio + wShareRatio) AS wRatio 
		From eBPlayTranAgent tc 
			 inner join mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wBPlayTranRID = @pBPlayTranRID
		AND (wRatio + wShareRatio) > 0 --FOR CHECKING 偷食
		group by tc.wAgentCodeIn, tc.wBPlayTranRID, m.wCName, m.wAgentCode_Display, tc.wParticipantName, tc.wParticipantType, wRatio , wShareRatio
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
																WHEN @sCompCount = 1 THEN N'- ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' END) 
														  --For agent ratio
														  --+ (CASE WHEN @sPrevAgentCodeIn != @sBPlayAgentCodeIn THEN ', ' + isnull(@sBAgentPortionStr,'') ELSE '' END)
				Insert into @sBPlayAgentPortion 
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
																	WHEN @sCompCount = 1 THEN N'- ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' END) +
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

--select * from @sBPlayAgentPortion return; 
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	--Only Send 佔成agent 
	-- Create Company Rate Portion (base on AgentLevel)　（Play agent and upper agent)
	--Declare @cuLvlAgentCodeIn nvarchar(18), @sAgentLevelCount int, @sAgentPortionStr_CurLevel nvarchar(300), @sAgentPortionStr_AccumLevel nvarchar(300)
	--Set @sAgentLevelCount = 0;
	--SET @sAgentPortionStr_AccumLevel ='';
	--DECLARE cuCompPortion CURSOR local static read_only		
	--FOR 
	--	Select wLvlAgentCodeIn
	--	From mAgentLevel
	--	Where wAgentCodeIn = @sBPlayAgentCodeIn And 
	--		  (wEffectYearMth <= @sSettlePeriod And (wExpireYearMth = '' OR wExpireYearMth >= @sSettlePeriod))
	--	Order by wAgentLevel desc

	--OPEN cuCompPortion
	--FETCH NEXT FROM cuCompPortion INTO @cuLvlAgentCodeIn
	--WHILE (@@FETCH_STATUS = 0)
	--BEGIN			
	--	SET @sAgentPortionStr_CurLevel = isnull((Select wAgentPortionStr from @sBPlayAgentPortion Where wAgentCodeIn = @cuLvlAgentCodeIn),'')
	--	SET @sAgentPortionStr_AccumLevel = @sAgentPortionStr_AccumLevel + 
	--									   (CASE WHEN @sAgentPortionStr_AccumLevel != '' And @sAgentPortionStr_CurLevel != '' THEN ',' ELSE '' END) + @sAgentPortionStr_CurLevel
	--	---
	--	Insert into @sBPlayAgentPortion 
	--			(wAgentCodeIn, wType, wParticipantName, wParticipantType, wAgentPortionStr) 
	--		Select @cuLvlAgentCodeIn, (CASE WHEN @cuLvlAgentCodeIn = @sBPlayAgentCodeIn THEN 'A' ELSE 'AU' END), '', '', @sAgentPortionStr_AccumLevel
	--	---
	--	SET @sAgentLevelCount = @sAgentLevelCount + 1;
	--	FETCH NEXT FROM cuCompPortion INTO @cuLvlAgentCodeIn

	--END
	--CLOSE cuCompPortion
	--DEALLOCATE cuCompPortion

	-- --if the 佔成agent is Play Agent or Upper Agent, then  delete it
	--Delete s from @sBPlayAgentPortion s
	--	Where s.wType = 'S' And s.wAgentCodeIn In (Select wAgentCodeIn From @sBPlayAgentPortion Where wType In ('A', 'AU'))

	Update @sBPlayAgentPortion Set wType = 'A'
		Where wType = 'S' And wAgentCodeIn = @sBPlayAgentCodeIn

	--Update @sBPlayAgentPortion Set wType = 'AU'
	--	Where wType = 'S' And wAgentCodeIn != @sBPlayAgentCodeIn

	-- update empty agentportionstr to '-'
	Update @sBPlayAgentPortion Set wAgentPortionStr='---' Where wAgentPortionStr =''

--select * from @sBPlayAgentPortion; return;
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	--- Add Share Record -----------
	insert into @sBPlayShareTelList
		select  
				mc.rowId, @pBPlayTranRID as wBPlayTranRID, mc.wCName, cpAll.wType, mc.wAgentCodeIn, mc.wCName,
				(CASE WHEN (substring(mc.wTelSMS,1,1) != '+') THEN  '+' + mc.wTelSMS ELSE mc.wTelSMS END ) as wTelSMS,
				'N', 'Y', 'N',
				 cpAll.wAgentPortionStr  as wAgentPortionStr, 
				 @sBPlayAgentCode_Display + ' ' + @sBPlayAgentCName  as wBPlayAgent, @sCustomerCName
			From @sBPlayAgentPortion cpAll
				 Left Join eBPlayTranAgent fta on fta.wAgentCodeIn = cpAll.wAgentCodeIn And fta.wParticipantType = cpAll.wParticipantType And fta.wBPlayTranRID = @pBPlayTranRID 
				 LEFT JOIN mAgent mc on mc.wAgentCodeIn = cpAll.wAgentCodeIn
			WHERE cpAll.wAgentCodeIn != @sBPlayAgentCodeIn And cpAll.wType != ''
				  -- And isnull(mc.wTelSMS,'') != ''
		UNION ALL
		select 
				mc.rowId, @pBPlayTranRID, mc.wCName, cpAll.wType, mc.wAgentCodeIn, mc.wCName,
				--(CASE WHEN isnull(wTelSMS_Foreign,'') != '' THEN (CASE WHEN (substring(wTelSMS_Foreign,1,1) != '+') THEN  '+' + wTelSMS_Foreign ELSE wTelSMS_Foreign END) ELSE 
				--(CASE WHEN (substring(wTelSMS,1,1) != '+') THEN  '+' + wTelSMS ELSE wTelSMS END ) END) as wTelSMS,				
				(CASE WHEN (substring(wTelSMS,1,1) != '+') THEN  '+' + wTelSMS ELSE wTelSMS END ) as wTelSMS,
				'N', 'Y', 'N',
				 cpAll.wAgentPortionStr  as wAgentPortionStr, 
				 @sBPlayAgentCode_Display + ' ' + @sBPlayAgentCName  as wBPlayAgent, @sCustomerCName
			FROM mAgent mc
				 inner JOIN @sBPlayAgentPortion cpAll on cpAll.wAgentCodeIn = mc.wAgentCodeIn
			WHERE mc.wAgentCodeIn = @sBPlayAgentCodeIn

	--- Add Management Record -----------  (all Tran need to send to Management Tel)
	Declare @sManageTelNo nvarchar(1300)
	--SET @sManageTelNo = isnull((Select wValue From mSysTable Where wItemCode='OVERSEA_MANAGE_TOURSMS'), '')
	
	--SET @sManageTelNo = ISNULL((SELECT wTel + ','
	--							FROM mSMSManageTel Bl2
	--							WHERE wType='BPlay'
	--							GROUP BY Bl2.wTel
	--							ORDER BY Bl2.wTel
	--							FOR XML PATH('')),'')

	SET @sManageTelNo = ISNULL((SELECT wTel + ',' From
								(Select wTel as wTel
									FROM mSMSManageTel Bl2
									WHERE wType='BPlay' And wGroup!=N'場面' 
								 UNION ALL
								 Select wSmsStaffCage from 
									mCompany Where wCompNo=@sBPlayCompNo
								) as tel
								GROUP BY tel.wTel
								ORDER BY tel.wTel
								FOR XML PATH('')), '')

	SET @sManageTelNo = LEFT(@sManageTelNo ,LEN(@sManageTelNo) - 1)
--Select * from @sBPlayShareTelList;return;
	insert into @sBPlayShareTelList
		select 
			-1, @pBPlayTranRID, cpAll.wParticipantName, 'S', '', cpAll.wParticipantName, @sManageTelNo as wTelSMS,
			'Y', 'Y', 'Y',
			cpAll.wAgentPortionStr  as wAgentPortionStr, 
			@sBPlayAgentCode_Display + ' ' + @sBPlayAgentCName  as wBPlayAgent, @sCustomerCName
		FROM @sBPlayAgentPortion cpAll
		WHERE cpAll.wParticipantType = 'MANAGE'

--Select * from @sBPlayShareTelList;return;
				
	-- if Share Record exist, add last record to End the loop (For PopupSMSPreview.xaml - AddOperateSMS())
	IF (Select Count(*) From @sBPlayShareTelList Where wType = 'S' or wType = 'A') > 0 BEGIN
		insert into @sBPlayShareTelList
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

	select * from @sBPlayShareTelList Order by wType, wBPlayTranRID, wIsSMSShowAgent, wIsSMSShowAllRatio, wIsManagement
	---------------------------------------------------------------------------------------------------------------------------------------------------------


END
GO
