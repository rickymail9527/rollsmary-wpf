SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzChangeAgentLineGrp_WithHistory]
(
	-- Remark: Change Agent Group (level 2, include all downline) to other Line with all history (for 外線 only)
	-- eg. Change All 'N' Level 2 Group to 'S' (exclude NB，NC，NN, keep at 'N' line)	
	-- 1000031951 N  ->　1000010033	S
	-- 2020-06-24, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2
	/* 
		exec util.spzChangeAgentLineGrp_WithHistory 'N', 'S', '2', '|NG|NH|NJ|NK|NU|NV|NW|NY1|NZ|', 'Y', 0, ''
	*/	
	@pOldUppperAgent nvarchar(10),			-- Old LineGrp (eg. N)
	@pNewUpperAgent nvarchar(10),			-- New LineGrp (eg. S)
	@pAgentLevel int,				-- Agent Level
	@pAgentList nvarchar(500),				-- |NG|NH|NJ|NK|NU|NV|NW|NY1|NZ|
	@pPreview varchar(1),
	@pRtn int output,
	@pErrMessage nvarchar(2000) output
)
AS
BEGIN
	SET NOCOUNT OFF 
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	Create table #sAgentLst
    (
		wRowID bigint IDENTITY(1,1) NOT NULL,
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wAgentLevel int,
		wOld_AgentCode nvarchar(20),
		wOld_AgentCode_Display nvarchar(20),
		wOld_AgentCode_Src nvarchar(20),
		wOld_AgentCode_Old nvarchar(20),
		wOld_GroupNo nvarchar(15),
		wOld_AgentNo nvarchar(20),
		wOld_ShareGrp nvarchar(20),
		wOld_LineGrp nvarchar(10),
		wNew_ShareGrp nvarchar(20)
	);
	-------------------------------------------------------------------------------
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info	
	----------------------------------------------------------------------------------------
	--- Checking Exist of Old, New LineGrp
	IF (Select count(*) from mAgent Where wStatus='A' And wAgentCode =@pOldUppperAgent) = 0 BEGIN
		set @pRtn = 1
		set @pErrMessage = 'Old Upper Agent Not Existed'
		raiserror (@pErrMessage, 11, 1);return;
	END
	IF (Select count(*) from mAgent Where wStatus='A' And wAgentCode =@pNewUpperAgent) = 0 BEGIN
		set @pRtn = 1
		set @pErrMessage = 'New Upper Agent Not Existed'
		raiserror (@pErrMessage, 11, 1);return;
	END
	----------------------------------------------------------------------------------------
	Declare @sAgentCodeIn_OldLineGrp nvarchar(10), @sAgentCodeIn_RID bigint, @sAgentCodeIn_NewLineGrp nvarchar(10), @sOldLineGrpLen int, @sNewLineGrpLen int
	Declare @sAgentCode_OldLineGrp nvarchar(10), @sAgentCode_NewLineGrp nvarchar(10), @sAgentCode_OldGroupID NVARCHAR(20), @sAgentCode_NewGroupID NVARCHAR(20)
	SET @sOldLineGrpLen = len(@pOldUppperAgent);
	SET @sNewLineGrpLen = len(@pNewUpperAgent);
	SET @sAgentCodeIn_RID = isnull((Select RowID from mAgent Where wStatus='A' And wAgentCode =@pOldUppperAgent),0);
	Set @sAgentCodeIn_OldLineGrp = isnull((Select wAgentCodeIn from mAgent Where wStatus='A' And wAgentCode =@pOldUppperAgent),0);
	Set @sAgentCodeIn_NewLineGrp = isnull((Select wAgentCodeIn from mAgent Where wStatus='A' And wAgentCode =@pNewUpperAgent),0);
	Set @sAgentCode_OldLineGrp = isnull((Select wLineGrp from mAgent Where wStatus='A' And wAgentCode =@pOldUppperAgent),0);
	Set @sAgentCode_NewLineGrp = isnull((Select wLineGrp from mAgent Where wStatus='A' And wAgentCode =@pNewUpperAgent),0);
	SET @sAgentCode_OldGroupID = ISNULL((Select wGroupID from mAgent Where wStatus='A' And wAgentCode =@pOldUppperAgent),0);
	SET @sAgentCode_NewGroupID = ISNULL((Select wGroupID from mAgent Where wStatus='A' And wAgentCode =@pNewUpperAgent),0);

	IF (@sAgentCodeIn_OldLineGrp ='' Or @sAgentCodeIn_NewLineGrp='') BEGIN
		set @pRtn = 1
		set @pErrMessage = 'Old Upper Agent/New Upper AgentCodeIn Not Allow Empty'
		raiserror (@pErrMessage, 11, 1);return;
	END
	---
	;With cteAgentInclude as (
		Select wAgentCodeIn, wAgentCode From mAgent
			Where wAgentLevel=@pAgentLevel And wAgentCode In
					(SELECT item as wLineGrp FROM dbo.fnSplit(@pAgentList,'|') Where item!='')
	)
	Insert into #sAgentLst 
			(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wOld_AgentCode, wOld_AgentCode_Display, wOld_AgentCode_Src, wOld_AgentCode_Old, wOld_GroupNo, 
			 wOld_AgentNo, wOld_ShareGrp, wOld_LineGrp, wNew_ShareGrp)
		Select v.wAgentCodeIn, v.wLvlAgentCodeIn, a.wAgentLevel, a.wAgentCode, a.wAgentCode_Display, a.wAgentCode_Src, a.wAgentCode_Old, a.wGroupNo, 
			   a.wAgentNo, a.wShareGrp, a.wLineGrp, Replace(a.wShareGrp, @pOldUppperAgent, @pNewUpperAgent)
				From mAgentLevel v
				inner join mAgent a on a.wAgentCodeIn = v.wAgentCodeIn And a.wType = 'AGENT'
			Where (v.wAgentCodeIn In (Select wAgentCodeIn From cteAgentInclude) And v.wLvlAgentCodeIn = @sAgentCodeIn_OldLineGrp)
						Or (v.wLvlAgentCodeIn In (Select wAgentCodeIn From cteAgentInclude))
					And v.wAgentCodeIn Not In ('2800020522')	-- skip NB5127
			Order by a.wAgentLevel, a.wSort1, a.wSort2, a.wSort3

