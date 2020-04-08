SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROC [util].[FixUpdateAgentLevelDateTo20191231_20191122] (
     --Fix 2019-11-22 08:03:22.8572803 更新了wLevelDate降至2019-11-30
    -- OP#35299:將 尊華會內所有層級, 不包括降落去尊華的身份(尊悅-新星 / 尊盈-太陽),期限於11月30日後降級的會員,期限延一個月至12月31日級別日期，調整至2019-12-31
    -- exec [util].[FixUpdateAgentLevelDateTo20191231_20191122] 1 --try run
	-- exec [util].[FixUpdateAgentLevelDateTo20191231_20191122] 0 -- run
    @pTestMode INT = 1   --0 commit  1 test
)
AS 
BEGIN
	CREATE TABLE #sTranV2List (
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14)
	);

	CREATE TABLE #sSynRecToOtherParties_AgentList(
	    RowNum INT IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14)
	);


	DECLARE  @sNow            DATETIME2(7) = dbo.fnUTC8Now(),
				@sActionType		VARCHAR(30) = 'NONSHARE_TO_SHARE',
				@sSpParam			VARCHAR(2000),
				@sRowID				BIGINT,
				@sAgentCodeIn		VARCHAR(14) = '',
				@sLoopAgentCount	INT = 1,
				@sLoopTotalCount	INT = 0


   BEGIN TRAN
	   SELECT IIF(@pTestMode = 0, 'Start RUN','Try run');

	   ;with cteUpdate AS (
			SELECT  wAgentCodeIn 
				FROM Rollsmary.dbo.eAgentAccountTypeTranV2 eacct 
				WHERE wUpdDt = '2019-11-21 12:27:08.0952911' 
		)
		INSERT INTO #sTranV2List(RowID, wAgentCodeIn)	
			SELECT eacct.RowID,eacct.wAgentCodeIn
				from Rollsmary.dbo.eAgentAccountTypeTranV2 eacct  
					INNER JOIN cteUpdate c on eacct.wAgentCodeIn = c.wAgentCodeIn
				where eacct.wUpdDt > '2019-11-21 12:27:08.0952911' and wLevelDate <'2019-12-31 23:59:59' and wAccountTypeFm = wAccountTypeTo
				order by wLevelDate,eacct.wAgentCodeIn,wUpdDt desc
		
		INSERT INTO #sSynRecToOtherParties_AgentList(wAgentCodeIn)
		    SELECT DISTINCT wAgentCodeIn  FROM #sTranV2List

	    SELECT N'eAgentAccountTypeTranV2即將Delete',* FROM Rollsmary.dbo.eAgentAccountTypeTranV2 WHERE RowID IN(SELECT RowID FROM #sTranV2List);
		DELETE Rollsmary.dbo.eAgentAccountTypeTranV2 WHERE RowID IN(SELECT RowID FROM #sTranV2List);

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
				



	IF @pTestMode = 0
		COMMIT;
	ELSE 
		ROLLBACK;


	 SELECT IIF(@pTestMode = 0, 'Done','End Try run');
		 IF OBJECT_ID('tempdb..#sSynRecToOtherParties_AgentList') IS NOT NULL
			DROP TABLE #sSynRecToOtherParties_AgentList;
		IF OBJECT_ID('tempdb..#sTranV2List') IS NOT NULL
			DROP TABLE #sTranV2List;
END
GO
