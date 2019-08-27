SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SupportTools_ChangeAgentLine_All_v1]
(
	/* Preview
		版面: Agent轉線Util (Header)
		----2019-04-26 Support tools log 經手人


		---- change 051組 2878 's upper from 051組 77 to [001組 1, 005組 95] (001 組1 testing for duplicate) 
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All '051組 2878', '', '', '005組 95', '201309', 'N', 'N', 'Y', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage
		-----
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec test.spzChangeAgentLine_All 'V001S8', '', '', 'V005V5', '201608', 'N', 'N', 'Y', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage

		---- change NB3086 's upper from NB55 to NU1
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All 'NB3086', 'NB', 'NU', 'NU1', '201309', 'N', 'N', 'Y', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage

		---- change to 舊lineGrp (must change from agentLevel 2 [ShareGrp])
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'SC', N'SC', N'舊02SC', N'舊', '201707', 'Y', 'N', 'N', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage	
		** Need to update 某D field manual (refer below script)


		---- change to 舊lineGrp (must change from agentLevel 2 [ShareGrp]) - have group no
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'S130組', N'S130', N'舊01S130', N'舊', '201707', 'Y', 'N', 'Y', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage
			
		-------------------------------------------------------------------------------------
		select wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCode_Src, wGroupNo, wSort1, wSort2, wShareGrp, wLineGrp, wAgentLevel, wShareLevel, wAllLevelAgentCodeIn
			From mAgent a
			Where (wAgentCodeIn In (select wAgentCodeIn from mAgentLevel where wLvlAgentCodeIn='9500026263' And wExpireYearMth='')
				or wUpLvlAgentCodeIn In (select wAgentCodeIn from mAgentLevel where wLvlAgentCodeIn='9500026263' And wExpireYearMth=''))		
		-------
		select v.*, b.wAgentCode_Display from mAgentLevel v
			inner join magent b on b.wAgentCodeIn=v.wLvlAgentCodeIn
			where v.wAgentCodeIn In ('1900028884') and wExpireYearMth='' 
			Order by v.wAgentCodeIn, v.wAgentLevel
		-------
		select v.*, b.wAgentCode_Display from eSettleItemSetLevel v
			inner join magent b on b.wAgentCodeIn=v.wLvlAgentCodeIn
			where v.wAgentCodeIn In ('1900028884') and wExpireYearMth=''
			Order by v.wAgentCodeIn, v.wAgentLevel

	*/
	@pAgentCode NVARCHAR(20),				-- Agent Code		(eg. 001組 897 to 002組 897, VA3330 to VV3330)
	@pPrefixOld NVARCHAR(10) = '',			-- ''/'130'/'VA', '' - if using GroupNo, not '' if have groupno, then replace groupno, otherwise replace AgentNo
	@pPrefixNew NVARCHAR(10) = '',			-- ''/'130'/'VA', '' - if using GroupNo, not '' if have groupno, then replace groupno, otherwise replace AgentNo
	@pChgUpperTo NVARCHAR(20),				-- Change Upper to  (eg. 002組 1 or VV1 )
	@pEffYearMth VARCHAR(6),				-- 201309
	@pIsExcludeLineGrp VARCHAR(1)='N',		-- if @pChgUpperTo='舊' And @pIsExcludeLineGrp='Y', then wLineGrp will change to '舊N1007' ['舊'+old lineGrp+'YYMM'] and not using lineGrp='舊' 
	@pIsExcludeCurrent VARCHAR(1) = 'N',  -- if Y , Exclude Change the current agent
	@pPreview nvarchar(10),					-- Preview (Y-View, N-Update db, BCREATE-Create to Batch Table for Individual Run, BPROCESS- Run Batch Table)	
	@pBatchRId bigint=null,					-- if Preview='BCREATE', must provide Batch RID
	@pUpdBy BIGINT,
	@pRtn int output,
	@pErrMessage nvarchar(2000) output
)
AS
BEGIN
	SET NOCOUNT ON 
	/* for Support Tools
	DECLARE @sAgentList TABLE
    (
		wRid int identity(1,1) primary key,
		wOldGroupNo nvarchar(15),
		wOldAgentNo nvarchar(20),
		wOldAgentCode nvarchar(20),
		wOldAgentDuplicate int,
		wOldAgentCodeUpper nvarchar(20),	 
		wNewGroupNo nvarchar(15),
		wNewAgentNo nvarchar(20),
		wNewAgentCode nvarchar(20),		
		wNewAgentDuplicate int,
		wNewAgentCodeUpper nvarchar(20),	
		wNewShareLevel int,
		wNewAgentLevel int,
		wEffYearMth varchar(6),
		wAgentCodeIn varchar(14),
		wAgentCodeInUpper varchar(14),
		wStatus varchar(2)
		UNIQUE Clustered (wNewAgentLevel, wRid)
    );
	SELECT * FROM @sAgentList
	RETURN;
    */ 

	Create table #sAgentList
    (
		wRid int identity(1,1) primary key,
		wOldGroupNo nvarchar(15),
		wOldAgentNo nvarchar(20),
		wOldAgentCode nvarchar(20),
		wOldAgentDuplicate int,
		wOldAgentCodeUpper nvarchar(20),	 
		wNewGroupNo nvarchar(15),
		wNewAgentNo nvarchar(20),
		wNewAgentCode nvarchar(20),		
		wNewAgentDuplicate int,
		wNewAgentCodeUpper nvarchar(20),	
		wNewShareLevel int,
		wNewAgentLevel int,
		wEffYearMth varchar(6),
		wAgentCodeIn varchar(14),
		wAgentCodeInUpper varchar(14),
		wStatus varchar(2)
		UNIQUE Clustered (wNewAgentLevel, wRid)
    );
	---------------------------------------------------------------------------------------
	Declare @sCurAgentCode nvarchar(20), @sNewAgentCodeUpper nvarchar(20), @sCurIsShareGrp varchar(1)
	Declare @sCurAgentCodeIn varchar(14), @sNewAgentCodeInUpper varchar(14), @sCurAgentLevel int, @sCurAgentUpperCodeIn varchar(14), @sCurAgentUpperCode_AgentLevel int
	Declare @sCurAgentCode_GroupNo nvarchar(15), @sCurAgentCode_LineGrp nvarchar(10), @sCurAgentCode_ShareLevel int
	Declare @sNewAgentCodeUpper_GroupNo nvarchar(15), @sNewAgentCodeUpper_LineGrp nvarchar(10)
	Declare @sNewAgentCodeUpper_ShareLevel int, @sNewAgentCodeUpper_AgentLevel int
	Declare @cuOldAgentCode nvarchar(20), @cuNewAgentCode nvarchar(20), @cuNewAgentCodeUpper nvarchar(20), @cuAgentCodeIn varchar(14), @cuPrefixNew NVARCHAR(10),
			@cuEffYearMth VARCHAR(6), @cuUpdSettleItemSet VARCHAR(1), @cuActiveAgentOnly VARCHAR(1), @cuIsExcludeLineGrp VARCHAR(1),
			@cuAgentCode_DefaultFormat NVARCHAR(50), @cuAgentNewGroupNo NVARCHAR(15), @cuDlRID bigint
	Declare @sRtn int, @sErrMessage nvarchar(2000)
	Declare @sAgentCode_DefaultFormat nvarchar(50) = null
	DECLARE @sIsSuncityAgent VARCHAR(1)='Y'
	DECLARE @sIsChangeToLineGrpOld_And_RenameGroupNo VARCHAR(1)='N'
	DECLARE @sIsUppperAgentAllStatus char(1)=(CASE WHEN @pChgUpperTo = N'舊' THEN 'Y' ELSE 'N' END)	-- Include all status	
	SET @pRtn=0;
	SET @pErrMessage='';
	----------------------------------------------------------------------------------------------
	IF (@pPreview='BPROCESS') BEGIN
		goto RunProcess
	END
	----------------------------------------------------------------------------------------------
	---- Checking
	--IF (len(@pEffYearMth) <> 6) begin
	--	set @pRtn = 1
	--	set @pErrMessage = '@pYearMth Not Valid'
	--	raiserror (@pErrMessage, 11, 1);goto spExit;
	--end
	--if (Select count(*) From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus In ('A','I')) != 1 begin		
	--	set @pRtn = 1
	--	set @pErrMessage = 'Agent more than 1 or not find: ' +
	--			isnull((Select wAgentCode + ', ' From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus In ('A','I') FOR XML PATH('')),'')
	--	raiserror (@pErrMessage, 11, 1);goto spExit;		
	--end	
	--if (Select count(*) From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' And (wStatus In ('A','I') Or @sIsUppperAgentAllStatus='Y')) != 1 begin
	--	set @pRtn = 2
	--	set @pErrMessage = 'Upper Agent more than 1 or not find: ' +	
	--			(Select wAgentCode + ', ' From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' 
	--				And (wStatus In ('A','I') Or @sIsUppperAgentAllStatus='Y') FOR XML PATH(''))
	--	raiserror (@pErrMessage, 11, 1);goto spExit;
	--end
	IF (@pPreview='BCREATE' And @pBatchRId is null) BEGIN
		set @pRtn = 3
		set @pErrMessage = '@pPreview is (BCREATE), Batch RID Missing'
		raiserror (@pErrMessage, 11, 1);goto spExit;
	END

	----------------------------------------------------------------------------------------------
	---- Get Parameter AgentcodeIn and Upper Info
	Select @sCurAgentCode = wAgentCode, @sCurAgentCodeIn = wAgentCodeIn, @sCurAgentUpperCodeIn = wUpLvlAgentCodeIn,
		   @sCurAgentLevel = wAgentLevel, @sCurAgentCode_GroupNo = wGroupNo, @sCurAgentCode_LineGrp = wLineGrp, @sCurIsShareGrp = wIsShareGrp, @sCurAgentCode_ShareLevel = wShareLevel
		From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus In ('A','I')
	Select @sNewAgentCodeUpper = wAgentCode, @sNewAgentCodeInUpper = wAgentCodeIn, @sNewAgentCodeUpper_GroupNo = wGroupNo, @sNewAgentCodeUpper_LineGrp = wLineGrp,
		   @sNewAgentCodeUpper_AgentLevel = wAgentLevel, @sNewAgentCodeUpper_ShareLevel = wShareLevel	
		From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' And (wStatus In ('A','I') Or @sIsUppperAgentAllStatus='Y')
	
	-- Current Upper Code AgentLevel
	Select @sCurAgentUpperCode_AgentLevel = wAgentLevel From mAgent Where wAgentCodeIn = @sCurAgentUpperCodeIn;
		
	-- Check is suncity Agent
	--SET @sIsSuncityAgent = (CASE WHEN @sCurAgentCode_GroupNo != '' AND @sCurAgentCode_LineGrp NOT IN (N'V') THEN 'Y' ELSE 'N' END)
	--SET @sIsChangeToLineGrpOld_And_RenameGroupNo = (CASE WHEN @pChgUpperTo = N'舊' AND @sCurAgentCode_GroupNo != '' THEN 'Y' ELSE 'N' END)

	---- Check if the change target is ShareGrp
	--IF (isnull(@sCurIsShareGrp,'') = 'Y') BEGIN
	--	SET @sNewAgentCodeUpper_GroupNo = @sCurAgentCode_GroupNo;
	--	SET @sNewAgentCodeUpper_ShareLevel = @sCurAgentCode_ShareLevel;
	--END
	----
	--if ((Select isnull(max(wEffectYearMth),'') from magentlevel where wExpireYearMth='' And wAgentCodeIn=@sCurAgentCodeIn) > @pEffYearMth) begin	
	--	set @pRtn = 2
	--	set @pErrMessage = 'New EffectYear Mth < Current Effect YearMth'
	--	raiserror (@pErrMessage, 11, 1);goto spExit;
	--end
	--if ((isnull(@sCurAgentCode_GroupNo, '') ='' And isnull(@sNewAgentCodeUpper_GroupNo, '') !='') Or (isnull(@sCurAgentCode_GroupNo, '') !='' And isnull(@sNewAgentCodeUpper_GroupNo, '') ='')) begin
	--	set @pRtn = 2
	--	set @pErrMessage = 'Only Allow to change agent with same group no setting (both have group or both have no group)'
	--	raiserror (@pErrMessage, 11, 1);goto spExit;
	--end
	--if (isnull(@sCurAgentCode_GroupNo, '') ='' And isnull(@sNewAgentCodeUpper_GroupNo, '') ='' And (@pPrefixOld = '' Or @pPrefixNew ='')) begin
	--	set @pRtn = 2
	--	set @pErrMessage = 'Please input Old and New Prefix'
	--	raiserror (@pErrMessage, 11, 1);goto spExit;
	--end
	--if (@sNewAgentCodeUpper_GroupNo != '' AND @sIsChangeToLineGrpOld_And_RenameGroupNo ='N') begin		
	--	SET @pPrefixOld ='';
	--	SET @pPrefixNew ='';
	--end

	----------------------------------------------------------------------------------------------
	---- Agent Change to 舊 LineGrp
	IF (@pChgUpperTo = N'舊') BEGIN
		-- use different default format base on condition
		IF (@sIsSuncityAgent = 'Y') BEGIN
			SET @sAgentCode_DefaultFormat = N'<wGroupNo>組 <wAgentNo>'  -- For SunCity Agent	
		END
		ELSE BEGIN
			SET @sAgentCode_DefaultFormat = N'<wGroupNo><wAgentNo>'	-- For 外線 Agent	
		END
	END

	----------------------------------
	-- Get Agent Display Format
	declare @sAgentCode_GroupFormat nvarchar(50), @sAgentCode_SrcFormat nvarchar(50), @sAgentCode_DisplayFormat nvarchar(50), @sCheckLineGrp nvarchar(10)	
	SET @sCheckLineGrp = '';
	IF (SELECT count(*) FROM mCompanyLineGrp WHERE wExpireYearMth ='' And wLineGrp = @sNewAgentCodeUpper_LineGrp) > 0 begin
		SET @sCheckLineGrp = @sNewAgentCodeUpper_LineGrp;
	END
	----------------------------------
	-- **** For wAgentCode *****	
	SET @sAgentCode_GroupFormat = @sAgentCode_DefaultFormat;
	IF (@sAgentCode_DefaultFormat is null) BEGIN
		Select @sAgentCode_GroupFormat = wValue from mSysTable Where wType ='COMP_CTRL' And wItemCode In ('AGENTCODE_FORMAT_GROUP'+
													(CASE WHEN @sCheckLineGrp <> '' THEN '_'+@sCheckLineGrp ELSE '' END));
		IF (@sAgentCode_GroupFormat is null) BEGIN
			SET @sAgentCode_GroupFormat = '<wGroupNo><wAgentNo>'
		END
	END

	----------------------------------
	-- Add Master Agent 
	IF (@pIsExcludeCurrent = 'N') BEGIN
		Insert into #sAgentList
			Select a.wGroupNo as wOldGroupNo, a.wAgentNo as wOldAgentNo, a.wAgentCode as wOldAgentCode, 0 as wOldAgentDuplicate, up.wAgentCode_Display,
					(CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN REPLACE(a.wGroupNo, @pPrefixOld, @pPrefixNew) ELSE @sNewAgentCodeUpper_GroupNo END) as wNewGroupNo, 
					(CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN a.wAgentNo ELSE REPLACE(a.wAgentNo, @pPrefixOld, @pPrefixNew) END) as wNewAgentNo, 
					REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', (CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN REPLACE(a.wGroupNo, @pPrefixOld, @pPrefixNew) ELSE @sNewAgentCodeUpper_GroupNo END)), 
							'<wAgentNo>', (CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN a.wAgentNo ELSE REPLACE(a.wAgentNo, @pPrefixOld, @pPrefixNew) END)
						) as wNewAgentCode, 
					0 as wNewAgentCount,
					@sNewAgentCodeUpper as wNewAgentCodeUpper, @sNewAgentCodeUpper_ShareLevel, 
					(a.wAgentLevel - @sCurAgentUpperCode_AgentLevel +@sNewAgentCodeUpper_AgentLevel) as wNewAgentLevel,
					@pEffYearMth, a.wAgentCodeIn, @sNewAgentCodeInUpper, a.wStatus
			From mAgentLevel v
				inner join mAgent a on a.wAgentCodeIn = v.wAgentCodeIn
				inner join mAgent up on up.wAgentCodeIn = a.wUpLvlAgentCodeIn
			Where v.wAgentCodeIn=v.wLvlAgentCodeIn And v.wLvlAgentCodeIn = @sCurAgentCodeIn And v.wExpireYearMth='' And a.wType='AGENT'
	END		
	-- Add Agent include downline
	Insert into #sAgentList
		Select a.wGroupNo as wOldGroupNo, a.wAgentNo as wOldAgentNo, a.wAgentCode as wOldAgentCode, 0 as wOldAgentDuplicate, up.wAgentCode_Display,
				(CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN REPLACE(a.wGroupNo, @pPrefixOld, @pPrefixNew) ELSE @sNewAgentCodeUpper_GroupNo END) as wNewGroupNo, 
				(CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN a.wAgentNo ELSE REPLACE(a.wAgentNo, @pPrefixOld, @pPrefixNew) END) as wNewAgentNo, 
				REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', (CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN REPLACE(a.wGroupNo, @pPrefixOld, @pPrefixNew) ELSE @sNewAgentCodeUpper_GroupNo END)), 
							'<wAgentNo>', (CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN a.wAgentNo ELSE REPLACE(a.wAgentNo, @pPrefixOld, @pPrefixNew) END)
						) as wNewAgentCode, 
				0 as wNewAgentCount,
				(CASE WHEN @pIsExcludeCurrent='Y' AND up.wAgentCodeIn=@sCurAgentCodeIn THEN				
						@sNewAgentCodeUpper
				ELSE
						REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', (CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN REPLACE(a.wGroupNo, @pPrefixOld, @pPrefixNew) ELSE @sNewAgentCodeUpper_GroupNo END)), 
							'<wAgentNo>', (CASE WHEN @sIsChangeToLineGrpOld_And_RenameGroupNo = 'Y' THEN up.wAgentNo ELSE REPLACE(up.wAgentNo, @pPrefixOld, @pPrefixNew) END)
						)
				END) as wAgentCodeUpper,
				@sNewAgentCodeUpper_ShareLevel, (a.wAgentLevel - @sCurAgentUpperCode_AgentLevel +@sNewAgentCodeUpper_AgentLevel) as wNewAgentLevel,
				@pEffYearMth, a.wAgentCodeIn, up.wAgentCodeIn, a.wStatus
		From mAgentLevel v
				inner join mAgent a on a.wAgentCodeIn = v.wAgentCodeIn
				inner join mAgent up on up.wAgentCodeIn = a.wUpLvlAgentCodeIn
			Where v.wAgentCodeIn != v.wLvlAgentCodeIn And v.wLvlAgentCodeIn = @sCurAgentCodeIn And v.wExpireYearMth=''
					And a.wType='AGENT' And up.wType='AGENT' --And a.wStatus='T'				
			Order by a.wAgentLevel, --CAST(a.wAgentLevel as int), 
      a.wUpLvlAgentCodeIn
	--
	;With TmpAgentCount as (
		Select t.wAgentCodeIn, isnull(max(wOldCount),0) as wOldCount, isnull(max(wNewCount),0) as wNewCount
		From 
			(Select s.wAgentCodeIn, 1 as wOldCount, 0 as wNewCount from #sAgentList s
					inner Join mAgent a on a.wType ='AGENT' And (a.wAgentCode=s.wOldAgentCode or a.wAgentCode_src=s.wOldAgentCode or a.wAgentCode_Old=s.wOldAgentCode)
						And a.wAgentCodeIn != s.wAgentCodeIn And a.wStatus !='T'
					Where s.wStatus != 'T'
			union all
			Select s.wAgentCodeIn, 0 as wOldCount, 1 as wNewCount from #sAgentList s
					inner Join mAgent a on a.wType ='AGENT' And (a.wAgentCode=s.wNewAgentCode or a.wAgentCode_src=s.wNewAgentCode or a.wAgentCode_Old=s.wNewAgentCode)
						And a.wAgentCodeIn != s.wAgentCodeIn And a.wStatus !='T'
					Where s.wStatus != 'T'
			) t					
			Group by t.wAgentCodeIn
	)			
	Update s Set 
			wOldAgentDuplicate = t.wOldCount, wNewAgentDuplicate = t.wNewCount
		From #sAgentList s inner join TmpAgentCount t on t.wAgentCodeIn=s.wAgentCodeIn

	-- Check the new agentCode before process	
	--if (Select count(*) from #sAgentList Where wOldAgentDuplicate>0 or wNewAgentDuplicate>0) >0 begin
	--	set @pRtn = 2
	--	set @pErrMessage = 'Old Agent Code or New Agent Code more than 1 :' + 
	--						' Old-' +  STUFF((Select ', ' + wOldAgentCode +'('+ CAST(wOldAgentDuplicate as varchar(10))+ '), ' From #sAgentList Where wOldAgentDuplicate > 0 FOR XML PATH('')), 1, 2, '') + 
	--						', New-' + STUFF((Select ', ' + wNewAgentCode +'('+ CAST(wNewAgentDuplicate as varchar(10))+ '), ' From #sAgentList Where wNewAgentDuplicate > 0 FOR XML PATH('')), 1, 2, '') 
	--						-- + ', ' + (Select wOldAgentCode + ', ' from #sAgentList Where wOldAgentDuplicate>0 or wNewAgentDuplicate>0 FOR XML PATH(''))
	--	Select @pErrMessage
	--	Select wOldAgentCode, wOldAgentDuplicate, wNewAgentCode, wNewAgentCodeUpper, wNewAgentDuplicate, wEffYearMth, wNewAgentLevel From #sAgentList;goto spExit		
	--	--raiserror (@pErrMessage, 11, 1);goto spExit;				
	--end
	---- Check the new agentcode's agentlevel must <= 10 (eSettleItemSet have 10 field, wAgentCodeIn09 (reserve) have not use now, exclude sharegrp)
	---- (eg. level 10 - sharelevel 1 =9 (need 9 field) *** 最盡只可開到 agentlevel 10
	--if (Select count(*) from #sAgentList Where wNewAgentLevel - wNewShareLevel > 9) >0 begin  
	--	set @pRtn = 2
	--	set @pErrMessage = N'New Agent excess max agentlevel (不能超過 層10)'
	--	Select @pErrMessage
	--	Select wOldAgentCode, wOldAgentDuplicate, wNewAgentCode, wNewAgentCodeUpper, wNewAgentDuplicate, wEffYearMth, wNewAgentLevel From #sAgentList;goto spExit		
	--	--raiserror (@pErrMessage, 11, 1);goto spExit;				
	--end

RunProcess:	
	-- Process
	------------
	IF (@pPreview = 'Y') BEGIN
		--- New Setting
		Select wAgentCodeIn, wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wOldAgentCodeUpper, wEffYearMth, wNewAgentLevel, wNewShareLevel 
			from #sAgentList
			Order by wRid
		--- Current Setting
		Select v.*, a.wAgentCode_Display, b.wAgentCode_Display 
		From mAgentLevel v
			Left join mAgent a on a.wAgentCodeIn=v.wAgentCodeIn
			Left join mAgent b on b.wAgentCodeIn=v.wLvlAgentCodeIn
		Where v.wAgentCodeIn=@sCurAgentCodeIn And (v.wEffectYearMth<=@pEffYearMth And (v.wExpireYearMth='' Or v.wExpireYearMth>=@pEffYearMth))
		Order by v.wAgentLevel
	END
	------------
	ELSE IF @pPreview = 'N' BEGIN
		DECLARE lv8_cursor CURSOR FOR
			Select wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wAgentCodeIn from #sAgentList 
			Where wNewAgentCodeUpper <> wOldAgentCode And wNewAgentCodeUpper <> wNewAgentCode
			Order by wRid
		OPEN lv8_cursor;
		FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn;
		WHILE @@FETCH_STATUS = 0
		BEGIN
			--Select @cuOldAgentCode as cuOldAgentCode, @cuNewAgentCode as cuNewAgentCode, @cuNewAgentCodeUpper as cuNewAgentCodeUpper, @pEffYearMth as pEffYearMth, 
			--		'Y' as pUpdSettleItemSet, 'N' as pActiveAgentOnly, @pIsExcludeLineGrp as pIsExcludeLineGrp, 'N' as pPreview, @sAgentCode_DefaultFormat as sAgentCode_DefaultFormat, @pPrefixNew as pPreFixNew,
			--		@sIsChangeToLineGrpOld_And_RenameGroupNo as sIsChangeToLineGrpOld_And_RenameGroupNo, @sNewAgentCodeUpper_GroupNo as sNewAgentCodeUpper_GroupNo, 
			--		@pPrefixOld as pPrefixOld, @pPrefixNew as pPrefixNew
			
			-- using wAgentCode for Search parameter
			exec util.spzChangeAgentLine @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @pEffYearMth, 'Y', 'N', @pIsExcludeLineGrp, 
						'N', @sAgentCode_DefaultFormat, @pPrefixNew, @sRtn output, @sErrMessage output

			---- get Agent Sort1, Sort2, Sort3 And update if the agent change
			IF (@cuOldAgentCode <> @cuNewAgentCode) BEGIN			
				exec util.spzCreateAgentSeq @cuAgentCodeIn, 'N', 0
			END

			FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn;
		END;
		CLOSE lv8_cursor;
		DEALLOCATE lv8_cursor;	

		--- New Setting
		--Select wAgentCodeIn, wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wOldAgentCodeUpper, wEffYearMth, wNewAgentLevel, wNewShareLevel from #sAgentList Order by wRid	

		----2019-04-26 Support tools log 經手人  
		DECLARE	@pErrCode	INT = 0 ,@pErrMsg	NVARCHAR(200) ;
		DECLARE @sDataXmlNew xml;
		DECLARE @sCompNo int, @sCageCodeIn varchar(10),@sAgentCodeIn varchar(14);
		SELECT @sCompNo = wCompNo,@sCageCodeIn = wCageCodeIn,@sAgentCodeIn = wAgentCodeIn from mAgent where wAgentCode = @pAgentCode
		SELECT  @sCompNo,@sCageCodeIn,@sAgentCodeIn
		SELECT @sDataXmlNew = (SELECT @pChgUpperTo AS wChgUpperTo, @pPrefixNew AS wPrefixNew,@sCompNo as wCompNo ,@sCageCodeIn as wCageCodeIn,@sAgentCodeIn as wAgentCodeIn  FOR XML RAW('Record'), ROOT('DataSet'));
		SELECT @sDataXmlNew;
		DECLARE @sDataXmlOrg xml;
		SELECT @sDataXmlOrg = (SELECT @pAgentCode AS wAgentCode, @pPrefixOld AS wPrefixOld FOR XML RAW('Record'), ROOT('DataSet'));
		SELECT @sDataXmlOrg;
		DECLARE @sDataDtlXmlNew xml;---這裡的數據應該從#sAgentList拿
		--SELECT @sDataDtlXmlNew = (Select wAgentCode AS wAgentCodeNew,  wAgentCodeIn AS wAgentCodeInNew,
		--	    wGroupNo AS wGroupNoNew,  wLineGrp AS wLineGrpNew
		--	From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' And wStatus In ('A','I')  FOR XML RAW('Record'), ROOT('DataSet'))
		SELECT @sDataDtlXmlNew =  (SELECT wNewAgentCode,wNewGroupNo,wNewAgentNo,wAgentCodeInUpper,wNewAgentCodeUpper FROM #sAgentList FOR XML RAW('Record'), ROOT('DataSet'))

		--SELECT @sDataDtlXmlNew = (SELECT TOP 2 wAgentCode AS wNewAgentCode,  wAgentCodeIn AS wNewAgentCodeIn,
		--	    wGroupNo AS wNewGroupNo,  wLineGrp AS wNewLineGrp,RowID FROM mAgent where ISNULL(wGroupNo,'')<>''  FOR XML RAW('Record'), ROOT('DataSet'));
		SELECT @sDataDtlXmlNew;
		DECLARE @sDataDtlXmlOrg xml;
		SELECT @sDataDtlXmlOrg = (SELECT wOldAgentCode,wOldGroupNo,wOldAgentNo,wAgentCodeIn,wOldAgentCodeUpper FROM #sAgentList FOR XML RAW('Record'), ROOT('DataSet'))
		--SELECT @sDataDtlXmlOrg = (SELECT TOP 2 wAgentCode AS wOrgAgentCode,  wAgentCodeIn AS wOrgAgentCodeIn,
		--	    wGroupNo AS wOrgGroupNo, wLineGrp AS wOrgLineGrp,RowID FROM mAgent where ISNULL(wGroupNo,'')<>''  FOR XML RAW('Record'), ROOT('DataSet'))
		--SELECT @sDataDtlXmlOrg = (Select wAgentCode AS wAgentCodeOrg,  wAgentCodeIn AS wAgentCodeInOrg,
		--	    wGroupNo AS wGroupNoOrg, wLineGrp AS wLineGrpOrg
		--	From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus In ('A','I')  FOR XML RAW('Record'), ROOT('DataSet'))

		SELECT @sDataDtlXmlOrg;
		EXEC [spa].[WriteSupportToolsLog] 'CHANGE_AGENTLINE','mAgent',@pUpdBy,@sDataXmlNew,@sDataXmlOrg,@sDataDtlXmlNew,@sDataDtlXmlOrg,@pErrCode OUTPUT,@pErrMsg OUTPUT


		Select * from #sAgentList Order by wRid
	END
	------------
	ELSE IF @pPreview = 'BCREATE' BEGIN
		DECLARE lv8_cursor CURSOR FOR
			Select wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wAgentCodeIn from #sAgentList 
			Where wNewAgentCodeUpper <> wOldAgentCode And wNewAgentCodeUpper <> wNewAgentCode
			Order by wRid
		OPEN lv8_cursor;
		FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn;
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			Insert into test.zKeep_ChangeAgentLine_Batch_Dtl 
				(wReferRID, wAgentCodeIn, wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wPrefixNew, wEffYearMth, wUpdSettleItemSet, wActiveAgentOnly, wIsExcludeLineGrp, wPreview, wAgentCode_DefaultFormat, 
                    wAgentNewGroupNo, wRtn, wErrMessage, wStatus)
			Select @pBatchRId, @cuAgentCodeIn, @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @pPrefixNew, @pEffYearMth, 'Y', 'N', @pIsExcludeLineGrp, 'N', @sAgentCode_DefaultFormat,
					@pPrefixNew, null, null, 'O'

			FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn;
		END;
		CLOSE lv8_cursor;
		DEALLOCATE lv8_cursor;	
	END
	------------
	ELSE IF @pPreview = 'BPROCESS' BEGIN
		DECLARE lv8_cursor CURSOR FOR
			Select RowID, wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wAgentCodeIn, wPrefixNew, wEffYearMth, wUpdSettleItemSet, wActiveAgentOnly, wIsExcludeLineGrp,
					wAgentCode_DefaultFormat, wAgentNewGroupNo
			from test.zKeep_ChangeAgentLine_Batch_Dtl 
			Where wStatus = 'O'
					AND wNewAgentCodeUpper <> wOldAgentCode And wNewAgentCodeUpper <> wNewAgentCode
			Order by wReferRID, RowID
		OPEN lv8_cursor;
		FETCH NEXT FROM lv8_cursor INTO @cuDlRID, @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn, @cuPrefixNew, @cuEffYearMth, @cuUpdSettleItemSet, @cuActiveAgentOnly, @cuIsExcludeLineGrp,
										@cuAgentCode_DefaultFormat, @cuAgentNewGroupNo;
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			SET @sRtn=0;
			SET @sErrMessage='';
			
			-- view
			/*
			select @cuDlRID as RowID, @cuOldAgentCode as wOldAgentCode, @cuNewAgentCode as wNewAgentCode, @cuNewAgentCodeUpper as wNewAgentCodeUpper, @cuAgentCodeIn as wAgentCodeIn, @cuPrefixNew as wPrefixNew,
					@cuEffYearMth as wEffYearMth, @cuUpdSettleItemSet as wUpdSettleItemSet, @cuActiveAgentOnly as wActiveAgentOnly, @cuIsExcludeLineGrp as wIsExcludeLineGrp,
					@cuAgentCode_DefaultFormat as wAgentCode_DefaultFormat, @cuAgentNewGroupNo as wAgentNewGroupNo
			*/

			--/*
			-- using wAgentCode for Search parameter
			exec util.spzChangeAgentLine @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuEffYearMth, 'Y', 'N', @cuIsExcludeLineGrp, 
						'N', @cuAgentCode_DefaultFormat, @cuPrefixNew, @sRtn output, @sErrMessage output

			---- get Agent Sort1, Sort2, Sort3 And update if the agent change
			IF (@cuOldAgentCode <> @cuNewAgentCode) BEGIN			
				exec util.spzCreateAgentSeq @cuAgentCodeIn, 'N', 0
			END			

			---- Update Batch Process Dtl Table
			Update d Set wRtn= @sRtn, wErrMessage = @sErrMessage, wStatus=(CASE WHEN @sRtn=0 THEN 'C' ELSE 'F' END)
			From test.zKeep_ChangeAgentLine_Batch_Dtl d
			Where RowID= @cuDlRID

			WAITFOR DELAY '00:00:03';  
			--*/

			FETCH NEXT FROM lv8_cursor INTO @cuDlRID, @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn, @cuPrefixNew, @cuEffYearMth, @cuUpdSettleItemSet, @cuActiveAgentOnly, @cuIsExcludeLineGrp,
											@cuAgentCode_DefaultFormat, @cuAgentNewGroupNo;
		END;
		CLOSE lv8_cursor;
		DEALLOCATE lv8_cursor;	
	END
	------------

spExit:
	----2019-04-26 Support tools log 經手人  
	--DECLARE	@pErrCode	INT = 0 ,@pErrMsg	NVARCHAR(200) ;
	--DECLARE @sDataXmlNew xml;
	--DECLARE @sCompNo int, @sCageCodeIn varchar(10),@sAgentCodeIn varchar(14);
	--SELECT @sCompNo = wCompNo,@sCageCodeIn = wCageCodeIn,@sAgentCodeIn = wAgentCodeIn from mAgent where wAgentCode = @pAgentCode
	--SELECT  @sCompNo,@sCageCodeIn,@sAgentCodeIn
	--SELECT @sDataXmlNew = (SELECT @pChgUpperTo AS wChgUpperTo, @pPrefixNew AS wPrefixNew,@sCompNo as wCompNo ,@sCageCodeIn as wCageCodeIn,@sAgentCodeIn as wAgentCodeIn  FOR XML RAW('Record'), ROOT('DataSet'));
	--SELECT @sDataXmlNew;
	--DECLARE @sDataXmlOrg xml;
	--SELECT @sDataXmlOrg = (SELECT @pAgentCode AS wAgentCode, @pPrefixOld AS wPrefixOld FOR XML RAW('Record'), ROOT('DataSet'));
	--SELECT @sDataXmlOrg;
	--DECLARE @sDataDtlXmlNew xml;---這裡的數據應該從#sAgentList拿
	----SELECT @sDataDtlXmlNew = (Select wAgentCode AS wAgentCodeNew,  wAgentCodeIn AS wAgentCodeInNew,
	----	    wGroupNo AS wGroupNoNew,  wLineGrp AS wLineGrpNew
	----	From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' And wStatus In ('A','I')  FOR XML RAW('Record'), ROOT('DataSet'))
	--SELECT @sDataDtlXmlNew =  (SELECT wNewAgentCode,wNewGroupNo,wNewAgentNo,wAgentCodeInUpper,wNewAgentCodeUpper FROM #sAgentList FOR XML RAW('Record'), ROOT('DataSet'))

	----SELECT @sDataDtlXmlNew = (SELECT TOP 2 wAgentCode AS wNewAgentCode,  wAgentCodeIn AS wNewAgentCodeIn,
	----	    wGroupNo AS wNewGroupNo,  wLineGrp AS wNewLineGrp,RowID FROM mAgent where ISNULL(wGroupNo,'')<>''  FOR XML RAW('Record'), ROOT('DataSet'));
	--SELECT @sDataDtlXmlNew;
	--DECLARE @sDataDtlXmlOrg xml;
	--SELECT @sDataDtlXmlOrg = (SELECT wOldAgentCode,wOldGroupNo,wOldAgentNo,wAgentCodeIn,wOldAgentCodeUpper FROM #sAgentList FOR XML RAW('Record'), ROOT('DataSet'))
	----SELECT @sDataDtlXmlOrg = (SELECT TOP 2 wAgentCode AS wOrgAgentCode,  wAgentCodeIn AS wOrgAgentCodeIn,
	----	    wGroupNo AS wOrgGroupNo, wLineGrp AS wOrgLineGrp,RowID FROM mAgent where ISNULL(wGroupNo,'')<>''  FOR XML RAW('Record'), ROOT('DataSet'))
	----SELECT @sDataDtlXmlOrg = (Select wAgentCode AS wAgentCodeOrg,  wAgentCodeIn AS wAgentCodeInOrg,
	----	    wGroupNo AS wGroupNoOrg, wLineGrp AS wLineGrpOrg
	----	From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus In ('A','I')  FOR XML RAW('Record'), ROOT('DataSet'))

	--SELECT @sDataDtlXmlOrg;
	--EXEC [spa].[WriteSupportToolsLog] 'CHANGE_AGENTLINE','mAgent',@pUpdBy,@sDataXmlNew,@sDataXmlOrg,@sDataDtlXmlNew,@sDataDtlXmlOrg,@pErrCode OUTPUT,@pErrMsg OUTPUT

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
END



/*** Need to update 某D field manual (refer below script)
	Select a.wStatus, a.wGroupNo, a.wagentno, a.wAgentCode, a.wAgentCode_Display, a.wAgentCode_Old, a.wAgentCode_Src, a.wSort1, a.wSort2, a.wSort3, a.wShareGrp, a.wLineGrp, a.wAllLevelAgentCodeIn, a.* 
		from magent a with (nolock)
		where 
		wAgentCodeIn In (select wAgentCodeIn from mAgentLevel where wExpireYearMth='' and wLvlAgentCodeIn='2800021539')

	/*
	------------------
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info	
	---
	select
	-- Update a Set 
		wAgentNo = N'舊02' + SUBSTRING(a.wAgentNo,CHARINDEX(N'SU', a.wAgentNo),20),
		wAgentCode = N'舊02' + SUBSTRING(a.wAgentCode,CHARINDEX(N'SU', a.wAgentCode),20), 
		wAgentCode_Display = N'舊02' + SUBSTRING(a.wAgentCode_Display,CHARINDEX(N'SU', a.wAgentCode_Display),20), 
		wAgentCode_Old =(CASE WHEN wAgentCode_Old!='' THEN N'舊02' + SUBSTRING(a.wAgentCode_Old,CHARINDEX(N'SU', a.wAgentCode_Old),20) ELSE '' END), 
		wAgentCode_Src = N'舊02' + SUBSTRING(a.wAgentCode_Src,CHARINDEX(N'SU', a.wAgentCode_Src),20), 
		wSort1 = N'舊',
		wSort2 = N'0000000002',
		wSort3 = SUBSTRING(a.wAgentCode,CHARINDEX(N'SU', a.wAgentCode),20)
		from magent a with (nolock)
		where wAgentCodeIn In (select wAgentCodeIn from mAgentLevel where wExpireYearMth='' and wLvlAgentCodeIn='2800021539')

	select  a.wStatus, a.wGroupNo, a.wagentno, a.wAgentCode, a.wAgentCode_Display, a.wAgentCode_Old, a.wAgentCode_Src, a.wSort1, a.wSort2, a.wSort3, a.wShareGrp, a.wLineGrp, a.wAllLevelAgentCodeIn ,
	-- Update a Set 
		wShareGrp=N'舊02SA'
		from magent a with (nolock)
		where wAgentCodeIn In (select wAgentCodeIn from mAgentLevel where wExpireYearMth='' and wLvlAgentCodeIn='2800021539')
	*/

	------------------
	-- Checking
	declare @sCurAgentCodeIn varchar(14)=2800020006
	Select 1, a.wCreateDate, a.wStatus, a.wGroupNo, a.wagentno, a.wShareGrp, a.wLineGrp, a.wAllLevelAgentCodeIn, a.wAgentCode, a.wAgentCode_Display, a.wAgentCode_Old, a.wAgentCode_Src, a.* 
		from mAgent a Where wAgentCodeIn=@sCurAgentCodeIn
	Select 2, v.*, a.wAgentCode, a.wAgentCode_Old, a1.wAgentCode, a1.wAgentCode_Old
		from mAgentLevel v
		inner join mAgent a on a.wAgentCodeIn=v.wLvlAgentCodeIn
		inner join mAgent a1 on a1.wAgentCodeIn=v.wAgentCodeIn
		Where v.wAgentCodeIn =@sCurAgentCodeIn and v.wExpireYearMth=''
		Order by v.wAgentLevel	  
	Select 3, v.*, a.wAgentCode, a.wAgentCode_Old, a1.wAgentCode, a1.wAgentCode_Old
		from eSettleItemSetLevel v
		inner join mAgent a on a.wAgentCodeIn=v.wLvlAgentCodeIn
		inner join mAgent a1 on a1.wAgentCodeIn=v.wAgentCodeIn
		Where v.wAgentCodeIn =@sCurAgentCodeIn and v.wExpireYearMth=''
		Order by v.wAgentLevel
	Select 4,* from eSettleItemSet Where wAgentCodeIn=@sCurAgentCodeIn And wExpireYearMth='' 

*/


GO
