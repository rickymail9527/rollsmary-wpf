SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAgentTree]
(
	-- exec spqGetAgentTree '', 'AA39'
	-- exec spqGetAgentTree 'AA39', ''
	@pAgentCode AS NVARCHAR(20),
	@pFindAgentCode AS NVARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON    
	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sAgentList TABLE
    (
		wRowID int IDENTITY(1,1) NOT NULL,
		wAgentLevel int,
		wAgentCode01 nvarchar(20) default '',
		wAgentCodeIn01 varchar(14) default '',
		wAgentCName01 nvarchar(30) default '',
		wAgentLevel01 int default null,
		wAgentCode02 nvarchar(20) default '',
		wAgentCodeIn02 varchar(14) default '',
		wAgentCName02 nvarchar(30) default '',
		wAgentLevel02 int default null,
		wAgentCode03 nvarchar(20) default '',
		wAgentCodeIn03 varchar(14) default '',
		wAgentCName03 nvarchar(30) default '',
		wAgentLevel03 int default null,
		wAgentCode04 nvarchar(20) default '',
		wAgentCodeIn04 varchar(14) default '',
		wAgentCName04 nvarchar(30) default '',
		wAgentLevel04 int default null,
		wAgentCode05 nvarchar(20) default '',
		wAgentCodeIn05 varchar(14) default '',
		wAgentCName05 nvarchar(30) default '',
		wAgentLevel05 int default null,
		wAgentCode06 nvarchar(20) default '',
		wAgentCodeIn06 varchar(14) default '',
		wAgentCName06 nvarchar(30) default '',
		wAgentLevel06 int default null,
		wAgentCode07 nvarchar(20) default '',
		wAgentCodeIn07 varchar(14) default '',
		wAgentCName07 nvarchar(30) default '',
		wAgentLevel07 int default null,		
		wAgentCode08 nvarchar(20) default '',
		wAgentCodeIn08 varchar(14) default '',
		wAgentCName08 nvarchar(30) default '',
		wAgentLevel08 int default null
    );
    --------------------------------------------------------------------------------------------------------------------------------    
	Declare @sErrMessage nvarchar(max)
    Declare @sAgentCode01 nvarchar(20), @sAgentCodeIn01 varchar(14), @sAgentCName01 nvarchar(30), @sUpLvlAgentCodeIn01 varchar(14), @sAgentLevel01 int
    Declare @sAgentCode02 nvarchar(20), @sAgentCodeIn02 varchar(14), @sAgentCName02 nvarchar(30), @sUpLvlAgentCodeIn02 varchar(14), @sAgentLevel02 int
    Declare @sAgentCode03 nvarchar(20), @sAgentCodeIn03 varchar(14), @sAgentCName03 nvarchar(30), @sUpLvlAgentCodeIn03 varchar(14), @sAgentLevel03 int
    Declare @sAgentCode04 nvarchar(20), @sAgentCodeIn04 varchar(14), @sAgentCName04 nvarchar(30), @sUpLvlAgentCodeIn04 varchar(14), @sAgentLevel04 int
    Declare @sAgentCode05 nvarchar(20), @sAgentCodeIn05 varchar(14), @sAgentCName05 nvarchar(30), @sUpLvlAgentCodeIn05 varchar(14), @sAgentLevel05 int
    Declare @sAgentCode06 nvarchar(20), @sAgentCodeIn06 varchar(14), @sAgentCName06 nvarchar(30), @sUpLvlAgentCodeIn06 varchar(14), @sAgentLevel06 int
    Declare @sAgentCode07 nvarchar(20), @sAgentCodeIn07 varchar(14), @sAgentCName07 nvarchar(30), @sUpLvlAgentCodeIn07 varchar(14), @sAgentLevel07 int
    Declare @sAgentCode08 nvarchar(20), @sAgentCodeIn08 varchar(14), @sAgentCName08 nvarchar(30), @sUpLvlAgentCodeIn08 varchar(14), @sAgentLevel08 int
	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sStartAgentLevel int, @sFindAgentLevel int, @sTempAgentLevel int, @sAgentCount int
	SET @sStartAgentLevel = 1;
	SET @sFindAgentLevel = null;
	IF @pAgentCode != ''
	BEGIN
		Select @sStartAgentLevel = max(wAgentLevel), @sAgentCount = count(*) From mAgent 
			Where (wAgentCode = @pAgentCode Or wAgentCode_Src = @pAgentCode Or wAgentCode_Old = @pAgentCode)
			And wType ='AGENT' And wStatus='A'
	END
	IF @sAgentCount >1 BEGIN
		set @sErrMessage = 'Current Period Not Found'
		raiserror (@sErrMessage, 11, 1)
	END
	
	IF @pFindAgentCode != ''
	BEGIN
		--------------------------------------------------------------------------------------------------------------------------------		
		Select @sAgentCode01 = wAgentCode, @sAgentCodeIn01 = wAgentCodeIn, @sAgentCName01 = wCName, @sUpLvlAgentCodeIn01 = wUpLvlAgentCodeIn, @sAgentLevel01 = wAgentLevel 
				From mAgent 
				Where (wAgentCode = @pFindAgentCode Or wAgentCode_Src = @pFindAgentCode Or wAgentCode_Old = @pFindAgentCode) And wType ='AGENT' And wStatus='A' 
		Select @sAgentCode02 = wAgentCode, @sAgentCodeIn02 = wAgentCodeIn, @sAgentCName02 = wCName, @sUpLvlAgentCodeIn02 = wUpLvlAgentCodeIn, @sAgentLevel02 = wAgentLevel 
				From mAgent Where wAgentCodeIn = @sUpLvlAgentCodeIn01 And wType ='AGENT' And wStatus='A' 
		Select @sAgentCode03 = wAgentCode, @sAgentCodeIn03 = wAgentCodeIn, @sAgentCName03 = wCName, @sUpLvlAgentCodeIn03 = wUpLvlAgentCodeIn, @sAgentLevel03 = wAgentLevel 
				From mAgent Where wAgentCodeIn = @sUpLvlAgentCodeIn02 And wType ='AGENT' And wStatus='A' 
		Select @sAgentCode04 = wAgentCode, @sAgentCodeIn04 = wAgentCodeIn, @sAgentCName04 = wCName, @sUpLvlAgentCodeIn04 = wUpLvlAgentCodeIn, @sAgentLevel04 = wAgentLevel 
				From mAgent Where wAgentCodeIn = @sUpLvlAgentCodeIn03 And wType ='AGENT' And wStatus='A' 
		Select @sAgentCode05 = wAgentCode, @sAgentCodeIn05 = wAgentCodeIn, @sAgentCName05 = wCName, @sUpLvlAgentCodeIn05 = wUpLvlAgentCodeIn, @sAgentLevel05 = wAgentLevel 
				From mAgent Where wAgentCodeIn = @sUpLvlAgentCodeIn04 And wType ='AGENT' And wStatus='A' 
		Select @sAgentCode06 = wAgentCode, @sAgentCodeIn06 = wAgentCodeIn, @sAgentCName06 = wCName, @sUpLvlAgentCodeIn06 = wUpLvlAgentCodeIn, @sAgentLevel06 = wAgentLevel 
				From mAgent Where wAgentCodeIn = @sUpLvlAgentCodeIn05 And wType ='AGENT' And wStatus='A' 
		Select @sAgentCode07 = wAgentCode, @sAgentCodeIn07 = wAgentCodeIn, @sAgentCName07 = wCName, @sUpLvlAgentCodeIn07 = wUpLvlAgentCodeIn, @sAgentLevel07 = wAgentLevel 
				From mAgent Where wAgentCodeIn = @sUpLvlAgentCodeIn06 And wType ='AGENT' And wStatus='A' 
		Select @sAgentCode08 = wAgentCode, @sAgentCodeIn08 = wAgentCodeIn, @sAgentCName08 = wCName, @sUpLvlAgentCodeIn08 = wUpLvlAgentCodeIn, @sAgentLevel08 = wAgentLevel 
				From mAgent Where wAgentCodeIn = @sUpLvlAgentCodeIn07 And wType ='AGENT' And wStatus='A' 
		Insert into	@sAgentList (wAgentCode01, wAgentCodeIn01, wAgentCName01, wAgentLevel01, wAgentCode02, wAgentCodeIn02, wAgentCName02, wAgentLevel02,
				wAgentCode03, wAgentCodeIn03, wAgentCName03, wAgentLevel03, wAgentCode04, wAgentCodeIn04, wAgentCName04, wAgentLevel04,
				wAgentCode05, wAgentCodeIn05, wAgentCName05, wAgentLevel05, wAgentCode06, wAgentCodeIn06, wAgentCName06, wAgentLevel06, 
				wAgentCode07, wAgentCodeIn07, wAgentCName07, wAgentLevel07, wAgentCode08, wAgentCodeIn08, wAgentCName08, wAgentLevel08)
			Select @sAgentCode01, @sAgentCodeIn01, @sAgentCName01, @sAgentLevel01,
					@sAgentCode02, @sAgentCodeIn02, @sAgentCName02, @sAgentLevel02,
					@sAgentCode03, @sAgentCodeIn03, @sAgentCName03, @sAgentLevel03,
					@sAgentCode04, @sAgentCodeIn04, @sAgentCName04, @sAgentLevel04,
					@sAgentCode05, @sAgentCodeIn05, @sAgentCName05, @sAgentLevel05,
					@sAgentCode06, @sAgentCodeIn06, @sAgentCName06, @sAgentLevel06,
					@sAgentCode07, @sAgentCodeIn07, @sAgentCName07, @sAgentLevel07,
					@sAgentCode08, @sAgentCodeIn08, @sAgentCName08, @sAgentLevel08
		------ Show Result
		Select wAgentCode01, wAgentCode02, wAgentCode03, wAgentCode04, wAgentCode05, wAgentCode06, wAgentCode07, wAgentCode08, 
			   wAgentCodeIn01, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08
			From @sAgentList Order by wRowID					
	END
	ELSE
	BEGIN	
		DECLARE @sLv int, @sLv_AgentCode nvarchar(20), @sLv_AgentCodeIn varchar(14), @sLv_AllLevel nvarchar(200), @sLv_AgentCName nvarchar(30) 
		DECLARE @sUpLv int, @sUp_AgentCode nvarchar(20), @sUp_AgentCodeIn varchar(14), @sUp_AgentCName nvarchar(30) 
		DECLARE @sDnLv int, @sDn_AgentCode nvarchar(20), @sDn_AgentCodeIn varchar(14), @sDn_AgentCName nvarchar(30) 
		Declare @sSwitchLv int
		SET @sSwitchLv = (CASE WHEN @sStartAgentLevel > 1 THEN @sStartAgentLevel - 1 ELSE @sStartAgentLevel END)
		--SET @sSwitchLv = 0;
		--------------------------------------------------------------------------------------------------------------------------------
		DECLARE lv_cursor CURSOR FOR
			SELECT wAgentLevel, isnull(wAgentCode,''), isnull(wAgentCodeIn,''), isnull(wCName,''), wAllLevelAgentCodeIn
				From mAgent Where wAgentLevel = @sStartAgentLevel And wType ='AGENT' 
				And (@pAgentCode ='' Or wAgentCode = @pAgentCode Or wAgentCode_Src = @pAgentCode Or wAgentCode_Old = @pAgentCode) And wStatus='A'
		OPEN lv_cursor;
		FETCH NEXT FROM lv_cursor INTO @sLv, @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName, @sLv_AllLevel
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			/*
			--------------------------------------------------------------------------------------------------------			
			-- Create Upper Level
			DECLARE up_cursor CURSOR FOR
				Select wAgentLevel, wAgentCode, wAgentCodeIn, wCName from mAgent m 
					inner join (Select item  from dbo.fnSplit( Replace(@sLv_AllLevel, '|'+@sLv_AgentCodeIn+'|',''), '|')) t 
					on t.item = m.wAgentCodeIn 
					Where t.item != '' And wType='AGENT' And wStatus='A' And wAgentLevel > 0 Order by wAgentLevel
			OPEN up_cursor;
			FETCH NEXT FROM up_cursor INTO @sUpLv, @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sUpLv-@sSwitchLv = 1) Insert into @sAgentList (wAgentCode01, wAgentCodeIn01, wAgentCName01) Select @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
				IF (@sUpLv-@sSwitchLv = 2) Insert into @sAgentList (wAgentCode02, wAgentCodeIn02, wAgentCName02) Select @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
				IF (@sUpLv-@sSwitchLv = 3) Insert into @sAgentList (wAgentCode03, wAgentCodeIn03, wAgentCName03) Select @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
				IF (@sUpLv-@sSwitchLv = 4) Insert into @sAgentList (wAgentCode04, wAgentCodeIn04, wAgentCName04) Select @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
				IF (@sUpLv-@sSwitchLv = 5) Insert into @sAgentList (wAgentCode05, wAgentCodeIn05, wAgentCName05) Select @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
				IF (@sUpLv-@sSwitchLv = 6) Insert into @sAgentList (wAgentCode06, wAgentCodeIn06, wAgentCName06) Select @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
				IF (@sUpLv-@sSwitchLv = 7) Insert into @sAgentList (wAgentCode07, wAgentCodeIn07, wAgentCName07) Select @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
				IF (@sUpLv-@sSwitchLv = 8) Insert into @sAgentList (wAgentCode08, wAgentCodeIn08, wAgentCName08) Select @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
				---
				FETCH NEXT FROM up_cursor INTO @sUpLv, @sUp_AgentCode, @sUp_AgentCodeIn, @sUp_AgentCName
			END;
			CLOSE up_cursor;
			DEALLOCATE up_cursor;
			*/
			--------------------------------------------------------------------------------------------------------		
			-- Create Current Level	
			IF (@sLv-@sSwitchLv = 1) Insert into @sAgentList (wAgentCode01, wAgentCodeIn01, wAgentCName01) Select @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName
			IF (@sLv-@sSwitchLv = 2) Insert into @sAgentList (wAgentCode02, wAgentCodeIn02, wAgentCName02) Select @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName
			IF (@sLv-@sSwitchLv = 3) Insert into @sAgentList (wAgentCode03, wAgentCodeIn03, wAgentCName03) Select @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName
			IF (@sLv-@sSwitchLv = 4) Insert into @sAgentList (wAgentCode04, wAgentCodeIn04, wAgentCName04) Select @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName
			IF (@sLv-@sSwitchLv = 5) Insert into @sAgentList (wAgentCode05, wAgentCodeIn05, wAgentCName05) Select @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName
			IF (@sLv-@sSwitchLv = 6) Insert into @sAgentList (wAgentCode06, wAgentCodeIn06, wAgentCName06) Select @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName
			IF (@sLv-@sSwitchLv = 7) Insert into @sAgentList (wAgentCode07, wAgentCodeIn07, wAgentCName07) Select @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName
			IF (@sLv-@sSwitchLv = 8) Insert into @sAgentList (wAgentCode08, wAgentCodeIn08, wAgentCName08) Select @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName
			--------------------------------------------------------------------------------------------------------			
			-- Create Below Level
			DECLARE dn_cursor CURSOR FOR
				Select wAgentLevel, wAgentCode, wAgentCodeIn, wCName from mAgent m
					Where m.wType ='AGENT' And m.wAgentLevel > 0 And m.wAgentCodeIn != @sLv_AgentCodeIn 
						And m.wAllLevelAgentCodeIn like '%'+@sLv_AllLevel+'%'
					Order by wAllLevelAgentCodeIn
			OPEN dn_cursor;
			FETCH NEXT FROM dn_cursor INTO @sDnLv, @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDnLv-@sSwitchLv = 1) Insert into @sAgentList (wAgentCode01, wAgentCodeIn01, wAgentCName01) Select @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
				IF (@sDnLv-@sSwitchLv = 2) Insert into @sAgentList (wAgentCode02, wAgentCodeIn02, wAgentCName02) Select @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
				IF (@sDnLv-@sSwitchLv = 3) Insert into @sAgentList (wAgentCode03, wAgentCodeIn03, wAgentCName03) Select @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
				IF (@sDnLv-@sSwitchLv = 4) Insert into @sAgentList (wAgentCode04, wAgentCodeIn04, wAgentCName04) Select @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
				IF (@sDnLv-@sSwitchLv = 5) Insert into @sAgentList (wAgentCode05, wAgentCodeIn05, wAgentCName05) Select @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
				IF (@sDnLv-@sSwitchLv = 6) Insert into @sAgentList (wAgentCode06, wAgentCodeIn06, wAgentCName06) Select @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
				IF (@sDnLv-@sSwitchLv = 7) Insert into @sAgentList (wAgentCode07, wAgentCodeIn07, wAgentCName07) Select @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
				IF (@sDnLv-@sSwitchLv = 8) Insert into @sAgentList (wAgentCode08, wAgentCodeIn08, wAgentCName08) Select @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
				---
				FETCH NEXT FROM dn_cursor INTO @sDnLv, @sDn_AgentCode, @sDn_AgentCodeIn, @sDn_AgentCName
			END;
			CLOSE dn_cursor;
			DEALLOCATE dn_cursor;
			--------------------------------------------------------------------------------------------------------			
			FETCH NEXT FROM lv_cursor INTO @sLv, @sLv_AgentCode, @sLv_AgentCodeIn, @sLv_AgentCName, @sLv_AllLevel
		END;
		CLOSE lv_cursor;
		DEALLOCATE lv_cursor;
		--------------------------------------------------------------------------------------------------------------------------------
		------ Show Result
		Select wAgentCode01, wAgentCName01, wAgentCode02, wAgentCName02, wAgentCode03, wAgentCName03,
		   wAgentCode04, wAgentCName04, wAgentCode05, wAgentCName05, wAgentCode06, wAgentCName06,
		   wAgentCode07, wAgentCName07, wAgentCode08, wAgentCName08
		From @sAgentList Order by wRowID
	END
	--------------------------------------------------------------------------------------------------------
END



GO
GRANT EXECUTE ON  [dbo].[spqGetAgentTree] TO [ITUserSU]
GO
