SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[testLevListSummary]
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @pShareDate				AS datetime	   = null,
			@pYearMth				AS nvarchar(6) = '201404',
			@pShowBaseLevel			AS nvarchar(1) = 'N',		-- Y/N (Y - show the base level wAgentLEvel=wLvlAgentLevel of mAgentLevel)
			@pBaseOnShareLevel		AS nvarchar(1) = 'N',		-- 'Y' - use Share Level (eg. use for Rolling), 'N' - Show full Level (eg. use for marker)
			@pFilterAgentCodeIn		AS varchar(18)= '',
			@pFilterLvlAgentCodeIn	AS varchar(18)= '1000010180',
			@pRequestLevel			AS int		   = 1,   -- 
			@pIsSHRMode				AS VARCHAR(1)  = 'Y',  --
			@dRowId					AS int,
			@pMsg					AS varchar(200);

	SET @pMsg = 'OK';
	DECLARE @vDiffCount int, @vRecTotalOld int, @vRecTotalNew int;

	CREATE TABLE #tmOld (
			wAgentCodeIn varchar(18),			-- Agent
			wLvlAgentCodeIn varchar(18),		-- upper agent
			wLevel int,							-- Level (1,2,3,7 [great than 4 set to 7])
			wIsShare int,						-- wAgentCodeIn is share or not
			wShareLevel int,					-- Share level of wAgentCodeIn
			wShareLevel_Grp int,				-- use to filter ShareGrp (1st,2nd) when @pBaseOnShareLevel is 'Y' (base on wAgentCodeIn + Upper_Share_level to search)
			wLvlShareLevel int,					-- upper share Level of wAgentCodeIn
			wGroupHasCapital BIT				-- does this shareGrp has capital
		);

	CREATE TABLE #tmNew (
			wAgentCodeIn varchar(18),			-- Agent
			wLvlAgentCodeIn varchar(18),		-- upper agent
			wLevel int,							-- Level (1,2,3,7 [great than 4 set to 7])
			wIsShare int,						-- wAgentCodeIn is share or not
			wShareLevel int,					-- Share level of wAgentCodeIn
			wShareLevel_Grp int,				-- use to filter ShareGrp (1st,2nd) when @pBaseOnShareLevel is 'Y' (base on wAgentCodeIn + Upper_Share_level to search)
			wLvlShareLevel int,					-- upper share Level of wAgentCodeIn
			wGroupHasCapital BIT				-- does this shareGrp has capital
		);

	DECLARE cur CURSOR 
	FOR SELECT wRowId, wShareDate, wYearMth, wShowBaseLevel, wBaseOnShareLevel, wFilterAgentCodeIn, wFilterLvlAgentCodeIn, wRequestLevel, wIsSHRMode FROM [test].[TestCase]
	OPEN cur;
	FETCH NEXT FROM cur INTO @dRowId, @pShareDate, @pYearMth, @pShowBaseLevel, @pBaseOnShareLevel, @pFilterAgentCodeIn, @pFilterLvlAgentCodeIn, @pRequestLevel, @pIsSHRMode;
	WHILE @@FETCH_STATUS = 0 
	BEGIN
		INSERT INTO #tmNew (wAgentCodeIn, wLvlAgentCodeIn, wLevel, wIsShare, wShareLevel, wLvlShareLevel, wGroupHasCapital)
		SELECT wAgentCodeIn, (CASE WHEN @pIsSHRMode = 'Y' AND @pRequestLevel = 1 AND ISNULL(wSHRGroup,'') <> '' THEN wSHRGroup ELSE wLvlAgentCodeIn END) AS wLvlAgentCodeIn
			  ,wLevel, wIsShare, wShareLevel, wLvlShareLevel,wGroupHasCapital
		   FROM eLevListSummary 
		   WHERE wEffectYearMth = @pYearMth
			-- wEffectYearMth <= @pYearMth AND (wExpireYearMth = '' OR wExpireYearMth>=@pYearMth) 
			-- 201404 = @pYearMth
			AND (@pShowBaseLevel = 'N' or (wAgentCodeIn = wLvlAgentCodeIn))  -- @pShowBaseLevel = 'Y'
			AND (@pBaseOnShareLevel = 'N' OR @pShowBaseLevel ='Y' OR (@pShowBaseLevel = 'N' AND (wLevel = 0 OR ISNULL(wShareLevel_Grp, wAgentCodeIn_Grp) IS NOT NULL OR wLvlShareLevel = 0)))  --@pBaseOnShareLevel = 'Y' 
			AND (@pFilterAgentCodeIn = '' or (wAgentCodeIn = @pFilterAgentCodeIn)) --@pFilterAgentCodeIn != '' 
			AND (@pFilterLvlAgentCodeIn ='' or (wLvlAgentCodeIn = @pFilterLvlAgentCodeIn)) --@pFilterLvlAgentCodeIn != ''
			AND (@pRequestLevel = 0 or (wLevel = @pRequestLevel)) --@pRequestLevel > 0
			AND ((@pIsSHRMode = 'Y' AND @pRequestLevel = 1 AND ISNULL(wSHRGroup, wLvlAgentCodeIn) = wAgentCodeIn_Grp) OR @pIsSHRMode <> 'Y' OR @pRequestLevel <> 1)
			--AND (@pIsSHRMode='N' or (wSHRGroup = @pFilterLvlAgentCodeIn) OR @pFilterLvlAgentCodeIn = ''
			--	OR (@pIsSHRMode='Y' AND @pRequestLevel = 1 AND ((wSHRGroup <> '') OR (wType In ('STOREC','STORE','SYS') AND wAgentCodeIn_A = @pFilterLvlAgentCodeIn))))
			;

		INSERT INTO #tmOld (wAgentCodeIn, wLvlAgentCodeIn, wLevel, wIsShare, wShareLevel, wLvlShareLevel, wGroupHasCapital )
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wLevel, wIsShare, wShareLevel, wLvlShareLevel, wGroupHasCapital 
			FROM dbo.fnGetLevelListWithFilter(@pShareDate, @pYearMth, @pShowBaseLevel, @pBaseOnShareLevel,@pFilterAgentCodeIn,@pFilterLvlAgentCodeIn,@pRequestLevel,@pIsSHRMode);

		SET @vRecTotalNew = ISNULL((SELECT COUNT(*) FROM #tmNew),0);
		SET @vRecTotalOld = ISNULL((SELECT COUNT(*) FROM #tmOld),0);

		IF @vRecTotalOld = @vRecTotalNew 
			PRINT '1. Records Count => passed ' + CAST(@vRecTotalNew AS VARCHAR);
		ELSE
		BEGIN
			SET @pMsg = '1. Records Count => failed (' 
				+ CAST(@vRecTotalNew AS VARCHAR) + ', ' + CAST(@vRecTotalOld AS VARCHAR) + ') RowId: ' + CAST(@dRowId AS VARCHAR);
			PRINT @pMsg;
		END

		SET @vDiffCount = ISNULL((
			SELECT COUNT(*) 
				FROM #tmOld o INNER JOIN #tmNew n 
					on o.wAgentCodeIn = n.wAgentCodeIn 
						AND o.wLvlAgentCodeIn = n.wLvlAgentCodeIn 
						AND o.wLevel = n.wLevel 
				where o.wLevel <> n.wLevel
				  OR  o.wIsShare <> n.wIsShare 
				  OR  o.wShareLevel <> n.wShareLevel 
				  OR  o.wShareLevel_Grp <> n.wShareLevel_Grp 
				  OR  o.wLvlShareLevel <> n.wLvlShareLevel 
				  OR  o.wGroupHasCapital <> n.wGroupHasCapital ),0);

		IF @vDiffCount = 0
			PRINT '2. Records Value same => passed'
		ELSE BEGIN
			SET @pMsg = '2. Records Value same => failed  RowId: ' + CAST(@dRowId AS VARCHAR);
			PRINT @pMsg;
		END

		SET @vDiffCount = ISNULL((
			SELECT COUNT(*) 
				FROM #tmOld o 
				WHERE NOT EXISTS (SELECT * FROM #tmNew n 
					WHERE o.wAgentCodeIn = n.wAgentCodeIn AND o.wLvlAgentCodeIn = n.wLvlAgentCodeIn )
			) ,0);

		IF @vDiffCount = 0
			PRINT '3. Old Records against New => passed';
		ELSE 
		BEGIN
			SET @pMsg =  '3. Old Records against New => failed  RowId: ' + CAST(@dRowId AS VARCHAR);
			PRINT @pMsg;
		END

		SET @vDiffCount = ISNULL((
			SELECT COUNT(*) 
				FROM #tmNew n
				WHERE NOT EXISTS (SELECT * FROM #tmOld o
					WHERE o.wAgentCodeIn = n.wAgentCodeIn AND o.wLvlAgentCodeIn = n.wLvlAgentCodeIn )
			) ,0);

		IF @vDiffCount = 0
			PRINT '4. New Records against Old => passed';
		ELSE 
		BEGIN
			SET @pMsg =  '4. New Records against Old => failed  RowId: ' + CAST(@dRowId AS VARCHAR);
			PRINT @pMsg;
		END

		DELETE FROM #tmNew;
		DELETE FROM #tmOld;

		IF @pMsg = 'OK'
		BEGIN
			FETCH NEXT FROM cur INTO @dRowId, @pShareDate, @pYearMth, @pShowBaseLevel, @pBaseOnShareLevel, @pFilterAgentCodeIn, @pFilterLvlAgentCodeIn, @pRequestLevel, @pIsSHRMode;
		END
		ELSE
		BEGIN
			BREAK;
		END
	END
	CLOSE cur
	DEALLOCATE cur	

	DROP TABLE #tmNew;
	DROP TABLE #tmOld;
END TRY
BEGIN CATCH
	-- Whoops, there was an error
	DROP TABLE #tmNew;
	DROP TABLE #tmOld;

	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();
	EXEC [spa].[WriteErrorLog]
	--(
		@pMainCompNo	= NULL,
		@pCompNo		= NULL,
		@pLogCode		='[test].[testLevListSummary]',  -- Name of stored procedure or predined event code
		@pLogInfo		= @ErrMsg, -- User define log message
		@pRtnCode		= @dRtnCode OUTPUT,
		@pErrMsg		= @ErrMsg OUTPUT;
	--)
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH

GO
