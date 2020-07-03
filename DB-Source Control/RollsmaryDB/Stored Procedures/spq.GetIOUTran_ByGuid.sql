SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetIOUTran_ByGuid]
	/*
	Date : 2016-07-15
	Page : MarkerDtlV2
	版面: 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸
	2020-06-23_15:10:56 OP#38950 新增現金M單利息到期日 [wTTLPenalty_CH_ExpiryDate](多張單取最小)

	EXEC [spq].[GetIOUTran_ByGuid] '20160714181806397_2900_STC'
	EXEC [spq].[GetIOUTran_ByGuid] '20200629112617100_1000_STC'
*/
	@pGuid VARCHAR(30)
AS
BEGIN
	--dbml
	/*
	DECLARE @GetIOUTran_ByGuid_Result TABLE (
		[wAgentCodeIn] VARCHAR(14),
		[wAgentCode_Display] NVARCHAR(30),
		[RowID] BIGINT not null,
		[wRefNo] VARCHAR(15),
		[wDisplayAmount] NUMERIC(18, 4) NOT NULL,
		[wAmount] NUMERIC(18, 4) NOT NULL,
		[wPendingAmount] NUMERIC(18, 4) NOT NULL,		
		[wMaxIOUHoldAmt] NUMERIC(18,4) NOT NULL,   
		[wPenaltyRtnAmount] NUMERIC(18, 4) NOT NULL,
		[wPenaltyAmount] NUMERIC(18, 4) NOT NULL,		     
		[wTranType] VARCHAR(5),
		[wRollSource] VARCHAR(15),
		[wContractNo] NVARCHAR(50),
		[wTTLPendingAmount] NUMERIC(18, 4) NOT NULL,
		[wTTLMaxIOUHoldAmt] NUMERIC(18,4) NOT NULL,
		[wTTLPenalty] NUMERIC(18, 4) NOT NULL,
		[wTTLPenalty_CH_ExpiryDate] DATE, --OP#38950 個人借貸利息到期日
		[wCreditDay] INT NOT NULL,
		[wPenaltyRate] NUMERIC(18, 4),
		[wBadDebt] VARCHAR(1),
		[wConditionType] VARCHAR(10)
		)

	SELECT *
	FROM @GetIOUTran_ByGuid_Result

	RETURN
	--*/

	CREATE TABLE #GetIOUTran_ByGuid_Result (
		[wAgentCodeIn] VARCHAR(14),
		[wAgentCode_Display] NVARCHAR(30),
		[RowID] BIGINT,
		[wRefNo] VARCHAR(15),
		[wDisplayAmount] NUMERIC(18, 4) NOT NULL,
		[wAmount] NUMERIC(18, 4),
		[wPendingAmount] NUMERIC(18, 4),
		[wMaxIOUHoldAmt] NUMERIC(18,4),
		[wPenaltyRtnAmount] NUMERIC(18, 4),
		[wPenaltyAmount] NUMERIC(18, 4),		
		[wTranType] VARCHAR(5),
		[wRollSource] VARCHAR(15),
		[wContractNo] NVARCHAR(50),
		[wTTLPendingAmount] NUMERIC(18, 4),
		[wTTLMaxIOUHoldAmt] NUMERIC(18,4) NOT NULL,
		[wTTLPenalty] NUMERIC(18, 4),
		[wTTLPenalty_CH_ExpiryDate] DATE, --個人借貸利息到期日-->多張單取最小
		[wCreditDay] INT NOT NULL,
		[wPenaltyRate] NUMERIC(18, 4),
		[wBadDebt] VARCHAR(1),
		[wConditionType] VARCHAR(10)
		)

	DECLARE @pIOUType VARCHAR(5) = 'IOU',
			@pGuid_O VARCHAR(30),
			@pTTLPendingAmount NUMERIC(18, 4) = 0,
			@pTTLMaxIOUHoldAmt NUMERIC(18, 4) = 0,
			@pTTLPenalty NUMERIC(18, 4) = 0,
			@pTTLPenalty_CH_ExpiryDate DATE; --OP#38950 新增現金M單利息到期日 [wTTLPenalty_CH_ExpiryDate](多張單取最小)

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wGuid FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wGuid FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT @pIOUType = 'SPIOU'
	FROM cteAllSpecialIOUTran
	WHERE wGuid = @pGuid


	IF @pIOUType = 'IOU'
	BEGIN

		;WITH cteAllIOUTran AS (
			 SELECT wGuid,wRefNo,wTranType FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT wGuid,wRefNo,wTranType FROM arch.vwIOUTran AS vit
		)

		SELECT @pGuid_O = iouO.wGuid FROM 		
		cteAllIOUTran iou
		INNER JOIN cteAllIOUTran iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		WHERE iou.wGuid = @pGuid;


		--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		--Cal 凍柴

		;WITH cteAllIOUTran AS (
			SELECT eit.wRefNo,eit.RowID,eit.wGuid,eit.wAgentCodeIn,eit.wMaxIOUHoldAmt,eit.wAmount,eit.wTotSetAmt,eit.wTranType,eit.wStatus FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT vit.wRefNo,vit.RowID,vit.wGuid,vit.wAgentCodeIn,vit.wMaxIOUHoldAmt,vit.wAmount,vit.wTotSetAmt,vit.wTranType,vit.wStatus FROM arch.vwIOUTran AS vit
		), cteMaxIOUHold AS (
			SELECT 
			ROW_NUMBER() OVER (ORDER BY u.wGuid) AS tmpID
			,u.wGuid AS wGuid
			,SUM(u.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt
			,SUM(u.wAmount) AS wTTLAmount
			,SUM(u.wTotSetAmt) AS wTTLTotSetAmt
			,CASE WHEN SUM(u.wMaxIOUHoldAmt) <= SUM(u.wAmount-u.wTotSetAmt) THEN SUM(u.wMaxIOUHoldAmt) ELSE SUM(u.wAmount-u.wTotSetAmt) END AS wOutStandingHoldAmt
			FROM cteAllIOUTran u
			WHERE u.wGuid = @pGuid_O
			AND RIGHT(u.wTranType,1) = 'O'
			GROUP BY u.wGuid
			HAVING SUM(u.wMaxIOUHoldAmt) > 0
			AND SUM(u.wAmount-u.wTotSetAmt) > 0
		)

		SELECT 
			mih.*,
			u.wRefNo AS wRefNo,
			u.RowID AS RowID,
			u.wAmount AS wAmount,
			u.wTotSetAmt AS wTotSetAmt,
			u.wMaxIOUHoldAmt AS wIOUHoldAmt,
			0 AS wRealMaxIOUHoldAmt
		INTO #tmpMaxIOUHold
		FROM cteMaxIOUHold mih
		LEFT JOIN cteAllIOUTran u
		ON mih.wGuid = u.wGuid
		AND u.wStatus = 'O'


		DECLARE @sLoopIndex INT = 1 ,
				@sLoopCount INT = (SELECT ISNULL(MAX(tmpID),0) FROM #tmpMaxIOUHold),
				@stmpOutStandingHoldAmt DECIMAL(18,6),@stmpOutStandingHoldAmt_Org DECIMAL(18,6)

		WHILE	@sLoopIndex <= @sLoopCount
		BEGIN
			SELECT TOP 1 @stmpOutStandingHoldAmt = tmih.wOutStandingHoldAmt,
			@stmpOutStandingHoldAmt_Org = tmih.wOutStandingHoldAmt 
			FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @sLoopIndex
	
			;WITH cteOrder AS (
				SELECT TOP 10000 *
				FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @sLoopIndex ORDER BY tmih.wTotSetAmt 
			)

			UPDATE tmih SET 
			tmih.wRealMaxIOUHoldAmt = @stmpOutStandingHoldAmt_Org - @stmpOutStandingHoldAmt 
			,@stmpOutStandingHoldAmt_Org = CASE WHEN @stmpOutStandingHoldAmt_Org != @stmpOutStandingHoldAmt THEN @stmpOutStandingHoldAmt ELSE @stmpOutStandingHoldAmt_Org END
			,@stmpOutStandingHoldAmt = CASE WHEN  @stmpOutStandingHoldAmt - wIOUHoldAmt < 0 THEN 0 ELSE @stmpOutStandingHoldAmt - wIOUHoldAmt END 
			FROM cteOrder tmih

			IF	(@stmpOutStandingHoldAmt > 0 )
			BEGIN
				;WITH cteOrder AS (
					SELECT TOP 1 *
					FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @sLoopIndex ORDER BY tmih.wRefNo desc 
				)

				UPDATE tmih SET 
				tmih.wRealMaxIOUHoldAmt = tmih.wRealMaxIOUHoldAmt + @stmpOutStandingHoldAmt 
				FROM cteOrder tmih
			END

			SET @sLoopIndex = @sLoopIndex + 1
		END

		--SELECT * FROM #tmpMaxIOUHold
	
		--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
					

		SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) 
		,@pTTLMaxIOUHoldAmt = SUM(iou.wRealMaxIOUHoldAmt)
		FROM #tmpMaxIOUHold iou WHERE iou.wGuid = @pGuid_O

		IF (SELECT COUNT(1) FROM #tmpMaxIOUHold) = 0
		BEGIN

			;WITH cteAllIOUTran AS (
				SELECT eit.RowID,eit.wGuid,eit.wAmount,eit.wTotSetAmt FROM dbo.eIOUTran AS eit
				 UNION ALL
				 SELECT vit.RowID,vit.wGuid,vit.wAmount,vit.wTotSetAmt FROM arch.vwIOUTran AS vit
			)

			SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) FROM cteAllIOUTran iou WHERE iou.wGuid = @pGuid_O

		END

		SET @pTTLPendingAmount = ISNULL(@pTTLPendingAmount,0)
		SET @pTTLMaxIOUHoldAmt = ISNULL(@pTTLMaxIOUHoldAmt,0)


		--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

		;WITH cteAllIOUPenalty AS 
	    (
		SELECT eip.wInAmt,eip.wTotSettleAmt,eip.wIOURid,eip.wRefNo,eip.wStatus FROM dbo.eIOUPenalty AS eip
		-- UNION ALL
		-- SELECT vip.wInAmt,vip.wTotSettleAmt,vip.wIOURid,vip.wRefNo,vip.wStatus FROM arch.vwIOUPenalty AS vip
	    ),
		cteAllIOUTran AS (
		  SELECT eit.RowID,eit.wRefNo,eit.wGuid FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT vit.RowID,vit.wRefNo,vit.wGuid FROM arch.vwIOUTran AS vit
		)
		SELECT @pTTLPenalty = SUM(ioup.wInAmt - ioup.wTotSettleAmt) FROM cteAllIOUTran iou
		INNER JOIN cteAllIOUPenalty ioup
		ON iou.RowID = ioup.wIOURid
		AND iou.wRefNo = ioup.wRefNo
		WHERE iou.wGuid = @pGuid_O
		AND ioup.wStatus = 'O'
		AND (ioup.wInAmt - ioup.wTotSettleAmt) > 0

		--OP#38950 個人借貸利息到期日
		;WITH cteAllIOUPenalty AS 
	    (
			SELECT eip.wInAmt,eip.wTotSettleAmt,eip.wIOURid,eip.wRefNo,eip.wStatus, eip.wPeriodCodeIn FROM dbo.eIOUPenalty AS eip
		-- UNION ALL
		-- SELECT vip.wInAmt,vip.wTotSettleAmt,vip.wIOURid,vip.wRefNo,vip.wStatus FROM arch.vwIOUPenalty AS vip
	    ),
		cteAllIOUTran AS (
		  SELECT eit.RowID,eit.wRefNo,eit.wGuid, eit.wIOUType, eit.wCreditDay, eit.wCheckOutDateTime, eit.wCurDateTime, eit.wPeriodCodeIn  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT vit.RowID,vit.wRefNo,vit.wGuid, vit.wIOUType, vit.wCreditDay, vit.wCheckOutDateTime, vit.wCurDateTime, vit.wPeriodCodeIn  FROM arch.vwIOUTran AS vit
		)
		SELECT @pTTLPenalty_CH_ExpiryDate = --MIN(DATEADD(MONTH,1, DATEADD(DAY,iou.wCreditDay,ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)))) -- 多張單取最小
			MIN(DATEADD(MONTH,1, DATEADD(DAY,iou.wCreditDay,
									 DATEADD(MONTH,DATEDIFF(MONTH,CAST(SUBSTRING(iou.wPeriodCodeIn,4,6) +'01' AS DATE),CAST(SUBSTRING(ioup.wPeriodCodeIn,4,6) + '01' AS DATE)),ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) --借款日期 + 罰息週期的月份差
                           )))

			FROM cteAllIOUTran iou
			INNER JOIN cteAllIOUPenalty ioup
				ON iou.RowID = ioup.wIOURid AND iou.wRefNo = ioup.wRefNo
			WHERE iou.wGuid = @pGuid_O
			AND ioup.wStatus = 'O'
			AND (ioup.wInAmt - ioup.wTotSettleAmt) > 0
			AND iou.wIOUType = 'CH';



		;WITH cteAllIOUPenalty AS 
	     (
		  SELECT eip.wInAmt,eip.wTotSettleAmt,eip.wIOURid,eip.wRefNo,eip.wStatus FROM dbo.eIOUPenalty AS eip
		--   UNION ALL
		--   SELECT vip.wInAmt,vip.wTotSettleAmt,vip.wIOURid,vip.wRefNo,vip.wStatus FROM arch.vwIOUPenalty AS vip
	     ),
		cteAllIOUTran AS (
		  SELECT eit.RowID,eit.wRefNo,eit.wGuid,eit.wCreditAgentCodeIn,eit.wAmount,eit.wTotSetAmt,eit.wPenaltyRtnAmount,eit.wTranType,
		  eit.wRollSource,eit.wIOUType,eit.wCashIOUContractNo,eit.wIOUContractNo,eit.wCreditDay,eit.wPenaltyRate,eit.wBadDebt,eit.wConditionType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT vit.RowID,vit.wRefNo,vit.wGuid,vit.wCreditAgentCodeIn,vit.wAmount,vit.wTotSetAmt,vit.wPenaltyRtnAmount,vit.wTranType,
		  vit.wRollSource,vit.wIOUType,vit.wCashIOUContractNo,vit.wIOUContractNo,vit.wCreditDay,vit.wPenaltyRate,vit.wBadDebt,vit.wConditionType FROM arch.vwIOUTran AS vit
		),
		ctePenalty AS (
			SELECT iou.wRefNo, SUM(ioup.wInAmt - ioup.wTotSettleAmt) AS wPenalty FROM cteAllIOUTran iou
			INNER JOIN cteAllIOUPenalty ioup
			ON iou.RowID = ioup.wIOURid
			AND iou.wRefNo = ioup.wRefNo
			WHERE iou.wGuid = @pGuid_O
			AND ioup.wStatus = 'O'
			AND (ioup.wInAmt - ioup.wTotSettleAmt) > 0
			GROUP BY iou.wRefNo
		)

		INSERT INTO #GetIOUTran_ByGuid_Result(wAgentCodeIn, wAgentCode_Display, RowID, wRefNo, wDisplayAmount, wAmount, wPendingAmount, wMaxIOUHoldAmt, wPenaltyRtnAmount, wPenaltyAmount, wTranType, wRollSource, wContractNo, wTTLPendingAmount, wTTLMaxIOUHoldAmt, wTTLPenalty, wTTLPenalty_CH_ExpiryDate, wCreditDay, wPenaltyRate, wBadDebt, wConditionType)
		SELECT iou.wCreditAgentCodeIn AS wAgentCodeIn,
			ag.wAgentCode_Display,
			iou.RowID,
			iou.wRefNo,
			iou.wAmount - iou.wTotSetAmt AS wDisplayAmount,
			iou.wAmount,
			iouO.wAmount - iouO.wTotSetAmt AS wPendingAmount,
			ISNULL(mh.wRealMaxIOUHoldAmt,0) AS wMaxIOUHoldAmt,
			iou.wPenaltyRtnAmount,
			ISNULL(cp.wPenalty,0) AS wPenaltyAmount,			
			iou.wTranType,
			iou.wRollSource,
			ISNULL(CASE WHEN iou.wIOUType = 'CH' THEN iou.wCashIOUContractNo ELSE iou.wIOUContractNo END, '') AS wContractNo,
			@pTTLPendingAmount AS wTTLPendingAmount,
			@pTTLMaxIOUHoldAmt AS wTTLMaxIOUHoldAmt,
			ISNULL(@pTTLPenalty,0) AS wTTLPenalty,	
			@pTTLPenalty_CH_ExpiryDate AS wTTLPenalty_CH_ExpiryDate,
			iou.wCreditDay,
			iou.wPenaltyRate,
			iou.wBadDebt,
			iou.wConditionType
		FROM cteAllIOUTran iou
		INNER JOIN cteAllIOUTran iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		LEFT JOIN #tmpMaxIOUHold mh
		ON iou.wRefNo = mh.wRefNo
		INNER JOIN dbo.mAgent ag
		ON iou.wCreditAgentCodeIn = ag.wAgentCodeIn
		LEFT JOIN ctePenalty cp
		ON iou.wRefNo = cp.wRefNo		
		WHERE iou.wGuid = @pGuid
	END
	ELSE
	BEGIN

		;WITH cteAllIOUTran AS (
			 SELECT wGuid,wRefNo,wTranType FROM dbo.eSpecialIOUTran AS eit
			 UNION ALL
			 SELECT wGuid,wRefNo,wTranType FROM arch.vwSpecialIOUTran AS vit
		)

		SELECT @pGuid_O = iouO.wGuid FROM 
		cteAllIOUTran iou
		INNER JOIN cteAllIOUTran iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		WHERE iou.wGuid = @pGuid

		--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		--Cal 凍柴

		;WITH cteAllIOUTran AS (
			SELECT eit.wRefNo,eit.RowID,eit.wGuid,eit.wAgentCodeIn,eit.wMaxIOUHoldAmt,eit.wAmount,eit.wTotSetAmt,eit.wTranType,eit.wStatus FROM dbo.eSpecialIOUTran AS eit
			 UNION ALL
			 SELECT vit.wRefNo,vit.RowID,vit.wGuid,vit.wAgentCodeIn,vit.wMaxIOUHoldAmt,vit.wAmount,vit.wTotSetAmt,vit.wTranType,vit.wStatus FROM arch.vwSpecialIOUTran AS vit
		), cteMaxIOUHold AS (
			SELECT 
			ROW_NUMBER() OVER (ORDER BY u.wGuid) AS tmpID
			,u.wGuid AS wGuid
			,SUM(u.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt
			,SUM(u.wAmount) AS wTTLAmount
			,SUM(u.wTotSetAmt) AS wTTLTotSetAmt
			,CASE WHEN SUM(u.wMaxIOUHoldAmt) <= SUM(u.wAmount-u.wTotSetAmt) THEN SUM(u.wMaxIOUHoldAmt) ELSE SUM(u.wAmount-u.wTotSetAmt) END AS wOutStandingHoldAmt
			FROM cteAllIOUTran u
			WHERE u.wGuid = @pGuid_O
			AND RIGHT(u.wTranType,1) = 'O'
			GROUP BY u.wGuid
			HAVING SUM(u.wMaxIOUHoldAmt) > 0
			AND SUM(u.wAmount-u.wTotSetAmt) > 0
		)

		SELECT 
			mih.*,
			u.wRefNo AS wRefNo,
			u.RowID AS RowID,
			u.wAmount AS wAmount,
			u.wTotSetAmt AS wTotSetAmt,
			u.wMaxIOUHoldAmt AS wIOUHoldAmt,
			0 AS wRealMaxIOUHoldAmt
		INTO #tmpMaxIOUHold_SP
		FROM cteMaxIOUHold mih
		LEFT JOIN cteAllIOUTran u
		ON mih.wGuid = u.wGuid
		AND u.wStatus = 'O'


		DECLARE @sLoopIndex_SP INT = 1 ,
				@sLoopCount_SP INT = (SELECT ISNULL(MAX(tmpID),0) FROM #tmpMaxIOUHold_SP),
				@stmpOutStandingHoldAmt_SP DECIMAL(18,6),@stmpOutStandingHoldAmt_Org_SP DECIMAL(18,6)

		WHILE	@sLoopIndex_SP <= @sLoopCount_SP
		BEGIN
			SELECT TOP 1 @stmpOutStandingHoldAmt_SP = tmih.wOutStandingHoldAmt,
			@stmpOutStandingHoldAmt_Org_SP = tmih.wOutStandingHoldAmt 
			FROM #tmpMaxIOUHold_SP tmih WHERE tmih.tmpID = @sLoopIndex_SP
	
			;WITH cteOrder AS (
				SELECT TOP 10000 *
				FROM #tmpMaxIOUHold_SP tmih WHERE tmih.tmpID = @sLoopIndex_SP ORDER BY tmih.wTotSetAmt 
			)

			UPDATE tmih SET 
			tmih.wRealMaxIOUHoldAmt = @stmpOutStandingHoldAmt_Org_SP - @stmpOutStandingHoldAmt_SP 
			,@stmpOutStandingHoldAmt_Org_SP = CASE WHEN @stmpOutStandingHoldAmt_Org_SP != @stmpOutStandingHoldAmt_SP THEN @stmpOutStandingHoldAmt_SP ELSE @stmpOutStandingHoldAmt_Org_SP END
			,@stmpOutStandingHoldAmt_SP = CASE WHEN  @stmpOutStandingHoldAmt_SP - wIOUHoldAmt < 0 THEN 0 ELSE @stmpOutStandingHoldAmt_SP - wIOUHoldAmt END 
			FROM cteOrder tmih

			IF	(@stmpOutStandingHoldAmt_SP > 0 )
			BEGIN
				;WITH cteOrder AS (
					SELECT TOP 1 *
					FROM #tmpMaxIOUHold_SP tmih WHERE tmih.tmpID = @sLoopIndex_SP ORDER BY tmih.wRefNo desc 
				)

				UPDATE tmih SET 
				tmih.wRealMaxIOUHoldAmt = tmih.wRealMaxIOUHoldAmt + @stmpOutStandingHoldAmt_SP 
				FROM cteOrder tmih
			END

			SET @sLoopIndex_SP = @sLoopIndex_SP + 1
		END

		--SELECT * FROM #tmpMaxIOUHold_SP
	
		--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		
		SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) 
		,@pTTLMaxIOUHoldAmt = SUM(iou.wMaxIOUHoldAmt) 
		FROM #tmpMaxIOUHold_SP iou WHERE iou.wGuid = @pGuid_O

		IF (SELECT COUNT(1) FROM #tmpMaxIOUHold_SP) = 0
		BEGIN

			;WITH cteAllIOUTran AS (
				SELECT eit.RowID,eit.wGuid,eit.wAmount,eit.wTotSetAmt FROM dbo.eSpecialIOUTran AS eit
				 UNION ALL
				 SELECT vit.RowID,vit.wGuid,vit.wAmount,vit.wTotSetAmt FROM arch.vwSpecialIOUTran  AS vit
			)

			SELECT @pTTLPendingAmount = SUM(iou.wAmount - iou.wTotSetAmt) FROM cteAllIOUTran iou WHERE iou.wGuid = @pGuid_O

		END

		SET @pTTLPendingAmount = ISNULL(@pTTLPendingAmount,0)
		SET @pTTLMaxIOUHoldAmt = ISNULL(@pTTLMaxIOUHoldAmt,0)
				
		--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

		;WITH cteAllIOUPenalty AS 
	    (
		SELECT eip.wInAmt,eip.wTotSettleAmt,eip.wIOURid,eip.wRefNo,eip.wStatus FROM dbo.eIOUPenalty AS eip
		-- UNION ALL
		-- SELECT vip.wInAmt,vip.wTotSettleAmt,vip.wIOURid,vip.wRefNo,vip.wStatus FROM arch.vwIOUPenalty AS vip
	    ),
		cteAllIOUTran AS (
		  SELECT eit.RowID,eit.wRefNo,eit.wGuid FROM dbo.eSpecialIOUTran AS eit
		  UNION ALL
		  SELECT vit.RowID,vit.wRefNo,vit.wGuid FROM arch.vwSpecialIOUTran AS vit
		)
		SELECT @pTTLPenalty = SUM(ioup.wInAmt - ioup.wTotSettleAmt) 
		FROM cteAllIOUTran iou
		INNER JOIN cteAllIOUPenalty ioup
		ON iou.RowID = ioup.wIOURid
		AND iou.wRefNo = ioup.wRefNo
		WHERE iou.wGuid = @pGuid_O
		AND ioup.wStatus = 'O'
		AND (ioup.wInAmt - ioup.wTotSettleAmt) > 0

		;WITH cteAllIOUPenalty AS 
	     (
		  SELECT eip.wInAmt,eip.wTotSettleAmt,eip.wIOURid,eip.wRefNo,eip.wStatus FROM dbo.eIOUPenalty AS eip
		--   UNION ALL
		--   SELECT vip.wInAmt,vip.wTotSettleAmt,vip.wIOURid,vip.wRefNo,vip.wStatus FROM arch.vwIOUPenalty AS vip
	     ),
		cteAllIOUTran AS (
		  SELECT eit.RowID,eit.wRefNo,eit.wGuid,eit.wCreditAgentCodeIn,eit.wAmount,eit.wTotSetAmt,eit.wPenaltyRtnAmount,eit.wTranType,
		  eit.wRollSource,eit.wIOUType,eit.wCreditDay,eit.wPenaltyRate,eit.wBadDebt,eit.wConditionType FROM dbo.eSpecialIOUTran AS eit
		  UNION ALL
		  SELECT vit.RowID,vit.wRefNo,vit.wGuid,vit.wCreditAgentCodeIn,vit.wAmount,vit.wTotSetAmt,vit.wPenaltyRtnAmount,vit.wTranType,
		  vit.wRollSource,vit.wIOUType,vit.wCreditDay,vit.wPenaltyRate,vit.wBadDebt,vit.wConditionType FROM arch.vwSpecialIOUTran AS vit
		),
		ctePenalty AS (
			SELECT iou.wRefNo, SUM(ioup.wInAmt - ioup.wTotSettleAmt) AS wPenalty FROM cteAllIOUTran iou
			INNER JOIN cteAllIOUPenalty ioup
			ON iou.RowID = ioup.wIOURid
			AND iou.wRefNo = ioup.wRefNo
			WHERE iou.wGuid = @pGuid_O
			AND ioup.wStatus = 'O'
			AND (ioup.wInAmt - ioup.wTotSettleAmt) > 0
			GROUP BY iou.wRefNo
		)

		INSERT INTO #GetIOUTran_ByGuid_Result(wAgentCodeIn, wAgentCode_Display, RowID, wRefNo, wDisplayAmount, wAmount, wPendingAmount, wMaxIOUHoldAmt, wPenaltyRtnAmount, wPenaltyAmount, wTranType, 
								wRollSource, wContractNo, wTTLPendingAmount, wTTLMaxIOUHoldAmt, wTTLPenalty, wTTLPenalty_CH_ExpiryDate, wCreditDay, wPenaltyRate, wBadDebt, wConditionType)
		SELECT iou.wCreditAgentCodeIn AS wAgentCodeIn,
			ag.wAgentCode_Display,
			iou.RowID,
			iou.wRefNo,
			iou.wAmount - iou.wTotSetAmt AS wDisplayAmount,
			iou.wAmount,
			iouO.wAmount - iouO.wTotSetAmt AS wPendingAmount,
			ISNULL(mh.wRealMaxIOUHoldAmt,0) AS wMaxIOUHoldAmt,
			iou.wPenaltyRtnAmount,
			ISNULL(cp.wPenalty,0) AS wPenaltyAmount,			
			iou.wTranType,
			iou.wRollSource,
			'' AS wContractNo,
			@pTTLPendingAmount AS wTTLPendingAmount,
			@pTTLMaxIOUHoldAmt AS wTTLMaxIOUHoldAmt,
			ISNULL(@pTTLPenalty,0) AS wTTLPenalty,	
			NULL AS wTTLPenalty_CH_ExpiryDate,		
			iou.wCreditDay,
			iou.wPenaltyRate,
			iou.wBadDebt,
			iou.wConditionType
		FROM cteAllIOUTran iou
		INNER JOIN cteAllIOUTran iouO
		ON iou.wRefNo = iouO.wRefNo
		AND RIGHT(iouO.wTranType,1) = 'O'
		LEFT JOIN #tmpMaxIOUHold_SP mh
		ON iou.wRefNo = mh.wRefNo
		INNER JOIN dbo.mAgent ag
		ON iou.wCreditAgentCodeIn = ag.wAgentCodeIn
		LEFT JOIN ctePenalty cp
		ON iou.wRefNo = cp.wRefNo
		WHERE iou.wGuid = @pGuid
	END
	

	SELECT * FROM #GetIOUTran_ByGuid_Result

	IF OBJECT_ID('tempdb..#GetIOUTran_ByGuid_Result') IS NOT NULL
		DROP TABLE #GetIOUTran_ByGuid_Result
	
	IF object_id('tempdb..#tmpMaxIOUHold') IS NOT NULL
		DROP TABLE #tmpMaxIOUHold

	IF object_id('tempdb..#tmpMaxIOUHold_SP') IS NOT NULL
		DROP TABLE #tmpMaxIOUHold_SP
END





GO
