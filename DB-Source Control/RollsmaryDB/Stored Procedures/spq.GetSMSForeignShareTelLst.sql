SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSForeignShareTelLst]
(
	/*
		select * from eForeignTranDtl where wForeignTranRID In (select RowId from eForeignTran where wRefNo='FTA000007')
		exec  [dbo].[spqGetSMSForeignShareTelLst] 12
		exec  [dbo].[spqGetSMSForeignShareTelLst] 1
		exec  [dbo].[spqGetSMSForeignShareTelLst] 173		
		exec  [dbo].[spqGetSMSForeignShareTelLst] 22

		exec  [spq].[GetSMSForeignShareTelLst] 1
	*/
	@pRowID AS	BIGINT --wForeignTranRID - RowID
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @sForeignShareTelList Table (
	   rowID bigint,
	   wForeignTranRID bigint,
	   wAgentCName nvarchar(30),
	   wType varchar(5),  -- A-Agent, U-Upper Agent, S is Share (佔成)
	   wAgentCodeIn varchar(14),
	   wShareCName nvarchar(30),
	   wTelSMS nvarchar(1000),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wAgentPortionStr nvarchar(100),
	   wForeignAgent nvarchar(100),
	   wForeignAgentNickName NVARCHAR(100),
	   wCustomerCName nvarchar(30),
	   wForeignAgentEng varchar(100),
	   wCustomerEName nvarchar(100)
	)
	/* For edmx
		Select * from @sForeignShareTelList
	*/

	
/*
-- use for edmx (wcf)
Declare @sRtn Table
	(
	   rowID bigint,
	   wForeignTranRID bigint,
	   wAgentCName nvarchar(50),
	   wType nvarchar(5),
	   wAgentCodeIn varchar(18),
	   wShareCName nvarchar(50),
	   wTelSMS nvarchar(1000),
	   wIsSMSShowAllRatio varchar(1),
	   wIsSMSShowAgent varchar(1),
	   wIsManagement varchar(1),
	   wAgentPortionStr nvarchar(100),
	   wForeignAgent nvarchar(100),
	   wForeignAgentNickName NVARCHAR(100),
	   wCustomerCName nvarchar(30),
	   wForeignAgentEng varchar(100),
	   wCustomerEName varchar(100)
);
 SELECT * from @sRtn;
*/

	Declare @sForeignAgentPortion Table (
	   wAgentCodeIn varchar(14),
	   wType varchar(2),
	   wParticipantName nvarchar(40),
	   wParticipantType nvarchar(15),
	   wAgentPortionStr nvarchar(300)
	)

	declare 
    	@pForeignTranDtlCurDateTime datetime,		
		@pForeignTranRID bigint,
		@pForeignStatus varchar(5),
		@pSeqNo int,
        @sSendAgentSMS varchar(1),
		@sForeignAgentCodeIn VARCHAR(14),
		@sForeignAgentCode_Display nvarchar(30),
		@sForeignAgentCode_Display_Eng nvarchar(50),
		@sForeignAgentCName nvarchar(30),
		@sForeignAgentEName nvarchar(100),
		@sIntroAgentCodeIn VARCHAR(14),
		@sIntroAgentCode_Display nvarchar(30),
		@sIntroAgentCName nvarchar(30),
		@sCustomerCName nvarchar(30),
		@sCustomerEName nvarchar(100),
		@sExternalAgentCodeName nvarchar(30),
		@sForeignCompNo int,
		@sForeignCageCodeIn varchar(14),
		@sForeignTranDate datetime,
		@sSettlePeriod varchar(6),
		@sForeignAgentNickName NVARCHAR(100);

     ;WITH cteAllForeignTran AS (
	   SELECT eft.RowID, eft.wCustomerRID, eft.wCustExtName, eft.wCompNo, eft.wCageCodeIn, eft.wDate FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT vft.RowID, vft.wCustomerRID, vft.wCustExtName, vft.wCompNo, vft.wCageCodeIn, vft.wDate FROM arch.vwForeignTran AS vft
	),
	cteAllForeignTranDtl AS (
		  SELECT eftd.wStatusForeign, eftd.wSeqNo, eftd.wCurDateTime, eftd.wAgentCodeIn, eftd.wExternalAgentCodeName, eftd.wForeignTranRID, eftd.RowID FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT vftd.wStatusForeign, vftd.wSeqNo, vftd.wCurDateTime, vftd.wAgentCodeIn, vftd.wExternalAgentCodeName, vftd.wForeignTranRID, vftd.RowID FROM arch.vwForeignTranDtl AS vftd
	)
	select @pForeignStatus = d.wStatusForeign, @pSeqNo = d.wSeqNo, @pForeignTranDtlCurDateTime = d.wCurDateTime, 
			@sForeignAgentCodeIn = isnull(d.wAgentCodeIn, ''),
			@sForeignAgentCode_Display = isnull(m.wAgentCode_Display,''), 
			@sForeignAgentCode_Display_Eng = '(' + m.wShareGrp + ') ' + m.wGroupNo + ' Group ' + m.wAgentNo,
			@sForeignAgentCName = isnull(m.wCName, ''),
			@sForeignAgentEName = isnull(m.wEName, isnull(m.wCName, '')),
			@sCustomerCName = (CASE WHEN isnull(t.wCustomerRID, 0) =0 THEN t.wCustExtName ELSE isnull(c.wCustCName, '') END),
			@sCustomerEName = (CASE WHEN isnull(t.wCustomerRID, 0) =0 THEN t.wCustExtName ELSE isnull(c.wCustEName, isnull(c.wCustCName, '')) END),
			@sExternalAgentCodeName = isnull(d.wExternalAgentCodeName,''),
			@sForeignCompNo = t.wCompNo,
			@sForeignCageCodeIn = t.wCageCodeIn,
			@sForeignTranDate = t.wDate,
			@sForeignAgentNickName = m.wNickName
		From cteAllForeignTranDtl d
		Left Join cteAllForeignTran t on t.RowID = d.wForeignTranRID
		Left Join dbo.mCustomer c on c.RowID = t.wCustomerRID
		Left Join dbo.mAgent m on m.wAgentCodeIn = d.wAgentCodeIn
		where d.RowID = @pRowID;
     WITH cteAllForeignTranDtl AS (
		  SELECT eftd.wForeignTranRID, eftd.wSendAgentSMS, eftd.RowID FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT vftd.wForeignTranRID, vftd.wSendAgentSMS, vftd.RowID FROM arch.vwForeignTranDtl AS vftd
	)
	select @pForeignTranRID = cteAllForeignTranDtl.wForeignTranRID, @sSendAgentSMS = cteAllForeignTranDtl.wSendAgentSMS from cteAllForeignTranDtl where cteAllForeignTranDtl.RowID = @pRowID
	select @sSettlePeriod = (Select wYear+wMonth from dbo.mSettlePeriod where wCompNo=@sForeignCompNo AND wCageCodeIn = @sForeignCageCodeIn
		And @sForeignTranDate between wStartDate And wEndDate)

	--print @pForeignTranRID
	--print @pSeqNo
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	declare @cuAgentCodeIn VARCHAR(14)
	declare @cuAgentName nvarchar(100)
	declare @cuRatio numeric(18,4), @cuParticipantName nvarchar(40), @cuParticipantType varchar(15), @cuAgentCode_Display nvarchar(30)
	declare @sAgentPortionStr nvarchar(300), @sPrevRatio numeric(18,4), @sCompCount int, @sRecCount int
	declare @sPrevAgentCodeIn VARCHAR(14), @cuAgentKey nvarchar(18)
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion (include all agentCode)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
	     WITH cteAllForeignTranAgent AS (
		  SELECT efta.wParticipantName, efta.wParticipantType, efta.wRatio, efta.wAgentCodeIn, efta.wForeignTranRID FROM dbo.eForeignTranAgent AS efta
		  UNION ALL
		  SELECT vfta.wParticipantName, vfta.wParticipantType, vfta.wRatio, vfta.wAgentCodeIn, vfta.wForeignTranRID FROM arch.vwForeignTranAgent AS vfta
	     )
		Select tc.wAgentCodeIn, m.wCName, wAgentCode_Display = CASE WHEN ISNULL(m.wAgentCode_Old,'') = '' THEN m.wAgentCode ELSE m.wAgentCode_Old END, tc.wParticipantName, tc.wParticipantType, tc.wRatio 
		From cteAllForeignTranAgent tc 
			left join dbo.mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wForeignTranRID = @pForeignTranRID and tc.wRatio != 0
		group by tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display,m.wAgentCode_Old,m.wAgentCode, tc.wParticipantName, tc.wParticipantType, tc.wRatio 
		UNION ALL 
		Select '9999999999', '', '', '', '', 999999
		Order by tc.wRatio, m.wCName	
			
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
				SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N' 各佔' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN N' 佔 ' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%' END) +
										(CASE WHEN @cuAgentCodeIn = '9999999999' THEN '' ELSE ', ' + 
												(CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END) END)
				SET @sPrevRatio = @cuRatio;
				SET @sCompCount = 1;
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

	Insert into @sForeignAgentPortion 
			(wAgentCodeIn, wType, wParticipantName, wParticipantType, wAgentPortionStr) 
		Select '', '', N'管理層', 'MANAGE', @sAgentPortionStr
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion By Comp Group (base on AgentCodeIn)
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only
	FOR 
		Select tc.wAgentCodeIn, m.wCName, wAgentCode_Display = CASE WHEN ISNULL(m.wAgentCode_Old,'') = '' THEN m.wAgentCode ELSE m.wAgentCode_Old END, tc.wParticipantName, tc.wParticipantType, tc.wRatio 
		From dbo.eForeignTranAgent tc 
			 inner join dbo.mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wForeignTranRID = @pForeignTranRID and tc.wRatio != 0
		group by tc.wAgentCodeIn, tc.wForeignTranRID, m.wCName,m.wAgentCode_Display,m.wAgentCode_Old,m.wAgentCode, tc.wParticipantName, tc.wParticipantType, tc.wRatio 
		UNION ALL 
		Select '9999999999', '', '', '', '', 999999
		Order by wAgentCodeIn, tc.wRatio, m.wCName	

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
				SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N' 各佔 ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN N' 佔 ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' END) 
				Insert into @sForeignAgentPortion 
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
					SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N' 各佔' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%'
																	WHEN @sCompCount = 1 THEN N' 佔 ' + CAST(convert(FLOAT, @sPrevRatio) as varchar(10)) +'%' END) +
											(CASE WHEN @cuAgentCodeIn = '9999999999' THEN '' ELSE ', ' + @cuAgentCode_Display END)
					SET @sPrevAgentCodeIn = @cuAgentCodeIn;
					SET @sPrevRatio = @cuRatio;	
					SET @sCompCount = 1;
				END
				ELSE BEGIN
				select @cuAgentCode_Display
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

	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion (base on AgentLevel)　（Play agent and upper agent)
	Declare @cuLvlAgentCodeIn VARCHAR(14), @sAgentLevelCount int, @sAgentPortionStr_CurLevel nvarchar(300), @sAgentPortionStr_AccumLevel nvarchar(300)
	Set @sAgentLevelCount = 0;
	SET @sAgentPortionStr_AccumLevel ='';
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		Select wLvlAgentCodeIn
		From dbo.mAgentLevel
		Where wAgentCodeIn = @sForeignAgentCodeIn And 
			  (wEffectYearMth <= @sSettlePeriod And (wExpireYearMth = '' OR wExpireYearMth >= @sSettlePeriod))
		Order by wAgentLevel desc

	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuLvlAgentCodeIn
	WHILE (@@FETCH_STATUS = 0)
	BEGIN			
		SET @sAgentPortionStr_CurLevel = isnull((Select wAgentPortionStr from @sForeignAgentPortion Where wAgentCodeIn = @cuLvlAgentCodeIn),'')
		SET @sAgentPortionStr_AccumLevel = @sAgentPortionStr_AccumLevel + 
										   (CASE WHEN @sAgentPortionStr_AccumLevel != '' And @sAgentPortionStr_CurLevel != '' THEN ',' ELSE '' END) + @sAgentPortionStr_CurLevel
		---
		Insert into @sForeignAgentPortion 
				(wAgentCodeIn, wType, wParticipantName, wParticipantType, wAgentPortionStr) 
			Select @cuLvlAgentCodeIn, (CASE WHEN @cuLvlAgentCodeIn = @sForeignAgentCodeIn THEN 'A' ELSE 'AU' END), '', '', @sAgentPortionStr_AccumLevel
		---
		SET @sAgentLevelCount = @sAgentLevelCount + 1;
		FETCH NEXT FROM cuCompPortion INTO @cuLvlAgentCodeIn
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion

	-- if the 佔成agent is Play Agent or Upper Agent, then  delete it
	Delete s from @sForeignAgentPortion s
		Where s.wType = 'S' And s.wAgentCodeIn In (Select wAgentCodeIn From @sForeignAgentPortion Where wType In ('A', 'AU'))

	-- update empty agentportionstr to '-'
	Update @sForeignAgentPortion Set wAgentPortionStr='---' Where wAgentPortionStr =''

