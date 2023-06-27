SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzTransferAgentTransaction]
(
	/*
		版面/Function: Check agent current outstanding transaction

		-- 此sp只轉換: IOU, 營運U, 海外U, 月息單, 存單, 轉碼, 消費, 凍M卡, 前食津, M息
		-- 需用人手轉換: 存卡, 欠前消費, 卡消費, 贈送積分, 客人資料
		-- 不會轉換: 會員卡, 場面輸贏數, 月結單, 批額, 戶口資料 
		-- 無Check: BPlay, ForeignPlay, OperatePlay, IOUBonus
	*/
	/*	
		-- Preview	
		exec util.spzTransferAgentTransaction '', '', 'AA1', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡,前食津,M息', '201310', 'N', '', 0, ''
		exec util.spzTransferAgentTransaction 'AA1', 'AA1', '', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡', '201410', 'N', '', 0, ''		
		exec util.spzTransferAgentTransaction 'AA10', 'AA10', '', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡', '201310', 'N', '', 0, ''		
		-- Process
		exec util.spzTransferAgentTransaction 'AA10', 'AA5', '', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡', '201310', 'Y', '', 0, ''
	*/	
	/*
		DECLARE @sAgentCodeIn NVARCHAR(50) = ''
		DECLARE curData CURSOR FOR 
			select wAgentCodeIn from magent where wAgentCode like N'%舊%' And wStatus='A'
			--Order by wAgentCodeIn
        OPEN curData
        FETCH NEXT FROM curData INTO @sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
            exec util.spzTransferAgentTransaction '', '', '', N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡,前食津,M息', '201508', 'N', @sAgentCodeIn, 0, ''	        
            FETCH NEXT FROM curData INTO @sAgentCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	*/

	@pOldAgentCode	as nvarchar(20),
	@pNewAgentCode	as nvarchar(20),
	@pUpperAgentCode as nvarchar(20),			-- for checking outstanding Tran only, @pIsUpdate must 'N', the agent with downline 
	@pUpdateType as nvarchar(100),		-- IOU,營運,海外,月息單,存單,轉碼,消費,凍M卡
	--@pTransferMarker as nvarchar(1) = 'N',		-- IOU
	--@pTransferYellowMarker as nvarchar(1) = 'N',		-- 營運
	--@pTransferForeignMarker as nvarchar(1) = 'N',		-- 海外
	--@pTransferMthInterest as nvarchar(1) = 'N',	-- 月息單
	--@pTransferStore_I as nvarchar(1) = 'N',		-- 存單
	--@pTransferRolling as nvarchar(1) = 'N',		-- 轉碼	(need YearMth)
	--@pTransferExpense as nvarchar(1) = 'N',		-- 消費	(need YearMth)
	--@pTransferCapitalF as nvarchar(1) = 'N',	-- 凍M卡	
	@pYearMth varchar(6),						-- 201304
	@pIsUpdate as varchar(1) = 'N',
	@pAgentCodeInCheck as nvarchar(20) ='',		-- for Checking, if AgentCodeIn existed
	@pIOURefNo AS VARCHAR(20) = '',				-- for 凍M卡
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	------------------------------------------------

	Create table #sAgentRec
    (		
		--wRowId int identity(1,1) primary key,
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),     
	    wAgentCodeIn varchar(14),
		wType nvarchar(15),
		wCurrCode varchar(3),
		wAmount numeric (18,6) default 0,
		wCanMove varchar(1)
		--wMarker numeric (18,6) default 0,
		--wYellowMarker numeric (18,6) default 0,
		--wForeignMarker numeric (18,6) default 0,
		--wMthInterest numeric (18,6) default 0,
		--wStore_I numeric (18,6) default 0,
		--wRolling numeric (18,6) default 0,
		--wExpense numeric (18,6) default 0,
		--wCapitalF numeric (18,6) default 0
    );
	Create table #sUpdateTypeList (
		wType nvarchar(15)
	);
	------------------------------------------------
	Declare @sIsNormalFlow varchar(1)
	Insert into #sUpdateTypeList
		SELECT item FROM dbo.fnSplit(@pUpdateType, ',')
	SET @sIsNormalFlow = (CASE WHEN @pAgentCodeInCheck = '' THEN 'Y' ELSE 'N' END);

	------------------------------------------------
	-- Check Miss Match Parameter	
	SELECT item AS wType
	INTO #CheckUpdateTypeList
	FROM dbo.fnSplit(N'IOU,營運U,海外U,月息單,存單,轉碼,消費,凍M卡,前食津,M息', ',')
	----

	IF (SELECT COUNT(*) FROM #sUpdateTypeList
			WHERE wType NOT IN (SELECT wType FROM #CheckUpdateTypeList)) > 0 BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'Invalid @pUpdateType: ' +
				ISNULL(STUFF((Select ', ' + wType From #sUpdateTypeList WHERE wType NOT IN (SELECT wType FROM #CheckUpdateTypeList) FOR XML PATH('')), 1, 2, ''),'')
		raiserror (@pErrMessage, 11, 1)
		
	END
	
	------------------------------------------------	
	IF (@sIsNormalFlow = 'Y') BEGIN
		IF (@pUpperAgentCode != '' And (@pOldAgentCode !='' or @pNewAgentCode !='')) BEGIN
			set @pRtnCode = 1
			set @pErrMessage = 'if input pUpperAgentCode, pOldAgentCode And pNewAgentCode must be empty'
			raiserror (@pErrMessage, 11, 1)
			
		END
		IF (@pUpperAgentCode ='' And (@pOldAgentCode ='' or @pNewAgentCode ='')) BEGIN
			set @pRtnCode = 1
			set @pErrMessage = 'pOldAgentCode And pNewAgentCode must be input'
			raiserror (@pErrMessage, 11, 1)
			
		END
		IF (@pUpperAgentCode != '' And @pIsUpdate='Y') BEGIN
			set @pRtnCode = 1
			set @pErrMessage = 'if input pUpperAgentCode, pIsUpdate must be N'
			raiserror (@pErrMessage, 11, 1)
			
		END
	END
	if (@pYearMth = '') BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'YearMth must be input'
		raiserror (@pErrMessage, 11, 1)
		
	END
	------------------------------------------------
	Declare @pUpperAgentCount int, @sOldAgentCount int, @sOldAgentRid bigint, @sNewAgentCount int, @sBase int
	Declare @pUpperAgentCodeIn varchar(14)
	Declare @sOldAgentCodeIn varchar(14), @sNewAgentCodeIn varchar(14)
	Declare @sOldAgentCName nvarchar(30), @sNewAgentCName nvarchar(30)
	Set @sBase = 10000;
	---
	IF (@sIsNormalFlow = 'Y') BEGIN
		IF (@pUpperAgentCode != '') BEGIN
			Select @pUpperAgentCount = count(*), @pUpperAgentCodeIn = max(wAgentCodeIn) 
				From dbo.mAgent 
				Where wType ='AGENT' And wStatus In ('A','I') And (wAgentCode = @pUpperAgentCode or wAgentCode_Src = @pUpperAgentCode or wAgentCode_Old = @pUpperAgentCode)
			---
			IF (@pUpperAgentCount = 0) BEGIN
				set @pRtnCode = 2
				set @pErrMessage = 'Old Upper AgentCode Not found'
				raiserror (@pErrMessage, 11, 1)
				
			END
			---

			INSERT INTO #sAgentRec
			EXEC util.spzCheckAgentOutstanding @pUpperAgentCodeIn, @pYearMth, 'Y'

		END
		ELSE BEGIN
			Select @sOldAgentCount = count(*), @sOldAgentCodeIn = max(wAgentCodeIn), @sOldAgentCName = max(wCName)  
				From dbo.mAgent 
				Where wType ='AGENT' And wStatus In ('A','I')
					And (wAgentCode = @pOldAgentCode or wAgentCode_Src = @pOldAgentCode or wAgentCode_Old = @pOldAgentCode)
			Select @sNewAgentCount = count(*), @sNewAgentCodeIn = max(a.wAgentCodeIn), @sNewAgentCName = max(a.wCName) 
				From dbo.mAgent a
				Where a.wType ='AGENT' And a.wStatus In ('A','I')
					And (a.wAgentCode = @pNewAgentCode or a.wAgentCode_Src = @pNewAgentCode	or a.wAgentCode_Old = @pNewAgentCode)
			---
			IF (@sOldAgentCount = 0 or @sNewAgentCount = 0) BEGIN
				set @pRtnCode = 2
				set @pErrMessage = 'Old/New AgentCode Not found (' + @pOldAgentCode +','+@pNewAgentCode +')'
				raiserror (@pErrMessage, 11, 1)
				
			END
			IF (@sOldAgentCount > 1 or @sNewAgentCount > 1) BEGIN
				set @pRtnCode = 3
				set @pErrMessage = 'Old/New AgentCode More Than One (' + @pOldAgentCode +','+@pNewAgentCode +')'
				raiserror (@pErrMessage, 11, 1)
				
			END
			---
			INSERT INTO #sAgentRec
			EXEC util.spzCheckAgentOutstanding @sOldAgentCodeIn, @pYearMth, 'N'
		END
	END
	ELSE BEGIN
		INSERT INTO #sAgentRec
		EXEC util.spzCheckAgentOutstanding  @pAgentCodeInCheck, @pYearMth, 'N'
	END

--Select * from #sTmpLevelList; ;
	------------------------------------------------		
	DECLARE @sBeginTranCount INT
	IF (@pIsUpdate ='Y' And @sIsNormalFlow = 'Y') BEGIN
		-- skip RecalAgentIOU
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipRecalAgentIOU' as varbinary(128))
		set Context_info @sContext_info	

		-- Keep the Last Trancount
		SET @sBeginTranCount = @@trancount
		---------------------------------
		BEGIN TRY
			BEGIN TRAN	
			--------------
			--- At Last Process, Run RecalAgentIOU
			IF (Select count(*) from #sUpdateTypeList Where wType = 'IOU') >0 BEGIN
				WITH cteAllIOUTran AS (
				    SELECT wAgentCodeIn, wAgentCodeInRoll, wRefNo, wTranType, wStatus, RowID FROM dbo.eIOUTran AS eit
				    --UNION ALL
				    --SELECT wAgentCodeIn, wAgentCodeInRoll, wRefNo, wTranType, wStatus, RowID FROM arch.vwIOUTran AS vit
				),
				cteAllIOUPenalty AS (
				    SELECT wIOURid, wMType, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wAgentCodeIn FROM dbo.eIOUPenalty AS eip
				    --UNION ALL
				    --SELECT wIOURid, wMType, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wAgentCodeIn FROM arch.vwIOUPenalty AS vip
				)
				Update u Set u.wAgentCodeIn = @sNewAgentCodeIn,
							 u.wAgentCodeInRoll = (CASE WHEN wAgentCodeInRoll = @sOldAgentCodeIn THEN @sNewAgentCodeIn ELSE wAgentCodeInRoll END)
					From cteAllIOUTran u
					Where u.wAgentCodeIn = @sOldAgentCodeIn 
						  And (u.wRefNo In (Select wRefNo from cteAllIOUTran
											Where wTranType In ('IO','SO','CIO','PO') And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
								Or
								u.RowID In (select i.wIOURid from cteAllIOUPenalty i 
											 Where i.wMType = 'IOU' And (i.wYearMth) <= @pYearMth And i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
													And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
													And i.wAgentCodeIn = @sOldAgentCodeIn)
								)

				--凍M
				;WITH cteAllCapitalTranFreezeDtl AS (
				    SELECT wIOUAgentCodeIn, wIOUType, wIOURid FROM dbo.eCapitalTranFreezeDtl AS ectfd
				    --UNION ALL
				    --SELECT wIOUAgentCodeIn, wIOUType, wIOURid FROM arch.vwCapitalTranFreezeDtl AS vctfd
				),
				cteAllIOUTran AS (
				    SELECT RowID, wAgentCodeIn FROM dbo.eIOUTran AS eit
				    --UNION ALL
				    --SELECT RowID, wAgentCodeIn FROM arch.vwIOUTran AS vit
				)
				Update e Set e.wIOUAgentCodeIn = @sNewAgentCodeIn
					From cteAllCapitalTranFreezeDtl e
					Where e.wIOUAgentCodeIn = @sOldAgentCodeIn And 
						wIOUType = 'IOU' And e.wIOURid In (Select RowID From cteAllIOUTran Where wAgentCodeIn = @sNewAgentCodeIn)
			END
			--------------
			--- At Last Process, Run RecalAgentIOU
			IF (Select count(*) from #sUpdateTypeList Where wType = N'營運U') >0 BEGIN
				WITH cteAllSpecialIOUTran AS (
				    SELECT wAgentCodeIn, wAgentCodeInRoll, wRefNo, wTranType, wStatus, RowID, wType FROM dbo.eSpecialIOUTran AS esit
				    --UNION ALL
				    --SELECT wAgentCodeIn, wAgentCodeInRoll, wRefNo, wTranType, wStatus, RowID, wType FROM arch.vwSpecialIOUTran AS vsit
				),
				cteAllIOUPenalty AS (
				    SELECT wIOURid, wMType, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wAgentCodeIn FROM dbo.eIOUPenalty AS eip
				    --UNION ALL
				    --SELECT wIOURid, wMType, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wAgentCodeIn FROM arch.vwIOUPenalty AS vip
				)
				Update u Set u.wAgentCodeIn = @sNewAgentCodeIn,
							 u.wAgentCodeInRoll = (CASE WHEN wAgentCodeInRoll = @sOldAgentCodeIn THEN @sNewAgentCodeIn ELSE wAgentCodeInRoll END)
					From cteAllSpecialIOUTran u
					Where u.wAgentCodeIn = @sOldAgentCodeIn And wType='Y' 
						  And (u.wRefNo In (Select wRefNo from cteAllSpecialIOUTran 
											Where wType='Y' And wTranType In ('IO','SO','CIO','TSO') And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
								Or
								u.RowID In (select i.wIOURid from cteAllIOUPenalty i 
											 Where i.wMType = 'Y' And (i.wYearMth) <= @pYearMth And i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
													And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
													And i.wAgentCodeIn = @sOldAgentCodeIn)
							   )
			END
			--------------
			--- At Last Process, Run RecalAgentIOU
			IF (Select count(*) from #sUpdateTypeList Where wType = N'海外U') >0 BEGIN
				WITH cteAllSpecialIOUTran AS (
				    SELECT wAgentCodeIn, wAgentCodeInRoll, wRefNo, wTranType, wStatus, RowID, wType FROM dbo.eSpecialIOUTran AS esit
				    --UNION ALL
				    --SELECT wAgentCodeIn, wAgentCodeInRoll, wRefNo, wTranType, wStatus, RowID, wType FROM arch.vwSpecialIOUTran AS vsit
				),
				cteAllIOUPenalty AS (
				    SELECT wIOURid, wMType, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wAgentCodeIn FROM dbo.eIOUPenalty AS eip
				    --UNION ALL
				    --SELECT wIOURid, wMType, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wAgentCodeIn FROM arch.vwIOUPenalty AS vip
				)
				Update u Set u.wAgentCodeIn = @sNewAgentCodeIn,
							 u.wAgentCodeInRoll = (CASE WHEN wAgentCodeInRoll = @sOldAgentCodeIn THEN @sNewAgentCodeIn ELSE wAgentCodeInRoll END)
					From cteAllSpecialIOUTran u
					Where u.wAgentCodeIn = @sOldAgentCodeIn And wType='F'
						  And (u.wRefNo In (Select wRefNo from cteAllSpecialIOUTran
											Where wType='F' And wTranType In ('IO','SO','CIO','TSO') And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
								Or
								u.RowID In (select i.wIOURid from cteAllIOUPenalty i 
											 Where i.wMType = 'F' And (i.wYearMth) <= @pYearMth And i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
													And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
													And i.wAgentCodeIn = @sOldAgentCodeIn)
							   )
			END
			--------------
			--- At Last Process, Run RecalAgentBalWithLineGrp_Agent
			IF (Select count(*) from #sUpdateTypeList Where wType = N'月息單') >0 BEGIN
				-- Old
				--WITH cteAllCapitalTran AS (
				--    SELECT wAgentCodeIn, wType, wRefNo, wTranType, wStatus FROM dbo.eCapitalTran AS ect
				--    --UNION ALL
				--    --SELECT wAgentCodeIn, wType, wRefNo, wTranType, wStatus FROM arch.vwCapitalTran AS vct
				--)
				--Update c Set c.wAgentCodeIn = @sNewAgentCodeIn
				--	From cteAllCapitalTran c
				--	Where c.wAgentCodeIn = @sOldAgentCodeIn And wType='M'
				--		  And c.wRefNo In (Select wRefNo from cteAllCapitalTran
				--							Where wType='M' And wTranType='CS' And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
				
				-- New
				EXEC util.spzTransferMthInterest @sOldAgentCodeIn, @sNewAgentCodeIn, '', 'Y', @pRtnCode OUTPUT, @pErrMessage OUTPUT    -- nvarchar(200)

				IF (@pRtnCode > 0)
				BEGIN
					raiserror (@pErrMessage, 11, 1)
				END
			END
			--------------
			--- At Last Process, Run RecalAgentBalWithLineGrp_Agent
			IF (Select count(*) from #sUpdateTypeList Where wType = N'存單') >0 BEGIN
				WITH cteAllChipTran AS (
				    SELECT wAgentCodeIn, wRefNo, wType, wTranType, wStatus FROM dbo.eChipTran AS ect
				    --UNION ALL
				    --SELECT wAgentCodeIn, wRefNo, wType, wTranType, wStatus FROM arch.vwChipTran AS vct
				)
				Update c Set c.wAgentCodeIn = @sNewAgentCodeIn
					From cteAllChipTran c
					Where c.wAgentCodeIn = @sOldAgentCodeIn And wType='I'
						  And c.wRefNo In (Select wRefNo from cteAllChipTran
											Where wType='I' And wTranType='CS' And wStatus='O' And wAgentCodeIn=@sOldAgentCodeIn)
			END
			--------------
			--- Need recal mAgentBalRollingDay, mAgentBalRollingMonth ?
			IF (Select count(*) from #sUpdateTypeList Where wType = N'轉碼') >0 BEGIN
				WITH cteAllRollTran AS (
				    SELECT wAgentCodeIn, wTranNo FROM dbo.eRollTran AS ert
				    --UNION ALL
				    --SELECT wAgentCodeIn, wTranNo FROM arch.vwRollTran AS vrt
				),
				cteAllRollTranDtl AS (
				    SELECT wTranNo, wYear, wMonth FROM dbo.eRollTranDtl AS ertd
				    --UNION ALL
				    --SELECT wTranNo, wYear, wMonth FROM arch.vwRollTranDtl AS vrtd
				)
				Update r Set r.wAgentCodeIn = @sNewAgentCodeIn
					From cteAllRollTran r
					Where r.wAgentCodeIn = @sOldAgentCodeIn
						  And r.wTranNo In (Select rt.wTranNo from cteAllRollTranDtl rd inner join cteAllRollTran rt on rt.wTranNo=rd.wTranNo 
											 Where rd.wYear+rd.wMonth =@pYearMth And rt.wAgentCodeIn=@sOldAgentCodeIn Group by rt.wTranNo)
				---
				;WITH cteAllRollTranDtl AS (
				    SELECT wAgentCodeIn, wYear, wMonth FROM dbo.eRollTranDtl AS ertd
				    --UNION ALL
				    --SELECT wAgentCodeIn, wYear, wMonth FROM arch.vwRollTranDtl AS vrtd
				)
				Update rd Set rd.wAgentCodeIn = @sNewAgentCodeIn
					From cteAllRollTranDtl rd
					Where rd.wYear+rd.wMonth =@pYearMth And rd.wAgentCodeIn=@sOldAgentCodeIn
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'消費') >0 BEGIN
				WITH cteAllExpTran AS (
				    SELECT wAgentCodeIn, wPeriodCodeIn, wExpGroup FROM dbo.eExpTran AS eet
				    --UNION ALL
				    --SELECT wAgentCodeIn, wPeriodCodeIn, wExpGroup FROM arch.vwExpTran AS vet
				)
				Update e Set e.wAgentCodeIn = @sNewAgentCodeIn
					From cteAllExpTran e
					LEFT JOIN dbo.mSettlePeriod sp ON e.wPeriodCodeIn = sp.wPeriodCodeIn
					Where e.wAgentCodeIn = @sOldAgentCodeIn 
						--AND dbo.fnGetPeriodCodeInYearMth(e.wPeriodCodeIn, 'N', 'N') = @pYearMth 
						AND sp.wYear + sp.wMonth = @pYearMth
						AND e.wExpGroup != 'UO'
			END
			--------------
			--- At Last Process, Run RecalAgentBalWithLineGrp_Agent
			IF (Select count(*) from #sUpdateTypeList Where wType = N'凍M卡') >0 BEGIN	
				-- Header
				With cteAllCapitalTran AS (
				    SELECT wAgentCodeIn, wType, ect.wIOURefNo FROM dbo.eCapitalTran AS ect
				    --UNION ALL
				    --SELECT wAgentCodeIn, wType FROM arch.vwCapitalTran AS vct
				)
				Update e Set e.wAgentCodeIn = @sNewAgentCodeIn
					From cteAllCapitalTran e
					Where e.wAgentCodeIn = @sOldAgentCodeIn And e.wType = 'F'
					AND (@pIOURefNo = '' OR e.wIOURefNo = @pIOURefNo)

				-- Detail
				;WITH cteAllCapitalTranFreezeDtl AS (
				    SELECT wAgentCodeIn, ectfd.wIOURefNo FROM dbo.eCapitalTranFreezeDtl AS ectfd
				    --UNION ALL
				    --SELECT wAgentCodeIn FROM arch.vwCapitalTranFreezeDtl AS vctfd
				)
				Update e Set e.wAgentCodeIn = @sNewAgentCodeIn
					From cteAllCapitalTranFreezeDtl e
					Where e.wAgentCodeIn = @sOldAgentCodeIn
					AND (@pIOURefNo = '' OR e.wIOURefNo = @pIOURefNo)

				--IOU Penalty
				IF	ISNULL(@pIOURefNo,'') = ''
				BEGIN
					;WITH cteAllIOUPenaltyAgentDtlTran AS (
						SELECT wAgentCodeIn FROM dbo.eIOUPenaltyAgentDtlTran AS eipadt
						--UNION ALL
						--SELECT wAgentCodeIn FROM arch.vwIOUPenaltyAgentDtlTran AS vipadt
					)
					UPDATE t Set t.wAgentCodeIn = @sNewAgentCodeIn
						FROM cteAllIOUPenaltyAgentDtlTran t 
						WHERE t.wAgentCodeIn = @sOldAgentCodeIn
				END
				ELSE
				BEGIN
					;WITH cteIOU AS (
						SELECT eit.RowID FROM dbo.eIOUTran eit 
						WHERE eit.wRefNo = @pIOURefNo AND RIGHT(eit.wTranType,1) = 'O'
					), cteIOUPenalty AS (
						SELECT eip.RowID 
						FROM dbo.eIOUPenalty eip 
						INNER JOIN cteIOU iou
						ON eip.wIOURid = iou.RowID
					), cteAllIOUPenaltyAgentDtlTran AS (
						SELECT wAgentCodeIn FROM dbo.eIOUPenaltyAgentDtlTran AS eipadt
						INNER JOIN cteIOUPenalty AS ioup
						ON eipadt.wPenaltyRID = ioup.RowID
					)

					UPDATE t Set t.wAgentCodeIn = @sNewAgentCodeIn
					FROM cteAllIOUPenaltyAgentDtlTran t 
					WHERE t.wAgentCodeIn = @sOldAgentCodeIn

				END

				--凍M SOURCE 
				;WITH cteAllCapitalTranFreezeSource AS (
				    SELECT wAgentCodeIn_Org, wRefNo, wRefRid FROM dbo.eCapitalTranFreezeSource AS ectfs
				),
				cteAllCapitalTran AS (
				    SELECT RowID, wAgentCodeIn, eit.wRefNo, eit.wIOURefNo FROM dbo.eCapitalTran AS eit WHERE eit.wType = 'F'
				)
				Update e Set e.wAgentCodeIn_Org = @sNewAgentCodeIn
					From cteAllCapitalTranFreezeSource e
					INNER JOIN cteAllCapitalTran ct
					ON e.wRefNo = ct.wRefNo
					AND e.wRefRid = ct.RowID
					Where e.wAgentCodeIn_Org = @sOldAgentCodeIn And 
						ct.wAgentCodeIn = @sNewAgentCodeIn AND
						(@pIOURefNo = '' OR ct.wIOURefNo = @pIOURefNo)


			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'前食津') >0 BEGIN	
				WITH cteAllBFTran AS (
				    SELECT wAgentCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus, wExpirePeriod FROM dbo.eBFTran AS ebt
				    --UNION ALL
				    --SELECT wAgentCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus, wExpirePeriod FROM arch.vwBFTran AS vbt
				)
				Update i Set i.wAgentCodeIn = @sNewAgentCodeIn
					From cteAllBFTran i
						inner join dbo.mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
					Where (m.wYear + m.wMonth) <= @pYearMth 
						And i.wActionType ='' And i.wItemGrp = 'DRINK' And i.wStatus = 'O'
						And i.wExpirePeriod >= @pYearMth
						And i.wAgentCodeIn = @sOldAgentCodeIn
			END
			--------------
			IF (Select count(*) from #sUpdateTypeList Where wType = N'M息') >0 BEGIN
				WITH cteAllIOUPenalty AS (
				    SELECT wAgentCodeIn, wPeriodCodeIn, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current FROM dbo.eIOUPenalty AS eip
				    --UNION ALL
				    --SELECT wAgentCodeIn, wPeriodCodeIn, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current FROM arch.vwIOUPenalty AS vip
				)
				Update i Set i.wAgentCodeIn = @sNewAgentCodeIn
					From cteAllIOUPenalty i
						inner join dbo.mSettlePeriod m on m.wPeriodCodeIn=i.wPeriodCodeIn
					Where (i.wYearMth) <= @pYearMth 
						And i.wItemType ='' And i.wActionType ='' And i.wStatus = 'O'
						And i.wDisable_Permanent != 1 And i.wDisable_Current != 1
						And i.wAgentCodeIn = @sOldAgentCodeIn
			END

			-------------------------------------------
			-- Add Log when update
			DECLARE @sContentNew	NVARCHAR(1000),
					@sUpdDt			DATETIME2(7),
					@sLogRtnCode	NVARCHAR(1000),
					@sLogErrMsg		NVARCHAR(1000)
			SET @sContentNew = 'pOldAgentCode:' + fns.ToString(@pOldAgentCode) + ','  + 
									'pOldAgentCodeIn:' + fns.ToString(@sOldAgentCodeIn) + ','  + 
									'pNewAgentCode:' + fns.ToString(@pNewAgentCode)  + ',' +
									'pNewAgentCodeIn:' + fns.ToString(@sNewAgentCodeIn) + ','  + 
									'pUpperAgentCode:' + fns.ToString(@pUpperAgentCode) + ','  + 
									'pUpdateType:' + fns.ToString(@pUpdateType) + ','  + 
									--'pTransferMarker: ' + fns.ToString(@pTransferMarker) + ',' +
									--'pTransferStore_I:' + fns.ToString (@pTransferStore_I)  + ',' +								
									--'pTransferRolling:' + fns.ToString(@pTransferRolling) + ',' +
									--'pTransferExpense:' + fns.ToString(@pTransferExpense) + ','  +
									'pYearMth:' + fns.ToString(@pYearMth) + ',' + 
									'pIsUpdate:' + fns.ToString(@pIsUpdate)
			SET @sUpdDt = GETDATE()
			--
			EXEC spa.WriteTableLog 10, N'1000000001', @sOldAgentCodeIn, @sOldAgentRid, N'spzTransferAgentTransaction', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
										   @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
			-------------------------------------------
			set @pRtnCode = 0
			set @pErrMessage = ''			
			COMMIT	

			-- Recal staging Table
			EXEC util.RecalAgentIOU @sOldAgentCodeIn
			EXEC util.RecalAgentIOU @sNewAgentCodeIn
			EXEC util.RecalAgentBalWithLineGrp_Agent 'Y', @sOldAgentCodeIn
			EXEC util.RecalAgentBalWithLineGrp_Agent 'Y', @sNewAgentCodeIn
		END TRY
		BEGIN CATCH
			DECLARE @error int, @message nvarchar(4000), @xstate int;
			SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
-- select 6, @error, @message    

			IF @xstate = -1 BEGIN
				IF @sBeginTranCount = 0
					ROLLBACK;
				ELSE BEGIN
					RAISERROR (@message, 11, 1)
					
				END
			END

			IF @xstate = 1 AND @sBeginTranCount = 0 BEGIN
				ROLLBACK
			END

			set @pRtnCode = 1
			set @pErrMessage = @message
			;
		END CATCH
	END
	--*/
	Select * from #sAgentRec Order by wAgentCode, wCanMove desc, wType;


	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
		DROP TABLE #sTmpLevelList
	IF OBJECT_ID('tempdb..#sAgentRec') IS NOT NULL 
		DROP TABLE #sAgentRec
	IF OBJECT_ID('tempdb..#sUpdateTypeList') IS NOT NULL 
		DROP TABLE #sUpdateTypeList
	IF OBJECT_ID('tempdb..#CheckUpdateTypeList') IS NOT NULL 
		DROP TABLE #CheckUpdateTypeList
END


/*
	util.spzRecalCapitalTranBBalance
		- eCapitalTran
	util.spzRecalChipTranBBalance
		- eChipTran
	util.RecalAgentIOU
		- mAgentIOU (relate eIOUTran, eSpecialIOUTran)
	util.RecalAgentBalWithLineGrp_Agent 
		- mAgentBal (relate eChipTran, eCapitalTran)
	util.RecalAgentBalRollingDay
		- mAgentBalRollingDay (relate eRollTran, eRollTranDtl, eRollTranDtlRatio)
	util.RecalAgentBalRollingMonth
		- mAgentBalRollingMonth (relate mAgentBalRollingDay)
*/
GO
