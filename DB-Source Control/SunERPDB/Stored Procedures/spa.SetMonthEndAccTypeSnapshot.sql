SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMonthEndAccTypeSnapshot]
/*
  Snapshot每月底會自動生成下個月的(每天8:00 RUN)， 後面只要換身份， 或從N01->AXX， GXX，SXX時才會Update
   注： 由spa.SetProcessAgentAccTypeV4調用(IF (EOMONTH(@pDate) = @pDate) AND @pUpdDataAction = 'DAILY_ALL_AGENT'時才調用到這個SP)
  2020-05-28_17:17:36 Sync 到一熊API  對比所有的Sync, 這部分Code只RUN一次在 2020-05-31
  2020-05-28_11:03:37 月底生成Snapshot時，如果本月的Snapshot跟上月前面一位不同，並且月底時沒有升降級， 則Sync 到一熊API 
  2019-12-31_08:59:52  Skip all trigger
*/
	@pIsPreview	VARCHAR(1) = 'Y',
	@pErrCode	INT OUTPUT,
	@pErrMsg	NVARCHAR(200) OUTPUT

AS
BEGIN
	DECLARE
		@sDate			DATE = DATEADD(DAY, 1, dbo.fnUTC8Now()),
		@sYearMth		VARCHAR(6) = '',
		@sLastYearMth	VARCHAR(6) = '',--上一個月， 用于對比會籍類型有沒變， 即尊華G, 尊悅G, 尊盈A, 尊皇S

		@sUpdDT			DATETIME2(7) = dbo.fnUTC8Now(),
		@sXML			XML
    
	-- Skip all trigger, test Use
	DECLARE @sContext_info VARBINARY(128);
	SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
	SET CONTEXT_INFO @sContext_info;


	SET @sYearMth = CAST(YEAR(@sDate) AS VARCHAR(4)) + RIGHT('00' + CAST(MONTH(@sDate) AS VARCHAR(2)), 2);
	--上一個月
	SET @sLastYearMth = FORMAT(DATEADD(DAY, -1, FORMAT(@sDate,'yyyy-MM-01')), 'yyyyMM');

	IF @sYearMth = '' RETURN

	CREATE TABLE #sSpecialSet (
		AgentCodeIn			VARCHAR(14)
	)

	CREATE TABLE #sSnapshotList (
		AgentCodeIn		VARCHAR(14),
		YearMth			VARCHAR(6),
		AccountType		VARCHAR(5),
		UpdDT			DATETIME2(7),
		RecordState		VARCHAR(1)
	)


	----月底生成Snapshot時，如果本月的Snapshot跟上月前面一位不同，並且月底時沒有升降級， 則Sync
	--跟上月不同的
	CREATE TABLE #sSnapshotDiff_sne (
		AgentCodeIn 			VARCHAR(14),
		YearMth     			VARCHAR(6),
		AccountType_Snapshot	VARCHAR(10),
		LastYearMth				VARCHAR(6),
		AccountType_LastSnapshot VARCHAR(10)
	);
	--加上月底時沒有升降級
	CREATE TABLE #sAgentListSyncOtherParties_sne(
		AgentCodeIn 			VARCHAR(14),
		YearMth     			VARCHAR(6),
		AccountType_Snapshot	VARCHAR(10),
		LastYearMth				VARCHAR(6),
		AccountType_LastSnapshot VARCHAR(10)
	);


	INSERT INTO #sSpecialSet
	(
	    AgentCodeIn
	)
	SELECT 
		awpss.AgentCodeIn 
	FROM dbo.AgentWynnPointSpecialSet awpss
	WHERE 
		awpss.RecStatus = 'ACTIVE'
		AND (awpss.EffectYearMth <= @sYearMth AND (awpss.ExpiredYearMth >= @sYearMth OR awpss.ExpiredYearMth = ''))


	INSERT INTO #sSnapshotList
	(
	    AgentCodeIn,
	    YearMth,
	    AccountType,
	    UpdDT,
	    RecordState
	)
	SELECT
		ma.wAgentCodeIn,
		@sYearMth, 
		ma.wAccountType,
		@sUpdDT,
		'I'
	FROM RollsMary.dbo.mAgent ma
	WHERE ma.wType = 'AGENT'
	AND ma.wStatus IN ('A', 'I')

	UPDATE sl
	SET sl.AccountType = 'G01'	
	FROM #sSnapshotList sl
	INNER JOIN #sSpecialSet sss
		ON sss.AgentCodeIn = sl.AgentCodeIn

	DELETE sl
	FROM #sSnapshotList sl
	INNER JOIN dbo.AgentAccTypeSnapshot aats
		ON aats.AgentCodeIn = sl.AgentCodeIn
		AND aats.YearMth = sl.YearMth
		AND aats.AccountType = sl.AccountType

	UPDATE sl
	SET sl.RecordState = 'U'	
	FROM #sSnapshotList sl
	INNER JOIN dbo.AgentAccTypeSnapshot aats
		ON aats.AgentCodeIn = sl.AgentCodeIn
		AND aats.YearMth = sl.YearMth


	IF ISNULL(@pIsPreview, '') = 'Y' 
	BEGIN
		SELECT * FROM #sSnapshotList ssl
	END
	ELSE
	BEGIN
		SET @sXML = '';					
		SELECT @sXML = (
			SELECT 
				sl.AgentCodeIn,
                sl.YearMth,
                sl.AccountType,
                sl.UpdDT,
                sl.RecordState
			FROM #sSnapshotList sl
			FOR XML RAW('Record'),
				ROOT('DataSet')
			);
 
		EXEC spa.SetAgentAccTypeSnapshot @pXML = @sXML,                 -- xml
										 @pMainCompNo = 10,             -- int
										 @pTestMode = 0,               -- int
										 @pNonceToken = NULL,            -- varchar(64)
										 @pErrCode = @pErrCode OUTPUT, -- int
										 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


		--月底生成Snapshot時，如果本月的Snapshot跟上月前面一位不同，並且月底時沒有升降級， 則Sync
		--跟上月不同
		INSERT INTO #sSnapshotDiff_sne(AgentCodeIn, YearMth, AccountType_Snapshot, LastYearMth, AccountType_LastSnapshot)
			SELECT aats_cur.AgentCodeIn,aats_cur.YearMth,aats_cur.AccountType AS AccountType_Snapshot, aats_lst.YearMth, aats_lst.AccountType AS AccountType_LastSnapshot
				FROM dbo.AgentAccTypeSnapshot aats_cur
				INNER JOIN dbo.AgentAccTypeSnapshot AS aats_lst ON aats_lst.AgentCodeIn = aats_cur.AgentCodeIn AND aats_lst.YearMth = @sLastYearMth
				WHERE aats_cur.YearMth = @sYearMth  AND LEFT(aats_cur.AccountType,1) <> LEFT(aats_lst.AccountType,1) AND aats_lst.AccountType <> 'N01' ;


		 /****************************************************************************************/
		 --2020-05-28_17:17:36 這部分Code只RUN一次在 2020-05-31 
		 BEGIN
	          --5月底轉月時時，特別Handle，累積的未Sync過去(因爲月底更新Snapshot時未Sync過去)   數據來自 AgentAccType_Mthend_Sync_To_OtherPart_2020_05_27.sql
	         IF @sYearMth = '202006'
			 BEGIN
					INSERT INTO #sSnapshotDiff_sne(AgentCodeIn, YearMth, AccountType_Snapshot, LastYearMth, AccountType_LastSnapshot)
						 SELECT  AgentCodeIn,@sYearMth, '', '',''
							FROM SUNERP_Log.dbo.AgentAccTypeLogDtl aatld
							WHERE aatld.UpdDataAction = 'MonthEnd_Sync_OtherAPI_Data202005' and aatld.CrtTimestamp = '2020-05-28 17:04:11.9318702'
	
			 END
		 END
		 --END 2020-05-28_17:17:36 這部分Code只RUN一次在 2020-05-31， 
		/****************************************************************************************/

		--並且月底沒有升降級
		INSERT INTO #sAgentListSyncOtherParties_sne(AgentCodeIn, YearMth, AccountType_Snapshot, LastYearMth, AccountType_LastSnapshot)
			SELECT snd.AgentCodeIn, snd.YearMth, snd.AccountType_Snapshot, snd.LastYearMth, snd.AccountType_LastSnapshot
			FROM #sSnapshotDiff_sne snd
			LEFT JOIN Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv ON eaattv.wAgentCodeIn = snd.AgentCodeIn AND eaattv.wDate = CAST(@sUpdDT AS DATE) and eaattv.wUpdDataAction = 'DAILY_ALL_AGENT'
			WHERE eaattv.wAgentCodeIn IS NULL;

		--寫AgentAccType to AgentAccTypeLogDtl
		INSERT INTO SUNERP_Log.dbo.AgentAccTypeLogDtl(CrtTimestamp, Remark, AgentCodeIn, UpdDataAction,  SysRemark, CalUpKeepJson,  BatchNo, UpdDataSource, UpdDataTableName, UpdDataTableRid, UpdBy,
				LevelDateFm, LevelDateTo, MemberDateFm, MemberDateTo, AccountTypeFm, AccountTypeTo)
			SELECT @sUpdDT, Remark = CONCAT(N'月底生成Snapshot時，如果本月的Snapshot跟上月前面一位不同，並且月底時沒有升降級， 則Sync_', CONVERT(VARCHAR(10),@sUpdDT)),t.AgentCodeIn, 
						'MonthEnd_Snapshot_SyncOthPart',SysRemark = CONCAT('MonthEnd_Snapshot_SyncOthPart_', CONVERT(VARCHAR(10),@sUpdDT),N''), 
				(SELECT * FROM #sAgentListSyncOtherParties_sne  WHERE AgentCodeIn = aat.AgentCodeIn FOR JSON PATH ),0,
				'spa.SetMonthEndAccTypeSnapshot','AgentAccType',aat.AgentCodeIn, UpdBy = 0,
				aat.LevelDate,aat.LevelDate, aat.MemberDate, aat.MemberDate, aat.AccountType, aat.AccountType
				FROM #sAgentListSyncOtherParties_sne t 
				INNER JOIN SUNERP.dbo.AgentAccType AS aat ON t.AgentCodeIn = aat.AgentCodeIn

		DECLARE @sSyncOtherPartAgentListJson NVARCHAR(max);
		SELECT @sSyncOtherPartAgentListJson = (SELECT DISTINCT ss.AgentCodeIn AS wAgentCodeIn FROM #sAgentListSyncOtherParties_sne AS ss  FOR JSON PATH);
		EXEC Rollsmary.util.SynAgentListToOtherParties @sSyncOtherPartAgentListJson, '',''

	END


	IF OBJECT_ID('tempdb..#sSpecialSet') IS NOT NULL 
		DROP TABLE #sSpecialSet
	IF OBJECT_ID('tempdb..#sSnapshotDiff_sne') IS NOT NULL 
		DROP TABLE #sSnapshotDiff_sne
	IF OBJECT_ID('tempdb..#sAgentListSyncOtherParties_sne') IS NOT NULL
		DROP TABLE #sAgentListSyncOtherParties_sne;
	IF OBJECT_ID('tempdb..#sSnapshotList') IS NOT NULL
		DROP TABLE #sSnapshotList;
END
GO
