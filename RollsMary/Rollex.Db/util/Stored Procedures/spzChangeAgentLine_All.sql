
CREATE PROCEDURE [util].[spzChangeAgentLine_All]
(
	/* Preview
		版面: Agent轉線Util (Header)

		---- change 051組 2878 's upper from 051組 77 to [001組 1, 005組 95] (001 組1 testing for duplicate) 
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All '051組 2878', '', '', '005組 95', '201309', 'N', 'Y', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage
		-----
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec test.spzChangeAgentLine_All 'V001S8', '', '', 'V005V5', '201608', 'N', 'Y', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage

		---- change NB3086 's upper from NB55 to NU1
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All 'NB3086', 'NB', 'NU', 'NU1', '201309', 'N', 'Y', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage

		---- change to 舊lineGrp (must change from agentLevel 2 [ShareGrp])
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'HH', N'HH', N'舊01HH', N'舊', '201510', 'N', 'Y', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage	
		-- Update a Set wAgentCode_Old=wAgentCode, wshareGrp=N'舊01HH' from magent a where a.wAgentCode  like N'%舊01HH%' 
			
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
	@pPrefixOld NVARCHAR(10) = '',				-- '' - if using GroupNo, 'VA' if not use Group No
	@pPrefixNew NVARCHAR(10) = '',				-- '' - if using GroupNo, 'VV' if not use Group No
	@pChgUpperTo NVARCHAR(20),				-- Change Upper to  (eg. 002組 1 or VV1 )
	@pEffYearMth VARCHAR(6),				-- 201309
	@pIsExcludeLineGrp VARCHAR(1)='N',		-- if @pChgUpperTo='舊' And @pIsExcludeLineGrp='Y', then wLineGrp will change to '舊N1007' ['舊'+old lineGrp+'MMDD'] and not '舊' 
	@pPreview nvarchar(1),					-- Preview (Y-View, N-Update db)	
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
	Declare @sCurAgentCode_GroupNo varchar(15), @sCurAgentCode_ShareLevel int
	Declare @sNewAgentCodeUpper_GroupNo nvarchar(15), @sNewAgentCodeUpper_LineGrp nvarchar(10)
	Declare @sNewAgentCodeUpper_ShareLevel int, @sNewAgentCodeUpper_AgentLevel int
	Declare @cuOldAgentCode nvarchar(20), @cuNewAgentCode nvarchar(20), @cuNewAgentCodeUpper nvarchar(20), @cuAgentCodeIn varchar(14)
	Declare @sRtn int, @sErrMessage nvarchar(2000)
	Declare @sAgentCode_DefaultFormat nvarchar(50) = null
	Declare @sIsUppperAgentAllStatus char(1)='N'
	----------------------------------------------------------------------------------------------
	---- Agent Change to 舊 LineGrp
	IF (@pChgUpperTo = N'舊') BEGIN
		SET @sAgentCode_DefaultFormat = '<wGroupNo><wAgentNo>'
		SET @sIsUppperAgentAllStatus ='Y'
	END

	---- Checking
	IF (len(@pEffYearMth) <> 6) begin
		set @pRtn = 1
		set @pErrMessage = '@pYearMth Not Valid'
		raiserror (@pErrMessage, 11, 1);return;
	end
	if (Select count(*) From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus='A') != 1 begin		
		set @pRtn = 1
		set @pErrMessage = 'Agent more than 1 or not find: ' +
				isnull((Select wAgentCode + ', ' From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus='A' FOR XML PATH('')),'')
		raiserror (@pErrMessage, 11, 1);return;		
	end	
	if (Select count(*) From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' And (wStatus='A' Or @sIsUppperAgentAllStatus='Y')) != 1 begin
		set @pRtn = 2
		set @pErrMessage = 'Upper Agent more than 1 or not find: ' +	
				(Select wAgentCode + ', ' From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' 
					And (wStatus='A' Or @sIsUppperAgentAllStatus='Y') FOR XML PATH(''))
		raiserror (@pErrMessage, 11, 1);return;
	end

	----------------------------------------------------------------------------------------------
	---- Get Parameter AgentcodeIn and Upper Info
	Select @sCurAgentCode = wAgentCode, @sCurAgentCodeIn = wAgentCodeIn, @sCurAgentUpperCodeIn = wUpLvlAgentCodeIn,
		   @sCurAgentLevel = wAgentLevel, @sCurAgentCode_GroupNo = wGroupNo, @sCurIsShareGrp = wIsShareGrp, @sCurAgentCode_ShareLevel = wShareLevel
		From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus='A'	
	Select @sNewAgentCodeUpper = wAgentCode, @sNewAgentCodeInUpper = wAgentCodeIn, @sNewAgentCodeUpper_GroupNo = wGroupNo, @sNewAgentCodeUpper_LineGrp = wLineGrp,
		   @sNewAgentCodeUpper_AgentLevel = wAgentLevel, @sNewAgentCodeUpper_ShareLevel = wShareLevel	
		From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' And (wStatus='A' Or @sIsUppperAgentAllStatus='Y')
	-- Current Upper Code AgentLevel
	Select @sCurAgentUpperCode_AgentLevel = wAgentLevel From mAgent Where wAgentCodeIn = @sCurAgentUpperCodeIn;
	-- Check if the change target is ShareGrp
	IF (isnull(@sCurIsShareGrp,'') = 'Y') BEGIN
		SET @sNewAgentCodeUpper_GroupNo = @sCurAgentCode_GroupNo;
		SET @sNewAgentCodeUpper_ShareLevel = @sCurAgentCode_ShareLevel;
	END
	--
	if ((Select isnull(max(wEffectYearMth),'') from magentlevel where wExpireYearMth='' And wAgentCodeIn=@sCurAgentCodeIn) > @pEffYearMth) begin	
		set @pRtn = 2
		set @pErrMessage = 'New EffectYear Mth < Current Effect YearMth'
		raiserror (@pErrMessage, 11, 1);return;
	end
	if ((isnull(@sCurAgentCode_GroupNo, '') ='' And isnull(@sNewAgentCodeUpper_GroupNo, '') !='') Or (isnull(@sCurAgentCode_GroupNo, '') !='' And isnull(@sNewAgentCodeUpper_GroupNo, '') ='')) begin
		set @pRtn = 2
		set @pErrMessage = 'Only Allow to change agent with same group no setting (both have group or both have no group)'
		raiserror (@pErrMessage, 11, 1);return;
	end
	if (isnull(@sCurAgentCode_GroupNo, '') ='' And isnull(@sNewAgentCodeUpper_GroupNo, '') ='' And (@pPrefixOld = '' Or @pPrefixNew ='')) begin
		set @pRtn = 2
		set @pErrMessage = 'Please input Old and New Prefix'
		raiserror (@pErrMessage, 11, 1);return;
	end
	if (@sNewAgentCodeUpper_GroupNo != '') begin
		Set @pPrefixOld ='';
		Set @pPrefixNew ='';
	end

	----------------------------------------------------------------------------------------------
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
	Insert into #sAgentList
		Select a.wGroupNo as wOldGroupNo, a.wAgentNo as wOldAgentNo, a.wAgentCode as wOldAgentCode, 0 as wOldAgentDuplicate, up.wAgentCode_Display,
				@sNewAgentCodeUpper_GroupNo as wNewGroupNo, replace(a.wAgentNo, @pPrefixOld, @pPrefixNew) as wNewAgentNo, 
				REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', @sNewAgentCodeUpper_GroupNo), 
					'<wAgentNo>', replace(a.wAgentNo, @pPrefixOld, @pPrefixNew)) as wNewAgentCode, 0 as wNewAgentCount,
				@sNewAgentCodeUpper as wNewAgentCodeUpper, @sNewAgentCodeUpper_ShareLevel, 
				(a.wAgentLevel - @sCurAgentUpperCode_AgentLevel +@sNewAgentCodeUpper_AgentLevel) as wNewAgentLevel,
				@pEffYearMth, a.wAgentCodeIn, @sNewAgentCodeInUpper, a.wStatus
		From mAgentLevel v
			inner join mAgent a on a.wAgentCodeIn = v.wAgentCodeIn
			inner join mAgent up on up.wAgentCodeIn = a.wUpLvlAgentCodeIn
		Where v.wAgentCodeIn=v.wLvlAgentCodeIn And v.wLvlAgentCodeIn = @sCurAgentCodeIn And v.wExpireYearMth='' And a.wType='AGENT'
			
	-- Add Agent include downline
	Insert into #sAgentList
		Select a.wGroupNo as wOldGroupNo, a.wAgentNo as wOldAgentNo, a.wAgentCode as wOldAgentCode, 0 as wOldAgentDuplicate, up.wAgentCode_Display,
				@sNewAgentCodeUpper_GroupNo as wNewGroupNo, replace(a.wAgentNo, @pPrefixOld, @pPrefixNew) as wNewAgentNo, 
				REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', @sNewAgentCodeUpper_GroupNo), 
					'<wAgentNo>', replace(a.wAgentNo, @pPrefixOld, @pPrefixNew)) as wNewAgentCode, 0 as wNewAgentCount,
				--REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', @sNewAgentCodeUpper_GroupNo),
				--	'<wAgentNo>', replace(up.wAgentNo, @pPrefixOld, @pPrefixOld)) as wAgentCodeUpper, 
				REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', @sNewAgentCodeUpper_GroupNo),
					'<wAgentNo>', replace(up.wAgentNo, @pPrefixOld, @pPrefixNew)) as wAgentCodeUpper, 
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
						And a.wAgentCodeIn != s.wAgentCodeIn And a.wStatus ='A'
					Where s.wStatus != 'T'
			union all
			Select s.wAgentCodeIn, 0 as wOldCount, 1 as wNewCount from #sAgentList s
					inner Join mAgent a on a.wType ='AGENT' And (a.wAgentCode=s.wNewAgentCode or a.wAgentCode_src=s.wNewAgentCode or a.wAgentCode_Old=s.wNewAgentCode)
						And a.wAgentCodeIn != s.wAgentCodeIn And a.wStatus ='A'
					Where s.wStatus != 'T'
			) t					
			Group by t.wAgentCodeIn
	)		
	Update s Set 
			wOldAgentDuplicate = t.wOldCount, wNewAgentDuplicate = t.wNewCount
		From #sAgentList s inner join TmpAgentCount t on t.wAgentCodeIn=s.wAgentCodeIn

	-- Check the new agentCode before process	
	if (Select count(*) from #sAgentList Where wOldAgentDuplicate>0 or wNewAgentDuplicate>0) >0 begin
		set @pRtn = 2
		set @pErrMessage = 'Old Agent Code or New Agent Code more than 1 :' + 
							' Old-' + convert(varchar(10), (Select wOldAgentDuplicate From #sAgentList)) + 
							', New-' + convert(varchar(10), (Select wNewAgentDuplicate From #sAgentList)) + ', ' +
				(Select wOldAgentCode + ', ' from #sAgentList Where wOldAgentDuplicate>0 or wNewAgentDuplicate>0 FOR XML PATH(''))
		Select @pErrMessage
		Select wOldAgentCode, wOldAgentDuplicate, wNewAgentCode, wNewAgentCodeUpper, wNewAgentDuplicate, wEffYearMth, wNewAgentLevel From #sAgentList;return		
		--raiserror (@pErrMessage, 11, 1);return;				
	end
	-- Check the new agentcode's agentlevel must <= 10 (eSettleItemSet have 10 field, wAgentCodeIn09 (reserve) have not use now, exclude sharegrp)
	-- (eg. level 10 - sharelevel 1 =9 (need 9 field) *** 最盡只可開到 agentlevel 10
	if (Select count(*) from #sAgentList Where wNewAgentLevel - wNewShareLevel > 9) >0 begin  
		set @pRtn = 2
		set @pErrMessage = N'New Agent excess max agentlevel (不能超過 層10)'
		Select @pErrMessage
		Select wOldAgentCode, wOldAgentDuplicate, wNewAgentCode, wNewAgentCodeUpper, wNewAgentDuplicate, wEffYearMth, wNewAgentLevel From #sAgentList;return		
		--raiserror (@pErrMessage, 11, 1);return;				
	end
	
	-- Process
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
	ELSE BEGIN
		DECLARE lv8_cursor CURSOR FOR
			Select wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wAgentCodeIn from #sAgentList 
			Where wNewAgentCodeUpper <> wOldAgentCode And wNewAgentCodeUpper <> wNewAgentCode
			Order by wRid
		OPEN lv8_cursor;
		FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn;
		WHILE @@FETCH_STATUS = 0
		BEGIN
			-- @pAgentCode, @pAgentNoNew, @pChgUpperTo, @pEffYearMth, @pUpdSettleItemSet(Y), @pActiveAgentOnly(N), @pIsExcludeLineGrp(N), @pPreview(N), @pAgentCode_DefaultFormat
			-- using wAgentCode for Search parameter
			exec util.spzChangeAgentLine @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @pEffYearMth, 'Y', 'N', @pIsExcludeLineGrp, 
						'N', @sAgentCode_DefaultFormat, @sRtn output, @sErrMessage output

			---- get Agent Sort1, Sort2, Sort3 And update if the agent change
			IF (@cuOldAgentCode <> @cuNewAgentCode) BEGIN			
				exec util.spzCreateAgentSeq @cuAgentCodeIn, 'N', 0
			END

			FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn;
		END;
		CLOSE lv8_cursor;
		DEALLOCATE lv8_cursor;	
		--- New Setting
		Select wAgentCodeIn, wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wOldAgentCodeUpper, wEffYearMth, wNewAgentLevel, wNewShareLevel from #sAgentList Order by wRid
	END

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
END