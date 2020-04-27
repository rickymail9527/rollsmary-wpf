SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[GenAllAgentAssistantContactToApps](
   /*
      版面: 同步Mary所有股東下線配對助手接觸設定到APPS設定

		DECLARE   @pErrCode INT = 0 ,
					@pErrMsg NVARCHAR(200);
		EXEC  [spa].[GenAllAgentAssistantContactToApps] 1,@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS ErrCode, @pErrMsg AS ErrMsg
   */
	  @sTestMode INT = 0,  
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sBeginTranCount INT = 0;          

    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';
	  
	BEGIN TRY
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		;WITH cteAllShareAgent AS (
		     SELECT ma.wAgentCodeIn
		     FROM RollsMary.dbo.mAgent ma
			 INNER JOIN RollsMary.dbo.mAgentBal mab ON ma.wAgentCodeIn= mab.wAgentCodeIn
			 WHERE (mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0) AND  ma.wStatus IN ('A','I') 
		),cteAllAgent AS (
		     SELECT wAgentCodeIn,wUpLvlAgentCodeIn = '' FROM  cteAllShareAgent 
		   UNION ALL 
		     SELECT ma.wAgentCodeIn,ma.wUpLvlAgentCodeIn  
			  FROM  RollsMary.dbo.mAgent ma
			  INNER JOIN cteAllShareAgent sa ON ma.wUpLvlAgentCodeIn = sa.wAgentCodeIn
			  WHERE  ma.wType = 'AGENT' AND ma.wStatus IN ('A','I') AND ma.wIsShareGrp = ''
		)
		 SELECT ISNULL(ap.RowID,0) AS RowID, ma.wAgentCodeIn AS AgentCodeIn, ProfileTranType = 'I', IsDefaultSetting = 'N',
			ISNULL(ap.IsBeforeMarkerNotify,'N') AS IsBeforeMarkerNotify, 
			ISNULL(ap.IsHoldCredit,'N') AS IsHoldCredit, 
			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.MarkerReturnDay,0),ISNULL(ap.MarkerReturnDay,0))  AS MarkerReturnDay, 
			ISNULL(mi.wValue,'N')  AS IsMappingAssistantContact,
			ISNULL(ap.IsChipIOrCashNotify,'N') AS IsChipIOrCashNotify,
            IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceiveCashCheckInSMS,'N'),ISNULL(ap.IsReceiveCashCheckInSMS,'N')) AS IsReceiveCashCheckInSMS,
			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceivePromoSMS,'N'),ISNULL(ap.IsReceivePromoSMS,'N')) AS IsReceivePromoSMS, 
			RecStatus = 'A', UpdBy = 1000000000,
			RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
		INTO #sDataSet_SyncAllAssistantContact
		FROM cteAllAgent ma
		INNER JOIN RollsMary.dbo.mDepartment dm ON dm.wCode = 'HOUSEKEEPER' AND dm.wActive = 'A'
		LEFT JOIN  RollsMary.dbo.mAgentIdentity  mi ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wDeptRid = dm.RowID AND mi.wType = 'DENY_CONTACT'
		LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap WITH(NOLOCK)
					ON ap.AgentCodeIn = ma.wAgentCodeIn
					AND ap.RecStatus = 'A'  
					AND ap.ProfileTranType = 'I'
		LEFT JOIN SUNERP.dbo.AgentProfileConditionSet aplvl WITH(NOLOCK)
					ON aplvl.AgentCodeIn = ma.wUpLvlAgentCodeIn
					AND aplvl.RecStatus = 'A'
					AND aplvl.ProfileTranType = 'D'
		WHERE ISNULL(mi.wValue,'N')  <> IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsMappingAssistantContact,'N'),ISNULL(ap.IsMappingAssistantContact,'N'))

		IF @sTestMode = 1 BEGIN
			SELECT * FROM #sDataSet_SyncAllAssistantContact 
		END

		IF EXISTS(SELECT 1 FROM #sDataSet_SyncAllAssistantContact) BEGIN
			DECLARE @sProcessJson NVARCHAR(MAX),
					@sBaseJson NVARCHAR(MAX) = N'{
										"TestMode": "0",
										"NonceToken": "",
										"LastUpdDT": "",
										"UpdDataSource": "MARY_GEN_FIRST_TIME"
										}';
			SELECT @sProcessJson = (SELECT * FROM #sDataSet_SyncAllAssistantContact FOR JSON PATH);
			EXEC SUNERP.[spa].[SetProcessAgentProfileConditionSet] @sBaseJson,@sProcessJson, 0 ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;
			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @sTestMode = 1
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
		
                -- Write Log
                EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW;
	END CATCH

	IF OBJECT_ID('tempdb..#sDataSet_SyncAllAssistantContact') IS NOT NULL
        DROP TABLE #sDataSet_SyncAllAssistantContact;	
END
GO
