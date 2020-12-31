SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[schInactivateAgent]
AS
BEGIN
	SET NOCOUNT ON;
    --六個月內沒有交易
	--  ===> OP#6367 Date: 2017-01-10 Cancel the condition  --->而存款少於$500
	/*
		- 六個月內沒有 以下交易 (包括In, out)
			轉碼
			存卡 (唔包 回贈)
			存單
			個人借貸
			月息單
			凍結存款
			凍結借貸
			股本存款
			團M存款
			消費
			IOU
			營運IOU
			海外IOU
		- 以下沒有餘數/欠數
			存單
			前積分 (不包 已過期)
			IOU
			營運IOU
			海外IOU
			前欠費	
		- 無任何 批額
	*/

	DECLARE @sCheckDate DATETIME = GETDATE()
	DECLARE @sPointExpirePeriod VARCHAR(6)

	SET @sPointExpirePeriod = (SELECT wYear+wMonth FROM mSettlePeriod WHERE wCompNo = 10 And CAST(@sCheckDate AS DATE) Between wStartDate AND wEndDate)
	IF @sPointExpirePeriod IS NULL BEGIN
		SET @sPointExpirePeriod = CONVERT(VARCHAR(6), GETDATE(), 112)
	END

	-----------------------------------------------------------------
	;WITH 
	cte6MonthHasRolling AS (
		--OP#13418
		SELECT mabrd.wAgentCodeIn
		FROM dbo.mAgentBalRollingDay mabrd
		WHERE mabrd.wDate >= DATEADD(MONTH, - 6, @sCheckDate) AND mabrd.wDate <= CAST(@sCheckDate AS DATE)
			AND (
				mabrd.wRollingAPlayHKD > 0
				OR mabrd.wRollingBPlayHKD > 0
				OR mabrd.wRollingInstantSettledAPlayHKD > 0
				OR mabrd.wRollingInstantSettledBPlayHKD > 0
				OR mabrd.wForeignTranHKD > 0
				)
		GROUP BY mabrd.wAgentCodeIn

		--SELECT wAgentCodeIn, wRolling = SUM(wRolling) FROM dbo.eRollTranDtl WHERE wRolldateTime >= DATEADD(MONTH, -6, GETDATE()) GROUP BY wAgentCodeIn
	),
	cteNoCreditTran AS (
		--OP#13418
		SELECT wAgentCodeIn FROM dbo.eCreditTran WITH (NOLOCK) 
		WHERE wStatus = 'O' AND (wCapitalAmt > 0 OR wCashLoanAmt > 0 OR wCreditAmt > 0 OR wCreditAmtForeign > 0 OR wCreditAmtYellow > 0 OR wCreditCapitalAmt > 0 
				OR wForeignCapitalAmt > 0 OR wMasterCasinoCreditAmt > 0 OR wMthInterestAmt > 0) 
		GROUP BY wAgentCodeIn

		--SELECT wAgentCodeIn FROM dbo.eCreditTran WITH (NOLOCK) WHERE wStatus = 'O' AND (wCapitalAmt > 0) GROUP BY wAgentCodeIn
	),
	cteNoChipTran AS (
		SELECT wAgentCodeIn FROM dbo.eChipTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, @sCheckDate)  AND wCurDatetime <= @sCheckDate
				AND ISNULL(wIsInterest,'') !='Y'
		GROUP BY wAgentCodeIn
	),
	cteNoCapitalTran AS (
		SELECT wAgentCodeIn FROM dbo.eCapitalTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, @sCheckDate) AND wCurDatetime <= @sCheckDate 
		GROUP BY wAgentCodeIn
	),
	cteNoExpTran AS (
		SELECT wAgentCodeIn FROM dbo.eExpTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, @sCheckDate) AND wCurDatetime <= @sCheckDate 
		GROUP BY wAgentCodeIn
	),
	cteNoIOUTran AS (
		SELECT wAgentCodeIn FROM dbo.eIOUTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, @sCheckDate) AND wCurDatetime <= @sCheckDate 
		GROUP BY wAgentCodeIn
	),
	cteNoSIOUTran AS (
		SELECT wAgentCodeIn FROM dbo.eSpecialIOUTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, @sCheckDate) AND wCurDatetime <= @sCheckDate 
		GROUP BY wAgentCodeIn
	),
	cteAgentBal AS (
		SELECT ab.wAgentCodeIn, wStoreCashChip = SUM(ab.wStoreCashChip) FROM dbo.mAgentBal ab WITH (NOLOCK) GROUP BY ab.wAgentCodeIn
	),
	cteChipTran AS (
		SELECT wAgentCodeIn, wCashChip = SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wCashChip) FROM dbo.eChipTran WITH (NOLOCK) 
		WHERE wType='I' AND wStatus='O' 
		GROUP BY wAgentCodeIn
	),
	cteIOU AS (
		SELECT wAgentCodeIn, wAmountHKD = SUM(wAmountHKD - wTotSetAmtHKD) FROM dbo.eIOUTran WITH (NOLOCK) 
		WHERE RIGHT(wTranType, 1) = 'O' AND wStatus='O' 
		GROUP BY wAgentCodeIn
	),
	cteSIOU AS (
		SELECT wAgentCodeIn, wAmountHKD = SUM(wAmountHKD - wTotSetAmtHKD) FROM dbo.eSpecialIOUTran WITH (NOLOCK) 
		WHERE RIGHT(wTranType, 1) = 'O' AND wStatus='O' 
		GROUP BY wAgentCodeIn
	),
    cteBFDrinkExp AS (
		SELECT bf.wAgentCodeIn FROM dbo.eBFTran bf 
		WHERE bf.wStatus = 'O' AND bf.wActionType !='ADJ' AND (wExpirePeriod = '' Or wExpirePeriod >=@sPointExpirePeriod)
		GROUP BY bf.wAgentCodeIn HAVING SUM(bf.wInAmt) - SUM(bf.wTotSetAmt) > 0
    ),
	cteExcludeLineGrp AS (
		SELECT clg.wLineGrp FROM dbo.mCompanyLineGrp clg WITH (NOLOCK) 
		WHERE clg.wExpireYearMth = '' and clg.wLineGrp != ''
	)

