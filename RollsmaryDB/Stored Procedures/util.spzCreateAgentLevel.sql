SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCreateAgentLevel]
(
	@pEffectYearMth varchar(6),
	@pRtn int output
)
AS
	SET NOCOUNT ON 
	DECLARE @sTemp TABLE
    (
		wRowID bigint IDENTITY(1,1) NOT NULL,
		wRID bigint,
        wAgentCodeIn varchar(14),
        wAgentLevel int,
        wLvlAgentCodeIn varchar(14),
        wIsShareGrp varchar(1),
        wShareLevel int,
        wType varchar(10)
	);
	-- Create up to 6 Level (now use to 4)
	----------------------------------------------------------------------------------------
	DECLARE @sLv int, @sLv_AgentCodeIn varchar(14), @sLv_AllLevel varchar(200), @sLv_IsShareGrp varchar(1), @sLv_ShareLevel int
	Declare @sLv_Intro1 nvarchar(18), @sLv_Intro2 nvarchar(18)
	Declare @sRID bigint
	----------------------------------------------------------------------------------------
	DECLARE lv_cursor CURSOR FOR
	SELECT wAgentLevel, wAgentCodeIn, Replace(wAllLevelAgentCodeIn, '|'+wAgentCodeIn+'|',''), wIsShareGrp, wShareLevel
			wIntroducerCodeIn, wIntroducerCodeIn2 
		FROM dbo.mAgent WHERE wType='AGENT' And wStatus='A' And wAgentLevel > 0
	OPEN lv_cursor;
	FETCH NEXT FROM lv_cursor INTO @sLv, @sLv_AgentCodeIn, @sLv_AllLevel, @sLv_Intro1, @sLv_Intro2, @sLv_IsShareGrp, @sLv_ShareLevel
	WHILE @@FETCH_STATUS = 0
	BEGIN	
		--- Create Upper Level
		Insert into @sTemp (wRID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wIsShareGrp, wShareLevel, wType) 			
			Select 0, @sLv_AgentCodeIn, wAgentLevel, wAgentCodeIn, wIsShareGrp, wShareLevel, 'AGENT' from mAgent m 
				inner join (Select item  from dbo.fnSplit(@sLv_AllLevel, '|')) t 
				on t.item = m.wAgentCodeIn 
				Where t.item != '' And wType='AGENT' And wStatus='A' And wAgentLevel > 0
		--- Create Current
		Insert into @sTemp (wRID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wIsShareGrp, wShareLevel, wType) 	
			Select 0, @sLv_AgentCodeIn, @sLv, @sLv_AgentCodeIn, @sLv_IsShareGrp, @sLv_ShareLevel, 'AGENT'
		Insert into @sTemp (wRID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wIsShareGrp, wShareLevel, wType) 	
			Select 0, @sLv_AgentCodeIn, 99, @sLv_Intro1, '', null, 'INTRO1'
		Insert into @sTemp (wRID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wIsShareGrp, wShareLevel, wType) 	
			Select 0, @sLv_AgentCodeIn, 99, @sLv_Intro2, '', null, 'INTRO2'
		----------------------------------------------------------------------------------------
		FETCH NEXT FROM lv_cursor INTO @sLv, @sLv_AgentCodeIn, @sLv_AllLevel, @sLv_Intro1, @sLv_Intro2, @sLv_IsShareGrp, @sLv_ShareLevel
	END;
	CLOSE lv_cursor;
	DEALLOCATE lv_cursor;
	---------------------------------------------------------------------------------------------
	Delete From @sTemp Where wLvlAgentCodeIn = '' or wLvlAgentCodeIn is null
	---------------------------------------------------------------------------------------------
	Declare @sCount int	
	Select @sCount = COUNT(*)+1 from @sTemp
	-----
	EXEC spaGetRowID '10', 'mAgentLevel', @sCount, @rtn = @sRID output;
	Update @sTemp Set wRID = wRID + @sRID;
	---------------------------------------------------------------------------------------------
	Insert into mAgentLevel (RowID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wIsShareGrp, wShareLevel, wType, wEffectYearMth, wExpireYearMth)	
			Select wRID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wIsShareGrp, wShareLevel, wType, @pEffectYearMth, '' From @sTemp





GO
