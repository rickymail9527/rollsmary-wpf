SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SupportTools_ChangeAgentLine]
(
	-- Remark: don't use this directly, use util.spzChangeAgentLine_All instead (more checking before process)
	/* 
		版面: Agent轉線Util (Detail)
		2020-03-05 Fix 保存有重複AGENT問題

		---- change 051組 1699 's upper from 051組 77 to 005組 95
		exec util.spzChangeAgentLine '051組 1699', '', '005組 95', '201309', 'Y', 'Y', 'N', 'Y', 0, ''
		exec util.spzChangeAgentLine '051組 1699', '005組 1699', '005組 95', '201309', 'Y', 'Y', 'N', 'Y', 0, ''

		---- change NB152 's upper from NB3003 to NU1
		exec util.spzChangeAgentLine 'NB152', 'NU152', 'NU1', '201309', 'Y', 'Y', 'N', 'Y', 0, ''

		---- change to 舊lineGrp (must change from agentLevel 2 [ShareGrp]) - have group no
		Declare @sRtn int, @sErrMessage nvarchar(2000), @sRID int
		exec util.spzChangeAgentLine N'S130組 1', N'舊S130組 1', N'舊01S130', '201707', 'Y', 'N', 'Y', 'N', N'<wGroupNo>組 <wAgentNo>', '舊01S130', @sRtn output, @sErrMessage output
		select @sRtn, @sErrMessage
	*/
	/*
		Update Step:
		step 1: update magent
		----
		step 2: update mAgentLevel ExpireYearMth where effect yearmth < new effect yearMth
				delete mAgentLevel ExpireYearMth where effect yearmth = new effect yearMth
				update eSettleItemSetLevel ExpireYearMth where effect yearmth < new effect yearMth
				delete eSettleItemSetLevel ExpireYearMth where effect yearmth = new effect yearMth
		----
		step 3: Insert mAgentLevel using new effect yearMth
				Insert eSettleItemSetLevel using new effect yearMth
		----
		step 4:
			if eSettleItemSet EffYearMth < new EffYearMth
				Update eSettleItemSet to Expire	
				Insert new eSettleItemSet Record
			else
				Update eSettleItemSet to new setting
	*/
	-- using wAgentCode (not wAgentCode_Old) for Search parameter (wAgentCode, wAgentNoNew)
	@pAgentCode NVARCHAR(20),				-- Agent Code	(eg. 051組 1699, NB44444)
	@pAgentCodeNew NVARCHAR(20),			-- Change to New Agent No (if pChgUpperTo have group no, then '' or '005組 1699', other type 'NU44444')
	@pChgUpperTo NVARCHAR(20),				-- Change Upper to  (eg. 005組 95, NU1)
	@pEffYearMth VARCHAR(6),				-- 201206	
	@pUpdSettleItemSet VARCHAR(1) = 'Y',	-- Update eSettleItemSetLevel
	@pActiveAgentOnly VARCHAR(1) = 'Y',		-- 'Y' For Active Agent Only
	@pIsExcludeLineGrp VARCHAR(1) ='N',		-- if @pChgUpperTo='舊' And @pIsExcludeLineGrp='Y', then wLineGrp will change to '舊N1007' ['舊'+old lineGrp+'YYMM'] and not using lineGrp='舊' 
	@pPreview VARCHAR(1),
	@pAgentCode_DefaultFormat NVARCHAR(50) = null,
	@pAgentPrefixOld NVARCHAR(10),		
	@pAgentPrefixNew NVARCHAR(10),
	@pAgentNewShareLevel_IsShareGrp int = null,			-- null- no change, 1/2 level
	@pRtn INT output,
	@pErrMessage NVARCHAR(2000) output
)
AS
BEGIN
	SET NOCOUNT OFF 
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	Create table #sAgentLst
    (
		wRowID bigint IDENTITY(1,1) NOT NULL,
		wCurAgentCodeIn varchar(14),
		wCurAgentCode nvarchar(20),
		wCurGroupNo nvarchar(20),
		wCurAgentNo nvarchar(20),
		--
        wNewShareGrp nvarchar(20),     
		wNewAgentCode nvarchar(20),     
		wNewAgentCode_Src nvarchar(20),     
		wNewAgentCode_Display nvarchar(30),  		
		wNewAgentCode_Old nvarchar(20),     
		wNewGroupNo nvarchar(15),
		wNewAgentNo nvarchar(20),
        wNewAgentLevel int,
		wNewShareLevel int,
		--
		wUpperAgentCodeIn varchar(14),
        wAllLevelAgentCodeIn varchar(200),        
        wIsShareGrp varchar(1),
		--
		wIsCompRelate VARCHAR(1),
		wAgentCodeIn_CompRelate VARCHAR(14)
	);
	----------------------------------------------------------------------------------------
	Declare @sAgentCodeNew nvarchar(20), @sAgentCodeNew_Src nvarchar(20), @sAgentCodeNew_Display nvarchar(30) 
	Declare @sCurGroupNo nvarchar(20), @sCurAgentNo nvarchar(20), @sCurAgentCodeIn varchar(14), @sCurLineGrp nvarchar(10), @sCurShareLevel int, @sCurUpLvlAgentCodeIn varchar(14)
	Declare @sCurIntro01 varchar(14), @sCurIntro02 varchar(14), @sCurIsShareGrp varchar(1), @sCurAgentRid bigint, @sCurIsAgentType varchar(1), @sCurCompNo INT
	Declare @sStartAgentLevel int, @sCheckAgentLevel int
	Declare @sChgToUpperCodeIn varchar(14), @sUpperShareLevel int, @sUpperLineGrp nvarchar(10), @sUpperGroupNo nvarchar(15), @sUpperViewGrp NVARCHAR(10), @sUpperGroupID NVARCHAR(20)  --, @sUpperIsCompRelate VARCHAR(1), @sUpperAgentCodeIn_CompRelate VARCHAR(14)	
	Declare @sNewAgentLevel int, @sNewAgentNo nvarchar(20)
	Declare @sLvlAgentCodeIn varchar(14), @sLvlIsShareGrp varchar(1), @sLvlShareLevel int, @sPrvLvlShareLevel int
	Declare @sRID bigint
	Declare @sDnLineChgToUpperCodeIn varchar(14), @sAllLevelAgentCodeIn nvarchar(200)
	Declare @sPrvYearMth varchar(6), @sSysUserCodeIn bigint, @sCurDateTime datetime
	Declare @sAgentCodeIn01 varchar(14), @sAgentCodeIn02 varchar(14), @sAgentCodeIn03 varchar(14), @sAgentCodeIn04 varchar(14),
			@sAgentCodeIn05 varchar(14), @sAgentCodeIn06 varchar(14), @sAgentCodeIn07 varchar(14),
			@sAgentCodeIn08 varchar(14), @sAgentCodeIn09 varchar(14), @sAgentCodeIn10 varchar(14)
	Declare @sAgentLevel01 int, @sAgentLevel02 int, @sAgentLevel03 int, @sAgentLevel04 int,
			@sAgentLevel05 int, @sAgentLevel06 int, @sAgentLevel07 int,
			@sAgentLevel08 int, @sAgentLevel09 int, @sAgentLevel10 int
	Declare @sLevelMax int
	--Declare @sIsUseGroupNoFormat varchar(1)
	DECLARE @sCurAgentCode nvarchar(20), @sCurAgentCode_Old nvarchar(20), @sCurShareGrp nvarchar(20), @sUpperShareGrp nvarchar(20)
	DECLARE @sIsChangeToLineGrpOld VARCHAR(1)='N'
	DECLARE @sIsUppperAgentAllStatus char(1)='N'
	DECLARE @sIsCompRelate VARCHAR(1), @sAgentCodeIn_CompRelate VARCHAR(14), @sAgentCodeIn_CompRelate_Temp VARCHAR(14)
	----------------------------------------------------------------------------------------
	IF (@pActiveAgentOnly = 'N') Begin
		IF (Select count(*) From dbo.mAgent Where wAgentCode = @pAgentCode And wType ='AGENT') >1 BEGIN
			SET @pActiveAgentOnly = 'Y';
		END  
	END

	/*** change to 舊 line handle ***/
	IF (@pChgUpperTo = N'舊') BEGIN
		SET @sIsUppperAgentAllStatus ='Y'
		IF (Select count(*) From dbo.mAgent Where wAgentCode = @pChgUpperTo And wType ='AGENT') >1 BEGIN
			SET @sIsUppperAgentAllStatus = 'N';
		END  
	END

	----------------------------------------------------------------------------------------
	---- Get Current Agent Information
	Select @sCurAgentRid = a.RowID, @sCurAgentCodeIn = a.wAgentCodeIn, @sCurIntro01 = a.wIntroducerCodeIn, @sCurIntro02 = a.wIntroducerCodeIn2,
		   @sCurIsShareGrp = a.wIsShareGrp, @sCurShareLevel = a.wShareLevel, @sCurIsAgentType=(CASE WHEN a.wType='agent' THEN 'Y' ELSE 'N' END), 
		   @sCurLineGrp = isnull(a.wLineGrp,''), @sCurGroupNo = isnull(a.wGroupNo, ''), @sCurAgentNo = isnull(a.wAgentNo, ''), 
		   @sCurAgentCode = a.wAgentCode, @sCurAgentCode_Old = a.wAgentCode_Old, @sCurShareGrp = isnull(a.wShareGrp,''),
           @sCurUpLvlAgentCodeIn = a.wUpLvlAgentCodeIn, @sCurCompNo = a.wCompNo
		From dbo.mAgent a
		Where a.wAgentCode = @pAgentCode And a.wType ='AGENT' And (@pActiveAgentOnly ='N' or a.wStatus In ('A','I'));	
	---- Get Upper Agent Infomation
	Select @sChgToUpperCodeIn = a.wAgentCodeIn, @sNewAgentLevel = a.wAgentLevel + 1,--CONVERT(nvarchar(2), CAST(wAgentLevel as int) +1),
		   @sAllLevelAgentCodeIn = a.wAllLevelAgentCodeIn + @sCurAgentCodeIn + '|',
		   @sUpperShareLevel = isnull(a.wShareLevel, 1), 
		   @sUpperLineGrp = (CASE WHEN @pIsExcludeLineGrp = 'Y' AND a.wAgentCodeIn = '1000034672'  -- 1000034672 舊
		   					 THEN 
								-- 舊N1007 ['舊'+old lineGrp+'YYMM'] and not using linegrp='舊' 
								ISNULL(a.wLineGrp, '') + @sCurLineGrp + SUBSTRING(CONVERT(NVARCHAR(10), GETDATE(), 112), 3, 4)
							 ELSE 
								ISNULL(a.wLineGrp, '') END), 
		   @sUpperGroupNo = isnull(a.wGroupNo, ''), @sUpperShareGrp = isnull(a.wShareGrp,''),
		   @sUpperViewGrp = a.wViewGrp,
		   @sUpperGroupID = a.wGroupID
		From dbo.mAgent a
		Where a.wAgentCode = @pChgUpperTo And a.wType = 'AGENT' And (@sIsUppperAgentAllStatus ='Y' or a.wStatus In ('A','I'));

	---- Get Agent Display Format
	Declare @sCheckLineGrp nvarchar(10)
	SET @sCheckLineGrp = '';
	IF (SELECT count(*) FROM dbo.mCompanyLineGrp WHERE wExpireYearMth ='' And wLineGrp = @sUpperLineGrp) > 0 begin
		SET @sCheckLineGrp = @sUpperLineGrp;
	END

	/*** change to 舊 line handle ***/
	--- Check is using GroupNo (舊 LineGrp, 1000034672)
	SET @sIsChangeToLineGrpOld = 'N';
	IF (@sChgToUpperCodeIn = '1000034672' 
				OR (SELECT COUNT(*) FROM dbo.mAgentLevel WHERE wExpireYearMth='' AND wAgentCodeIn = @sChgToUpperCodeIn AND wLvlAgentCodeIn = '1000034672') > 0
			 ) 
	BEGIN
		SET @sIsChangeToLineGrpOld = 'Y';
	END

	----------------------------------------------------------------------------------------------
	-- Find Agent Line Change Type (refer sample of util.spzChangeAgentLine_All [Find Agent Line Change Type])
	Declare @sAgentCode_Format nvarchar(50), @sAgentCode_SrcFormat nvarchar(50), @sAgentCode_DisplayFormat nvarchar(50), @sAgentCodeNew_Old nvarchar(50) 
	SET @sAgentCode_Format=null;
	SET @sAgentCode_SrcFormat=null;
	SET @sAgentCode_DisplayFormat=null;
	SET @sAgentCodeNew_Old=null;

	IF @sIsChangeToLineGrpOld  ='Y' BEGIN
		/*** change to 舊 line handle ***/		
		-- change to 舊lineGrp (must change from agentLevel 2 [ShareGrp])
		IF (isnull(@sCurIsShareGrp,'') = 'Y') BEGIN
			SET @sUpperGroupNo = @sCurGroupNo;
			SET @sUpperShareGrp = @sCurShareGrp;
			SET @sUpperShareLevel = @sCurShareLevel;
		END
		--
		SET @sUpperGroupNo = (CASE WHEN @sUpperGroupNo != '' THEN @pAgentPrefixNew ELSE '' END) + @sUpperGroupNo;
		SET @sNewAgentNo = (CASE WHEN @sUpperGroupNo = '' THEN @pAgentPrefixNew ELSE '' END) + @sCurAgentNo;
		SET @sUpperShareGrp = @pAgentPrefixNew + @sUpperShareGrp;
		SET @sAgentCode_Format = @pAgentCode_DefaultFormat;
		SET @sAgentCode_SrcFormat = N'<wGroupNo><wAgentNo>';
		SET @sAgentCode_DisplayFormat = N'<wAgentCode>';--(CASE WHEN @sUpperGroupNo != '' THEN N'(<wShareGrp>) <wAgentCode>' ELSE N'<wAgentCode>' END);
		--
		SET @sAgentCodeNew = REPLACE(REPLACE(@sAgentCode_Format, '<wGroupNo>', @sUpperGroupNo), '<wAgentNo>', @sNewAgentNo);		
		SET @sAgentCodeNew_Src = REPLACE(REPLACE(@sAgentCode_SrcFormat, '<wGroupNo>', @sUpperGroupNo), '<wAgentNo>', @sNewAgentNo);		
		SET @sAgentCodeNew_Display = REPLACE(REPLACE(@sAgentCode_DisplayFormat, '<wShareGrp>', REPLACE(@sUpperShareGrp, @pAgentPrefixNew, '')), '<wAgentCode>', @sAgentCodeNew);
		SET @sAgentCodeNew_Old = @pAgentPrefixNew + @sCurAgentCode_Old;
	END
	ELSE BEGIN
		IF (isnull(@sCurIsShareGrp,'') = 'Y') AND @pAgentNewShareLevel_IsShareGrp IS NOT NULL BEGIN
			SET @sUpperGroupNo = @sCurGroupNo;
			SET @sUpperShareGrp = @sCurShareGrp;
			SET @sUpperShareLevel = (CASE WHEN ISNULL(@pAgentNewShareLevel_IsShareGrp, 0) IN (1,2) THEN @pAgentNewShareLevel_IsShareGrp ELSE @sCurShareLevel END)
		END
		ELSE IF (isnull(@sCurIsShareGrp,'') = '') BEGIN	-- no use ??
			SET @sCurShareLevel = @sUpperShareLevel
		END

		-- **** For wAgentCode --> <wGroupNo>組 <wAgentNo> *****
		SET @sAgentCode_Format = @pAgentCode_DefaultFormat;
		IF (@pAgentCode_DefaultFormat is null) BEGIN
			Select @sAgentCode_Format = wValue from dbo.mSysTable Where wType ='COMP_CTRL' And wItemCode In ('AGENTCODE_FORMAT_GROUP'+
														(CASE WHEN @sCheckLineGrp <> '' THEN '_'+@sCheckLineGrp ELSE '' END));
			IF (@sAgentCode_Format is null) BEGIN
				SET @sAgentCode_Format = '<wGroupNo><wAgentNo>'
			END	
		END
				
		-- **** For wAgentCode_Src --> <wGroupNo><wAgentNo> *****
		Select @sAgentCode_SrcFormat = wValue from dbo.mSysTable Where wType ='COMP_CTRL' And wItemCode In ('AGENTCODE_FORMAT_SRC'+
													(CASE WHEN @sCheckLineGrp <> '' THEN '_'+@sCheckLineGrp ELSE '' END));
		IF (@sAgentCode_SrcFormat is null) BEGIN
			SET @sAgentCode_SrcFormat = '<wGroupNo><wAgentNo>'
		END	
		
		-- **** For wAgentCode_Display --> (<wShareGrp>) <wAgentCode> *****
		SET @sAgentCode_DisplayFormat = '<wAgentCode>'
		IF (@pAgentCode_DefaultFormat is null) BEGIN
			Select @sAgentCode_DisplayFormat = wValue from dbo.mSysTable Where wType ='COMP_CTRL' And wItemCode In ('AGENTCODE_FORMAT_DISPLAY'+
														(CASE WHEN @sCheckLineGrp <> '' THEN '_'+@sCheckLineGrp ELSE '' END));
			IF (@sAgentCode_DisplayFormat is null) BEGIN
				SET @sAgentCode_DisplayFormat = '<wAgentCode>'
			END	
		END

		--
		-- SET @sUpperGroupNo = @sUpperGroupNo;
		IF (@sCurGroupNo != '' AND @sUpperGroupNo != '') BEGIN
			SET @sNewAgentNo = @sCurAgentNo;
		END
		ELSE IF (@sCurGroupNo != '' AND @sUpperGroupNo = '') BEGIN
			SET @sNewAgentNo = @sUpperShareGrp + @sCurAgentNo;
		END
		ELSE IF (@sCurGroupNo = '' AND @sUpperGroupNo != '') BEGIN
			SET @sNewAgentNo = REPLACE(@sCurAgentNo, @pAgentPrefixOld, '');
		END
		ELSE IF (@sCurGroupNo = '' AND @sUpperGroupNo = '') BEGIN
			SET @sNewAgentNo = @pAgentCodeNew;
		END

		--
		SET @sAgentCodeNew = REPLACE(REPLACE(REPLACE(@sAgentCode_Format, '<wGroupNo>', @sUpperGroupNo), '<wAgentNo>', @sNewAgentNo), '<wShareGrp>', @sUpperShareGrp);		
		SET @sAgentCodeNew_Src = REPLACE(REPLACE(REPLACE(@sAgentCode_SrcFormat, '<wGroupNo>', @sUpperGroupNo), '<wAgentNo>', @sNewAgentNo), '<wShareGrp>', @sUpperShareGrp);		
		SET @sAgentCodeNew_Display = REPLACE(REPLACE(@sAgentCode_DisplayFormat, '<wShareGrp>', @sUpperShareGrp), '<wAgentCode>', @sAgentCodeNew);
		SET @sAgentCodeNew_Old = (CASE 
									WHEN @sCurGroupNo = '' AND @sUpperGroupNo = '' THEN REPLACE(@sCurAgentCode_Old, @pAgentPrefixOld, @pAgentPrefixNew)
									WHEN @sUpperGroupNo != '' THEN (@sUpperShareGrp + @sNewAgentNo)
									ELSE @sNewAgentNo
								END)
	END