--	SELECT 
--		a.wAgentCode_Display, a.wCName, a.wTel, ab.wStoreCashChip
	SELECT  
    	DISTINCT a.wAgentCodeIn, a.RowID		
    INTO 
    	#tmpAgentCodeIn
    FROM
		dbo.mAgent a WITH (NOLOCK)
	LEFT JOIN
		cte6MonthHasRolling r ON a.wAgentCodeIn = r.wAgentCodeIn
    LEFT JOIN
    	cteNoCreditTran credit on a.wAgentCodeIn = credit.wAgentCodeIn
	LEFT JOIN
		cteNoChipTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn
	LEFT JOIN
		cteNoCapitalTran cap ON a.wAgentCodeIn = cap.wAgentCodeIn
	LEFT JOIN
		cteNoExpTran exp ON a.wAgentCodeIn = exp.wAgentCodeIn
	LEFT JOIN
		cteNoIOUTran iou ON a.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN
		cteNoSIOUTran siou ON a.wAgentCodeIn = siou.wAgentCodeIn
	LEFT JOIN
		cteExcludeLineGrp lg ON a.wLineGrp = lg.wLineGrp
	LEFT JOIN
		cteAgentBal ab ON a.wAgentCodeIn = ab.wAgentCodeIn
	LEFT JOIN
		cteChipTran cti ON a.wAgentCodeIn = cti.wAgentCodeIn
	LEFT JOIN
		cteIOU ioub ON a.wAgentCodeIn = ioub.wAgentCodeIn
	LEFT JOIN
		cteSIOU sioub ON a.wAgentCodeIn = sioub.wAgentCodeIn
    LEFT JOIN
    	cteBFDrinkExp bf ON a.wAgentCodeIn = bf.wAgentCodeIn
	WHERE a.wUpdDt < DATEADD(MONTH, - 6, GETDATE())
		AND a.wType = 'AGENT'
		AND a.wStatus = 'A'
		AND a.wIsShareGrp != 'Y'
		AND a.wAgentLevel >= 3
		AND r.wAgentCodeIn IS NULL
		AND ct.wAgentCodeIn IS NULL
		AND cap.wAgentCodeIn IS NULL
		AND exp.wAgentCodeIn IS NULL
		AND iou.wAgentCodeIn IS NULL
		AND siou.wAgentCodeIn IS NULL
		AND cti.wCashChip IS NULL
		AND ioub.wAmountHKD IS NULL
		AND sioub.wAmountHKD IS NULL
		AND credit.wAgentCodeIn IS NULL
		AND bf.wAgentCodeIn IS NULL
		AND lg.wLineGrp IS NULL
	    --AND (ab.wStoreCashChip IS NULL OR ab.wStoreCashChip < 500) -- OP#6367

        --SELECT a.* FROM vwagent a inner join  #tmpAgentCodeIn fil on a.wAgentCodeIn = fil.wAgentCOdeIn

	DECLARE 
    	@sAgentCodeIn 	varchar(14),
        @sNow			DATETIME2,
	   @vXML XML;
    
    SET @sNow = dbo.fnUTC8Now();
	-- Skip all trigger
	declare @sContext_info	varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info

	BEGIN TRAN
		/* Cancel CRM2011 Old API 20160323
    	-- WRITE API LOG for CRM
		DECLARE curLog CURSOR FOR 
			SELECT wAgentCodeIn FROM #tmpAgentCodeIn
		
		OPEN curLog
		FETCH NEXT FROM curLog INTO @sAgentCodeIn

		WHILE @@FETCH_STATUS = 0 BEGIN
			EXEC [spa].[WriteApiLog]
				@pCompNo = 10,
				@pApiName = N'updateMAgent',
				@pQueryStr = N'',
				@pPostData = N'',
				@pTranType = 'O',
				@pSrc = 'DB',
				@pResponse = N'',
				@pFailCnt = 0,
				@pReferRID = @sAgentCodeIn,
				@pStatus = 'O',
				@pActionDt = NULL,
				@pType = ''
				
			FETCH NEXT FROM curLog 
			INTO @sAgentCodeIn
		END 
		CLOSE curLog;
		DEALLOCATE curLog;
		*/

        -- UPDATE agent status to 'I'
		UPDATE
			a
		SET
			a.wStatus = 'I', a.wUpdDt = @sNow
		FROM
			dbo.mAgent a
		INNER JOIN
			#tmpAgentCodeIn aFil ON a.wAgentCodeIn = aFil.wAgentCodeIn

	   /* Send SMS to MD Agent Follow via Que */
	   --SELECT @vXML = (SELECT taci.wAgentCodeIn AS pAgentCodeIn FROM #tmpAgentCodeIn AS taci FOR XML RAW('Record'), ROOT('DataSet'));

	   --EXEC [spa].[SetQueProcs] 'INACTIVEAGENTMDFOLLOW', @vXML, 0, '';
	   /* Send SMS to MD Agent Follow via Que */     

		/*************************************************/
		/******* Sync to CRM API  2015                   */
		/************************************************/
		--IF isnull((Select count(*) from #tmpAgentCodeIn),0)> 0 BEGIN
		--	declare @dAgentCodeIn varchar(14)
		--	declare @dSyncCRMUrl nvarchar(3000)
		--	declare @dSyncUrl nvarchar(3000)		
		--	declare @dXmlRowId bigint
		--	declare @pErrCode int
		--	declare @pErrMsg  nvarchar(200)
		--	declare @pActionType varchar(1)
		--	declare 
		--			@dCRMLicKey				AS varchar(40) = '',
		--			@dApiName				AS varchar(50) = 'CRM_API_',
		--			@dDataXml				AS xml,								
		--			@dDataStr				AS nvarchar(max) = ''
		--	set @dXmlRowId=null
		--	set @dSyncCRMUrl =null
		--	set @pErrCode =0
		--	set @pErrMsg =''
		--	set @pActionType='U'
		--	set @dSyncCRMUrl =null
		--	set @dCRMLicKey  =null
		--	SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
		--	SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
		--	IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
		--	BEGIN	
		--		SET @dApiName = @dApiName + 'Agent'				
		--		-- WRITE API LOG for CRM
		--		DECLARE curLog CURSOR FOR 
		--			SELECT wAgentCodeIn, RowID FROM #tmpAgentCodeIn		
		--		OPEN curLog
		--		FETCH NEXT FROM curLog INTO @dAgentCodeIn, @dXmlRowId
		--		WHILE @@FETCH_STATUS = 0 BEGIN			
		--			SET @dSyncUrl = @dSyncCRMUrl + '/api/updateAgent'+'?key='+@dCRMLicKey						
		--			SET @dDataStr = '{"AgentId":"'+@dAgentCodeIn+'"}'
		--			EXEC spa.WriteApiLog 
		--				@pCompNo = 10,
		--				@pApiName = @dApiName,
		--				@pQueryStr = @dSyncUrl,
		--				@pPostData = @dDataStr,
		--				@pTranType = 'O',
		--				@pSrc = 'MARY',
		--				@pResponse = '',
		--				@pFailCnt = 0,
		--				@pReferRID = @dXmlRowId,
		--				@pStatus = 'O',
		--				@pActionDt = NULL,
		--				@pType = 'SYNC',
		--				@pRtnCode = @pErrCode OUTPUT,
		--				@pErrMsg = @pErrMsg OUTPUT

				
		--			FETCH NEXT FROM curLog INTO @dAgentCodeIn, @dXmlRowId
		--		END 
		--		CLOSE curLog;
		--		DEALLOCATE curLog;
		--	END
		--END
		/**********************************************************/    

		--OP#34439,[一熊API] suncitygroup/account/sync,因為發現這個job一次性update了wStatus後沒有同步給一熊，加返
		DECLARE @vAgentCodeIn VARCHAR(14),
				@vAgentRowID BIGINT,
				@vQueProcsRowID BIGINT,
				@vSpParam NVARCHAR(MAX)

		DECLARE curQueProcs CURSOR FOR 
			SELECT wAgentCodeIn, RowID FROM #tmpAgentCodeIn		
		OPEN curQueProcs
		FETCH NEXT FROM curQueProcs INTO @vAgentCodeIn, @vAgentRowID
		WHILE @@FETCH_STATUS = 0 BEGIN			
			
			SET @vSpParam = '@pCompMainNo=''' + CONVERT(VARCHAR(4), 10) + '''' +
							', @pActionName=''' + 'AGENT' + '''' +
							', @pSyncRefRowID=''' + CONVERT(VARCHAR(14), @vAgentRowID) + '''' +
							', @pSyncData=NULL' +
							', @pActionType=''' + 'U' + '''' +
							', @pErrCode=@pErrCode OUTPUT' +
							', @pErrMsg=@pErrMsg OUTPUT';

			EXEC spa.GetRowID 10, 'eQueProcs', @vQueProcsRowID OUTPUT;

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
				@vQueProcsRowID ,
				10 ,
				'SYN_RECTO_OTHER_PARTIES' ,
				'spa.SynRecToOtherParties' ,
				@vSpParam ,
				'O' ,
				1000000000 ,
				@sNow ,
				1000000000 ,
				@sNow
			);
				
			FETCH NEXT FROM curQueProcs INTO @vAgentCodeIn, @vAgentRowID
		END 
		CLOSE curQueProcs;
		DEALLOCATE curQueProcs;
	
	COMMIT 	
	
	IF OBJECT_ID('tempdb..#tmpAgentCodeIn') IS NOT NULL
		DROP TABLE #tmpAgentCodeIn
END

GO