--select * from @sForeignAgentPortion; return;
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	--- Add Share Record -----------
	insert into @sForeignShareTelList
		select  
				mc.RowID, @pForeignTranRID as wForeignTranRID, mc.wCName, cpAll.wType, mc.wAgentCodeIn, mc.wCName,
				(CASE WHEN (substring(mc.wTelSMS,1,1) != '+') THEN  '+' + mc.wTelSMS ELSE mc.wTelSMS END ) as wTelSMS,
				'N', 'Y', 'N',
				 cpAll.wAgentPortionStr  as wAgentPortionStr, 
				 @sForeignAgentCode_Display + ' ' + @sForeignAgentCName  as wForeignAgent,
				 @sForeignAgentNickName AS wForeignAgentNickName,
				 @sCustomerCName as wCustomerCName,
				 @sForeignAgentCode_Display_Eng + ' ' + @sForeignAgentEName as wForeignAgentEng,
				 @sCustomerEName as wCustomerEName
			From @sForeignAgentPortion cpAll
				 Left Join dbo.eForeignTranAgent fta on fta.wAgentCodeIn = cpAll.wAgentCodeIn And fta.wParticipantType = cpAll.wParticipantType And fta.wForeignTranRID = @pForeignTranRID 
				 LEFT JOIN dbo.mAgent mc on mc.wAgentCodeIn = cpAll.wAgentCodeIn
			WHERE cpAll.wAgentCodeIn != @sForeignAgentCodeIn And cpAll.wType != ''
				  -- And isnull(mc.wTelSMS,'') != ''
		UNION ALL
		select 
				mc.RowID, @pForeignTranRID, mc.wCName, cpAll.wType, mc.wAgentCodeIn, mc.wCName,
				(CASE WHEN isnull(mc.wTelSMS_Foreign,'') != '' THEN (CASE WHEN (substring(mc.wTelSMS_Foreign,1,1) != '+') THEN  '+' + mc.wTelSMS_Foreign ELSE mc.wTelSMS_Foreign END) ELSE 
				(CASE WHEN (substring(mc.wTelSMS,1,1) != '+') THEN  '+' + mc.wTelSMS ELSE mc.wTelSMS END ) END) as wTelSMS,
				'N', 'Y', 'N',
				 cpAll.wAgentPortionStr  as wAgentPortionStr, 
				 @sForeignAgentCode_Display + ' ' + @sForeignAgentCName  as wForeignAgent,
				 @sForeignAgentNickName AS wForeignAgentNickName,
				 @sCustomerCName as wCustomerCName,
				 @sForeignAgentCode_Display_Eng + ' ' + @sForeignAgentEName as wForeignAgentEng,
				 @sCustomerEName as wCustomerEName
			FROM dbo.mAgent mc
				 inner JOIN @sForeignAgentPortion cpAll on cpAll.wAgentCodeIn = mc.wAgentCodeIn
			WHERE mc.wAgentCodeIn = @sForeignAgentCodeIn

	--- Add Management Record -----------  (all Tran need to send to Management Tel)
	Declare @sManageTelNo nvarchar(1000)
	SET @sManageTelNo = isnull((Select wValue From dbo.mSysTable Where wItemCode='OVERSEA_MANAGE_TOURSMS'), '')
	insert into @sForeignShareTelList
		select 
			-1, @pForeignTranRID, cpAll.wParticipantName, 'S', @sForeignAgentCodeIn, cpAll.wParticipantName, @sManageTelNo as wTelSMS,
			'Y', 'Y', 'Y',
			cpAll.wAgentPortionStr  as wAgentPortionStr, 
			@sForeignAgentCode_Display + ' ' + @sForeignAgentCName  as wForeignAgent,
			@sForeignAgentNickName AS wForeignAgentNickName,
				 @sCustomerCName as wCustomerCName,
				 @sForeignAgentCode_Display_Eng + ' ' + @sForeignAgentEName as wForeignAgentEng,
				 @sCustomerEName as wCustomerEName
		FROM @sForeignAgentPortion cpAll
		WHERE cpAll.wParticipantType = 'MANAGE'

