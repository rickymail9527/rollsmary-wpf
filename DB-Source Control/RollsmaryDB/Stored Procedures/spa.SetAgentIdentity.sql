SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentIdentity] (
    /*
	   查數易 > 客戶分類
	   2019-08-13 OP#32499，同步配對助手接觸設定到APPS設定
	   2019-08-14 FIx 同步配對助手接觸BUG
	   2019-09-06 FIX 同步配對助手接觸設定 相反
    */

    @pXML		  XML,
    @pMainCompNo INT,
	@pIsReturnRowID	CHAR(1) = 'Y',
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE
	   @sThisTableName	VARCHAR(50) = 'mAgentIdentity', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sLoopStart		INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sNow			DATETIME2	  = dbo.fnUTC8Now();

    --   DECLARE @sReturnRowID TABLE (
    --   	RowID		BIGINT
    --   )

    --SELECT * FROM @sReturnRowID
    --RETURN

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  mAgentIdentity
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetAgentIdentity
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wAgentCodeIn VARCHAR(14),
			  wDeptRid BIGINT,
			  wType VARCHAR(30),
			  wValue VARCHAR(50),
			  wCurDateTime DATETIME2,
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wRemark	NVARCHAR(2000),
			  RecordState VARCHAR(1),
			  UpdateType VARCHAR(10),
			  wAuthBy	BIGINT
		   );

    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...

    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   -- Change Insert to Update if record already existing in DB
	   UPDATE sdssai
	   SET
		  sdssai.RowID = mai.RowID,
		  sdssai.RecordState = 'U'
	   FROM #sDataSet_SetAgentIdentity AS sdssai
	   INNER JOIN dbo.mAgentIdentity AS mai ON mai.wAgentCodeIn = sdssai.wAgentCodeIn AND mai.wDeptRid = sdssai.wDeptRid AND mai.wType = sdssai.wType AND sdssai.RecordState = 'I';

	   DECLARE @sGiftFreezeLogJson NVARCHAR(MAX)
	   IF EXISTS(SELECT 1 FROM #sDataSet_SetAgentIdentity WHERE wType IN ('FREEZE_GIFT', 'FREEZE_SERVICE', 'DE_FREEZE_GIFT', 'DE_FREEZE_SERVICE')) BEGIN
	   SET @sGiftFreezeLogJson = (
				SELECT
					RowID = 0, 
					AgentCodeIn = tmp.wAgentCodeIn, 
					CrtTimeStamp = tmp.wUpdDt,
					Category = IIF(tmp.wType LIKE '%GIFT', 'GIFT', 'SERVICE'),
					FreezeType = IIF(tmp.wValue = 'N' OR tmp.RecordState = 'D', CONCAT(IIF(tmp.wType LIKE 'DE_FREEZE_%', 'DE_FREEZE', 'FREEZE'), '_CANCEL'), IIF(tmp.wType LIKE 'DE_FREEZE_%', 'DE_FREEZE', 'FREEZE')),
					UpdBy = tmp.wUpdBy,
					wAuthBy = tmp.wAuthBy,
					RecordState = 'I'
				FROM
					#sDataSet_SetAgentIdentity tmp
				LEFT JOIN dbo.mAgentIdentity mai
				ON mai.RowID = (
					SELECT mai.RowID
					FROM dbo.mAgentIdentity mai
					WHERE tmp.RecordState = 'U'
					AND mai.RowID = tmp.RowID
					AND mai.wValue = tmp.wValue
				)
				WHERE 
					tmp.wType IN ('FREEZE_GIFT', 'FREEZE_SERVICE', 'DE_FREEZE_GIFT', 'DE_FREEZE_SERVICE')
				AND (
						tmp.RecordState IN ('I', 'D')
					OR	(tmp.RecordState = 'U' AND mai.RowID IS NULL)
					)
				FOR JSON AUTO
			);
	   END


	   --Checking for CF_INACTIVE, CF_NON_STANDARD
	   IF(SELECT COUNT(1) FROM #sDataSet_SetAgentIdentity ds WHERE wType IN ('CF_INACTIVE','CF_NON_STANDARD') AND ds.RecordState = 'D') > 0
	   BEGIN
			SET @pErrCode = 1
			RAISERROR(N'不能取消 合資不活躍/合資不達標, 請提出申請',16,1);				
	   END	

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetAgentIdentity))
	   BEGIN
		  IF (SELECT RecordState FROM #sDataSet_SetAgentIdentity WHERE wRowNum = @sLoopStart) = 'I'
		  BEGIN

			 INSERT INTO dbo.mAgentIdentity (	 wAgentCodeIn,
										 wDeptRid,
										 wType,
										 wValue,
										 wCurDateTime,
										 wUpdBy,
										 wUpdDt,
										 wRemark,
										 wAuthBy
									  )
			 SELECT
				-- Can use dbo.fnGetAllFieldNameInTable('mAgentIdentity','','N','N','N','') to get below string
				wAgentCodeIn,
				wDeptRid,
				wType,
				wValue,
				@sNow,
				wUpdBy,
				@sNow,
				wRemark,
				wAuthBy
			 FROM #sDataSet_SetAgentIdentity
			 WHERE wRowNum = @sLoopStart
			 -- 'STAR' AND 'HEAD' type are saved in mAgentExt
			 AND wType NOT IN ( 'HEAD')
			 ;

		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentIdentity WHERE wRowNum = @sLoopStart) = 'U'
		  BEGIN

			 UPDATE ct
			 SET
				wAgentCodeIn = tmp.wAgentCodeIn,
				wDeptRid = tmp.wDeptRid,
				wType = tmp.wType,
				wValue = tmp.wValue,
				wCurDateTime = tmp.wCurDateTime,
				wUpdBy = tmp.wUpdBy,
				wUpdDt = @sNow,
				ct.wRemark = tmp.wRemark,
				wAuthBy = tmp.wAuthBy
			 FROM dbo.mAgentIdentity ct
			 INNER JOIN #sDataSet_SetAgentIdentity tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart
			  -- 'STAR' AND 'HEAD' type are saved in mAgentExt
			 WHERE tmp.wType NOT IN ( 'HEAD')
			 ;


		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentIdentity WHERE wRowNum = @sLoopStart) = 'D'
		  BEGIN

			 UPDATE ct
			 SET
				wValue = 'N',
				wUpdBy = tmp.wUpdBy,
				wUpdDt = @sNow,
				ct.wRemark = tmp.wRemark,
				wAuthBy = tmp.wAuthBy
			 FROM dbo.mAgentIdentity ct
			 INNER JOIN #sDataSet_SetAgentIdentity tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart
			  -- 'STAR' AND 'HEAD' type are saved in mAgentExt
			 WHERE tmp.wType NOT IN ( 'HEAD');

		  END;

		  SET @sLoopStart = @sLoopStart + 1;
	   END;


	   --CF_INACTIVE Update mAgent
		IF EXISTS(SELECT * FROM #sDataSet_SetAgentIdentity WHERE wType = 'CF_INACTIVE' AND RecordState IN ('I','U'))
		BEGIN 
			UPDATE et SET et.wStatus = 'I', et.wUpdDt = dbo.fnUTC8Now(), et.wUpdBy = tmp.wUpdBy, et.wAuthBy = tmp.wAuthBy
			FROM dbo.mAgent et
			INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
			WHERE tmp.wType = 'CF_INACTIVE' AND et.wStatus = 'A'
		END;

	   -------------If Exist STAR / HEAD Type UPDATE mAgentExt
	 --  IF EXISTS(SELECT * FROM #sDataSet_SetAgentIdentity WHERE wType = 'STAR' AND RecordState = 'I')
	 --  BEGIN 
		--UPDATE et SET wMarketLevelType = 'STAR' 
		--FROM dbo.mAgentExt et
		--INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
		--WHERE tmp.wType = 'STAR'
	 --  END;

	 --  IF EXISTS(SELECT * FROM #sDataSet_SetAgentIdentity WHERE wType = 'STAR' AND RecordState = 'D')
	 --  BEGIN 
		--UPDATE et SET wMarketLevelType = 'EMPTY' 
		--FROM dbo.mAgentExt et
		--INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
		--WHERE tmp.wType = 'STAR'
	 --  END;

	   IF EXISTS(SELECT * FROM #sDataSet_SetAgentIdentity WHERE wType = 'HEAD' AND RecordState = 'I')
	   BEGIN 
		UPDATE et SET wIsPatron = 'Y' 
		FROM dbo.mAgentExt et
		INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
		WHERE tmp.wType = 'HEAD'
	   END;

	   IF EXISTS(SELECT * FROM #sDataSet_SetAgentIdentity WHERE wType = 'HEAD' AND RecordState = 'D')
	   BEGIN 
		UPDATE et SET wIsPatron = 'N' 
		FROM dbo.mAgentExt et
		INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
		WHERE tmp.wType = 'HEAD'
	   END;

		--add record status to AgentLabelIdentityHist
		DECLARE @sLabelIdentityHistXml XML

		SELECT @sLabelIdentityHistXml =
		(
			SELECT mai.wAgentCodeIn                          AS wAgentCodeIn,
				   CASE WHEN mai.wType IN ('BOSS_SPECIAL', 'BOSS_CUSTOMER') THEN 'DEVELOP' ELSE 'CAGE' END AS wDepartmentCD,
				   dbo.fnGetNowPeriodYearMonth(@pMainCompNo) AS wYearMth,
				   mai.wType								 AS wType,
				   mai.wValue                                AS wValue,
				   mai.wUpdBy                                AS wUpdBy,
				   mai.wUpdDt                                AS wUpdDt,
				   'I'                                       AS RecordState
			FROM #sDataSet_SetAgentIdentity AS sdssai
			INNER JOIN dbo.mAgentIdentity   AS mai
				ON mai.wAgentCodeIn = sdssai.wAgentCodeIn
				   AND mai.wDeptRid = sdssai.wDeptRid
				   AND mai.wType = sdssai.wType
			WHERE mai.wType IN ('BOSS_SPECIAL', 'BOSS_CUSTOMER', 'CF_INACTIVE','CF_NON_STANDARD')
			FOR XML RAW('Record'), ROOT('DataSet')
		);

		EXEC spa.SetAgentLabelIdentityHist @sLabelIdentityHistXml,
										   @pMainCompNo,
										   '',
										   @pErrCode OUTPUT,
										   @pErrMsg OUTPUT;

	   IF (@pErrCode <> 0) BEGIN
		RAISERROR (@pErrMsg, 16, 1);
	   END

	   UPDATE et SET wIsPatron = 'N' 
		FROM dbo.mAgentExt et
		INNER JOIN #sDataSet_SetAgentIdentity tmp ON et.wAgentCodeIn = tmp.wAgentCodeIn
		WHERE tmp.wType = 'HEAD'


	   --2019-08-12 OP#32499,同步配對助手接觸設定到apps  select * FROM dbo.mAgentIdentity WHERE wType = 'DENY_CONTACT'
	   IF EXISTS(SELECT 1 FROM #sDataSet_SetAgentIdentity WHERE wType = 'DENY_CONTACT' AND ISNULL(UpdateType,'') <> 'SYNC' AND (SUNERP.[dbo].[fnGetAgentIsShare](wAgentCodeIn,'Y') = 'Y' OR  SUNERP.[dbo].[fnGetAgentIsShare](wAgentCodeIn,'N') = 'Y'))
	   BEGIN
	      SELECT ISNULL(ap.RowID,0) AS RowID, mi.wAgentCodeIn AS AgentCodeIn, ProfileTranType = 'I', IsDefaultSetting = 'N',
			ISNULL(ap.IsBeforeMarkerNotify,'N') AS IsBeforeMarkerNotify, 
			ISNULL(ap.IsHoldCredit,'N') AS IsHoldCredit, 
			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.MarkerReturnDay,0),ISNULL(ap.MarkerReturnDay,0))  AS MarkerReturnDay, 
			(CASE WHEN mi.wValue = 'Y' THEN 'N' ELSE 'Y' END) AS IsMappingAssistantContact,
			ISNULL(ap.IsChipIOrCashNotify,'N') AS IsChipIOrCashNotify,
            IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceiveCashCheckInSMS,'N'),ISNULL(ap.IsReceiveCashCheckInSMS,'N')) AS IsReceiveCashCheckInSMS,
			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceivePromoSMS,'N'),ISNULL(ap.IsReceivePromoSMS,'N')) AS IsReceivePromoSMS, 
			RecStatus = 'A', UpdBy = mi.wUpdBy,
			RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
			INTO #sDataSet_SyncAssistantContact
			FROM  dbo.mAgentIdentity  mi
			INNER JOIN (SELECT wAgentCodeIn FROM #sDataSet_SetAgentIdentity 
			            WHERE (SUNERP.[dbo].[fnGetAgentIsShare](wAgentCodeIn,'Y') = 'Y' OR  SUNERP.[dbo].[fnGetAgentIsShare](wAgentCodeIn,'N') = 'Y')
								AND wType = 'DENY_CONTACT' 
								AND ISNULL(UpdateType,'') <> 'SYNC'
						GROUP BY wAgentCodeIn
			           ) smi ON mi.wAgentCodeIn = smi.wAgentCodeIn 
			INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = smi.wAgentCodeIn 
			INNER JOIN RollsMary.dbo.mDepartment dm On dm.RowID = mi.wDeptRid AND dm.wActive = 'A'
			LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap WITH(NOLOCK)
						ON ap.AgentCodeIn = ma.wAgentCodeIn
						AND ap.RecStatus = 'A'  
						AND ap.ProfileTranType = 'I'
			LEFT JOIN SUNERP.dbo.AgentProfileConditionSet aplvl WITH(NOLOCK)
						ON aplvl.AgentCodeIn = ma.wUpLvlAgentCodeIn
						AND aplvl.RecStatus = 'A'
						AND aplvl.ProfileTranType = 'D'
			WHERE mi.wType = 'DENY_CONTACT' AND dm.wCode = 'HOUSEKEEPER' AND (CASE WHEN mi.wValue = 'Y' THEN 'N' ELSE 'Y' END) <> IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsMappingAssistantContact,'N'),ISNULL(ap.IsMappingAssistantContact,'N'))

			IF EXISTS(SELECT 1 FROM #sDataSet_SyncAssistantContact) BEGIN
				DECLARE @sProcessJson NVARCHAR(MAX),
						@sBaseJson NVARCHAR(MAX) = N'{
											"TestMode": "0",
											"NonceToken": "",
											"LastUpdDT": "",
											"UpdDataSource": "MARY_SETAGENTIDENTITY"
											}';
				SELECT @sProcessJson = (SELECT * FROM #sDataSet_SyncAssistantContact FOR JSON PATH);
				EXEC SUNERP.[spa].[SetProcessAgentProfileConditionSet] @sBaseJson,@sProcessJson, 0 ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;
				IF @pErrCode <> 0 BEGIN
					RAISERROR(@pErrMsg,16,1);
				END
		    END
	   END

	   --add record to GiftFreezeLog
	   IF EXISTS(SELECT 1 FROM #sDataSet_SetAgentIdentity WHERE wType IN ('FREEZE_GIFT', 'FREEZE_SERVICE', 'DE_FREEZE_GIFT', 'DE_FREEZE_SERVICE')) BEGIN
			DECLARE @sBaseGiftFreezeLogJson NVARCHAR(MAX) = N'{
										"TestMode": "0",
										"NonceToken": "",
										"LastUpdDT": "",
										"UpdDataSource": "MARY_SETAGENTIDENTITY"
										}';


			EXEC SUNERP.[spa].[SetGiftFreezeLog] @sBaseGiftFreezeLogJson, @sGiftFreezeLogJson, 0, 'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;
			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
	   END

	   -- Return RowID affected
	   IF (@pIsReturnRowID = 'Y') BEGIN
			SELECT RowID = RowID FROM #sDataSet_SetAgentIdentity;
	   END

	   IF @sBeginTranCount = 0 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

    END TRY
    BEGIN CATCH
	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;
	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
	IF OBJECT_ID('tempdb..#sDataSet_SyncAssistantContact') IS NOT NULL
        DROP TABLE #sDataSet_SyncAssistantContact;
END;


GO
