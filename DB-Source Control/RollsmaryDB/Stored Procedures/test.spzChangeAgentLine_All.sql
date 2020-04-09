SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spzChangeAgentLine_All]
(
	/* Preview
		版面: Agent轉線Util (Header)

		----------------------------------------
		---- change group no to group no
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'059組 5777', N'', N'', N'019組 36', '201805', 'N', 'N', 'Y', null, @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage
		
		---- change group no to group no (V線)
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'V631V1', N'', N'', N'V531V95', '201805', 'N', 'N', 'Y', null, @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage
		
		---- change Non-group no to Non-group no
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'FM33', N'FM', N'FE', N'FE88', '201805', 'N', 'N', 'Y', null, @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage
		
		---- change group no to Non-group no
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'JX88', N'', N'JO', N'JO8', '201805', 'N', 'N', 'Y', null, @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage		

		---- change non-group no to group no
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'JO8', N'JO', N'', N'JX88', '201805', 'N', 'N', 'Y', null, @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage		

		----------------------------------------
		---- change to 舊lineGrp (must change from agentLevel 2 [ShareGrp]) - group no
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'969組', N'', N'舊01', N'舊', '201805', 'Y', 'N', 'Y', null, @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage

		---- change to 舊lineGrp (must change from agentLevel 2 [ShareGrp]) - non-group no
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'QB', N'', N'舊02', N'舊', '201805', 'Y', 'N', 'Y', null, @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage
		
		---- change to 舊lineGrp (must change from agentLevel 2 [ShareGrp]) - group no (V線)
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine_All N'V552V', N'', N'舊02', N'舊', '201805', 'Y', 'N', 'Y', null, @sRtn output, @sErrMessage output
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
	Declare @cuOldAgentCode nvarchar(20), @cuNewAgentCode nvarchar(20), @cuNewAgentCodeUpper nvarchar(20), @cuNewAgentShareLevel int, @cuAgentCodeIn varchar(14), 
			@cuPrefixOld NVARCHAR(10), @cuPrefixNew NVARCHAR(10),
			@cuEffYearMth VARCHAR(6), @cuUpdSettleItemSet VARCHAR(1), @cuActiveAgentOnly VARCHAR(1), @cuIsExcludeLineGrp VARCHAR(1),
			@cuAgentCode_DefaultFormat NVARCHAR(50), @cuDlRID bigint	
	Declare @sRtn int, @sErrMessage nvarchar(2000)
	Declare @sAgentCode_DefaultFormat nvarchar(50)
	DECLARE @sAgentLine_ChangeType VARCHAR(20)
	DECLARE @sIsUppperAgentAllStatus char(1)
	DECLARE @sCurAgentShareLevelChgTo int
				
	SET @sAgentLine_ChangeType='';
	SET @sIsUppperAgentAllStatus='N';
	SET @sCurAgentShareLevelChgTo=null;	-- null- nochange, 1- level 1, 2- level 2
	--SET @sCurAgentShareLevelChgTo=2	-- set to 2 (for MA, MB change to ShareGrp 2, OP19267)
	SET @pRtn=0;
	SET @pErrMessage='';
	----------------------------------------------------------------------------------------------
	/*** change to 舊 line handle ***/
	SET @sIsUppperAgentAllStatus=(CASE WHEN @pChgUpperTo = N'舊' THEN 'Y' ELSE 'N' END)	-- Include all status	

	----------------------------------------------------------------------------------------------
	IF (@pPreview='BPROCESS') BEGIN
		goto RunProcess
	END
	----------------------------------------------------------------------------------------------
	---- Checking
	IF (len(@pEffYearMth) <> 6) begin
		set @pRtn = 1
		set @pErrMessage = '@pYearMth Not Valid'
		raiserror (@pErrMessage, 11, 1);goto spExit;
	end
	if (Select count(*) From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus In ('A','I')) != 1 begin		
		set @pRtn = 1
		set @pErrMessage = 'Agent more than 1 or not find: ' +
				isnull((Select wAgentCode + ', ' From mAgent Where (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus In ('A','I') FOR XML PATH('')),'')
		raiserror (@pErrMessage, 11, 1);goto spExit;		
	end	
	if (Select count(*) From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' And (wStatus In ('A','I') Or @sIsUppperAgentAllStatus='Y')) != 1 begin
		set @pRtn = 2
		set @pErrMessage = 'Upper Agent more than 1 or not find: ' + @pChgUpperTo +	
				ISNULL((Select wAgentCode + ', ' From mAgent Where (wAgentCode=@pChgUpperTo Or wAgentCode_src=@pChgUpperTo or wAgentCode_Old=@pChgUpperTo) And wType='AGENT' 
					And (wStatus In ('A','I') Or @sIsUppperAgentAllStatus='Y') FOR XML PATH('')),'')
		raiserror (@pErrMessage, 11, 1);goto spExit;
	end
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
		
	-- Get Agent Display Format	
	Declare @sCheckLineGrp nvarchar(10)	
	SET @sCheckLineGrp = '';
	IF (SELECT count(*) FROM mCompanyLineGrp WHERE wExpireYearMth ='' And wLineGrp = @sNewAgentCodeUpper_LineGrp) > 0 begin
		SET @sCheckLineGrp = @sNewAgentCodeUpper_LineGrp;
	END
	
	----------------------------------------------------------------------------------------------
	-- Find Agent Line Change Type
	declare @sAgentCode_Format nvarchar(50), @sGroup_Format nvarchar(50), @sAgentNo_Format nvarchar(50)
	SET @sAgentCode_DefaultFormat=null;
	SET @sGroup_Format=null;
	SET @sAgentNo_Format=null;
	SET @sAgentCode_Format=null;

	IF (@pChgUpperTo = N'舊') BEGIN
		/*** change to 舊 line handle ***/		
		-- change to 舊lineGrp (must change from agentLevel 2 [ShareGrp])
		IF (isnull(@sCurIsShareGrp,'') = 'Y') BEGIN
			SET @sNewAgentCodeUpper_GroupNo = @sCurAgentCode_GroupNo;
			SET @sNewAgentCodeUpper_ShareLevel = @sCurAgentCode_ShareLevel;
		END

		IF　@sCurAgentCode_LineGrp IN (N'V') BEGIN
			-- Agent Change to 舊 LineGrp (special handle for V line)
			-- Group No:V028	 |Agent No:V849	| V028V849		| VK849		| (VK) V028V849
			-- Group No:舊01V028 |Agent No:V849	| 舊01V028V849	| 舊01VK849	| (VK) 舊01V028V849
			SET @sAgentLine_ChangeType = 'Grp_To_Grp'
			SET @pPrefixOld = '';
			SET @sAgentCode_DefaultFormat = N'<wGroupNo><wAgentNo>';	-- For 外線 Agent
			SET @sGroup_Format = @pPrefixNew + N'<wGroupNo>';
			SET @sAgentNo_Format = N'<wAgentNo>';
			SET @sAgentCode_Format = @pPrefixNew + N'<wGroupNo><wAgentNo>';
		END
		ELSE BEGIN
			IF (@sCurAgentCode_GroupNo != '' AND @sNewAgentCodeUpper_GroupNo != '') BEGIN
				-- Group No:123		|Agent No:0015	| 123組 0015		 | CA0015		| (CA) 123組 0015 
				-- Group No:舊01123	|Agent No:0015	| 舊01123組 0015	 | 舊01CA0015	| (CA) 舊01123組 0015				
				SET @sAgentLine_ChangeType = 'Grp_To_Grp'
				SET @pPrefixOld = '';
				SET @sAgentCode_DefaultFormat = N'<wGroupNo>組 <wAgentNo>';  -- For SunCity Agent	
				SET @sGroup_Format = @pPrefixNew + N'<wGroupNo>';
				SET @sAgentNo_Format = N'<wAgentNo>';
				SET @sAgentCode_Format = @pPrefixNew + N'<wGroupNo>組 <wAgentNo>';					
			END
			ELSE IF (@sCurAgentCode_GroupNo = '' AND @sNewAgentCodeUpper_GroupNo = '') BEGIN
				-- Group No: |Agent No:CA0015		| CA0015	 | CA0015		| CA0015
				-- Group No: |Agent No:舊01CA0015	| 舊01CA0015	 | 舊01CA0015	| 舊01CA0015
				SET @sAgentLine_ChangeType = 'NonGrp_To_NonGrp';
				SET @pPrefixOld = '';
				SET @sAgentCode_DefaultFormat = N'<wAgentNo>';
				SET @sGroup_Format = N'<wGroupNo>';
				SET @sAgentNo_Format = @pPrefixNew + N'<wAgentNo>';
				SET @sAgentCode_Format = @pPrefixNew + N'<wAgentNo>';
			END
		END
	END
	ELSE BEGIN		
		-- Check IsShareGrp Type
		IF (isnull(@sCurIsShareGrp,'') = 'Y') BEGIN
			SET @sNewAgentCodeUpper_GroupNo = @sCurAgentCode_GroupNo;
			-- check ShareGrp Line to other Share Level
			SET @sNewAgentCodeUpper_ShareLevel = (CASE WHEN ISNULL(@sCurAgentShareLevelChgTo, 0) IN (1,2) THEN @sCurAgentShareLevelChgTo ELSE @sCurAgentCode_ShareLevel END)
		END

		-- **** For wAgentCode *****	
		SET @sAgentCode_Format = @sAgentCode_DefaultFormat;
		IF (@sAgentCode_DefaultFormat is null) BEGIN
			Select @sAgentCode_Format = wValue from mSysTable Where wType ='COMP_CTRL' And wItemCode In ('AGENTCODE_FORMAT_GROUP'+
														(CASE WHEN @sCheckLineGrp <> '' THEN '_'+@sCheckLineGrp ELSE '' END));
			IF (@sAgentCode_Format is null) BEGIN
				SET @sAgentCode_Format = '<wGroupNo><wAgentNo>'
			END
		END
		--
		IF (@sCurAgentCode_GroupNo != '' AND @sNewAgentCodeUpper_GroupNo != '') BEGIN
			-- Group No:123	|Agent No:0015	| 123組 0015	 | CA0015	| (CA) 123組 0015
			-- Group No:456	|Agent No:0015	| 456組 0015	 | BK0015	| (BK) 456組 0015
			SET @sAgentLine_ChangeType = 'Grp_To_Grp'
			SET @pPrefixOld = '';
			SET @pPrefixNew = '';
			--SET @sAgentCode_DefaultFormat = N'<wGroupNo>組 <wAgentNo>';
			SET @sGroup_Format = N'<wGroupNo>';
			SET @sAgentNo_Format = N'<wAgentNo>';
			--SET @sAgentCode_Format = N'<wGroupNo>組 <wAgentNo>';
		END
		ELSE IF (@sCurAgentCode_GroupNo != '' AND @sNewAgentCodeUpper_GroupNo = '') BEGIN
			-- Group No:123	|Agent No:0015	 | 123組 0015	| CA0015 | (CA) 123組 0015
			-- Group No:	|Agent No:BK0015 | BK0015		| BK0015 | BK0015
			SET @sAgentLine_ChangeType = 'Grp_To_NonGrp'
			SET @pPrefixOld = '';
			SET @sAgentCode_DefaultFormat = N'<wAgentNo>';
			SET @sGroup_Format = N'<wGroupNo>';
			SET @sAgentNo_Format = @pPrefixNew + N'<wAgentNo>';
			SET @sAgentCode_Format = @pPrefixNew + N'<wAgentNo>';
		END
		ELSE IF (@sCurAgentCode_GroupNo = '' AND @sNewAgentCodeUpper_GroupNo != '') BEGIN
			-- Group No:	|Agent No:CA0015 | CA0015		| CA0015 | CA0015
			-- Group No:456	|Agent No:0015	 | 456組 0015	| BK0015 | (BK) 456組 0015
			SET @sAgentLine_ChangeType = 'NonGrp_To_Grp'
			SET @pPrefixNew = '';
			--SET @sAgentCode_DefaultFormat = N'<wGroupNo>組 <wAgentNo>';
			SET @sGroup_Format = N'<wGroupNo>';
			SET @sAgentNo_Format = N'<wAgentNo>';
			--SET @sAgentCode_Format = N'<wGroupNo>組 <wAgentNo>';
		END
		ELSE IF (@sCurAgentCode_GroupNo = '' AND @sNewAgentCodeUpper_GroupNo = '') BEGIN
			-- Group No: |Agent No:CA0015 | CA0015	| CA0015 | CA0015
			-- Group No: |Agent No:BK0015 | BK0015	| BK0015 | BK0015
			SET @sAgentLine_ChangeType = 'NonGrp_To_NonGrp'
			SET @sAgentCode_DefaultFormat = N'<wAgentNo>';
			SET @sGroup_Format = N'<wGroupNo>';
			SET @sAgentNo_Format = @pPrefixNew + N'<wAgentNo>';
			SET @sAgentCode_Format = @pPrefixNew + N'<wAgentNo>';
		END
	END
print @sAgentLine_ChangeType
print @sAgentCode_DefaultFormat
print @sGroup_Format
print @sAgentNo_Format
print @sAgentCode_Format

	----------------------------------------------------------------------------------------------
	-- Checking (after get Agent Info)
	if ((Select isnull(max(wEffectYearMth),'') from magentlevel where wExpireYearMth='' And wAgentCodeIn=@sCurAgentCodeIn) > @pEffYearMth) begin	
		set @pRtn = 2
		set @pErrMessage = 'New EffectYear Mth < Current Effect YearMth'
		raiserror (@pErrMessage, 11, 1);goto spExit;
	end
	/*
	if ((isnull(@sCurAgentCode_GroupNo, '') ='' And isnull(@sNewAgentCodeUpper_GroupNo, '') !='') Or (isnull(@sCurAgentCode_GroupNo, '') !='' And isnull(@sNewAgentCodeUpper_GroupNo, '') ='')) begin
		set @pRtn = 2
		set @pErrMessage = 'Only Allow to change agent with same group no setting (both have group or both have no group)'
		raiserror (@pErrMessage, 11, 1);goto spExit;
	end
	*/

	IF (@pChgUpperTo != N'舊') BEGIN
		IF (@sAgentLine_ChangeType = 'Grp_To_NonGrp') And (@pPrefixNew ='') begin
			set @pRtn = 2
			set @pErrMessage = 'Please Input New Prefix (' + @sAgentLine_ChangeType + ')'
			raiserror (@pErrMessage, 11, 1);goto spExit;
		END
		IF (@sAgentLine_ChangeType = 'NonGrp_To_Grp') And (@pPrefixOld ='') begin
			set @pRtn = 2
			set @pErrMessage = 'Please Input Old Prefix (' + @sAgentLine_ChangeType + ')'
			raiserror (@pErrMessage, 11, 1);goto spExit;
		END
		IF (@sAgentLine_ChangeType = 'NonGrp_To_NonGrp') And (@pPrefixOld = '' Or @pPrefixNew ='') begin
			set @pRtn = 2
			set @pErrMessage = 'Please input Old and New Prefix (' + @sAgentLine_ChangeType + ')'
			raiserror (@pErrMessage, 11, 1);goto spExit;
		END
	END 

	/*** change to 舊 line handle ***/
	IF (@pChgUpperTo = N'舊') BEGIN
		IF (ISNULL(@sCurIsShareGrp, '') != 'Y') BEGIN
			set @pRtn = 2
			set @pErrMessage = N'Change to 舊Line, must change from agentLevel 2 [ShareGrp]'
			raiserror (@pErrMessage, 11, 1);goto spExit;		
		END
		IF (@pPrefixNew ='') BEGIN
			set @pRtn = 2
			set @pErrMessage = N'Change to 舊Line, must input New Prefix (eg. 舊01, 舊02)'
			raiserror (@pErrMessage, 11, 1);goto spExit;
		END
	END

	----------------------------------
	-- Add Master Agent 
	IF (@pIsExcludeCurrent = 'N') BEGIN
		Insert into #sAgentList
			Select a.wGroupNo as wOldGroupNo, a.wAgentNo as wOldAgentNo, a.wAgentCode as wOldAgentCode, 0 as wOldAgentDuplicate, up.wAgentCode_Display,		
					REPLACE(@sGroup_Format, '<wGroupNo>', @sNewAgentCodeUpper_GroupNo) as wNewGroupNo,
					REPLACE(@sAgentNo_Format, '<wAgentNo>', REPLACE(a.wAgentNo, @pPrefixOld, '')) as wNewAgentNo,
					REPLACE(REPLACE(@sAgentCode_Format, 
								'<wGroupNo>', @sNewAgentCodeUpper_GroupNo)
							,'<wAgentNo>', REPLACE(a.wAgentNo, @pPrefixOld, '')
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
select * from #sAgentList
	-- Add Agent include downline
	Insert into #sAgentList
		Select a.wGroupNo as wOldGroupNo, a.wAgentNo as wOldAgentNo, a.wAgentCode as wOldAgentCode, 0 as wOldAgentDuplicate, up.wAgentCode_Display,
				REPLACE(@sGroup_Format, '<wGroupNo>', @sNewAgentCodeUpper_GroupNo) as wNewGroupNo,
				REPLACE(@sAgentNo_Format, '<wAgentNo>', REPLACE(a.wAgentNo, @pPrefixOld, '')) as wNewAgentNo,
				REPLACE(REPLACE(@sAgentCode_Format, 
							'<wGroupNo>', @sNewAgentCodeUpper_GroupNo)
						,'<wAgentNo>', REPLACE(a.wAgentNo, @pPrefixOld, '')
				) as wNewAgentCode,
				0 as wNewAgentCount,
				(CASE WHEN @pIsExcludeCurrent='Y' AND up.wAgentCodeIn=@sCurAgentCodeIn 
					THEN @sNewAgentCodeUpper
					ELSE
						REPLACE(REPLACE(@sAgentCode_Format, 
									'<wGroupNo>', @sNewAgentCodeUpper_GroupNo)
								,'<wAgentNo>', REPLACE(up.wAgentNo, @pPrefixOld, '')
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
						And a.wAgentCodeIn != s.wAgentCodeIn And a.wStatus !='T' And a.wShareLevel = s.wNewShareLevel
					Where s.wStatus != 'T'
			) t					
			Group by t.wAgentCodeIn
	)			
	Update s Set 
			wOldAgentDuplicate = t.wOldCount, wNewAgentDuplicate = t.wNewCount
		From #sAgentList s inner join TmpAgentCount t on t.wAgentCodeIn=s.wAgentCodeIn
Select '#sAgentlist', * from #sAgentList 
	-- Check the new agentCode before process	
	if (Select count(*) from #sAgentList Where wOldAgentDuplicate>0 or wNewAgentDuplicate>0) >0 begin
		set @pRtn = 2
		set @pErrMessage = 'Old Agent Code or New Agent Code more than 1 :' + 
							' Old-' +  ISNULL(STUFF((Select ', ' + wOldAgentCode +'('+ CAST(wOldAgentDuplicate as varchar(10))+ '), ' From #sAgentList Where wOldAgentDuplicate > 0 FOR XML PATH('')), 1, 2, ''),'') + 
							', New-' + ISNULL(STUFF((Select ', ' + wNewAgentCode +'('+ CAST(wNewAgentDuplicate as varchar(10))+ '), ' From #sAgentList Where wNewAgentDuplicate > 0 FOR XML PATH('')), 1, 2, ''),'') 
							-- + ', ' + (Select wOldAgentCode + ', ' from #sAgentList Where wOldAgentDuplicate>0 or wNewAgentDuplicate>0 FOR XML PATH(''))
		Select @pErrMessage
		Select wOldAgentCode, wOldAgentDuplicate, wNewAgentCode, wNewAgentCodeUpper, wNewAgentDuplicate, wEffYearMth, wNewAgentLevel From #sAgentList;goto spExit		
		--raiserror (@pErrMessage, 11, 1);goto spExit;				
	end
	-- Check the new agentcode's agentlevel must <= 10 (eSettleItemSet have 10 field, wAgentCodeIn09 (reserve) have not use now, exclude sharegrp)
	-- (eg. level 10 - sharelevel 1 =9 (need 9 field) *** 最盡只可開到 agentlevel 10
	if (Select count(*) from #sAgentList Where wNewAgentLevel - wNewShareLevel > 9) >0 begin
		set @pRtn = 2
		set @pErrMessage = N'New Agent excess max agentlevel (不能超過 層10)'
		Select @pErrMessage
		Select wOldAgentCode, wOldAgentDuplicate, wNewAgentCode, wNewAgentCodeUpper, wNewAgentDuplicate, wEffYearMth, wNewAgentLevel From #sAgentList;goto spExit		
		--raiserror (@pErrMessage, 11, 1);goto spExit;				
	end

RunProcess:	
	-- Process
	------------
	IF (@pPreview = 'Y') BEGIN
		--- New Setting		
		Select wAgentCodeIn, wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wOldAgentCodeUpper, wEffYearMth, wNewAgentLevel, wNewShareLevel, '||', wNewGroupNo, wNewAgentNo
			from #sAgentList
			Order by wRid
		--- Current Setting
		Select v.*, a.wAgentCode_Display, b.wAgentCode_Display 
		From mAgentLevel v
			Left join mAgent a on a.wAgentCodeIn=v.wAgentCodeIn
			Left join mAgent b on b.wAgentCodeIn=v.wLvlAgentCodeIn
		Where v.wAgentCodeIn=@sCurAgentCodeIn And (v.wEffectYearMth<=@pEffYearMth And (v.wExpireYearMth='' Or v.wExpireYearMth>=@pEffYearMth))
		Order by v.wAgentLevel
		
		Select @sAgentCode_DefaultFormat as wAgentCode_DefaultFormat, @sAgentLine_ChangeType as wAgentLine_ChangeType
	END
	------------
	ELSE IF @pPreview = 'N' BEGIN
		DECLARE lv8_cursor CURSOR FOR
			Select wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wAgentCodeIn, wNewShareLevel from #sAgentList 
			Where wNewAgentCodeUpper <> wOldAgentCode And wNewAgentCodeUpper <> wNewAgentCode
			Order by wRid
		OPEN lv8_cursor;
		FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn, @cuNewAgentShareLevel;
		WHILE @@FETCH_STATUS = 0
		BEGIN
			--Select @cuOldAgentCode as cuOldAgentCode, @cuNewAgentCode as cuNewAgentCode, @cuNewAgentCodeUpper as cuNewAgentCodeUpper, @pEffYearMth as pEffYearMth, 
			--		'Y' as pUpdSettleItemSet, 'N' as pActiveAgentOnly, @pIsExcludeLineGrp as pIsExcludeLineGrp, 'N' as pPreview, @sAgentCode_DefaultFormat as sAgentCode_DefaultFormat, 
			--		@pPrefixOld as pPrefixOld, @pPrefixNew as pPrefixNew, @sAgentLine_ChangeType as sAgentLine_ChangeType, @sNewAgentCodeUpper_GroupNo as sNewAgentCodeUpper_GroupNo		
			
			-- using wAgentCode for Search parameter
			exec test.spzChangeAgentLine @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @pEffYearMth, 'Y', 'N', @pIsExcludeLineGrp, 
						'N', @sAgentCode_DefaultFormat, @pPrefixOld, @pPrefixNew, @cuNewAgentShareLevel, @sRtn output, @sErrMessage output

			---- get Agent Sort1, Sort2, Sort3 And update if the agent change
			IF (@cuOldAgentCode <> @cuNewAgentCode) BEGIN			
				exec util.spzCreateAgentSeq @cuAgentCodeIn, 'N', 0
			END

			FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn, @cuNewAgentShareLevel;
		END;
		CLOSE lv8_cursor;
		DEALLOCATE lv8_cursor;	

		--- New Setting
		--Select wAgentCodeIn, wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wOldAgentCodeUpper, wEffYearMth, wNewAgentLevel, wNewShareLevel from #sAgentList Order by wRid	
		Select * from #sAgentList Order by wRid
	END
	------------
	ELSE IF @pPreview = 'BCREATE' BEGIN
		DECLARE lv8_cursor CURSOR FOR
			Select wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wAgentCodeIn from #sAgentList 
			Where wNewAgentCodeUpper <> wOldAgentCode And wNewAgentCodeUpper <> wNewAgentCode
					And (wStatus In ('A','I') Or @sIsUppperAgentAllStatus='Y')
			Order by wRid
		OPEN lv8_cursor;
		FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn;
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			Insert into test.zKeep_ChangeAgentLine_Batch_Dtl 
				(wReferRID, wType, wAgentCodeIn, wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wPrefixOld, wPrefixNew, wEffYearMth, wUpdSettleItemSet, wActiveAgentOnly, wIsExcludeLineGrp, wPreview, wAgentCode_DefaultFormat, 
                    wRtn, wErrMessage, wStatus)
			Select @pBatchRId, 'CHG_LINE', @cuAgentCodeIn, @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @pPrefixOld, @pPrefixNew, @pEffYearMth, 'Y', 'N', @pIsExcludeLineGrp, 'N', @sAgentCode_DefaultFormat,
					null, null, 'O'
			UNION ALL
			Select @pBatchRId, 'CHG_TELB_CUST', @cuAgentCodeIn, @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @pPrefixOld, @pPrefixNew, '', '', '', '', '', '', null, null, 'O'

			FETCH NEXT FROM lv8_cursor INTO @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn;
		END;
		CLOSE lv8_cursor;
		DEALLOCATE lv8_cursor;
	END
	------------
	ELSE IF @pPreview = 'BPROCESS' BEGIN
		DECLARE lv8_cursor CURSOR FOR
			Select RowID, wOldAgentCode, wNewAgentCode, wNewAgentCodeUpper, wAgentCodeIn, wPrefixOld, wPrefixNew, wEffYearMth, wUpdSettleItemSet, wActiveAgentOnly, wIsExcludeLineGrp,
					wAgentCode_DefaultFormat
			from test.zKeep_ChangeAgentLine_Batch_Dtl 
			Where wStatus = 'O' AND wType = 'CHG_LINE'
					AND wNewAgentCodeUpper <> wOldAgentCode AND wNewAgentCodeUpper <> wNewAgentCode
			Order by wReferRID, RowID
		OPEN lv8_cursor;
		FETCH NEXT FROM lv8_cursor INTO @cuDlRID, @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn, @cuPrefixOld, @cuPrefixNew, @cuEffYearMth, @cuUpdSettleItemSet, @cuActiveAgentOnly, @cuIsExcludeLineGrp,
										@cuAgentCode_DefaultFormat, @cuNewAgentShareLevel;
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
			exec test.spzChangeAgentLine @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuEffYearMth, 'Y', 'N', @cuIsExcludeLineGrp, 
						'N', @cuAgentCode_DefaultFormat, @cuPrefixOld, @cuPrefixNew, NULL, @sRtn output, @sErrMessage output

			---- get Agent Sort1, Sort2, Sort3 And update if the agent change
			IF (@cuOldAgentCode <> @cuNewAgentCode) BEGIN			
				exec util.spzCreateAgentSeq @cuAgentCodeIn, 'N', 0
			END			

			---- Update Batch Process Dtl Table
			Update d Set wRtn= @sRtn, wErrMessage = @sErrMessage, wStatus=(CASE WHEN @sRtn=0 THEN 'C' ELSE 'F' END)
			From test.zKeep_ChangeAgentLine_Batch_Dtl d
			Where RowID= @cuDlRID

			--WAITFOR DELAY '00:00:03';  
			--*/

			FETCH NEXT FROM lv8_cursor INTO @cuDlRID, @cuOldAgentCode, @cuNewAgentCode, @cuNewAgentCodeUpper, @cuAgentCodeIn, @cuPrefixOld, @cuPrefixNew, @cuEffYearMth, @cuUpdSettleItemSet, @cuActiveAgentOnly, @cuIsExcludeLineGrp,
											@cuAgentCode_DefaultFormat;
		END;
		CLOSE lv8_cursor;
		DEALLOCATE lv8_cursor;	
	END
	------------
spExit:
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
