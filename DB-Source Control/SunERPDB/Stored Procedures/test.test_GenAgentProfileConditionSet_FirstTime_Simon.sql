SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [test].[test_GenAgentProfileConditionSet_FirstTime_Simon]
(
	/*
	   同步RollsMary所有股東下線的“接收現金開工信息設定”和“接收推廣信息設定”到app個人化設定
	   2019-07-15 fix bug
	   2019-08-06 Gen股東預設條件的默認設置

	   DECLARE   @pErrCode INT = 0 ,
				 @pErrMsg NVARCHAR(200);
	   EXEC  [test].[test_GenAgentProfileConditionSet_FirstTime_Simon] 0,@pErrCode OUTPUT, @pErrMsg OUTPUT
	   SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
      @pTestMode INT = 1, -- 0: 提交, 1: 測試，不提交
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sBeginTranCount INT = @@trancount,
			@sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sProcessJson NVARCHAR(MAX),
			@sBaseJson NVARCHAR(MAX)

	CREATE TABLE #Gen_AgentList(
		wAgentCodeIn VARCHAR(14),
		wUpLvlAgentCodeIn VARCHAR(14),
		wMarkerReturnDay INT
	)
	CREATE INDEX INDEX_wAgentCodeIn ON #Gen_AgentList(wAgentCodeIn)

	SELECT  @pErrCode = 0 ,
			@pErrMsg = '';

	BEGIN TRY	                
		IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

		;WITH cteShareAgent AS (
		    --股東
			SELECT ma.wAgentCodeIn ,wUpLvlAgentCodeIn = ''
			FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK)
			INNER JOIN RollsMary.dbo.mAgentBal mab ON ma.wAgentCodeIn = mab.wAgentCodeIn
			--INNER JOIN SUNERP.dbo.AgentProfileSet aps ON aps.AgentCodeIn =  ma.wAgentCodeIn AND aps.EnableAppsSetting = 'Y'
			WHERE (mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0) 
				  AND ma.wStatus IN ('A','I')
			GROUP BY ma.wAgentCodeIn
		),cteDownAgent AS (
		   --下線
		   SELECT ma.wAgentCodeIn,ma.wUpLvlAgentCodeIn
		   FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
		   INNER JOIN cteShareAgent sa ON ma.wUpLvlAgentCodeIn = sa.wAgentCodeIn
		   WHERE ma.wType = 'AGENT'
				AND ma.wStatus IN ('A','I')
				AND ma.wIsShareGrp = ''
		),cteAllAgent AS (
		   --股東和下線
		   SELECT wAgentCodeIn,wUpLvlAgentCodeIn FROM (
			   SELECT wAgentCodeIn,wUpLvlAgentCodeIn FROM cteShareAgent
			   UNION ALL
			   SELECT wAgentCodeIn,wUpLvlAgentCodeIn FROM cteDownAgent
		   ) AS data 
		   GROUP BY wAgentCodeIn,wUpLvlAgentCodeIn 
		)
		INSERT INTO #Gen_AgentList
		(
		    wAgentCodeIn,
		    wUpLvlAgentCodeIn,
			wMarkerReturnDay
		)
		SELECT  caa.wAgentCodeIn,
			   caa.wUpLvlAgentCodeIn,
			   0
		FROM cteAllAgent caa

		;WITH cteShareAgent AS(
			SELECT al.wAgentCodeIn, al.wUpLvlAgentCodeIn
			FROM #Gen_AgentList al
			WHERE al.wUpLvlAgentCodeIn = ''
		),cteDownAgent AS(
			SELECT al.wAgentCodeIn, al.wUpLvlAgentCodeIn
			FROM #Gen_AgentList al
			WHERE al.wUpLvlAgentCodeIn <> ''
		),cteShareMarkerReturnDay AS(
			SELECT csa.wAgentCodeIn,MIN(eips.wCreditDay) AS wCreditDay
			FROM cteShareAgent csa
			INNER JOIN RollsMary.dbo.eIOUPenaltySet eips ON eips.wAgentCodeIn_Share = csa.wAgentCodeIn
			WHERE eips.wStatus = 'O'
			GROUP BY csa.wAgentCodeIn
		),cteDownMarkerReturnDay AS(
			SELECT cda.wAgentCodeIn,cda.wUpLvlAgentCodeIn,MIN(eips.wCreditDay) AS wCreditDay
			FROM cteDownAgent cda
			INNER JOIN RollsMary.dbo.eIOUPenaltySet eips ON eips.wAgentCodeIn = cda.wAgentCodeIn
			WHERE eips.wStatus = 'O'
			GROUP BY cda.wAgentCodeIn,cda.wUpLvlAgentCodeIn
		),cteShareDownMinMarkerReturnDay AS(
			SELECT cdmrd.wUpLvlAgentCodeIn, MIN(cdmrd.wCreditDay) AS wCreditDay
			FROM cteDownMarkerReturnDay cdmrd
			GROUP BY cdmrd.wUpLvlAgentCodeIn
		),cteShareFinalMarkerReturnDay AS (
			SELECT csa.wAgentCodeIn, COALESCE(csmrd.wCreditDay,cdmmrd.wCreditDay,20) AS wCreditDay
			FROM cteShareAgent csa
			LEFT JOIN cteShareMarkerReturnDay csmrd ON csmrd.wAgentCodeIn = csa.wAgentCodeIn
			LEFT JOIN cteShareDownMinMarkerReturnDay cdmmrd ON cdmmrd.wUpLvlAgentCodeIn = csa.wAgentCodeIn
		),cteDownFinalMarkerReturnDay AS(
			SELECT cda.wAgentCodeIn,COALESCE(cdmrd.wCreditDay,csfmrd.wCreditDay,20) AS wCreditDay
			FROM cteDownAgent cda
			LEFT JOIN cteDownMarkerReturnDay cdmrd ON cdmrd.wAgentCodeIn = cda.wAgentCodeIn
			LEFT JOIN cteShareFinalMarkerReturnDay csfmrd ON csfmrd.wAgentCodeIn = cda.wUpLvlAgentCodeIn
		),cteAllFinalMarkerReturnDay AS(
			SELECT csfmrd.wAgentCodeIn,csfmrd.wCreditDay
			FROM cteShareFinalMarkerReturnDay csfmrd

			UNION

			SELECT cdfmrd.wAgentCodeIn,cdfmrd.wCreditDay
			FROM cteDownFinalMarkerReturnDay cdfmrd
		)
		UPDATE al
		SET al.wMarkerReturnDay = cafmrd.wCreditDay
		FROM #Gen_AgentList al
		INNER JOIN cteAllFinalMarkerReturnDay cafmrd ON cafmrd.wAgentCodeIn = al.wAgentCodeIn
        
		--把所有股東下線的RollsMary的設定和app個人化設定對比，找出設定不同的部分，同步到app個人化設定
		;WITH cteConditionSet AS (
		    --App設定
			SELECT ISNULL(ap.RowID,0) AS RowID,al.wAgentCodeIn AS AgentCodeIn, 
					IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceivePromoSMS,'Y'),ISNULL(ap.IsReceivePromoSMS,'Y')) AS IsReceivePromoSMS, 
					ISNULL(ap.IsDefaultSetting,'Y') AS IsDefaultSetting,
					ISNULL(ap.IsBeforeMarkerNotify,'Y') AS IsBeforeMarkerNotify,ISNULL(ap.IsHoldCredit,'N') AS IsHoldCredit, 
					IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.MarkerReturnDay,20),ISNULL(ap.MarkerReturnDay,0))  AS MarkerReturnDay, 
					IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsMappingAssistantContact,'Y'),ISNULL(ap.IsMappingAssistantContact,'Y')) AS IsMappingAssistantContact, 
					ISNULL(ap.IsChipIOrCashNotify,'Y') AS IsChipIOrCashNotify,
					IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceiveCashCheckInSMS,'Y'),ISNULL(ap.IsReceiveCashCheckInSMS,'Y')) AS IsReceiveCashCheckInSMS
			FROM #Gen_AgentList al 
			LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap WITH(NOLOCK)
						ON ap.AgentCodeIn = al.wAgentCodeIn
						AND ap.RecStatus = 'A'
						AND ap.ProfileTranType = 'I'
			LEFT JOIN SUNERP.dbo.AgentProfileConditionSet aplvl WITH(NOLOCK)
						ON aplvl.AgentCodeIn = al.wUpLvlAgentCodeIn
						AND aplvl.RecStatus = 'A'
						AND aplvl.ProfileTranType = 'D'
		),cteSMSGroupSet AS (
		    --RollsMary接收推廣信息設定
			SELECT al.wAgentCodeIn , wStatus = MAX(CASE WHEN ISNULL(us1.wStatus,'T') = 'T' AND ISNULL(us2.wStatus,'T') = 'T' THEN 'N' ELSE 'Y' END) 
			FROM #Gen_AgentList al 
			LEFT JOIN [RollsMary].dbo.eUsrSMSGroupSet us1 ON al.wAgentCodeIn = us1.wAgentCodeIn AND us1.wSMSGrp = 'SMS_GRP_PROMO' AND us1.wOutputType = 'APP_UO' 
			LEFT JOIN [RollsMary].dbo.eUsrSMSGroupSet us2 ON al.wAgentCodeIn = us2.wAgentCodeIn AND us2.wSMSGrp = 'SMS_GRP_PROMO' AND us2.wOutputType = 'SMS_UO' 
			GROUP BY al.wAgentCodeIn
		)
		SELECT TOP 10 ISNULL(ds.RowID,0) AS RowID, ds.AgentCodeIn, ProfileTranType = 'I', 'N' AS IsDefaultSetting, 
						ds.IsBeforeMarkerNotify, ds.IsHoldCredit,  
						ma.wMarkerReturnDay AS MarkerReturnDay, ds.IsMappingAssistantContact, ds.IsChipIOrCashNotify, 
						ISNULL(ae.wRollSMSUnderAgent,'N') AS IsReceiveCashCheckInSMS, 
						IsReceivePromoSMS = us.wStatus, 
						RecStatus = 'A', UpdBy = 0,RecordState = CASE WHEN ISNULL(ds.RowID,0) = 0 THEN 'I' ELSE 'U' END
		INTO #Gen_AgentProfileConditionSet
		FROM #Gen_AgentList ma 
		INNER JOIN cteConditionSet ds ON ds.AgentCodeIn = ma.wAgentCodeIn
		INNER JOIN cteSMSGroupSet us ON ds.AgentCodeIn = us.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mAgentExt ae  ON ds.AgentCodeIn = ae.wAgentCodeIn
		WHERE ds.IsReceivePromoSMS <> us.wStatus OR ds.IsReceiveCashCheckInSMS <> ISNULL(ae.wRollSMSUnderAgent,'N') OR (ma.wUpLvlAgentCodeIn <> '' AND ae.wStopM <> ds.IsHoldCredit) OR (ma.wUpLvlAgentCodeIn <> '' AND ma.wMarkerReturnDay <> ds.MarkerReturnDay)

		IF EXISTS(SELECT 1 FROM #Gen_AgentProfileConditionSet) BEGIN
			SELECT @sBaseJson = (SELECT 0 AS TestMode, '' AS  NonceToken, @sNow AS LastUpdDT, 'MARY_GENAGENTPROFILECONDITIONSET_FIRSTTIME' AS UpdDataSource FOR JSON PATH);
			SELECT @sProcessJson = (SELECT * FROM #Gen_AgentProfileConditionSet FOR JSON PATH);

			EXEC SUNERP.[spa].[SetProcessAgentProfileConditionSet] @sBaseJson,@sProcessJson, 0 ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
		END

		;WITH cteDownAgent AS (
			--下線
			SELECT al.wAgentCodeIn, al.wUpLvlAgentCodeIn
			FROM #Gen_AgentList al
			WHERE al.wUpLvlAgentCodeIn <> ''
		),cteCreditTran AS(
			SELECT ect.wAgentCodeIn, ect.wCurrCode, ect.wCreditCapitalAmt
			FROM RollsMary.dbo.eCreditTran ect WITH(NOLOCK)
			INNER JOIN cteDownAgent cda WITH(NOLOCK) ON cda.wAgentCodeIn = ect.wAgentCodeIn
			WHERE ect.wStatus = 'O' AND
				  ect.wCreditCapitalAmt > 0
		)
		SELECT TOP 10 ISNULL(apcs.RowID,0) AS RowID,
			   @sNow AS CrtTimestamp,
			   cct.wAgentCodeIn AS AgentCodeIn,
			   cct.wCurrCode AS CurrCode,
			   'UPDATE_CREDITAMT' AS CreditAction,
			   cct.wCreditCapitalAmt AS CreditActionAmt,
			   'A' AS RecStatus,
			   0 AS UpdBy,
			   @sNow AS UpdDT,
			   IIF(apcs.RowID IS NOT NULL,'U','I') AS RecordState
		INTO #Gen_AgentProfileCreditSet
		FROM cteCreditTran cct
		LEFT JOIN SUNERP.dbo.AgentProfileCreditSet apcs ON apcs.AgentCodeIn = cct.wAgentCodeIn AND apcs.CurrCode = cct.wCurrCode AND apcs.RecStatus = 'A'
		WHERE cct.wCreditCapitalAmt <> ISNULL(apcs.CreditAmt,0)

		IF EXISTS(SELECT 1 FROM #Gen_AgentProfileCreditSet) BEGIN
			SELECT @sBaseJson = (SELECT 0 AS TestMode, '' AS  NonceToken, @sNow AS LastUpdDT, 'MARY_GENAGENTPROFILECONDITIONSET_FIRSTTIME' AS UpdDataSource, 'N' AS IsUpdFromAPPS FOR JSON PATH);
			SELECT @sProcessJson = (SELECT * FROM #Gen_AgentProfileCreditSet FOR JSON PATH);

			SELECT '#Gen_AgentProfileCreditSet',* FROM #Gen_AgentProfileCreditSet

			EXEC SUNERP.[spa].[SetProcessAgentProfileCreditSet] @sBaseJson,@sProcessJson, 0 ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
		END


		--一定要放到最後面，因為如果在前面先run的話，會影響到下線的同步，覆蓋了現在的數據
		--所有股東需要先Gen出下線預設
		--回M數期  20
		--配對助手接觸 Y
		--接收現金開工信息 Y
		--接收公司推廣訊息 Y
		--B數最高佔成  N
		;WITH cteShareAgent AS(
			SELECT al.wAgentCodeIn,al.wMarkerReturnDay
			FROM #Gen_AgentList al
			WHERE al.wUpLvlAgentCodeIn = ''
		)
		SELECT TOP 10 0 AS RowID, csa.wAgentCodeIn AS AgentCodeIn, 'D' AS ProfileTranType, 'N' AS IsDefaultSetting, 
			   'Y' AS IsBeforeMarkerNotify, 'N' AS IsHoldCredit,  
			   csa.wMarkerReturnDay AS MarkerReturnDay, 'Y' AS IsMappingAssistantContact, 'Y' AS IsChipIOrCashNotify, 
			   'Y' AS IsReceiveCashCheckInSMS, 'Y' AS IsReceivePromoSMS, 'A' AS RecStatus,
			   0 AS UpdBy,'I' AS RecordState
		INTO #Gen_ShareAgentProfileConditionSet
		FROM cteShareAgent csa
		LEFT JOIN dbo.AgentProfileConditionSet apcs ON apcs.AgentCodeIn = csa.wAgentCodeIn AND apcs.RecStatus = 'A' AND apcs.ProfileTranType = 'D'
		WHERE apcs.RowID IS NULL

		IF EXISTS(SELECT 1 FROM #Gen_ShareAgentProfileConditionSet) BEGIN
			SELECT @sBaseJson = (SELECT 0 AS TestMode, '' AS  NonceToken, @sNow AS LastUpdDT, 'MARY_GENAGENTPROFILECONDITIONSET_FIRSTTIME' AS UpdDataSource FOR JSON PATH);
			SELECT @sProcessJson = (SELECT * FROM #Gen_ShareAgentProfileConditionSet FOR JSON PATH);

			EXEC SUNERP.[spa].[SetProcessAgentProfileConditionSet] @sBaseJson,@sProcessJson, 0 ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
		END

		--所有股東下線預設B數最高佔成為N
		;WITH cteShareAgent AS(
			SELECT al.wAgentCodeIn
			FROM #Gen_AgentList al
			WHERE al.wUpLvlAgentCodeIn = ''
		)
		SELECT TOP 10 0 AS RowID, @sNow AS CrtTimestamp, csa.wAgentCodeIn AS AgentCodeIn, 'D' AS ProfileTranType, 1 AS BaseLevel, 
			   'N' AS UseAdvanced, 'all' AS LocationGrp, 0 AS CompNo, '' AS CageCodeIn, N'' AS CanBPlayMaxRatio,
		       'A' AS RecStatus, 0 AS UpdBy, @sNow AS UpdDT, 'I' AS RecordState
		INTO #Gen_ShareAgentProfileBPlayRatio
		FROM cteShareAgent csa
		LEFT JOIN dbo.AgentProfileBPlayRatio apbpr ON apbpr.AgentCodeIn = csa.wAgentCodeIn AND apbpr.RecStatus = 'A' AND apbpr.ProfileTranType = 'D' AND apbpr.BaseLevel = 1 
		WHERE apbpr.RowID IS NULL
		IF EXISTS(SELECT 1 FROM #Gen_ShareAgentProfileBPlayRatio) BEGIN
			SELECT @sBaseJson = (SELECT 0 AS TestMode, '' AS  NonceToken, @sNow AS LastUpdDT, 'MARY_GENAGENTPROFILECONDITIONSET_FIRSTTIME' AS UpdDataSource FOR JSON PATH);
			SELECT @sProcessJson = (SELECT * FROM #Gen_ShareAgentProfileBPlayRatio FOR JSON PATH);

			EXEC SUNERP.[spa].[SetProcessAgentProfileBPlayRatio] @sBaseJson,@sProcessJson, 0 ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
		END

		IF @pTestMode = 1 BEGIN
		   SELECT * FROM #Gen_AgentProfileConditionSet

		   SELECT * FROM #Gen_AgentProfileCreditSet

		   SELECT * FROM #Gen_ShareAgentProfileConditionSet
		   
		   SELECT * FROM #Gen_ShareAgentProfileBPlayRatio
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END

	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT ,
			@sCatchErrorMessage NVARCHAR(4000) ,
			@xstate INT ,
			@sProcedureName VARCHAR(100) ,
			@sRtnCodeLog INT ,
			@sErrMessageLog NVARCHAR(4000);
        
		SET  @sErrorNum = ERROR_NUMBER();
		SET	 @sCatchErrorMessage = ERROR_MESSAGE();
		SET	 @xstate = XACT_STATE();
		SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
		IF ISNULL(@pErrCode, 0) = 0
			BEGIN
				SET @pErrCode = 999;
			END;
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
								@sCatchErrorMessage);
		
		IF @sBeginTranCount = 0
			BEGIN
				IF @xstate <> 0
					ROLLBACK;
			END;
		ELSE
			THROW;
	END CATCH

	IF OBJECT_ID('tempdb..#Gen_AgentList') IS NOT NULL
        DROP TABLE #Gen_AgentList;
	IF OBJECT_ID('tempdb..#Gen_AgentProfileConditionSet') IS NOT NULL
            DROP TABLE #Gen_AgentProfileConditionSet;
	IF OBJECT_ID('tempdb..#Gen_AgentProfileCreditSet') IS NOT NULL
            DROP TABLE #Gen_AgentProfileCreditSet;
	IF OBJECT_ID('tempdb..#Gen_ShareAgentProfileConditionSet') IS NOT NULL
            DROP TABLE #Gen_ShareAgentProfileConditionSet;
	IF OBJECT_ID('tempdb..#Gen_ShareAgentProfileBPlayRatio') IS NOT NULL
            DROP TABLE #Gen_ShareAgentProfileBPlayRatio;
END
GO