--Select * from #sAgentLst;return;
	----------------------------------------------------------------------------------------
	BEGIN TRY		
		begin transaction
		--- Process
		
		IF (@pPreview = 'Y')
		BEGIN
			----------------------------------------------------------
			-- Change Auth
			Select 1,
					RowID, wCName, wType, wAuthIdentity,
					wAgentCode = replace(wAgentCode, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wUpLvlAgentCodeIn = (CASE WHEN wUpLvlAgentCodeIn=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wUpLvlAgentCodeIn END), 
					wIntroducerCodeIn = (CASE WHEN wIntroducerCodeIn=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wIntroducerCodeIn END), 
					wIntroducerCodeIn2 = (CASE WHEN wIntroducerCodeIn2=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wIntroducerCodeIn2 END), 
					wAllLevelAgentCodeIn = replace(wAllLevelAgentCodeIn ,'|'+@sAgentCodeIn_OldLineGrp+'|','|'+@sAgentCodeIn_NewLineGrp+'|'), 
					wSort1 = replace(wSort1, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentNo = replace(wAgentNo, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Src = replace(wAgentCode_Src, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Old = replace(wAgentCode_Old, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wShareGrp = replace(wShareGrp, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Display = replace(wAgentCode_Display, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wLineGrp = replace(wLineGrp, @sAgentCode_OldLineGrp, @sAgentCode_NewLineGrp), 
					wGroupID = replace(wGroupID, @sAgentCode_OldGroupID, @sAgentCode_NewGroupID), 
					wUpdBy = 1000000000, 
					wUpdDt = getdate()
				From mAgent a
					inner join #sAgentLst t on t.wAgentCodeIn = a.wUpLvlAgentCodeIn
				Where a.wType ='AUTH'
			----------------------------------------------------------
			-- Change Agent
			Select 2,
					RowID, wType,
					wAgentCode = replace(wAgentCode, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wUpLvlAgentCodeIn = (CASE WHEN wUpLvlAgentCodeIn=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wUpLvlAgentCodeIn END), 
					wIntroducerCodeIn = (CASE WHEN wIntroducerCodeIn=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wIntroducerCodeIn END), 
					wIntroducerCodeIn2 = (CASE WHEN wIntroducerCodeIn2=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wIntroducerCodeIn2 END), 
					wAllLevelAgentCodeIn = replace(wAllLevelAgentCodeIn ,'|'+@sAgentCodeIn_OldLineGrp+'|','|'+@sAgentCodeIn_NewLineGrp+'|'), 
					wSort1 = replace(wSort1, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentNo = replace(wAgentNo, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Src = replace(wAgentCode_Src, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Old = replace(wAgentCode_Old, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wShareGrp = replace(wShareGrp, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Display = replace(wAgentCode_Display, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wLineGrp = replace(wLineGrp, @sAgentCode_OldLineGrp, @sAgentCode_NewLineGrp), 
					wGroupID = replace(wGroupID, @sAgentCode_OldGroupID, @sAgentCode_NewGroupID), 
					wUpdBy = 1000000000, 
					wUpdDt = getdate()
				From mAgent a
					inner join #sAgentLst t on t.wAgentCodeIn = a.wAgentCodeIn			
				Where a.wType ='AGENT'
			----------------------------------------------------------
			-- Change mAgentLevel
			Select 3, v.*
				From mAgentLevel v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn And v.wLvlAgentCodeIn= @sAgentCodeIn_OldLineGrp
			----------------------------------------------------------
			-- Change eSettleItemsetLevel
			Select 4, v.*
				From eSettleItemSetLevel v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn And v.wLvlAgentCodeIn= @sAgentCodeIn_OldLineGrp
			----------------------------------------------------------
			-- Change eSettleItemSet
			Select 5,v.*
				From eSettleItemSetV2 v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn And wAgentCodeIn01= @sAgentCodeIn_OldLineGrp
			----------------------------------------------------------
			-- Change eSettleTran
			Select 6,v.*
				From eSettleTran v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn
				Where v.wSettleLineGrp='N'
			----------------------------------------------------------
			-- Change eSettleTranDtl
			Select 7,v.*
				From eSettleTranDtl v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn
				Where v.wSettleLineGrp='N'

		END
		ELSE BEGIN
			----------------------------------------------------------
			-- Change Auth
			Update a Set
					wAgentCode = replace(wAgentCode, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wUpLvlAgentCodeIn = (CASE WHEN wUpLvlAgentCodeIn=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wUpLvlAgentCodeIn END), 
					wIntroducerCodeIn = (CASE WHEN wIntroducerCodeIn=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wIntroducerCodeIn END), 
					wIntroducerCodeIn2 = (CASE WHEN wIntroducerCodeIn2=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wIntroducerCodeIn2 END), 
					wAllLevelAgentCodeIn = replace(wAllLevelAgentCodeIn ,'|'+@sAgentCodeIn_OldLineGrp+'|','|'+@sAgentCodeIn_NewLineGrp+'|'), 
					wSort1 = replace(wSort1, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentNo = replace(wAgentNo, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Src = replace(wAgentCode_Src, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Old = replace(wAgentCode_Old, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wShareGrp = replace(wShareGrp, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Display = replace(wAgentCode_Display, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wLineGrp = replace(wLineGrp, @sAgentCode_OldLineGrp, @sAgentCode_NewLineGrp), 
					wGroupID = replace(wGroupID, @sAgentCode_OldGroupID, @sAgentCode_NewGroupID), 
					wUpdBy = 1000000000, 
					wUpdDt = getdate()
				From mAgent a
					inner join #sAgentLst t on t.wAgentCodeIn = a.wUpLvlAgentCodeIn
				Where a.wType ='AUTH'
			----------------------------------------------------------
			-- Change Agent
			Update a Set
					wAgentCode = replace(wAgentCode, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wUpLvlAgentCodeIn = (CASE WHEN wUpLvlAgentCodeIn=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wUpLvlAgentCodeIn END), 
					wIntroducerCodeIn = (CASE WHEN wIntroducerCodeIn=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wIntroducerCodeIn END), 
					wIntroducerCodeIn2 = (CASE WHEN wIntroducerCodeIn2=@sAgentCodeIn_OldLineGrp THEN @sAgentCodeIn_NewLineGrp ELSE wIntroducerCodeIn2 END), 
					wAllLevelAgentCodeIn = replace(wAllLevelAgentCodeIn ,'|'+@sAgentCodeIn_OldLineGrp+'|','|'+@sAgentCodeIn_NewLineGrp+'|'), 
					wSort1 = replace(wSort1, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentNo = replace(wAgentNo, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Src = replace(wAgentCode_Src, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Old = replace(wAgentCode_Old, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wShareGrp = replace(wShareGrp, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wAgentCode_Display = replace(wAgentCode_Display, t.wOld_ShareGrp, t.wNew_ShareGrp), 
					wLineGrp = replace(wLineGrp, @sAgentCode_OldLineGrp, @sAgentCode_NewLineGrp), 
					wGroupID = replace(wGroupID, @sAgentCode_OldGroupID, @sAgentCode_NewGroupID), 
					wUpdBy = 1000000000, 
					wUpdDt = getdate()
				From mAgent a
					inner join #sAgentLst t on t.wAgentCodeIn = a.wAgentCodeIn			
				Where a.wType ='AGENT'
			----------------------------------------------------------
			-- Change mAgentLevel
			Update v SET
					wLvlAgentCodeIn = @sAgentCodeIn_NewLineGrp
				From mAgentLevel v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn And v.wLvlAgentCodeIn= @sAgentCodeIn_OldLineGrp
			----------------------------------------------------------
			-- Change eSettleItemsetLevel
			update v SET
					wLvlAgentCodeIn = @sAgentCodeIn_NewLineGrp
				From eSettleItemSetLevel v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn And v.wLvlAgentCodeIn= @sAgentCodeIn_OldLineGrp
			----------------------------------------------------------
			-- Change eSettleItemSet
			update v SET
					wAgentCodeIn01 = @sAgentCodeIn_NewLineGrp
				From eSettleItemSetV2 v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn And wAgentCodeIn01= @sAgentCodeIn_OldLineGrp
			----------------------------------------------------------
			-- Change eSettleTran
			update v SET
					wSettleLineGrp = replace(v.wSettleLineGrp, @sAgentCode_OldLineGrp, @sAgentCode_NewLineGrp) 
				From eSettleTran v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn
				Where v.wSettleLineGrp='N'
			----------------------------------------------------------
			-- Change eSettleTranDtl
			update v SET
					wSettleLineGrp = replace(v.wSettleLineGrp, @sAgentCode_OldLineGrp, @sAgentCode_NewLineGrp)
				From eSettleTranDtl v
					inner join #sAgentLst t on t.wAgentCodeIn = v.wAgentCodeIn
				Where v.wSettleLineGrp='N'
		END
	
	--------------------------------------------------------------------------------------------	
	EXITCHG:
		COMMIT;

		--------------------
		IF (@pPreview = 'N')
		BEGIN
			BEGIN TRY
				DECLARE
    				@sRtnCode 		INT,
					@sErrMsg 		NVARCHAR(2000),
					@sNow			DATETIME2 = GETDATE(),
					@sContentNew	NVARCHAR(MAX)
				SET @sContentNew = 'pOldUppperAgent:' + fns.ToString(@pOldUppperAgent) + ','  + 
										'pNewUpperAgent:' + fns.ToString(@pNewUpperAgent)  + ',' +
										'pAgentLevel: ' + fns.ToString(@pAgentLevel) + ',' +
										'pAgentList:' + fns.ToString (@pAgentList)  + ',' +
										'pPreview:' + fns.ToString(@pPreview)
                
        		EXEC spa.writeTableLog 10, N'1000000001', @sAgentCodeIn_OldLineGrp, @sAgentCodeIn_RID, N'spzChangeAgentLineGrp_WithHistory', NULL, 
            		@sContentNew, 'u', 1000000000, @sNow --, @sRtnCode, @sErrMsg

			END TRY
			BEGIN CATCH
			END CATCH

			-- Process Sync Api	
			DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)		
			EXEC [spa].[SynRecToOtherParties]
					@pCompMainNo = 95,
					@pActionName = N'AGENT',
					@pSyncRefRowID = @sAgentCodeIn_RID,
					@pSyncData = NULL,
					@pActionType = N'U',
					@pErrCode = @vSync_ErrCode OUTPUT,
					@pErrMsg = @vSync_ErrMsg OUTPUT	
				--EXEC dbo.spaCreateApiLog 'AGENT', 10, @sAgentCodeIn_RID		-- Add Sync Record for UO and CRM
		END
		--------------------
		SET @pRtn = 0;
		SET @pErrMessage = 'OK' 
		RETURN 0
	        
	END TRY
	BEGIN CATCH
		If @@trancount <> 0 rollback tran
		set @pRtn = -1
		set @pErrMessage = 'Error'
		raiserror (@pErrMessage, 11, 1)

		RETURN -1

	END CATCH 

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst

END





GO
