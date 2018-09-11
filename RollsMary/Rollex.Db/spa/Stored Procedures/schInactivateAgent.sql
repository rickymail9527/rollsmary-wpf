CREATE PROCEDURE [spa].[schInactivateAgent]
AS
BEGIN
	SET NOCOUNT ON;
    --六個月內沒有交易
	--  ===> OP#6367 Date: 2017-01-10 Cancel the condition  --->而存款少於$500

	WITH cte6MonthHasRolling AS (
		SELECT wAgentCodeIn, wRolling = SUM(wRolling) FROM erolltrandtl WHERE wRolldateTime >= DATEADD(MONTH, -6, GETDATE()) GROUP BY wAgentCodeIn
	),
	cteNoCreditTran AS (
		SELECT wAgentCodeIn FROM eCreditTran WITH (NOLOCK) WHERE wStatus = 'O' AND wCapitalAmt > 0  GROUP BY wAgentCodeIn
	),
	cteNoChipTran AS (
		SELECT wAgentCodeIn FROM eChipTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, GETDATE()) GROUP BY wAgentCodeIn
	),
	cteNoCapitalTran AS (
		SELECT wAgentCodeIn FROM eCapitalTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, GETDATE()) GROUP BY wAgentCodeIn
	),
	cteNoExpTran AS (
		SELECT wAgentCodeIn FROM eExpTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, GETDATE()) GROUP BY wAgentCodeIn
	),
	cteNoIOUTran AS (
		SELECT wAgentCodeIn FROM eIOUTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, GETDATE()) GROUP BY wAgentCodeIn
	),
	cteNoSIOUTran AS (
		SELECT wAgentCodeIn FROM eSpecialIOUTran WITH (NOLOCK) WHERE wCurDatetime >= DATEADD(MONTH, -6, GETDATE()) GROUP BY wAgentCodeIn
	),
	cteAgentBal AS (
		SELECT wAgentCodeIn, wStoreCashChip = SUM(ab.wStoreCashChip) FROM mAgentBal ab WITH (NOLOCK) GROUP BY wAgentCodeIn
	),
	cteChipTran AS (
		SELECT wAgentCodeIn, wCashChip = SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wCashChip) FROM eCHipTran WITH (NOLOCK) WHERE wType='I' GROUP BY wAgentCodeIn
	),
	cteIOU AS (
		SELECT wAgentCodeIn, wAmountHKD = SUM(wAmountHKD - wTotSetAmtHKD) FROM eIOUTran WITH (NOLOCK) WHERE RIGHT(wTranType, 1) = 'O' AND wStatus='O' GROUP BY wAgentCodeIn
	),
	cteSIOU AS (
		SELECT wAgentCodeIn, wAmountHKD = SUM(wAmountHKD - wTotSetAmtHKD) FROM eSpecialIOUTran WITH (NOLOCK) WHERE RIGHT(wTranType, 1) = 'O' AND wStatus='O' GROUP BY wAgentCodeIn
	),
    cteBFDrinkExp AS (
		SELECT wAgentCodeIn FROM eBFTran bf WHERE wStatus = 'O' GROUP BY wAgentCodeIn HAVING SUM(wInAmt) - SUM(wTotSetAmt) > 0
    ),
	cteExcludeLineGrp AS (
		SELECT clg.wLineGrp FROM mCompanyLineGrp clg WITH (NOLOCK) WHERE wExpireYearMth = '' and wLineGrp != ''
	)