--Select * from @sForeignShareTelList;return;
				
	-- if Share Record exist, add last record to End the loop (For PopupSMSPreview.xaml - AddOperateSMS())
	IF (Select Count(*) From @sForeignShareTelList Where wType = 'S' or wType = 'A') > 0 BEGIN
		insert into @sForeignShareTelList
			select 9999999999 as rowID, 999999 as wOperateCompRID, '' as wCompCName, 'S' as wType, '9999999999' as wAgentCodeIn, '' as wShareCName, '' as wTelSMS,
				'N' as wIsSMSShowAllRatio, 'N' as wIsSMSShowAgent, 'N' as wIsManagement, '' as wCompPortionStr, 
				 @sForeignAgentCode_Display + ' ' + @sForeignAgentCName  as wForeignAgent,
				 @sForeignAgentNickName AS wForeignAgentNickName,
				 @sCustomerCName as wCustomerCName,
				 @sForeignAgentCode_Display_Eng + ' ' + @sForeignAgentEName as wForeignAgentEng,
				 @sCustomerEName as wCustomerEName
	END 
--Select * from @sOperateShareTelList

	Declare @sMainOperateComp bigint
	Declare @sIntrodOperateCompRID bigint
	Declare @sIntroducer nvarchar(20)
	SET @sMainOperateComp = (Select RowID From dbo.mOperateComp Where wMain=1);
	SET @sIntrodOperateCompRID = 0;

	select * from @sForeignShareTelList Order by wType, wForeignTranRID, wIsSMSShowAgent, wIsSMSShowAllRatio, wIsManagement
	---------------------------------------------------------------------------------------------------------------------------------------------------------

 


END




GO
