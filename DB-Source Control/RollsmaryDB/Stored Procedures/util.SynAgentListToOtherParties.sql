SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SynAgentListToOtherParties]
(
/*
	OP#32175, OP#34846 傳 AgentList Loop  寫入 eQueProcs, wSpName: spa.SynRecToOtherParties.
	Fix Data可以直接傳AgentList進來, 方便更新
	2019-11-22_15:40:40 新增

	DECLARE  @sNow   DATETIME2(7) = dbo.fnUTC8Now();
	exec  [util].[SynAgentListToOtherParties] '1000031731','',''
	exec  [util].[SynAgentListToOtherParties] N'[{"wAgentCodeIn":"1000010180"},{"wAgentCodeIn":"1000049328"},{"wAgentCodeIn":"1000010253"}]','',''

	SELECT * from RollsMary.dbo.eQueProcs where wSpName = 'spa.SynRecToOtherParties' and wCrtDt >= @sNow

*/
	@pAgentList NVARCHAR(max),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE  #sSynRecToOtherParties_AgentList (
		 RowNum INT IDENTITY(1,1),
		 wAgentCodeIn VARCHAR(14)
	)

	DECLARE  @sNow            DATETIME2(7) = dbo.fnUTC8Now(),
			@sActionType		VARCHAR(30) = 'NONSHARE_TO_SHARE',
			@sSpParam			VARCHAR(2000),
			@sRowID				BIGINT,
			@sAgentCodeIn		VARCHAR(14) = '',
			@sLoopAgentCount	INT = 1,
			@sLoopTotalCount	INT = 0

	--參數或以接受單個Agent或Json格式的多個Agent List
	IF ISNULL(@pAgentList,'') <> '' 
	BEGIN
		IF  @pAgentList LIKE '%{%'
		BEGIN
	   		INSERT #sSynRecToOtherParties_AgentList(wAgentCodeIn)
				SELECT wAgentCodeIn
				FROM OPENJSON(@pAgentList)
				WITH(
					wAgentCodeIn varchar(14)
				);
		END
		ELSE 
		BEGIN
		 	INSERT #sSynRecToOtherParties_AgentList(wAgentCodeIn)
				VALUES(@pAgentList);
		END
	END
	--ELSE
	--BEGIN
	--	SELECT @pErrCode = 1001;
	--	SELECT  @pErrMsg = N'要傳AgentList'
	--END
		   
	SET @sLoopAgentCount = 1
	SELECT @sLoopTotalCount = COUNT(*) FROM #sSynRecToOtherParties_AgentList

	WHILE @sLoopAgentCount <= @sLoopTotalCount 
	BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM #sSynRecToOtherParties_AgentList WHERE RowNum = @sLoopAgentCount

		SET @sSpParam = '@pCompMainNo=''' + CONVERT(VARCHAR(4), 10) + '''' +
						', @pActionName=''' + 'AGENT' + '''' +
						', @pSyncRefRowID=''' + @sAgentCodeIn + '''' +
						', @pSyncData=NULL' +
						', @pActionType=''' + 'U' + '''' +
						', @pErrCode=@pErrCode OUTPUT' +
						', @pErrMsg=@pErrMsg OUTPUT';

		EXEC spa.GetRowID 10, 'eQueProcs', @sRowID OUTPUT;

		INSERT INTO RollsMary.dbo.eQueProcs
		(   RowID ,
			wCompNo ,
			wProcsType ,
			wSpName ,
			wSpParam ,
			wStatus ,
			wCrtBy ,
			wCrtDt ,
			wUpdBy ,
			wUpdDt 
		)
		VALUES  
		(
			@sRowID ,
			10 ,
			'SYN_RECTO_OTHER_PARTIES' ,
			'spa.SynRecToOtherParties' ,
			@sSpParam ,
			'O' ,
			1000000000 ,
			@sNow ,
			1000000000 ,
			@sNow
		);

		SET @sLoopAgentCount = @sLoopAgentCount + 1
	END
				
	IF OBJECT_ID('tempdb..#sSynRecToOtherParties_AgentList') IS NOT NULL
		DROP TABLE #sSynRecToOtherParties_AgentList;


END

GO