--	SELECT 
--		a.wAgentCode_Display, a.wCName, a.wTel, ab.wStoreCashChip
	SELECT  
    	DISTINCT a.wAgentCodeIn, a.RowID		
    INTO 
    	#tmpAgentCodeIn
    FROM
		magent a WITH (NOLOCK)
	LEFT JOIN
		cte6MonthHasRolling r ON a.wAgentCodeIn = r.wAgentCOdeIn
    LEFT JOIN
    	cteNoCreditTran credit on a.wAgentCodeIn = credit.wAgentCodeIn
	LEFT JOIN
		cteNoChipTran ct ON a.wAgentCodeIn = ct.wAgentCOdeIn
	LEFT JOIN
		cteNoCapitalTran cap ON a.wAgentCodeIn = cap.wAgentCOdeIn
	LEFT JOIN
		cteNoExpTran exp ON a.wAgentCodeIn = exp.wAgentCOdeIn
	LEFT JOIN
		cteNoIOUTran iou ON a.wAgentCodeIn = iou.wAgentCOdeIn
	LEFT JOIN
		cteNoSIOUTran siou ON a.wAgentCodeIn = siou.wAgentCOdeIn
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
	WHERE
    	a.wUpdDt < DATEADD(MONTH, -6, GETDATE())
    AND
		a.wType = 'AGENT' AND a.wStatus='A' AND a.wIsShareGrp != 'Y'
	AND
		a.wAgentLevel >= 3
	AND
		r.wAgentCodeIn is null AND ct.wAgentCodeIn IS NULL AND cap.wAgentCodeIn IS NULL 
		AND exp.wAgentCodeIn IS NULL AND iou.wAgentCodeIn IS NULL AND siou.wAgentCodeIn IS NULL
		AND cti.wCashChip IS NULL AND ioub.wAmountHKD IS NULL AND sioub.wAmountHKD IS NULL
        AND credit.wAgentCodeIn IS NULL AND bf.wAgentCodeIn IS NULL
	--AND			-- OP#6367
	--	(ab.wStoreCashChip IS NULL OR ab.wStoreCashChip < 500)
	AND
		lg.wLineGrp IS NULL
    
    --SELECT a.* FROM vwagent a inner join  #tmpAgentCodeIn fil on a.wAgentCodeIn = fil.wAgentCOdeIn

	DECLARE 
    	@sAgentCodeIn 	varchar(14),
        @sNow			DATETIME2
    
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
			a.wStatus = 'I', wUpdDt = @sNow
		FROM
			mAgent a
		INNER JOIN
			#tmpAgentCodeIn aFil ON a.wAgentCodeIn = aFil.wAgentCodeIn
        

		/*************************************************/
		/******* Sync to CRM API  2015                   */
		/************************************************/
		IF isnull((Select count(*) from #tmpAgentCodeIn),0)> 0 BEGIN
			declare @dAgentCodeIn varchar(14)
			declare @dSyncCRMUrl nvarchar(3000)
			declare @dSyncUrl nvarchar(3000)		
			declare @dXmlRowId bigint
			declare @pErrCode int
			declare @pErrMsg  nvarchar(200)
			declare @pActionType varchar(1)
			declare 
					@dCRMLicKey				AS varchar(40) = '',
					@dApiName				AS varchar(50) = 'CRM_API_',
					@dDataXml				AS xml,								
					@dDataStr				AS nvarchar(max) = ''
			set @dXmlRowId=null
			set @dSyncCRMUrl =null
			set @pErrCode =0
			set @pErrMsg =''
			set @pActionType='U'
			set @dSyncCRMUrl =null
			set @dCRMLicKey  =null
			SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
			SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
			IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
			BEGIN	
				SET @dApiName = @dApiName + 'Agent'				
				-- WRITE API LOG for CRM
				DECLARE curLog CURSOR FOR 
					SELECT wAgentCodeIn, RowID FROM #tmpAgentCodeIn		
				OPEN curLog
				FETCH NEXT FROM curLog INTO @dAgentCodeIn, @dXmlRowId
				WHILE @@FETCH_STATUS = 0 BEGIN			
					SET @dSyncUrl = @dSyncCRMUrl + '/api/updateAgent'+'?key='+@dCRMLicKey						
					SET @dDataStr = '{"AgentId":"'+@dAgentCodeIn+'"}'
					EXEC [spa].[WriteApiLog] 
						@pCompNo = 10,
						@pApiName = @dApiName,
						@pQueryStr = @dSyncUrl,
						@pPostData = @dDataStr,
						@pTranType = 'O',
						@pSrc = 'MARY',
						@pResponse = '',
						@pFailCnt = 0,
						@pReferRID = @dXmlRowId,
						@pStatus = 'O',
						@pActionDt = NULL,
						@pType = 'SYNC',
						@pRtnCode = @pErrCode OUTPUT,
						@pErrMsg = @pErrMsg OUTPUT

				
					FETCH NEXT FROM curLog INTO @dAgentCodeIn, @dXmlRowId
				END 
				CLOSE curLog;
				DEALLOCATE curLog;
			END
		END
		/**********************************************************/    
	
	COMMIT 	
	
	IF OBJECT_ID('tempdb..#tmpAgentCodeIn') IS NOT NULL
		DROP TABLE #tmpAgentCodeIn
END