print @sAgentCode_Format
print @sAgentCode_SrcFormat
print @sAgentCode_DisplayFormat
	
--select @sUpperLineGrp, @sUpperShareLevel, @sNewAgentLevel, @sUpperGroupNo, @sUpperShareGrp, @sUpperViewGrp, @sUpperGroupID
--select @sAgentCodeNew, @sAgentCodeNew_Src, @sAgentCodeNew_Display, @sAgentCodeNew_Old, @sAgentCodeNew, @sAgentCode_SrcFormat, @sAgentCode_DisplayFormat;	

	----------------------------------------------------------------------------------------
	-- Check the exist of Agent Code And Upper Agent
	IF (@sCurAgentCodeIn is null or @sChgToUpperCodeIn is null) begin
		set @pRtn = 1
		set @pErrMessage = 'Agent or Upper not found ' + @pChgUpperTo +'('+isnull(@sChgToUpperCodeIn,'') +'),' + @pAgentCode + '('+isnull(@sCurAgentCodeIn,'') +')'
		raiserror (@pErrMessage, 11, 1);return;
	end
	if (@pAgentCode = @pChgUpperTo Or @sAgentCodeNew = @pChgUpperTo) begin
		set @pRtn = 1
		set @pErrMessage = 'Agent/NewAgent cannot same as Upper'
		raiserror (@pErrMessage, 11, 1);return;
	end
	-- Check @pYearMth
	IF (len(@pEffYearMth) <> 6) begin
		set @pRtn = 1
		set @pErrMessage = '@pYearMth Not Valid'
		raiserror (@pErrMessage, 11, 1);return;
	end
	----
	Set @sSysUserCodeIn = '1000000000';
	Set @sCurDateTime = GETDATE();
	Set @sPrvYearMth = Convert(varchar(6),DATEADD(month, -1, CONVERT(dateTime, Left(@pEffYearMth,4)+'/'+Right(@pEffYearMth,2)+'/01')), 112)
	Set @sAgentCodeIn01 = ''; Set @sAgentCodeIn02 =''; Set @sAgentCodeIn03 =''; Set @sAgentCodeIn04 ='';
	Set @sAgentCodeIn05 = ''; Set @sAgentCodeIn06 =''; Set @sAgentCodeIn07 ='';
	Set @sAgentCodeIn08 = ''; Set @sAgentCodeIn09 =''; Set @sAgentCodeIn10 ='';
	Set @sAgentLevel01 = null; Set @sAgentLevel02 = null; Set @sAgentLevel03 = null; Set @sAgentLevel04 = null;
	Set @sAgentLevel05 = null; Set @sAgentLevel06 = null; Set @sAgentLevel07 = null;
	Set @sAgentLevel08 = null; Set @sAgentLevel09 = null; Set @sAgentLevel10 = null;
	-- SET @sAgentCodeNew = @pAgentCode  /* no Agent New code because it need to send mail to suncity related account so change code using the program */

	----------------------------------------------------------------------------------------
	--- Checking
	IF (@sCurIsAgentType ='Y') begin
		-- IF not the new Effect Year Month
		Declare @sCount int, @sDupCount int
		Select @sCount=COUNT(*) From dbo.mAgentLevel Where wAgentCodeIn = @sCurAgentCodeIn And wExpireYearMth >= @pEffYearMth
		IF (@sCount > 0)
		BEGIN
			set @pRtn = 1
			set @pErrMessage = 'Have Expire Period >= Effect Period'
			raiserror (@pErrMessage, 11, 1);return;
		END	
		-- Check duplicate Agent Code
		IF @pAgentCode <> @sAgentCodeNew begin
			Select @sDupCount = Count(*) From dbo.mAgent 
				Where (wAgentCode = @sAgentCodeNew_Src or wAgentCode_Old = @sAgentCodeNew_Src or wAgentCode_Src = @sAgentCodeNew_Src)
						And wType ='AGENT' --And wStatus='A';	
					    And wStatus <> 'T';	  --2020-03-05 防止Agent重複
			IF (@sDupCount > 0)
			BEGIN
				PRINT @sAgentCodeNew_Src;

				set @pRtn = 1
				set @pErrMessage = 'The New Agent Code Already Existed'
				raiserror (@pErrMessage, 11, 1);return;
			END	
		END

		IF EXISTS(SELECT 1 FROM dbo.mAgentCategory ac WHERE ac.wValue=@sAgentCodeNew_Old AND ac.wType = 'RESERVED_ACC_NO' AND (ac.wYearMth = '' OR ac.wYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))) BEGIN
			SELECT * 
			FROM dbo.mAgentCategory ac
			WHERE ac.wValue=@sAgentCodeNew_Old AND ac.wType = 'RESERVED_ACC_NO' AND (ac.wYearMth = '' OR ac.wYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))
			---
			SET @pRtn = 3
			SET @pErrMessage = 'New Agent Code exsits on mAgentCategory.wType = ''RESERVED_ACC_NO''';
			RAISERROR (@pErrMessage, 11, 1)
		END
		/*
		-- Check have same group no format
		if ((isnull(@sCurGroupNo, '') ='' And isnull(@sUpperGroupNo, '') !='') Or (isnull(@sCurGroupNo, '') !='' And isnull(@sUpperGroupNo, '') ='')) begin
			set @pRtn = 2
			set @pErrMessage = 'Only Allow to change agent with same group no setting (both have group or both have no group)'
			raiserror (@pErrMessage, 11, 1);return;
		end
		*/
		-- Check the new agentcode's agentlevel must <= 10 (eSettleItemSet have 10 field, wAgentCodeIn09 (reserve) have not use now, exclude sharegrp)
		-- (eg. level 10 - sharelevel 1 =9 (need 9 field) *** 最盡只可開到 agentlevel 10
		if (Select @sNewAgentLevel - @sUpperShareLevel) >9 begin
			set @pRtn = 2
			set @pErrMessage = N'New Agent excess max agentlevel (不能超過 層10)'
			Select @pErrMessage
			Select @sAgentCodeNew as wAgentCodeNew, @sNewAgentLevel as wNewAgentLevel, @sUpperShareLevel as wUpperShareLevel;return		
			--raiserror (@pErrMessage, 11, 1);return;
		end
	END

	----------------------------------------------------------------------------------------	
	BEGIN TRY			
		--- mAgent
		begin TRANSACTION
        
		--- Get CompRelate For AgentExt
		SET @sIsCompRelate = ''
		SET @sAgentCodeIn_CompRelate = ''
		SET @sAgentCodeIn_CompRelate_Temp = dbo.fnGetCompRelateAgentCodeIn(@sCurCompNo, @sUpperShareGrp)
		SET @sIsCompRelate = ISNULL((CASE WHEN @sAgentCodeIn_CompRelate_Temp = '' THEN 'N' ELSE 'Y' END), 'N')
		SET @sAgentCodeIn_CompRelate = ISNULL((CASE WHEN @sAgentCodeIn_CompRelate_Temp = '' THEN dbo.fnGetCompRelateAgentCodeIn(0, @sUpperShareGrp) ELSE @sAgentCodeIn_CompRelate_Temp END), '')
		/*
		IF @sNewAgentLevel = 3 BEGIN
			SET @sIsCompRelate = ISNULL((CASE WHEN @sAgentCodeIn_CompRelate_Temp = '' THEN 'N' ELSE 'Y' END), 'N')
			SET @sAgentCodeIn_CompRelate = ISNULL((CASE WHEN @sAgentCodeIn_CompRelate_Temp = '' THEN dbo.fnGetCompRelateAgentCodeIn(0, @sUpperShareGrp) ELSE @sAgentCodeIn_CompRelate_Temp END), '')
		END
		ELSE IF @sNewAgentLevel > 3 BEGIN
			SET @sIsCompRelate = ISNULL(@sUpperIsCompRelate, 'N')
			SET @sAgentCodeIn_CompRelate = ISNULL(@sUpperAgentCodeIn_CompRelate, '')
		END
		*/  

		--- Change Name And Upper line 
		Insert into #sAgentLst 
			Select @sCurAgentCodeIn, @sCurAgentCode, @sCurGroupNo, @sCurAgentNo, 
				   @sUpperShareGrp, @sAgentCodeNew, @sAgentCodeNew_Src, @sAgentCodeNew_Display, @sAgentCodeNew_Old,
				   @sUpperGroupNo, @sNewAgentNo, @sNewAgentLevel, @sUpperShareLevel,
				   @sChgToUpperCodeIn, @sAllLevelAgentCodeIn, @sCurIsShareGrp, @sIsCompRelate, @sAgentCodeIn_CompRelate

		--- Update Agent Master		
		IF @pPreview = 'Y'
		BEGIN
			/*
			Select e.wCurAgentCode, e.wNewAgentCode, e.wNewGroupNo, e.wNewAgentNo, e.wNewAgentCode_Src, e.wNewAgentCode_Display, e.wNewAgentCode_Old, 
					e.wNewShareGrp, e.wNewAgentLevel, e.wNewShareLevel, e.wUpperAgentCodeIn, e.wAllLevelAgentCodeIn, e.wIsShareGrp, e.wIsCompRelate, e.wAgentCodeIn_CompRelate
					From dbo.mAgent m Left Join #sAgentLst e on e.wCurAgentCodeIn = m.wAgentCodeIn 
					Where e.wRowID is not null --And m.wType = 'AGENT'
			*/

			Select m.wGroupNo, m.wAgentNo, m.wShareGrp, m.wAgentLevel, m.wShareLevel, m.wAgentCode, m.wAgentCode_Src, m.wAgentCode_Display, m.wAgentCode_Old, 
					m.wUpLvlAgentCodeIn, m.wAllLevelAgentCodeIn, m.wIsShareGrp, m.wLineGrp, m.wViewGrp, m.wGroupID, wUpdBy
				From dbo.mAgent m Left Join #sAgentLst e on e.wCurAgentCodeIn = m.wAgentCodeIn 
				Where e.wRowID is not null And (@sCurIsAgentType = 'N' or (@sCurIsAgentType = 'Y' And m.wType = 'AGENT'))
			union all
			Select e.wNewGroupNo, e.wNewAgentNo, e.wNewShareGrp, e.wNewAgentLevel, e.wNewShareLevel, e.wNewAgentCode, e.wNewAgentCode_Src, e.wNewAgentCode_Display, e.wNewAgentCode_Old,
					e.wUpperAgentCodeIn, e.wAllLevelAgentCodeIn, e.wIsShareGrp, @sUpperLineGrp, @sUpperViewGrp, @sUpperGroupID, @sSysUserCodeIn
				From dbo.mAgent m Left Join #sAgentLst e on e.wCurAgentCodeIn = m.wAgentCodeIn
				Where e.wRowID is not null And (@sCurIsAgentType = 'N' or (@sCurIsAgentType = 'Y' And m.wType = 'AGENT'))
		END
		ELSE
		BEGIN
			/*
				Need to update wGroupNo, wAgentNo, wShareGrp, wAgentLevel, wShareLevel, wAgentCode, wAgentCode_Src, wAgentCode_Display, wAgentCode_Old
				wUpLvlAgentCodeIn, wAllLevelAgentCodeIn, wIsShareGrp, wLineGrp
			*/

			/* --- AgentCode should not be reused --- */
			DECLARE @vXMLAgentCategory XML
			SET @vXMLAgentCategory = (
				SELECT
					DISTINCT
					wType = 'RESERVED_ACC_NO',
					wValue = m.wAgentCode_Old,
					wYearMth = '',
					wUpdBy = 1000000000,
					wRemark = CONCAT(N'轉線 SP, 新戶號: ', e.wNewAgentCode_Old)
				FROM
					dbo.mAgent m 
				LEFT JOIN
					#sAgentLst e ON e.wCurAgentCodeIn = m.wAgentCodeIn 
				Where 
					e.wRowID is not null 
				AND
					(@sCurIsAgentType = 'N' OR (@sCurIsAgentType = 'Y' AND m.wType = 'AGENT'))
				AND
					m.wAgentCode <> e.wNewAgentCode
				FOR XML RAW('Record'), ROOT('DataSet') 
			)

			IF @vXMLAgentCategory IS NOT NULL
				EXEC [spa].[SetAgentCategory] @vXMLAgentCategory, 'I', 10, '', 0, '', 0;
			/* --- END AgentCode should not be reused --- */

			Update m set 
					m.wGroupNo = e.wNewGroupNo,
					m.wAgentNo = e.wNewAgentNo,
					m.wShareGrp = e.wNewShareGrp,
					m.wAgentLevel = e.wNewAgentLevel,
					m.wShareLevel = e.wNewShareLevel,
					m.wAgentCode = e.wNewAgentCode,
					m.wAgentCode_Src = e.wNewAgentCode_Src,
					m.wAgentCode_Display = e.wNewAgentCode_Display,
					m.wAgentCode_Old = e.wNewAgentCode_Old,
					m.wUpLvlAgentCodeIn = e.wUpperAgentCodeIn, 
					m.wAllLevelAgentCodeIn = e.wAllLevelAgentCodeIn, 
					m.wIsShareGrp = e.wIsShareGrp, 
					m.wLineGrp= @sUpperLineGrp,
					m.wViewGrp= @sUpperViewGrp,
					m.wGroupID = @sUpperGroupID,
					m.wUpdBy = @sSysUserCodeIn, m.wUpdDt = GETDATE()
				From dbo.mAgent m 
				Left Join #sAgentLst e on e.wCurAgentCodeIn = m.wAgentCodeIn 
				Where e.wRowID is not null And (@sCurIsAgentType = 'N' or (@sCurIsAgentType = 'Y' And m.wType = 'AGENT'))
				
			UPDATE ae SET 
					ae.wIsCompRelate = e.wIsCompRelate,
					ae.wAgentCodeIn_CompRelate = e.wAgentCodeIn_CompRelate
				FROM dbo.mAgentExt ae 
				INNER JOIN #sAgentLst e on e.wCurAgentCodeIn = ae.wAgentCodeIn 	
				--INNER JOIN mAgent a ON a.wAgentCodeIn = e.wCurAgentCodeIn AND a.wType ='AGENT'
					
--SELECT @sUpperLineGrp, * FROM #sAgentLst e Where e.wRowID is not null And (@sCurIsAgentType = 'N' or (@sCurIsAgentType = 'Y'))

			---- Update Auth
			IF (@sCurIsAgentType = 'Y') BEGIN
				Update m set 
					m.wGroupNo = e.wNewGroupNo,
					m.wShareGrp = e.wNewShareGrp,
					m.wAgentLevel = e.wNewAgentLevel,
					m.wShareLevel = e.wNewShareLevel,
					m.wAgentCode = e.wNewAgentCode,
					m.wAgentCode_Src = e.wNewAgentCode_Src,
					m.wAgentCode_Display = e.wNewAgentCode_Display,
					m.wAgentCode_Old = e.wNewAgentCode_Old,
					m.wAllLevelAgentCodeIn = e.wAllLevelAgentCodeIn + m.wAgentCodeIn +'|', 
					m.wLineGrp= @sUpperLineGrp,
					m.wViewGrp= @sUpperViewGrp,
					m.wGroupID= @sUpperGroupID,
					m.wUpdBy = @sSysUserCodeIn, m.wUpdDt = GETDATE()
				From dbo.mAgent m Left Join #sAgentLst e on e.wCurAgentCodeIn = m.wUpLvlAgentCodeIn 
				Where e.wRowID is not null And m.wType != 'AGENT'
				
				UPDATE ae SET 
					ae.wIsCompRelate = '',
					ae.wAgentCodeIn_CompRelate = ''
				FROM #sAgentLst e 
				INNER JOIN dbo.mAgent a on a.wUpLvlAgentCodeIn = e.wCurAgentCodeIn AND a.wType != 'AGENT'
				INNER JOIN dbo.mAgentExt ae on ae.wAgentCodeIn = a.wAgentCodeIn
			END

			-- sync to other line group
			DECLARE @vXML XML;
			DECLARE @dSyncUrl	AS nvarchar(3000);
			DECLARE @compNo int, @rowId bigint, @lineGrp nvarchar(10)
			DECLARE sync_cursor CURSOR FOR
				SELECT a.wCompNo,a.RowID,a.wLineGrp FROM #sAgentLst s
				inner join dbo.mAgent a on s.wCurAgentCodeIn = a.wAgentCodeIn 
			OPEN sync_cursor;
			FETCH NEXT FROM sync_cursor INTO @compNo, @rowId, @lineGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN	
			SET @dSyncUrl = NULL;

			SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @lineGrp;
				IF @dSyncUrl IS NOT NULL
				BEGIN
					SELECT @vXML=
						(SELECT @compNo		AS pCompMainNo,
								'mAgent'		AS pTableName,
								@rowId		AS pRowId,
								'U'	AS pActionType,
								@lineGrp  AS pAgentLineGrp,
								'AGENTONLY'		AS pSyncType,
								0				AS pIsPostNow
						FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC spa.SetQueProcs 'SYOTHGRP', @vXML,@pRtn OUTPUT, @pErrMessage OUTPUT
				END
			FETCH NEXT FROM sync_cursor INTO @compNo, @rowId, @lineGrp
			END
			CLOSE sync_cursor;
			DEALLOCATE sync_cursor;	
			-- end sync to other line group
		END
		--------------------------------------------------------------------------------------------
		--- mAgentLevel, eSettleItemSetLevel
		IF @pPreview = 'N'
		BEGIN
			Update dbo.mAgentLevel Set wExpireYearMth=@sPrvYearMth Where wAgentCodeIn = @sCurAgentCodeIn 
					And wEffectYearMth<@pEffYearMth	And wExpireYearMth = ''
			Delete dbo.mAgentLevel Where wAgentCodeIn = @sCurAgentCodeIn 
					And wEffectYearMth=@pEffYearMth	And wExpireYearMth = ''	
			--
			IF (@pUpdSettleItemSet ='Y' And @sCurIsAgentType='Y')
			BEGIN
				--Select @sAgentCodeIn01 = wAgentCodeIn01, @sAgentCodeIn02 = wAgentCodeIn02,
				--	   @sAgentCodeIn03 = wAgentCodeIn03, @sAgentCodeIn04 = wAgentCodeIn04,
				--	   @sAgentCodeIn05 = wAgentCodeIn05, @sAgentCodeIn06 = wAgentCodeIn06,
				--	   @sAgentCodeIn07 = wAgentCodeIn07	FROM eSettleItemSet 
				--	Where wAgentCodeIn = @sCurAgentCodeIn And wEffectYearMth<=@pEffYearMth And wExpireYearMth = ''
				---
				Update dbo.eSettleItemSetLevel Set wExpireYearMth=@sPrvYearMth Where wAgentCodeIn = @sCurAgentCodeIn 
						And wEffectYearMth<@pEffYearMth	And wExpireYearMth = ''
				Delete dbo.eSettleItemSetLevel Where wAgentCodeIn = @sCurAgentCodeIn 
						And wEffectYearMth=@pEffYearMth	And wExpireYearMth = ''	
			END
		END	
		---
		SELECT @sStartAgentLevel = 1, @sCheckAgentLevel = 1;
		SELECT @sLevelMax=COUNT(v.item) FROM dbo.fnSplit(@sAllLevelAgentCodeIn,'|') v
			inner join dbo.mAgent m on m.wAgentCodeIn = v.item 
			Where v.item !='' and m.wIsShareGrp != 'Y'
		-- Generate AgentLevel, SettleItemSetLevel
		DECLARE rec_cursor CURSOR FOR
			SELECT v.item, m.wIsShareGrp, m.wShareLevel FROM dbo.fnSplit(@sAllLevelAgentCodeIn,'|') v
				inner join dbo.mAgent m on m.wAgentCodeIn = v.item 
				Where v.item !=''
				ORDER BY m.wAgentLevel
		OPEN rec_cursor;
		FETCH NEXT FROM rec_cursor INTO @sLvlAgentCodeIn, @sLvlIsShareGrp, @sLvlShareLevel;
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			IF(@sLvlIsShareGrp != 'Y') begin
				IF (@sCheckAgentLevel = 1) begin
					SET @sAgentCodeIn01 = @sLvlAgentCodeIn;
					SET @sAgentLevel01 = @sStartAgentLevel;
				end
				IF (@sCheckAgentLevel = 2) begin
					SET @sAgentCodeIn02 = @sLvlAgentCodeIn;
					SET @sAgentLevel02 = @sStartAgentLevel;
				end
				IF (@sCheckAgentLevel = 3) BEGIN
					if (@sLvlShareLevel = @sPrvLvlShareLevel) begin -- Same sharelevel
						SET @sAgentCodeIn03 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN '' ELSE @sLvlAgentCodeIn END);
						SET @sAgentLevel03 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN null ELSE @sStartAgentLevel END);
						SET @sAgentCodeIn10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sLvlAgentCodeIn ELSE '' END);
						SET @sAgentLevel10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sStartAgentLevel ELSE null END);
					end
					else begin
						SET @sAgentCodeIn03 = @sLvlAgentCodeIn;
						SET @sAgentLevel03 = @sStartAgentLevel;
					end				
				END			
				IF (@sCheckAgentLevel = 4) 
				BEGIN
					SET @sAgentCodeIn04 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN '' ELSE @sLvlAgentCodeIn END);
					SET @sAgentLevel04 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN null ELSE @sStartAgentLevel END);
					SET @sAgentCodeIn10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sLvlAgentCodeIn ELSE '' END);
					SET @sAgentLevel10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sStartAgentLevel ELSE null END);
				END
				IF (@sCheckAgentLevel = 5) 
				BEGIN
					SET @sAgentCodeIn05 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN '' ELSE @sLvlAgentCodeIn END);
					SET @sAgentLevel05 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN null ELSE @sStartAgentLevel END);
					SET @sAgentCodeIn10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sLvlAgentCodeIn ELSE '' END);
					SET @sAgentLevel10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sStartAgentLevel ELSE null END);
				END
				IF (@sCheckAgentLevel = 6) 
				BEGIN
					SET @sAgentCodeIn06 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN '' ELSE @sLvlAgentCodeIn END);
					SET @sAgentLevel06 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN null ELSE @sStartAgentLevel END);
					SET @sAgentCodeIn10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sLvlAgentCodeIn ELSE '' END);
					SET @sAgentLevel10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sStartAgentLevel ELSE null END);
				END
				IF (@sCheckAgentLevel = 7) 
				BEGIN
					SET @sAgentCodeIn07 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN '' ELSE @sLvlAgentCodeIn END);
					SET @sAgentLevel07 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN null ELSE @sStartAgentLevel END);
					SET @sAgentCodeIn10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sLvlAgentCodeIn ELSE '' END);
					SET @sAgentLevel10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sStartAgentLevel ELSE null END);
				END
				IF (@sCheckAgentLevel = 8) 
				BEGIN
					SET @sAgentCodeIn08 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN '' ELSE @sLvlAgentCodeIn END);
					SET @sAgentLevel08 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN null ELSE @sStartAgentLevel END);
					SET @sAgentCodeIn10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sLvlAgentCodeIn ELSE '' END);
					SET @sAgentLevel10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sStartAgentLevel ELSE null END);
				END
				IF (@sCheckAgentLevel = 9) 
				BEGIN
					SET @sAgentCodeIn09 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN '' ELSE @sLvlAgentCodeIn END);
					SET @sAgentLevel09 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN null ELSE @sStartAgentLevel END);
					SET @sAgentCodeIn10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sLvlAgentCodeIn ELSE '' END);
					SET @sAgentLevel10 = (CASE WHEN @sCheckAgentLevel = @sLevelMax	THEN @sStartAgentLevel ELSE null END);
				END
				IF (@sCheckAgentLevel = 10) 
				BEGIN
					SET @sAgentCodeIn10 = @sLvlAgentCodeIn;
					SET @sAgentLevel10 = @sStartAgentLevel;
				END
				SET @sPrvLvlShareLevel = @sLvlShareLevel;
				SET @sCheckAgentLevel += 1;
			end
			--		
			IF (@pPreview = 'N')
			BEGIN
				EXEC dbo.spaGetRowID '10', 'mAgentLevel', 0, @rtn = @sRID output;
				Insert into dbo.mAgentLevel (RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, 
							wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel) 
					Select @sRID, @sCurAgentCodeIn, @sLvlAgentCodeIn, @sStartAgentLevel, 'AGENT', 
							@pEffYearMth, '', @sLvlIsShareGrp, @sLvlShareLevel
				--
				IF (@pUpdSettleItemSet ='Y' And @sCurIsAgentType='Y')
				BEGIN
					EXEC dbo.spaGetRowID '10', 'eSettleItemSetLevel', 0, @rtn = @sRID output;
					Insert into dbo.eSettleItemSetLevel (RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, 
							wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel)  
						Select @sRID, @sCurAgentCodeIn, @sLvlAgentCodeIn, @sStartAgentLevel , 'AGENT', 
							@pEffYearMth, '', @sLvlIsShareGrp, @sLvlShareLevel						
				END
			END
			--Select @sRID, @sCurAgentCodeIn, @sLvlAgentCodeIn, @sStartAgentLevel, 'AGENT', @pEffYearMth, '', @sLvlIsShareGrp, @sLvlShareLevel
			SET @sStartAgentLevel += 1;		
			FETCH NEXT FROM rec_cursor INTO @sLvlAgentCodeIn, @sLvlIsShareGrp, @sLvlShareLevel;
		END;
		CLOSE rec_cursor;
		DEALLOCATE rec_cursor;		
		
		--------
		-- Add INTRO2 to eSettleItemSetLevel if @sAgentCodeIn_CompRelate is not empty 
		IF (@pPreview = 'N')
		BEGIN
			--
			IF (@pUpdSettleItemSet ='Y' And @sCurIsAgentType='Y') And @sAgentCodeIn_CompRelate <> ''
			BEGIN
				EXEC dbo.spaGetRowID '10', 'eSettleItemSetLevel', 0, @rtn = @sRID output;
				Insert into dbo.eSettleItemSetLevel (RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, 
						wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel)  
					Select @sRID, @sCurAgentCodeIn, @sAgentCodeIn_CompRelate, 99 AS wAgentLevel , 'INTRO2', 
						@pEffYearMth, '', @sLvlIsShareGrp, @sLvlShareLevel		
			END
		END			
		--------------------------------------------------------------------------------------------	
		IF (@pUpdSettleItemSet ='N') begin
			goto EXITCHG;
		end
		IF (@sCurIsAgentType ='N') begin
			goto EXITCHG;
		END

		--- eSettleItemSet
		Declare @sSetRID bigint, @sEffectYearMth varchar(6), @sNewSetRID bigint		--
		DECLARE set_cursor CURSOR FOR
			WITH cteAllSettleItemSet AS (
				SELECT RowID, wEffectYearMth, wAgentCodeIn, wExpireYearMth, wCompNo FROM dbo.eSettleItemSet AS esis
				--UNION ALL
				--SELECT RowID, wEffectYearMth, wAgentCodeIn, wExpireYearMth, wCompNo FROM arch.vwSettleItemSet AS vsis
			)
			SELECT RowID, wEffectYearMth FROM cteAllSettleItemSet Where wAgentCodeIn = @sCurAgentCodeIn 
					 And wEffectYearMth<=@pEffYearMth And wExpireYearMth = '' Order by wCompNo
		OPEN set_cursor;
		FETCH NEXT FROM set_cursor INTO @sSetRID, @sEffectYearMth;
		WHILE @@FETCH_STATUS = 0
		BEGIN
			-- Copy a New Record for New Setting if @pEffYearMth > Previous Effect YearMth
			SET @sNewSetRID = @sSetRID;
			IF (@sEffectYearMth < @pEffYearMth)
			BEGIN
				IF (@pPreview ='Y')
				BEGIN
					GOTO NEXT1
					--Select 'Expired:'+@sPrvYearMth, * from eSettleItemSet Where RowID = @sSetRID; 
				END
				ELSE
				BEGIN
					-- Set Previous Setting to Expire
					Update dbo.eSettleItemSet Set wExpireYearMth = @sPrvYearMth Where RowID = @sSetRID;
					-- Create New For New Period Setting
					--EXEC dbo.spaGetRowID '10', 'eSettleItemSet', 0, @rtn = @sNewSetRID output;
					EXEC spa.GetRowID '10', 'eSettleItemSet', @sNewSetRID output;
					Insert into dbo.eSettleItemSet
						(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wCurrCode,wFxRate,wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, 
						 wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,  
						 wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, 
						 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,    
						 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
						 wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10,   
						 wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
						 wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04,
						 wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wPlayType, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
					Select @sNewSetRID, @sNewSetRID, s.wCompNo, ISNULL(msp.wPeriodCodeIn, (CAST(s.wCompNo as varchar(2))+'_'+@pEffYearMth+'_00')), s.wCurrCode,s.wFxRate, s.wChipCode, s.wSettleType, s.wType, s.wAgentCodeIn, s.wCompCodeIn, 
						s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10, 
						'' as wIntroducerCodeIn01, '' as wIntroducerCodeIn02, s.wRollTypeCode, 
						-- CommRate, DrinkRate -----------------------
						s.wCompCommRate, s.wCommRate01, s.wCommRate02, s.wCommRate03, s.wCommRate04, s.wCommRate05, s.wCommRate06, s.wCommRate07, s.wCommRate08, s.wCommRate09, s.wCommRate10,
						0 as wIntroCommRate01, 0 as wIntroCommRate02, 
						s.wCompDrinkRate, s.wDrinkRate01, s.wDrinkRate02, s.wDrinkRate03, s.wDrinkRate04, s.wDrinkRate05, s.wDrinkRate06, s.wDrinkRate07, s.wDrinkRate08, s.wDrinkRate09, s.wDrinkRate10,
						0 as wIntroDrinkRate01,0 as wIntroDrinkRate02, 
						-----------------------------------
						'O', @sSysUserCodeIn, @sCurDateTime, s.wDrinkToCashRate, s.wDrinkPeriod, s.wDrinkStatus, s.wUpdBy_Drink, s.wUpdDt_Drink, 
						@pEffYearMth, '', s.wDrinkToCashRate_Share, s.wLineGrp, 
						@sAgentLevel01, @sAgentLevel02, @sAgentLevel03, @sAgentLevel04, @sAgentLevel05, @sAgentLevel06, @sAgentLevel07, @sAgentLevel08, @sAgentLevel09, @sAgentLevel10, s.wPlayType, s.wCageCodeIn,
						'' AS  wRewardsCodeIn01,0 AS wRewardsCommRate01,0 AS wRewardsDrinkRate01
						From dbo.eSettleItemSet s
						LEFT JOIN dbo.mSettlePeriod msp
							ON msp.wCompNo = s.wCompNo
							AND msp.wCageCodeIn = s.wCageCodeIn
							AND msp.wYear + msp.wMonth = @pEffYearMth
						WHERE s.RowID = @sSetRID

				END
				NEXT1:
			END

			-- Apply New Setting to New Period Record
			IF (@pPreview = 'N')
			BEGIN
				Update dbo.eSettleItemSet Set 
						wAgentCodeIn01=@sAgentCodeIn01, wAgentCodeIn02=@sAgentCodeIn02,
						wAgentCodeIn03=@sAgentCodeIn03, wAgentCodeIn04=@sAgentCodeIn04,
						wAgentCodeIn05=@sAgentCodeIn05, wAgentCodeIn06=@sAgentCodeIn06,
						wAgentCodeIn07=@sAgentCodeIn07, wAgentCodeIn08=@sAgentCodeIn08, 
						wAgentCodeIn09=@sAgentCodeIn09, wAgentCodeIn10=@sAgentCodeIn10, 
						wAgentLevel01=@sAgentLevel01, wAgentLevel02=@sAgentLevel02, wAgentLevel03=@sAgentLevel03,
						wAgentLevel04=@sAgentLevel04, wAgentLevel05=@sAgentLevel05, wAgentLevel06=@sAgentLevel06,
						wAgentLevel07=@sAgentLevel07, wAgentLevel08=@sAgentLevel08, wAgentLevel09=@sAgentLevel09,
						wAgentLevel10=@sAgentLevel10,
						wIntroducerCodeIn01 ='', wIntroducerCodeIn02 = (CASE WHEN @sAgentCodeIn_CompRelate != '' THEN @sAgentCodeIn_CompRelate ELSE '' END),
						wRewardsCodeIn01 = '',
						-- CommRate -----------------------
						wCommRate02=(CASE WHEN @sAgentLevel02 is null THEN 0 ELSE wCommRate02 +
										(CASE WHEN @sAgentLevel03 is null THEN wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) + 
										(CASE WHEN @sAgentLevel10 is null THEN wCommRate10 ELSE 0 END) END),
						wCommRate03=(CASE WHEN @sAgentLevel03 is null THEN 0 ELSE wCommRate03 +
										(CASE WHEN @sAgentLevel04 is null THEN wCommRate04+wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 
						wCommRate04=(CASE WHEN @sAgentLevel04 is null THEN 0 ELSE wCommRate04 +
										(CASE WHEN @sAgentLevel05 is null THEN wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 		
						wCommRate05=(CASE WHEN @sAgentLevel05 is null THEN 0 ELSE wCommRate05 +
										(CASE WHEN @sAgentLevel06 is null THEN wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 
						wCommRate06=(CASE WHEN @sAgentLevel06 is null THEN 0 ELSE wCommRate06 +
										(CASE WHEN @sAgentLevel07 is null THEN wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 
						wCommRate07=(CASE WHEN @sAgentLevel07 is null THEN 0 ELSE wCommRate07 +
										(CASE WHEN @sAgentLevel08 is null THEN wCommRate08+wCommRate09 ELSE 0 END) END), 
						wCommRate08=(CASE WHEN @sAgentLevel08 is null THEN 0 ELSE wCommRate08 +
										(CASE WHEN @sAgentLevel09 is null THEN wCommRate09 ELSE 0 END) END), 
						wCommRate09=(CASE WHEN @sAgentLevel09 is null THEN 0 ELSE wCommRate09 END),
						wCommRate10=(CASE WHEN @sAgentLevel10 is null THEN 0 ELSE wCommRate10 END),
						-- DrinkRate ----------------------
						wDrinkRate02=(CASE WHEN @sAgentLevel02 is null THEN 0 ELSE wDrinkRate02 +
										(CASE WHEN @sAgentLevel03 is null THEN wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) + 
										(CASE WHEN @sAgentLevel10 is null THEN wDrinkRate10 ELSE 0 END) END),
						wDrinkRate03=(CASE WHEN @sAgentLevel03 is null THEN 0 ELSE wDrinkRate03 +
										(CASE WHEN @sAgentLevel04 is null THEN wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate04=(CASE WHEN @sAgentLevel04 is null THEN 0 ELSE wDrinkRate04 +
										(CASE WHEN @sAgentLevel05 is null THEN wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 		
						wDrinkRate05=(CASE WHEN @sAgentLevel05 is null THEN 0 ELSE wDrinkRate05 +
										(CASE WHEN @sAgentLevel06 is null THEN wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate06=(CASE WHEN @sAgentLevel06 is null THEN 0 ELSE wDrinkRate06 +
										(CASE WHEN @sAgentLevel07 is null THEN wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate07=(CASE WHEN @sAgentLevel07 is null THEN 0 ELSE wDrinkRate07 +
										(CASE WHEN @sAgentLevel08 is null THEN wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate08=(CASE WHEN @sAgentLevel08 is null THEN 0 ELSE wDrinkRate08 +
										(CASE WHEN @sAgentLevel09 is null THEN wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate09=(CASE WHEN @sAgentLevel09 is null THEN 0 ELSE wDrinkRate09 END),
						wDrinkRate10=(CASE WHEN @sAgentLevel10 is null THEN 0 ELSE wDrinkRate10 END),
						-----------------------------------
						wIntroCommRate01=0, wIntroCommRate02=0,wIntroDrinkRate01=0, wIntroDrinkRate02=0, wRewardsCommRate01=0, wRewardsDrinkRate01=0,
						wStatus ='O',
						wUpdBy = @sSysUserCodeIn, wUpdDt = @sCurDateTime
					Where RowID = @sNewSetRID
			END
			--Select 'NEW', 0, '', wCompNo, (CAST(wCompNo as nvarchar(2))+'_'+@pEffYearMth+'_00'), wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
			--		@sAgentCodeIn01, @sAgentCodeIn02, @sAgentCodeIn03, @sAgentCodeIn04, @sAgentCodeIn05, @sAgentCodeIn06, @sAgentCodeIn07, wIntroducerCodeIn01, 
			--		wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
			--		wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
			--		wIntroDrinkRate01, wIntroDrinkRate02, 'O', @sSysUserCodeIn, @sCurDateTime, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, 
			--		@pEffYearMth, '', wDrinkToCashRate_Share, wLineGrp
			--	From eSettleItemSet Where RowID = @sSetRID		
			
			FETCH NEXT FROM set_cursor INTO @sSetRID, @sEffectYearMth;
		END;
		CLOSE set_cursor;
		DEALLOCATE set_cursor;

		--- eBPlaySettleItemSet
		DECLARE set_cursor CURSOR FOR
			WITH cteAllSettleItemSet AS (
				SELECT RowID, wEffectYearMth, wAgentCodeIn, wExpireYearMth, wCompNo FROM dbo.eBPlaySettleItemSet AS esis
			)
			SELECT RowID, wEffectYearMth FROM cteAllSettleItemSet Where wAgentCodeIn = @sCurAgentCodeIn 
					 And wEffectYearMth<=@pEffYearMth And wExpireYearMth = '' Order by wCompNo
		OPEN set_cursor;
		FETCH NEXT FROM set_cursor INTO @sSetRID, @sEffectYearMth;
		WHILE @@FETCH_STATUS = 0
		BEGIN
			-- Copy a New Record for New Setting if @pEffYearMth > Previous Effect YearMth
			SET @sNewSetRID = @sSetRID;
			IF (@sEffectYearMth < @pEffYearMth)
			BEGIN
				IF (@pPreview ='Y')
				BEGIN
					GOTO NEXT2
				END
				ELSE
				BEGIN
					-- Set Previous Setting to Expire
					Update dbo.eBPlaySettleItemSet Set wExpireYearMth = @sPrvYearMth Where RowID = @sSetRID;
					-- Create New For New Period Setting
					EXEC spa.GetRowID '10', 'eBPlaySettleItemSet', @sNewSetRID output;
					Insert into dbo.eBPlaySettleItemSet
						 (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wLineGrp, wRatio, wType, wCurrCode, wChipCode, wPlayType, wCustType, wCapitalType, wStatus, 
                         wEffectYearMth, wExpireYearMth, wSettleCurrCode, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, 
                         wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
						 wCompCommRate, wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
                         wIntroCommRate01, wIntroCommRate02, 
						 wCompDrinkRate, wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
						 wIntroDrinkRate01, wIntroDrinkRate02, 
						 wDrinkToCashRate, wDrinkToCashRate_Share, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, 
						 wAgentLevel09, wAgentLevel10, wUpdBy, wUpdDt, wRemark)
					Select @sNewSetRID, s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, s.wLineGrp, s.wRatio, s.wType, s.wCurrCode, s.wChipCode, s.wPlayType, s.wCustType, s.wCapitalType, 'O',
							@pEffYearMth, '', s.wSettleCurrCode, s.wCompCodeIn, s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, s.wAgentCodeIn05, 
							s.wAgentCodeIn06, s.wAgentCodeIn07, s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10, '' as wIntroducerCodeIn01, '' as wIntroducerCodeIn02, 
							-- CommRate, DrinkRate -----------------------
							s.wCompCommRate, s.wCommRate01, s.wCommRate02, s.wCommRate03, s.wCommRate04, s.wCommRate05, s.wCommRate06, s.wCommRate07, s.wCommRate08, s.wCommRate09, s.wCommRate10,
							0 as wIntroCommRate01, 0 as wIntroCommRate02, 
							s.wCompDrinkRate, s.wDrinkRate01, s.wDrinkRate02, s.wDrinkRate03, s.wDrinkRate04, s.wDrinkRate05, s.wDrinkRate06, s.wDrinkRate07, s.wDrinkRate08, s.wDrinkRate09, s.wDrinkRate10,
							0 as wIntroDrinkRate01,0 as wIntroDrinkRate02, 
							-----------------------------------
							s.wDrinkToCashRate, s.wDrinkToCashRate_Share, @sAgentLevel01, @sAgentLevel02, @sAgentLevel03, @sAgentLevel04, @sAgentLevel05, @sAgentLevel06, @sAgentLevel07, @sAgentLevel08, 
							@sAgentLevel09, @sAgentLevel10, @sSysUserCodeIn, @sCurDateTime, s.wRemark
						FROM dbo.eBPlaySettleItemSet s
						WHERE s.RowID = @sSetRID

				END
				NEXT2:
			END
			-- Apply New Setting to New Period Record
			IF (@pPreview = 'N')
			BEGIN
				Update dbo.eBPlaySettleItemSet Set 
						wAgentCodeIn01=@sAgentCodeIn01, wAgentCodeIn02=@sAgentCodeIn02,
						wAgentCodeIn03=@sAgentCodeIn03, wAgentCodeIn04=@sAgentCodeIn04,
						wAgentCodeIn05=@sAgentCodeIn05, wAgentCodeIn06=@sAgentCodeIn06,
						wAgentCodeIn07=@sAgentCodeIn07, wAgentCodeIn08=@sAgentCodeIn08, 
						wAgentCodeIn09=@sAgentCodeIn09, wAgentCodeIn10=@sAgentCodeIn10, 
						wAgentLevel01=@sAgentLevel01, wAgentLevel02=@sAgentLevel02, wAgentLevel03=@sAgentLevel03,
						wAgentLevel04=@sAgentLevel04, wAgentLevel05=@sAgentLevel05, wAgentLevel06=@sAgentLevel06,
						wAgentLevel07=@sAgentLevel07, wAgentLevel08=@sAgentLevel08, wAgentLevel09=@sAgentLevel09,
						wAgentLevel10=@sAgentLevel10,
						wIntroducerCodeIn01 ='', wIntroducerCodeIn02 = (CASE WHEN @sAgentCodeIn_CompRelate != '' THEN @sAgentCodeIn_CompRelate ELSE '' END),						
						-- CommRate -----------------------
						wCommRate02=(CASE WHEN @sAgentLevel02 is null THEN 0 ELSE wCommRate02 +
										(CASE WHEN @sAgentLevel03 is null THEN wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) + 
										(CASE WHEN @sAgentLevel10 is null THEN wCommRate10 ELSE 0 END) END),
						wCommRate03=(CASE WHEN @sAgentLevel03 is null THEN 0 ELSE wCommRate03 +
										(CASE WHEN @sAgentLevel04 is null THEN wCommRate04+wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 
						wCommRate04=(CASE WHEN @sAgentLevel04 is null THEN 0 ELSE wCommRate04 +
										(CASE WHEN @sAgentLevel05 is null THEN wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 		
						wCommRate05=(CASE WHEN @sAgentLevel05 is null THEN 0 ELSE wCommRate05 +
										(CASE WHEN @sAgentLevel06 is null THEN wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 
						wCommRate06=(CASE WHEN @sAgentLevel06 is null THEN 0 ELSE wCommRate06 +
										(CASE WHEN @sAgentLevel07 is null THEN wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 
						wCommRate07=(CASE WHEN @sAgentLevel07 is null THEN 0 ELSE wCommRate07 +
										(CASE WHEN @sAgentLevel08 is null THEN wCommRate08+wCommRate09 ELSE 0 END) END), 
						wCommRate08=(CASE WHEN @sAgentLevel08 is null THEN 0 ELSE wCommRate08 +
										(CASE WHEN @sAgentLevel09 is null THEN wCommRate09 ELSE 0 END) END), 
						wCommRate09=(CASE WHEN @sAgentLevel09 is null THEN 0 ELSE wCommRate09 END),
						wCommRate10=(CASE WHEN @sAgentLevel10 is null THEN 0 ELSE wCommRate10 END),
						-- DrinkRate ----------------------
						wDrinkRate02=(CASE WHEN @sAgentLevel02 is null THEN 0 ELSE wDrinkRate02 +
										(CASE WHEN @sAgentLevel03 is null THEN wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) + 
										(CASE WHEN @sAgentLevel10 is null THEN wDrinkRate10 ELSE 0 END) END),
						wDrinkRate03=(CASE WHEN @sAgentLevel03 is null THEN 0 ELSE wDrinkRate03 +
										(CASE WHEN @sAgentLevel04 is null THEN wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate04=(CASE WHEN @sAgentLevel04 is null THEN 0 ELSE wDrinkRate04 +
										(CASE WHEN @sAgentLevel05 is null THEN wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 		
						wDrinkRate05=(CASE WHEN @sAgentLevel05 is null THEN 0 ELSE wDrinkRate05 +
										(CASE WHEN @sAgentLevel06 is null THEN wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate06=(CASE WHEN @sAgentLevel06 is null THEN 0 ELSE wDrinkRate06 +
										(CASE WHEN @sAgentLevel07 is null THEN wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate07=(CASE WHEN @sAgentLevel07 is null THEN 0 ELSE wDrinkRate07 +
										(CASE WHEN @sAgentLevel08 is null THEN wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate08=(CASE WHEN @sAgentLevel08 is null THEN 0 ELSE wDrinkRate08 +
										(CASE WHEN @sAgentLevel09 is null THEN wDrinkRate09 ELSE 0 END) END), 
						wDrinkRate09=(CASE WHEN @sAgentLevel09 is null THEN 0 ELSE wDrinkRate09 END),
						wDrinkRate10=(CASE WHEN @sAgentLevel10 is null THEN 0 ELSE wDrinkRate10 END),
						-----------------------------------
						wIntroCommRate01=0, wIntroCommRate02=0,wIntroDrinkRate01=0, wIntroDrinkRate02=0, 
						wStatus ='O',
						wUpdBy = @sSysUserCodeIn, wUpdDt = @sCurDateTime
					Where RowID = @sNewSetRID
			END
						
			FETCH NEXT FROM set_cursor INTO @sSetRID, @sEffectYearMth;
		END;
		CLOSE set_cursor;
		DEALLOCATE set_cursor;
		--------------------------------------------------------------------------------------------	

	EXITCHG:        
		-- UPDATE AgentLevel Staging table
        DECLARE @sAgentLevelRtnMsg VARCHAR(200)
		EXEC dbo.spaUpdLevListSummary @sCurAgentCodeIn, @sAgentLevelRtnMsg

/*
	Select 1,* from mAgent Where wAgentCodeIn=@sCurAgentCodeIn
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

		COMMIT;
		--ROLLBACK;

		--------------------
		--IF (@pPreview = 'N')
		--BEGIN
		--	BEGIN TRY
		--		DECLARE
  --  				@sRtnCode 		INT,
		--			@sErrMsg 		NVARCHAR(2000),
		--			@sNow			DATETIME2 = GETDATE(),
		--			@sContentNew	NVARCHAR(MAX)
		--		SET @sContentNew = 'pAgentCode:' + fns.ToString(@pAgentCode) + ','  + 
		--								'sAgentCodeNew:' + fns.ToString(@sAgentCodeNew)  + ',' +
		--								'pChgUpperTo: ' + fns.ToString(@pChgUpperTo) + ',' +
		--								'pEffYearMth:' + fns.ToString (@pEffYearMth)  + ',' +								
		--								'pUpdSettleItemSet:' + fns.ToString(@pUpdSettleItemSet) + ',' +
		--								'pPreview:' + fns.ToString(@pPreview) + ','  +
		--								'sGroupNoNew:' + fns.ToString(@sUpperGroupNo) + ',' + 
		--								'sAgentNoNew:' + fns.ToString(@sNewAgentNo) + ',' + 
		--								'sAgentCodeNew:' + fns.ToString(@sAgentCodeNew) + ',' + 
		--								'sAgentCodeNew_Src:' + fns.ToString(@sAgentCodeNew_Src) + ',' + 
		--								'sAgentCodeIn:' + fns.ToString(@sCurAgentCodeIn) + ',' + 
		--								'sAgentLevel:' + fns.ToString(@sNewAgentLevel) + ',' + 
		--								'sChgToUpperCodeIn:' + fns.ToString(@sChgToUpperCodeIn)
                
  --      		EXEC spa.WriteTableLog 10, N'1000000001', @sCurAgentCodeIn, @sCurAgentRid, N'spzChangeAgentLine', NULL, 
  --          		@sContentNew, 'u', 1000000000, @sNow --, @sRtnCode, @sErrMsg
		--	END TRY
		--	BEGIN CATCH
		--	END CATCH

		--	-- Process Sync Api	
		--	DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)	
		--	EXEC [spa].[SynRecToOtherParties]
		--			@pCompMainNo = 95,
		--			@pActionName = N'AGENT',
		--			@pSyncRefRowID = @sCurAgentRid,
		--			@pSyncData = NULL,
		--			@pActionType = N'U',
		--			@pErrCode = @vSync_ErrCode OUTPUT,
		--			@pErrMsg = @vSync_ErrMsg OUTPUT				
		--		--EXEC dbo.spaCreateApiLog 'AGENT', 10, @sCurAgentRid		-- Add Sync Record for UO and CRM
		--		--EXEC util.ResendBTMAgentAccountType @sAgentCodeNew		-- Resend to BTM
		--END
		--------------------
		SET @pRtn = 0;
		SET @pErrMessage = 'OK' 
		RETURN 0
	        
	END TRY
	BEGIN CATCH
		declare @error int, @message nvarchar(4000), @xstate int;
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();

		If @@trancount <> 0 rollback tran
		set @pRtn = -1
		set @pErrMessage = 'Error:' + @message
		raiserror (@pErrMessage, 11, 1)

		RETURN -1

	END CATCH 

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst

END






GO
