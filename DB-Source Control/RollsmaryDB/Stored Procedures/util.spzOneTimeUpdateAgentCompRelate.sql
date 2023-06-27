SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzOneTimeUpdateAgentCompRelate]
--2020-06-28, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2
AS
BEGIN
	SET NOCOUNT ON;	

	----------------------------
	SELECT c.*, a.wAgentCode_Display, a.wCName AS wAgentCName, a.wStatus, a.wSort1, a.wSort2, a.wSort3,
		-- Action Type
		(CASE 
			WHEN (c.wIsCompRelate='N' AND c.wIsCompRelate=c.wIsCompRelate_New) AND (c.wAgentCodeIn_CompRelate=c.wAgentCodeIn_CompRelate_New) THEN 'same'
			WHEN (c.wIsCompRelate='Y' AND c.wIsCompRelate=c.wIsCompRelate_New) AND (c.wAgentCodeIn_CompRelate=c.wAgentCodeIn_CompRelate_New) THEN 'same'
			WHEN (c.wIsCompRelate='' AND c.wIsCompRelate_New<>'') AND (c.wAgentCodeIn_CompRelate='' AND c.wAgentCodeIn_CompRelate_New='') THEN 'update' -- (same, need update mAgentExt-wIsCompRelate)
			WHEN (c.wIsCompRelate='' AND c.wIsCompRelate_New<>'') AND (c.wAgentCodeIn_CompRelate='' AND c.wAgentCodeIn_CompRelate_New<>'') THEN 'update' -- (different, need update mAgentExt-wIsCompRelate, eSettleItemSetLevel, eSettleItemSet)
			WHEN (c.wIsCompRelate = 'N' AND c.wIsCompRelate<>c.wIsCompRelate_New) AND (c.wAgentCodeIn_CompRelate<>c.wAgentCodeIn_CompRelate_New) THEN 'update' -- (different, need update mAgentExt-wIsCompRelate, eSettleItemSetLevel, eSettleItemSet)
			WHEN (c.wIsCompRelate = 'Y' AND c.wIsCompRelate<>c.wIsCompRelate_New) AND (c.wAgentCodeIn_CompRelate<>c.wAgentCodeIn_CompRelate_New) THEN 'update' -- (different, need update mAgentExt-wIsCompRelate, eSettleItemSetLevel, eSettleItemSet)
			WHEN (c.wIsCompRelate=c.wIsCompRelate_New AND c.wAgentCodeIn_CompRelate<>c.wAgentCodeIn_CompRelate_New) THEN 'update'
		END) AS wActionType,
		-- Update mAgentExt
		CAST('' AS VARCHAR(3)) AS wAction_mAgentExt,
		-- Update/insert eSettleItemSetLevel
		CAST('' AS VARCHAR(3)) AS wAction_eSettleItemSetLevel,
		-- , eSettleItemSet
		CAST('' AS VARCHAR(3)) AS wAction_eSettleItemSet,
		--
		c.wActionStatus AS wAction_Status
	INTO #sCompRelate_CorrectList
	FROM test.AgentCompRelate_Correct c
		INNER JOIN magent a ON c.wagentcodein=a.wagentCodeIn
		--INNER JOIN mAgentExt e ON a.wAgentCodeIn=e.wAgentCodeIn
	ORDER BY a.wSort1,  a.wSort2,  a.wSort3
	
	----------------------------
	UPDATE c SET 
			wAction_mAgentExt = (CASE WHEN wActionType='update' THEN 'UPD' ELSE '' END) ,
			wAction_eSettleItemSetLevel = (CASE WHEN wActionType='update' THEN 
												(CASE WHEN wAgentCodeIn_CompRelate ='' AND wAgentCodeIn_CompRelate_New <>'' THEN
														'INS'
													ELSE	
														(CASE WHEN wAgentCodeIn_CompRelate ='' AND wAgentCodeIn_CompRelate_New ='' THEN '' ELSE 'UPD' END)
													END)
											ELSE
												''
											END),
			wAction_eSettleItemSet = (CASE WHEN wActionType='update' THEN 
											(CASE WHEN wAgentCodeIn_CompRelate ='' AND wAgentCodeIn_CompRelate_New ='' THEN '' ELSE 'UPD' END)	
										ELSE
											'' 
										END),
			wAction_Status = (CASE WHEN wActionType='update' THEN 'O' ELSE '' END)
	FROM  #sCompRelate_CorrectList c

	----------------------------
	/*
		SELECT c.RowID, c.wAgentCodeIn, c.wAction_mAgentExt, c.wAction_eSettleItemSetLevel, c.wAction_eSettleItemSet
			FROM #sCompRelate_CorrectList c
			ORDER BY c.wSort1, c.wSort2, c.wSort3
	*/

	-- Update Process
	DECLARE @sErrorNum INT, 
			@sCatchErrorMessage NVARCHAR(4000), 
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)
	DECLARE @wUpdRid BIGINT, @wAgentCodeIn VARCHAR(14), @wAction_mAgentExt VARCHAR(5), @wAction_eSettleItemSetLevel VARCHAR(5), @wAction_eSettleItemSet VARCHAR(5),
			@wIsCompRelate_New VARCHAR(1), @wAgentCodeIn_CompRelate_New VARCHAR(14)
	DECLARE @sSetLevelRowID BIGINT

	DECLARE cuCorrectTran CURSOR FORWARD_ONLY FOR		
		SELECT 
			c.RowID, c.wAgentCodeIn, c.wAction_mAgentExt, c.wAction_eSettleItemSetLevel, c.wAction_eSettleItemSet, c.wIsCompRelate_New, c.wAgentCodeIn_CompRelate_New
		FROM #sCompRelate_CorrectList c
		ORDER BY c.wSort1, c.wSort2, c.wSort3
	OPEN cuCorrectTran
	FETCH NEXT FROM cuCorrectTran INTO @wUpdRid, @wAgentCodeIn, @wAction_mAgentExt, @wAction_eSettleItemSetLevel, @wAction_eSettleItemSet, @wIsCompRelate_New, @wAgentCodeIn_CompRelate_New
	WHILE (@@FETCH_STATUS = 0) BEGIN
		BEGIN TRY	
	        BEGIN TRAN
				-- mAgentExt
				IF (@wAction_mAgentExt = 'UPD') BEGIN
					UPDATE e SET 
							e.wIsCompRelate = @wIsCompRelate_New, 
							e.wAgentCodeIn_CompRelate = @wAgentCodeIn_CompRelate_New
					FROM dbo.mAgentExt e 
					WHERE e.wAgentCodeIn= @wAgentCodeIn
				END			

				/*
				declare @sContext_info varbinary(128)
				SET @sContext_info = cast('skipTableLog' as varbinary(128))
				SET Context_info @sContext_info	
				*/

				---- eSettleItemSetLevel
				IF (@wAction_eSettleItemSetLevel = 'UPD') BEGIN
					UPDATE v SET
							v.wLvlAgentCodeIn = @wAgentCodeIn_CompRelate_New
					FROM eSettleItemSetLevel v
					WHERE v.wExpireYearMth='' and v.wType='INTRO2' and v.wAgentCodeIn= @wAgentCodeIn
				END
				ELSE IF (@wAction_eSettleItemSetLevel = 'INS') BEGIN 
					EXEC dbo.spaGetRowID 95, 'eSettleItemSetLevel', 1, @sSetLevelRowID OUTPUT
					INSERT INTO dbo.eSettleItemSetLevel (RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wEffectYearMth, wExpireYearMth, wType, wIsShareGrp, wShareLevel)
					SELECT 
						@sSetLevelRowID, @wAgentCodeIn, @wAgentCodeIn_CompRelate_New, 99, s.wEffectYearMth, s.wExpireYearMth, 'INTRO2', s.wIsShareGrp, s.wShareLevel
					FROM dbo.eSettleItemSetLevel s
					WHERE s.wExpireYearMth='' AND s.wAgentCodeIn=@wAgentCodeIn AND s.wAgentCodeIn=s.wLvlAgentCodeIn
				END

				-- eSettleItemSet
				IF (@wAction_eSettleItemSet = 'UPD') BEGIN
					UPDATE s SET
							s.wIntroducerCodeIn02 = @wAgentCodeIn_CompRelate_New
					FROM dbo.eSettleItemSetV2 s
					WHERE s.wExpireYearMth= '' AND s.wAgentCodeIn= @wAgentCodeIn
				END

				-- test.AgentCompRelate_Correct
				UPDATE e SET wActionStatus = 'C'
					FROM test.AgentCompRelate_Correct e
					WHERE e.ROWID=@wUpdRid

			-- Commit
			COMMIT			
		END TRY
		BEGIN CATCH
			SELECT 
				@sErrorNum = ERROR_NUMBER(), 
				@sCatchErrorMessage = ERROR_MESSAGE(), 
				@xstate = XACT_STATE(), 
				@sProcedureName = OBJECT_NAME(@@PROCID)	
		
			IF (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
				ROLLBACK;
			END

			PRINT CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		END CATCH

		-----
		FETCH NEXT FROM cuCorrectTran INTO @wUpdRid, @wAgentCodeIn, @wAction_mAgentExt, @wAction_eSettleItemSetLevel, @wAction_eSettleItemSet, @wIsCompRelate_New, @wAgentCodeIn_CompRelate_New
	END
	CLOSE cuCorrectTran
	DEALLOCATE cuCorrectTran

	----------------------------
	IF OBJECT_ID('tempdb..#sCompRelate_CorrectList') IS NOT NULL
		DROP TABLE #sCompRelate_CorrectList	
	RETURN

END

/*
	-- total 94023
	Select a.wAgentCode_Display, a.wCName as wAgentCName, a.wStatus, c.*
	from test.AgentCompRelate_Correct c
		inner join magent a on c.wagentcodein=a.wagentCodeIn
		--where (c.wIsCompRelate='N' AND c.wIsCompRelate=c.wIsCompRelate_New) and (c.wAgentCodeIn_CompRelate=c.wAgentCodeIn_CompRelate_New)	-- 17139 (same)
		--where (c.wIsCompRelate='Y' AND c.wIsCompRelate=c.wIsCompRelate_New) and (c.wAgentCodeIn_CompRelate=c.wAgentCodeIn_CompRelate_New)	-- 26579 (same)
		--where (c.wIsCompRelate='' and c.wIsCompRelate_New<>'') and (c.wAgentCodeIn_CompRelate='' and c.wAgentCodeIn_CompRelate_New='')	-- 46555 (same, need update mAgentExt-wIsCompRelate)
		--where (c.wIsCompRelate='' and c.wIsCompRelate_New<>'') and (c.wAgentCodeIn_CompRelate='' and c.wAgentCodeIn_CompRelate_New<>'')		-- 77 (different, need update mAgentExt-wIsCompRelate, eSettleItemSetLevel, eSettleItemSet)
		--Where (c.wIsCompRelate = 'N' and c.wIsCompRelate<>c.wIsCompRelate_New) and (c.wAgentCodeIn_CompRelate<>c.wAgentCodeIn_CompRelate_New)	-- 955 (different, need update mAgentExt-wIsCompRelate, eSettleItemSetLevel, eSettleItemSet)
		--Where (c.wIsCompRelate = 'Y' and c.wIsCompRelate<>c.wIsCompRelate_New) and (c.wAgentCodeIn_CompRelate<>c.wAgentCodeIn_CompRelate_New)	-- 1853 (different, need update mAgentExt-wIsCompRelate, eSettleItemSetLevel, eSettleItemSet)
	Where (c.wIsCompRelate=c.wIsCompRelate_New and c.wAgentCodeIn_CompRelate<>c.wAgentCodeIn_CompRelate_New)	-- 865 (different, need update mAgentExt-wIsCompRelate, eSettleItemSetLevel, eSettleItemSet)
	Order by a.wSort1,  a.wSort2,  a.wSort3
*/
GO
