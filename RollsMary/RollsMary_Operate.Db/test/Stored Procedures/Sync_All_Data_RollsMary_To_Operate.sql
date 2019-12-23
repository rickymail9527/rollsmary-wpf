
--RollsMary Operate sync to Operate
CREATE PROCEDURE [test].[Sync_All_Data_RollsMary_To_Operate]
/*
	-- 重要: 此操作會刪除此Db所有數據，僅用于第一次導數據，請謹慎操作.

	SELECT @@SERVERNAME AS ServerName, Db_Name() AS dbName

	EXEC  [test].[Sync_All_Data_RollsMary_To_Operate] '','',NULL,'2017-4-27 12:00'

*/
(
   @pServerName nvarchar(50),--現時ServerName =@@SERVERNAME
   @pDbName varchar(100),  --現時db Name = Db_Name()，
   @pFromDateTime  DATETIME,--開始時間,傳null時是獲取所有的數據
   @pToDateTime    DATETIME --結束時間,傳null時是獲取所有的數據

)
AS
BEGIN
	--DECLARE  	@sBeginTranCount		INT = 0,
	--			@TransactionName        VARCHAR(20) = 'TranSync_All_Data_RollsMary_To_Operate';
	--    SET @sBeginTranCount = @@trancount;

		DECLARE @smLookUp INT,
		@seAppsPushNotificationDtl INT,
		@seAppsRegistrationInfo  INT,
		@seOperateCompCredit	INT,
		@seOperateTran	 INT,
		@seOperateTranComp INT,
		@seOperateTranCustHis  INT,
		@seOperateTranDtl  INT,
		@seOperateTranDtlPhoto INT,
		@seOperateTranDtlSection INT,
		@seOperateTranIOU INT,
		@seOperateTranSettle INT,
		@seOperateTranSettleDtl INT,
		@seOperateTranSMS INT,
		@seOperateTranStaff INT,
		@seSMS INT,
		@seSMSDtl INT,
		@seSMSMessage INT,
		@seSysRetryProcess INT,
		@seSysRetryProcessDone INT,
		@seTranLog INT,
		@smOperateComp INT,
		@smOperateCompDtl INT,
		@smOperateLocationMapping INT,
		@smSeqNoOperateDtl INT,
		@smSeqNoSMSDtl INT,
		@seOperateTranDtlCapital INT;

		DECLARE @orgmLookUp INT,
		@orgeAppsPushNotificationDtl INT,
		@orgeAppsRegistrationInfo  INT,
		@orgeOperateCompCredit	INT,
		@orgeOperateTran	 INT,
		@orgeOperateTranComp INT,
		@orgeOperateTranCustHis  INT,
		@orgeOperateTranDtl  INT,
		@orgeOperateTranDtlPhoto INT,
		@orgeOperateTranDtlSection INT,
		@orgeOperateTranIOU INT,
		@orgeOperateTranSettle INT,
		@orgeOperateTranSettleDtl INT,
		@orgeOperateTranSMS INT,
		@orgeOperateTranStaff INT,
		@orgeSMS INT,
		@orgeSMSDtl INT,
		@orgeSMSMessage INT,
		@orgeSysRetryProcess INT,
		@orgeSysRetryProcessDone INT,
		@orgeTranLog INT,
		@orgmOperateComp INT,
		@orgmOperateCompDtl INT,
		@orgmOperateLocationMapping INT,
		@orgmSeqNoOperateDtl INT,
		@orgmSeqNoSMSDtl INT,
		@orgeOperateTranDtlCapital INT;

		--2017-04-27，創建個臨時表存時間範圍內的eOperateTran中的RowID
		CREATE TABLE #seOperateTranRID(
			wOperateTranRID BIGINT
		)


	BEGIN TRY
		--IF @sBeginTranCount = 0 BEGIN
  --      		BEGIN TRAN @TransactionName
		--END
		DECLARE @sDbCurrnt_Name varchar(100),
				@sCntOpCount  int,
				@sServerName nvarchar(50);
		SET @sDbCurrnt_Name = Db_Name();
		SET @sServerName = @@SERVERNAME;
		SELECT @sCntOpCount = COUNT(*) FROM eOperateTran

		IF @sDbCurrnt_Name <> @pDbName AND @sCntOpCount > 0 AND @pServerName <> @sServerName
		BEGIN
			PRINT(N'數據庫與參數的不一致，請確認:' + @sDbCurrnt_Name)
			SELECT CONCAT(@sDbCurrnt_Name,N'已有記錄:',@sCntOpCount,N',此操作會刪除此Db所有數據，請傳兩個參數') AS wMsg,
					CONCAT(N'',@sServerName) AS wParam1,
					CONCAT(N'',@sDbCurrnt_Name) AS wParam2,
					CONCAT(N'已填的參數1:',@pServerName) AS wInputParam1,
				   CONCAT(N'已填的參數2:',@pDbName) AS wInputParam1

			RETURN;

		END

		IF @pFromDateTime IS NOT NULL AND @pToDateTime IS NOT NULL AND @pFromDateTime > @pToDateTime
		BEGIN
			PRINT(N'Sync的開始時間不能大於結束時間')
			RETURN;
		END

		--插入數據到臨時表中，取出時間範圍內需要Sync的eOperateTran的RowID
		INSERT INTO #seOperateTranRID( wOperateTranRID )
		SELECT ot.RowID
		FROM [RollsMary].[dbo].[eOperateTran] ot
		INNER JOIN [RollsMary].[dbo].[eOperateTranDtl] otd ON otd.wOperateTranRID = ot.RowID
		WHERE (@pFromDateTime IS NULL OR otd.wUpdDt >= @pFromDateTime) AND
			  (@pToDateTime IS NULL OR otd.wUpdDt<= @pToDateTime)
		GROUP BY ot.RowID
		
		
		SELECT @smLookUp = COUNT(*)  FROM  [dbo].[mLookUp]
		select @seAppsPushNotificationDtl = COUNT(*) from  [dbo].[eAppsPushNotificationDtl]
		select @seAppsRegistrationInfo = COUNT(*) from [dbo].[eAppsRegistrationInfo]
		select @seOperateCompCredit = COUNT(*) from [dbo].[eOperateCompCredit]
		select @seOperateTran = COUNT(*) from [dbo].[eOperateTran]
		select @seOperateTranComp  = COUNT(*) from [dbo].[eOperateTranComp]
		select @seOperateTranCustHis = COUNT(*) from [dbo].[eOperateTranCustHis]
		select @seOperateTranDtl = COUNT(*) from [dbo].[eOperateTranDtl]
		SELECT @seOperateTranDtlPhoto = COUNT(*)  FROM [dbo].[eOperateTranDtlPhoto]
		SELECT @seOperateTranDtlSection = COUNT(*)  FROM [dbo].[eOperateTranDtlSection]
		SELECT @seOperateTranIOU = COUNT(*)  FROM [dbo].[eOperateTranIOU]
		SELECT @seOperateTranSettle = COUNT(*)  FROM [dbo].[eOperateTranSettle]
		SELECT @seOperateTranSettleDtl = COUNT(*)  FROM [dbo].[eOperateTranSettleDtl]
		SELECT @seOperateTranSMS = COUNT(*)  FROM [dbo].[eOperateTranSMS]
		SELECT @seOperateTranStaff = COUNT(*)  FROM [dbo].[eOperateTranStaff]
		SELECT @seSMS = COUNT(*)  FROM [dbo].[eSMS]
		SELECT @seSMSDtl = COUNT(*)  FROM [dbo].[eSMSDtl]
		SELECT @seSMSMessage = COUNT(*)  FROM [dbo].[eSMSMessage]
		SELECT @seSysRetryProcess = COUNT(*) FROM [dbo].[eSysRetryProcess]
		SELECT @seSysRetryProcessDone = COUNT(*) FROM [dbo].[eSysRetryProcessDone]
		SELECT @seTranLog = COUNT(*)  FROM [dbo].[eTranLog]
		SELECT @smOperateComp = COUNT(*)  FROM [dbo].[mOperateComp]
		SELECT @smOperateCompDtl = COUNT(*)  FROM [dbo].[mOperateCompDtl]
		SELECT @smOperateLocationMapping = COUNT(*)  FROM [dbo].[mOperateLocationMapping]
		SELECT @smSeqNoOperateDtl = COUNT(*)  FROM [dbo].[mSeqNoOperateDtl]
		SELECT @smSeqNoSMSDtl = COUNT(*)  FROM [dbo].[mSeqNoSMSDtl]
		SELECT @seOperateTranDtlCapital = COUNT(*) FROM [dbo].[eOperateTranDtlCapital]


		SELECT @orgmLookUp = COUNT(*)  FROM  [RollsMary].[dbo].[mLookUp]
		select @orgeAppsPushNotificationDtl = COUNT(*) from  [RollsMary].[dbo].[eAppsPushNotificationDtl]
		select @orgeAppsRegistrationInfo = COUNT(*) from [RollsMary].[dbo].[eAppsRegistrationInfo]
		select @orgeOperateCompCredit = COUNT(*) from [RollsMary].[dbo].[eOperateCompCredit]
		select @orgeOperateTran = COUNT(*) from [RollsMary].[dbo].[eOperateTran]
		select @orgeOperateTranComp  = COUNT(*) from [RollsMary].[dbo].[eOperateTranComp]
		select @orgeOperateTranCustHis = COUNT(*) from [RollsMary].[dbo].[eOperateTranCustHis]
		select @orgeOperateTranDtl = COUNT(*) from [RollsMary].[dbo].[eOperateTranDtl]
		SELECT @orgeOperateTranDtlPhoto = COUNT(*)  FROM [RollsMary].[dbo].[eOperateTranDtlPhoto]
		--SELECT @orgeOperateTranDtlSection = COUNT(*)  FROM [RollsMary].[dbo].[eOperateTranDtlSection]
		SELECT @orgeOperateTranIOU = COUNT(*)  FROM [RollsMary].[dbo].[eOperateTranIOU]
		SELECT @orgeOperateTranSettle = COUNT(*)  FROM [RollsMary].[dbo].[eOperateTranSettle]
		--SELECT @orgeOperateTranSettleDtl = COUNT(*)  FROM [RollsMary].[dbo].[eOperateTranSettleDtl]
		SELECT @orgeOperateTranSMS = COUNT(*)  FROM [RollsMary].[dbo].[eOperateTranSMS]
	--	SELECT @orgeOperateTranStaff = COUNT(*)  FROM [RollsMary].[dbo].[eOperateTranStaff]
		SELECT @orgeSMS = COUNT(*)  FROM [RollsMary].[dbo].[eSMS]
		SELECT @orgeSMSDtl = COUNT(*)  FROM [RollsMary].[dbo].[eSMSDtl]
		SELECT @orgeSMSMessage = COUNT(*)  FROM [RollsMary].[dbo].[eSMSMessage]
		SELECT @orgeSysRetryProcess = COUNT(*) FROM [RollsMary].[dbo].[eSysRetryProcess]
		SELECT @orgeSysRetryProcessDone = COUNT(*) FROM [RollsMary].[dbo].[eSysRetryProcessDone]
		SELECT @orgeTranLog = COUNT(*)  FROM [RollsMary].[dbo].[eTranLog]
		SELECT @orgmOperateComp = COUNT(*)  FROM [RollsMary].[dbo].[mOperateComp]
		SELECT @orgmOperateCompDtl = COUNT(*)  FROM [RollsMary].[dbo].[mOperateCompDtl]
		--SELECT @orgmOperateLocationMapping = COUNT(*)  FROM [RollsMary].[dbo].[mOperateLocationMapping]
		SELECT @orgmSeqNoOperateDtl = COUNT(*)  FROM [RollsMary].[dbo].[mSeqNoOperateDtl]
		SELECT @orgmSeqNoSMSDtl = COUNT(*)  FROM [RollsMary].[dbo].[mSeqNoSMSDtl]



	SELECT DB_NAME() AS dbName,'Before Sync',@smLookUp AS smLookUp, @seAppsPushNotificationDtl AS seAppsPushNotificationDtl,@seAppsRegistrationInfo AS seAppsRegistrationInfo, @seOperateCompCredit AS seOperateCompCredit, 
			@seOperateTran AS seOperateTran, @seOperateTranComp AS seOperateTranComp, @seOperateTranCustHis AS seOperateTranCustHis, @seOperateTranDtl AS seOperateTranDtl,
			@seOperateTranDtlPhoto AS seOperateTranDtlPhoto, @seOperateTranDtlSection AS seOperateTranDtlSection, 
		   @seOperateTranIOU AS seOperateTranIOU, @seOperateTranSettle AS seOperateTranSettle, @seOperateTranSettleDtl AS seOperateTranSettleDtl, @seOperateTranSMS AS seOperateTranSMS, @seOperateTranStaff AS seOperateTranStaff,
		   @seSMS AS seSMS, @seSMSDtl AS seSMSDtl, @seSMSMessage AS seSMSMessage, @seSysRetryProcess AS seSysRetryProcess, @seSysRetryProcessDone AS seSysRetryProcessDone, @seTranLog AS seTranLog, @smOperateComp AS smOperateComp, 
		   @smOperateCompDtl AS smOperateCompDtl, @smOperateLocationMapping AS smOperateLocationMapping, @smSeqNoOperateDtl AS smSeqNoOperateDtl, @smSeqNoSMSDtl AS smSeqNoSMSDtl, @seOperateTranDtlCapital AS seOperateTranDtlCapital;

   


   	ALTER TABLE [dbo].[mLookUp] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eAppsPushNotificationDtl] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eAppsRegistrationInfo] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateCompCredit] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTran] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranComp] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranCustHis] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranDtl] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranDtlPhoto] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranDtlSection] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranIOU] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranSettle] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranSettleDtl] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranSMS] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranStaff] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eSMS] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eSMSDtl] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eSMSMessage] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eSysRetryProcess] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eSysRetryProcessDone] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eTranLog]  DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[mOperateComp] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[mOperateCompDtl] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[mOperateLocationMapping] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[mSeqNoOperateDtl] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[mSeqNoSMSDtl] DISABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranDtlCapital] DISABLE TRIGGER ALL

	--Delete All Data
	DELETE [dbo].[mLookUp]
	DELETE [dbo].[eAppsPushNotificationDtl]
	DELETE [dbo].[eAppsRegistrationInfo]
	DELETE [dbo].[eOperateCompCredit]
	--DELETE [dbo].[eOperateTran] --2017-04-27 這個表需要部分Sync
	--DELETE [dbo].[eOperateTranComp] --2017-04-27 這個表需要部分Sync
	DELETE [dbo].[eOperateTranCustHis]
	--DELETE [dbo].[eOperateTranDtl] --2017-04-27 這個表需要部分Sync
	DELETE [dbo].[eOperateTranDtlPhoto]
	--DELETE [dbo].[eOperateTranDtlSection] --2017-04-27 這個表需要部分Sync
	DELETE [dbo].[eOperateTranIOU]
	--DELETE [dbo].[eOperateTranSettle] --2017-04-27 這個表需要部分Sync
	--DELETE [dbo].[eOperateTranSettleDtl] --2017-04-27 這個表需要部分Sync
	DELETE [dbo].[eOperateTranSMS]
	DELETE [dbo].[eOperateTranStaff]
	DELETE [dbo].[eSMS]
	DELETE [dbo].[eSMSDtl]
	DELETE [dbo].[eSMSMessage]
	DELETE [dbo].[eSysRetryProcess]
	DELETE [dbo].[eSysRetryProcessDone]
	DELETE [dbo].[eTranLog]
	DELETE [dbo].[mOperateComp]
	DELETE [dbo].[mOperateCompDtl]
	DELETE [dbo].[mOperateLocationMapping]
	DELETE [dbo].[mSeqNoOperateDtl]
	DELETE [dbo].[mSeqNoSMSDtl]
	DELETE [dbo].[eOperateTranDtlCapital] --2017-04-27 這個表需要部分Sync
	--DELETE [dbo].[tmpSyncSettle] --2017-04-27 這個表需要部分Sync

	--2017-04-27 有幾個表是需要部分Sync的，所以只需要delete @sFromDateTime 和 @sToDateTime之間部分就可以了
	DELETE ot
	FROM [dbo].[eOperateTran] ot
	INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = ot.RowID 

	DELETE otc
	FROM [dbo].[eOperateTranComp] otc
	INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = otc.wOperateTranRID

	DELETE otd
	FROM [dbo].[eOperateTranDtl] otd
	INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = otd.wOperateTranRID 

	DELETE otds
	FROM [dbo].[eOperateTranDtlSection] otds
	INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = otds.wOperateTranRID 

	DELETE ots
	FROM [dbo].[eOperateTranSettle] ots
	INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = ots.wOperateTranRID

	DELETE otsd
	FROM [dbo].[eOperateTranSettleDtl] otsd
	INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = otsd.wOperateTranRID

	DELETE otdc
	FROM [dbo].[eOperateTranDtlCapital] otdc
	INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = otdc.wOperateTranRID

	DELETE se
	FROM [dbo].[tmpSyncSettle] se
	INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = se.wOperateTranRID

	print('--[dbo].[mLookUp]--')
	print(sysDateTime());

	--[dbo].[mLookUp]
	SET IDENTITY_INSERT [dbo].[mLookUp] ON;
	INSERT INTO [dbo].[mLookUp](
		  [RowID]
		  ,[wType]
		  ,[wCode]
		  ,[wSeqNo]
		  ,[wTitle]
		  ,[wDescr]
		  ,[wActive]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wUserLineGrp]
		  ,[wParentCode]
		  ,[wCanEdit]
		  ,[wCanSelect]
	)
	SELECT [RowID]
		  ,[wType]
		  ,[wCode]
		  ,[wSeqNo]
		  ,[wTitle]
		  ,[wDescr]
		  ,[wActive]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wUserLineGrp]
		  ,[wParentCode]
		  ,[wCanEdit]
		  ,[wCanSelect]
	  FROM [RollsMary].[dbo].[mLookUp] WHERE wType  in('COMMTYPE','COMMTYPEDAY','COMMTYPERATE');--,'OPERATESITE','OPERATESITETAX');
   	SET IDENTITY_INSERT [dbo].[mLookUp] OFF;

	INSERT INTO [dbo].[mLookUp](
			[wType]
		  ,[wCode]
		  ,[wSeqNo]
		  ,[wTitle]
		  ,[wDescr]
		  ,[wActive]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wUserLineGrp]
		  ,[wParentCode]
		  ,[wCanEdit]
		  ,[wCanSelect]
	)
	VALUES('COMMTYPERATE_D'
		  ,'3'
		  ,1
		  ,1.8
		  ,N'營運占成佣金率月結->其他館'
		  ,'Y'
		  ,'1000000251'
		  ,GETDATE()
		  ,''
		  ,NULL
		  ,'N'
		  ,'Y');

	--[dbo].[mOperateComp] --doing
		print('--[dbo].[mOperateComp] doing--')
	print(sysDateTime());
	SET IDENTITY_INSERT [dbo].[mOperateComp] ON;
	INSERT INTO [dbo].mOperateComp([RowID]
		  ,[wCName]
		  ,[wStatus]
		  ,[wCreateDateTime]
		  ,[wRemark]
		  ,[wTerminatedDateTime]
		  ,[wMain]
		  ,[wCompGrp]
		  ,[wCompGrpMain]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wCommRate]
		  ,[wAppBidTakeRest]
		  ,[wIsOutside]
		  ,[wCredit]
		  ,[wCompGroup]
		  ,[wIsCheckCredit]
		  ,[wIsCheckCreditAddCapital]
		  ,[wCreditHoldMultiple]
		  ,[wIsMainComp]
		  ,[wIsSystem])
	SELECT [RowID]
		  ,[wCName]
		  ,[wStatus]
		  ,[wCreateDateTime]
		  ,[wRemark]
		  ,[wTerminatedDateTime]
		  ,[wMain]
		  ,[wCompGrp]
		  ,[wCompGrpMain]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wCommRate]
		  ,[wAppBidTakeRest]
		  ,[wIsOutside]
		  ,[wCredit]
		  ,[wCompGroup]
		  ,[wIsCheckCredit]
		  ,[wIsCheckCreditAddCapital]
		  ,[wCreditHoldMultiple]
		  ,[wIsMainComp],
		  'N'
	  FROM [RollsMary].[dbo].[mOperateComp]


	 DELETE [dbo].[mOperateComp]  WHERE RowID IN(99998,99999);
	INSERT [dbo].[mOperateComp] ([RowID], [wCName], [wStatus], [wCreateDateTime], [wRemark], [wTerminatedDateTime], [wMain], [wCompGrp], [wCompGrpMain], [wUpdBy], [wUpdDt], [wCommRate], [wAppBidTakeRest], [wIsOutside], [wCredit], [wCompGroup], [wIsCheckCredit], [wIsCheckCreditAddCapital], [wCreditHoldMultiple], [wIsMainComp], [wIsSystem]) 
		VALUES (99998, N'營運部', N'O', CAST(0x075075E31F64673B0B AS DateTime2), N'', NULL, 1, N'', 1, NULL, CAST(0x07C4DCE31F64673B0B AS DateTime2), CAST(0.0000 AS Numeric(18, 4)), N'Y', N'N', CAST(0.0000 AS Numeric(18, 4)), N'', N'N', N'N', CAST(1.00 AS Numeric(4, 2)), N'N', N'Y')
	INSERT [dbo].[mOperateComp] ([RowID], [wCName], [wStatus], [wCreateDateTime], [wRemark], [wTerminatedDateTime], [wMain], [wCompGrp], [wCompGrpMain], [wUpdBy], [wUpdDt], [wCommRate], [wAppBidTakeRest], [wIsOutside], [wCredit], [wCompGroup], [wIsCheckCredit], [wIsCheckCreditAddCapital], [wCreditHoldMultiple], [wIsMainComp], [wIsSystem]) 
	VALUES (99999, N'海外部', N'O', CAST(0x075075E31F64673B0B AS DateTime2), N'', NULL, 1, N'', 1, NULL, CAST(0x07C4DCE31F64673B0B AS DateTime2), CAST(0.0000 AS Numeric(18, 4)), N'Y', N'N', CAST(0.0000 AS Numeric(18, 4)), N'', N'N', N'N', CAST(1.00 AS Numeric(4, 2)), N'N', N'Y')

	SET IDENTITY_INSERT [dbo].[mOperateComp] OFF;

	print('--[dbo].[mOperateCompDtl] doing--')
	print(sysDateTime());
	--[dbo].[mOperateCompDtl]
	SET IDENTITY_INSERT [dbo].[mOperateCompDtl] ON;
	INSERT INTO [dbo].[mOperateCompDtl]([RowID]
		  ,[wOperateCompRID]
		  ,[wCurDateTime]
		  ,[wAgentCodeIn]
		  ,[wCName]
		  ,[wTelSMS]
		  ,[wRemark]
		  ,[wShare]
		  ,[wStatus]
		  ,[wTerminatedDatetime]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wCreateDateTime]
		  ,[wIsSMSShowAgent]
		  ,[wIsSMSShowAllRatio]
		  ,[wIsManagement]
		  ,[wUseAppNotify]
		  ,[wSendSMS])
	SELECT [RowID]
		  ,[wOperateCompRID]
		  ,[wCurDateTime]
		  ,[wAgentCodeIn]
		  ,[wCName]
		  ,[wTelSMS]
		  ,[wRemark]
		  ,[wShare]
		  ,[wStatus]
		  ,[wTerminatedDatetime]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wCreateDateTime]
		  ,[wIsSMSShowAgent]
		  ,[wIsSMSShowAllRatio]
		  ,[wIsManagement]
		  ,[wUseAppNotify]
		  ,[wSendSMS]
	  FROM [RollsMary].[dbo].[mOperateCompDtl];
	SET IDENTITY_INSERT [dbo].[mOperateCompDtl] OFF;
		print('--[dbo].[mSeqNoOperateDtl doing--')
	print(sysDateTime());
	--[dbo].[mSeqNoOperateDtl]
	SET IDENTITY_INSERT [dbo].[mSeqNoOperateDtl] ON;
	INSERT INTO [dbo].[mSeqNoOperateDtl](
			[RowID]
		  ,[wDate]
		  ,[wSeqNo]
		  ,[wCompNo]
	)
	SELECT [RowID]
		  ,[wDate]
		  ,[wSeqNo]
		  ,[wCompNo]
	  FROM [RollsMary].[dbo].[mSeqNoOperateDtl];
	SET  IDENTITY_INSERT [dbo].[mSeqNoOperateDtl] OFF;

		print('--[dbo].[mSeqNoSMSDtl] doing--')
	print(sysDateTime());
	--[dbo].[mSeqNoSMSDtl]
	SET  IDENTITY_INSERT [dbo].[mSeqNoSMSDtl] ON;
	INSERT INTO [dbo].[mSeqNoSMSDtl](
		[RowID]
			  ,[wRoomId]
			  ,[wTel]
			  ,[wYear]
			  ,[wMonth]
			  ,[wSeqNo]
		)
		SELECT  [RowID]
			  ,[wRoomId]
			  ,[wTel]
			  ,[wYear]
			  ,[wMonth]
			  ,[wSeqNo]
		  FROM [RollsMary].[dbo].[mSeqNoSMSDtl];
	SET IDENTITY_INSERT [dbo].[mSeqNoSMSDtl] OFF;


	--[dbo].[eAppsPushNotificationDtl]
	SET IDENTITY_INSERT [dbo].[eAppsPushNotificationDtl] ON;
	INSERT INTO [dbo].[eAppsPushNotificationDtl](
			[RowID]
			,[wAppsID]
			,[wDate]
			,[wCurDateTime]
			,[wAgentCodeIn]
			,[wRegistrationID]
			,[wType]
			,[wMessage]
			,[wPushData]
			,[wStatus])
	SELECT [RowID]
			,[wAppsID]
			,[wDate]
			,[wCurDateTime]
			,[wAgentCodeIn]
			,[wRegistrationID]
			,[wType]
			,[wMessage]
			,[wPushData]
			,[wStatus]
		FROM [RollsMary].[dbo].[eAppsPushNotificationDtl];
	SET IDENTITY_INSERT [dbo].[eAppsPushNotificationDtl] OFF;

	--[dbo].[eAppsRegistrationInfo]
	SET IDENTITY_INSERT  [dbo].[eAppsRegistrationInfo] ON;
	INSERT INTO [dbo].[eAppsRegistrationInfo](
	[RowID]
		  ,[wAppsID]
		  ,[wRegistrationID]
		  ,[wAgentCodeIn]
		  ,[wStatus]
	)
	SELECT [RowID]
		  ,[wAppsID]
		  ,[wRegistrationID]
		  ,[wAgentCodeIn]
		  ,[wStatus]
	  FROM [RollsMary].[dbo].[eAppsRegistrationInfo];
	SET IDENTITY_INSERT  [dbo].[eAppsRegistrationInfo] OFF;

			print('--[dbo].[eOperateCompCredit] doing--')
	print(sysDateTime());
	--[dbo].[eOperateCompCredit]
	--沒有設置主鍵，So，不需要以下這句SET IDENTITY_INSERT [dbo].[eOperateCompCredit] ON;
	INSERT INTO [dbo].[eOperateCompCredit](
	[RowID]
		  ,[wOperateCompRID]
		  ,[wPeriodCodeIn]
		  ,[wDate]
		  ,[wCurDateTime]
		  ,[wCredit]
		  ,[wCreditBal]
		  ,[wStatus]
		  ,[wCurrCode]
		  ,[wFxRate]
		  ,[wCreditHKD]
		  ,[wCreditBalHKD]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wRemark]
		  ,[wOperateTranRID]
	)
	SELECT [RowID]
		  ,[wOperateCompRID]
		  ,[wPeriodCodeIn]
		  ,[wDate]
		  ,[wCurDateTime]
		  ,[wCredit]
		  ,[wCreditBal]
		  ,[wStatus]
		  ,[wCurrCode]
		  ,[wFxRate]
		  ,[wCreditHKD]
		  ,[wCreditBalHKD]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wRemark]
		  ,[wOperateTranRID]
	  FROM [RollsMary].[dbo].[eOperateCompCredit]

  
  			print('--[dbo].[eOperateTran]] doing--')
	print(sysDateTime());

	--[dbo].[eOperateTran]
	SET IDENTITY_INSERT [dbo].[eOperateTran] ON;
	INSERT INTO [dbo].[eOperateTran](
	[RowID]
		  ,[wCompNo]
		  ,[wCageCodeIn]
		  ,[wCurDateTime]
		  ,[wDate]
		  ,[wShift]
		  ,[wPeriodCodeIn]
		  ,[wRefNo]
		  ,[wSPIOURefNo]
		  ,[wIntroducer]
		  ,[wAgentCodeIn]
		  ,[wCustomerRID]
		  ,[wCompCommRate]
		  ,[wStatus]
		  ,[wStatusSMS]
		  ,[wMutiplyPercentage]
		  ,[wCapitalHKD]
		  ,[wRollingHKD]
		  ,[wWinLossHKD]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wStartDate]
		  ,[wEndDate]
		  ,[wLastSeqNo]
		  ,[wCustCName]
		  ,[wIsMainIntroduce]
		  ,[wIsAllowSubmitRatio]
		  ,[wLastSubmitRatioDt]
		  ,[wOccupiedPercentage]
		  ,[wNotifiedComp]
		  ,[wRefNoOutside]
		  ,[wMultiplyOutside]
		  ,[wCompGroup]
		  ,[wIsBPlayCutOff]
		  ,[wFaceGroupGuid]
	)
	SELECT [RowID]
		  ,[wCompNo]
		  ,[wCageCodeIn]
		  ,[wCurDateTime]
		  ,[wDate]
		  ,[wShift]
		  ,[wPeriodCodeIn]
		  ,[wRefNo]
		  ,[wSPIOURefNo]
		  ,[wIntroducer]
		  ,[wAgentCodeIn]
		  ,[wCustomerRID]
		  ,[wCompCommRate]
		  ,[wStatus]
		  ,[wStatusSMS]
		  ,[wMutiplyPercentage]
		  ,[wCapitalHKD]
		  ,[wRollingHKD]
		  ,[wWinLossHKD]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wStartDate]
		  ,[wEndDate]
		  ,[wLastSeqNo]
		  ,[wCustCName]
		  ,[wIsMainIntroduce]
		  ,[wIsAllowSubmitRatio]
		  ,[wLastSubmitRatioDt]
		  ,[wOccupiedPercentage]
		  ,[wNotifiedComp]
		  ,[wRefNoOutside]
		  ,[wMultiplyOutside]
		  ,[wCompGroup]
		  ,[wIsBPlayCutOff]
		  ,NULL
		FROM [RollsMary].[dbo].[eOperateTran] ot
		INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = ot.RowID --2017-04-27 只取出需要部分
	SET IDENTITY_INSERT [dbo].[eOperateTran] OFF;

	INSERT INTO [dbo].[tmpSyncSettle](wOperateTranRID,wIsSync,wIsSettled, wCreateDate)
	SELECT RowID,'N','N',GETDATE()  
	FROM [RollsMary].[dbo].[eOperateTran] ot
	INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = ot.RowID --2017-04-27 只取出需要部分

	print('--[dbo].[eOperateTranDtl] doing--')
	print(sysDateTime());

	--[dbo].[eOperateTranDtl]
	SET IDENTITY_INSERT [dbo].[eOperateTranDtl] ON;
	INSERT INTO [dbo].[eOperateTranDtl](
		  [RowID]
		  ,[wOperateTranRID]
		  ,[wSeqNo]
		  ,[wCompNo]
		  ,[wCageCodeIn]
		  ,[wCurDateTime]
		  ,[wDate]
		  ,[wShift]
		  ,[wGunterID]
		  ,[wPeriodCodeIn]
		  ,[wGameSite]
		  ,[wGameSiteTax]
		  ,[wAgentCodeIn]
		  ,[wIntroducer]
		  ,[wRollTranNo]
		  ,[wMutiplyPercentage]
		  ,[wCommType]
		  ,[wCommRate]
		  ,[wTableName]
		  ,[wPlayType]
		  ,[wRemark]
		  ,[wStatusPlace]
		  ,[wStatusOperate]
		  ,[wStatusSMS]
		  ,[wCapital]
		  ,[wCapitalTemp]
		  ,[wCapitalTempSMS]
		  ,[wCapitalCurrCode]
		  ,[wCapitalFxRate]
		  ,[wCapitalFxRateDiv]
		  ,[wCustAmount]
		  ,[wCustCurrCode]
		  ,[wCustFxRate]
		  ,[wCustFxRateDiv]
		  ,[wAmount]
		  ,[wCapitalToCompFxRate]
		  ,[wCapitalToCompFxRateDiv]
		  ,[wCustToCompFxRate]
		  ,[wCustToCompFxRateDiv]
		  ,[wRolling]
		  ,[wWinLoss]
		  ,[wSendAgentSMS]
		  ,[wOpenBalance]
		  ,[wStartBy]
		  ,[wEndBy]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wOpenBalanceRemark]
		  ,[wGunterLogin]
		  ,[wGunterPassword]
		  ,[wExternalAgentCodeName]
		  ,[wFollowStaff]
		  ,[wCapitalTempRemark]
		  ,[wMainDailySeqNo]
		  ,[wOnTableCapitalAmt]
		  ,[wCustBetRemark]
		  ,[wCapitalTempSMSStr]
		  ,[wInDateTime]
		  ,[wOutDateTime]
		  ,[wAuthBy]
		  ,[wSettleCurrCode]
		  ,[wLastSectionNo]
		  ,[wLastSectionRolling]
		  ,[wLastSectionWinLoss]
		  ,[wLastRolling]
		  ,[wLastWinLoss]
		  ,[wTotCapitalTempSMS]
	)
	SELECT [RowID]
		  ,otd.[wOperateTranRID]
		  ,[wSeqNo]
		  ,[wCompNo]
		  ,[wCageCodeIn]
		  ,[wCurDateTime]
		  ,[wDate]
		  ,[wShift]
		  ,[wGunterID]
		  ,[wPeriodCodeIn]
		  ,[wGameSite]
		  ,[wGameSiteTax]
		  ,[wAgentCodeIn]
		  ,[wIntroducer]
		  ,[wRollTranNo]
		  ,[wMutiplyPercentage]
		  ,[wCommType]
		  ,[wCommRate]
		  ,[wTableName]
		  ,[wPlayType]
		  ,[wRemark]
		  ,[wStatusPlace]
		  ,[wStatusOperate]
		  ,[wStatusSMS]
		  ,[wCapital]
		  ,[wCapitalTemp]
		  ,[wCapitalTempSMS]
		  ,[wCapitalCurrCode]
		  ,[wCapitalFxRate]
		  ,[wCapitalFxRateDiv]
		  ,[wCustAmount]
		  ,[wCustCurrCode]
		  ,[wCustFxRate]
		  ,[wCustFxRateDiv]
		  ,[wAmount]
		  ,[wCapitalToCompFxRate]
		  ,[wCapitalToCompFxRateDiv]
		  ,[wCustToCompFxRate]
		  ,[wCustToCompFxRateDiv]
		  ,[wRolling]
		  ,[wWinLoss]
		  ,[wSendAgentSMS]
		  ,[wOpenBalance]
		  ,[wStartBy]
		  ,[wEndBy]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wOpenBalanceRemark]
		  ,[wGunterLogin]
		  ,[wGunterPassword]
		  ,[wExternalAgentCodeName]
		  ,[wFollowStaff]
		  ,[wCapitalTempRemark]
		  ,[wMainDailySeqNo]
		  ,[wOnTableCapitalAmt]
		  ,[wCustBetRemark]
		  ,[wCapitalTempSMSStr]
		  ,[wInDateTime]
		  ,[wOutDateTime]
		  ,[wAuthBy]
		  ,[wSettleCurrCode]
		  ,1 AS wLastSectionNo
		  ,0 AS wLastSectionRolling
		  ,0 as wLastSectionWinLoss
		  ,0 as wLastRolling
		  ,0 as wLastWinLoss
		  ,0 as wTotCapitalTempSMS
	  FROM [RollsMary].[dbo].[eOperateTranDtl] otd
	  INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = otd.wOperateTranRID --2017-04-27 只取出需要部分
	SET IDENTITY_INSERT [dbo].[eOperateTranDtl] OFF;

	--[dbo].[eOperateTranComp]  
	--要加上處理多場多局
	print('--[dbo].[eOperateTranComp] doing--')
	print(sysDateTime());
	INSERT INTO [dbo].[eOperateTranComp](
		  [wOperateTranRID]
		  ,[wOperateCompRID]
		  ,[wRatio]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wCommRate]
		  ,[wFromApp]
		  ,[wAgentCodeInBid]
		  ,[wLock]
		  ,[wOperateTranDtlRID]
		  ,[wSectionNo])
	SELECT  otc.[wOperateTranRID]
		  ,[wOperateCompRID]
		  ,[wRatio]
		  ,otc.[wUpdBy]
		  ,otc.[wUpdDt]
		  ,otc.[wCommRate]
		  ,[wFromApp]
		  ,[wAgentCodeInBid]
		  ,[wLock]
		  ,otd.RowID
		  ,1 AS wSectionNo
	  FROM [RollsMary].[dbo].[eOperateTranComp] AS otc INNER JOIN
		   [RollsMary].[dbo].[eOperateTranDtl] AS otd ON otc.wOperateTranRID = otd.wOperateTranRID INNER JOIN
		   #seOperateTranRID AS otr ON otr.wOperateTranRID = otc.wOperateTranRID --2017-04-27 只取出需要部分


	--[dbo].[eOperateTranCustHis]
	print('--[dbo].[eOperateTranCustHis] doing--')
	print(sysDateTime());

	SET IDENTITY_INSERT [dbo].[eOperateTranCustHis] ON;
	INSERT INTO [dbo].[eOperateTranCustHis](
		[RowID]
		  ,[wOperateTranRID]
		  ,[wOperateTranDate]
		  ,[wCapitalHKD]
		  ,[wRollingHKD]
		  ,[wWinLossHKD]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wAddCapital]
	)
	SELECT [RowID]
		  ,[wOperateTranRID]
		  ,[wOperateTranDate]
		  ,[wCapitalHKD]
		  ,[wRollingHKD]
		  ,[wWinLossHKD]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wAddCapital]
	  FROM [RollsMary].[dbo].[eOperateTranCustHis];
	SET IDENTITY_INSERT [dbo].[eOperateTranCustHis] OFF;

	--[dbo].[eOperateTranDtlPhoto]
	print('--[dbo].[[eOperateTranDtlPhoto]] doing--')
	print(sysDateTime());
	SET IDENTITY_INSERT [dbo].[eOperateTranDtlPhoto] ON;
	INSERT INTO [dbo].[eOperateTranDtlPhoto](
		[RowID]
		  ,[wOperateTranDtlRID]
		  ,[wSeqNo]
		  ,[wPhoto]
		  ,[wStatus]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wImportRID]
		  ,[wGameSet]
		  ,[wTableName]
	)
	SELECT [RowID]
		  ,[wOperateTranDtlRID]
		  ,[wSeqNo]
		  ,[wPhoto]
		  ,[wStatus]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wImportRID]
		  ,[wGameSet]
		  ,[wTableName]
	  FROM [RollsMary].[dbo].[eOperateTranDtlPhoto];
	SET IDENTITY_INSERT [dbo].[eOperateTranDtlPhoto] OFF;

	--[dbo].[eOperateTranDtlSection]
	print('--[dbo].[[[eOperateTranIOU]]] doing--')
	print(sysDateTime());

	--[dbo].[eOperateTranIOU]
	SET IDENTITY_INSERT [dbo].[eOperateTranIOU] ON;
	INSERT INTO [dbo].[eOperateTranIOU](
			[RowID]
		  ,[wOperateTranDtlRID]
		  ,[wSPIOURID]
		  ,[wSPIOURefNo]
		  ,[wIOURID]
		  ,[wIOUType]
		  ,[wIOURefNo]
		  ,[wUpdBy]
		  ,[wUpdDt]
	)
	SELECT [RowID]
		  ,[wOperateTranDtlRID]
		  ,[wSPIOURID]
		  ,[wSPIOURefNo]
		  ,[wIOURID]
		  ,[wIOUType]
		  ,[wIOURefNo]
		  ,[wUpdBy]
		  ,[wUpdDt]
	  FROM [RollsMary].[dbo].[eOperateTranIOU];
	SET IDENTITY_INSERT [dbo].[eOperateTranIOU] OFF;

	--[dbo].[eOperateTranSettle]
		print('--[dbo].[eOperateTranSettle] doing--')
	print(sysDateTime());
	SET IDENTITY_INSERT [dbo].[eOperateTranSettle] ON;
	INSERT INTO [dbo].[eOperateTranSettle](
	[RowID]
		  ,[wOperateTranRID]
		  ,[wCompNo]
		  ,[wCurDateTime]
		  ,[wDate]
		  ,[wShift]
		  ,[wOperateCompRID]
		  ,[wOperateCompDtlRID]
		  ,[wAgentCodeIn]
		  ,[wShare]
		  ,[wCommRate]
		  ,[wRatio]
		  ,[wCapitalCurrCode]
		  ,[wCapitalCommission]
		  ,[wCapitalRealWinLoss_Org]
		  ,[wCapitalRealWinLoss]
		  ,[wCustCurrCode]
		  ,[wCustCommission]
		  ,[wCustRealWinLoss]
		  ,[wCommissionHKD]
		  ,[wRealWinLossHKD]
		  ,[wRealWinLossDiffHKD]
		  ,[wCommissionDiffHKD]
		  ,[wExchangeDiffHKD]
		  ,[wProfitRatio]
		  ,[wSettleDateTime]
		  ,[wType]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wSettleCurrCode]
		  ,[wSettleCommission]
		  ,[wSettleRealWinLoss]
		  ,[wSettleRealWinLossDiff]
		  ,[wSettleCommissionDiff]
		  ,[wSettleExchangeDiff]
	)
	SELECT [RowID]
		  ,ots.[wOperateTranRID]
		  ,[wCompNo]
		  ,[wCurDateTime]
		  ,[wDate]
		  ,[wShift]
		  ,[wOperateCompRID]
		  ,[wOperateCompDtlRID]
		  ,[wAgentCodeIn]
		  ,[wShare]
		  ,[wCommRate]
		  ,[wRatio]
		  ,[wCapitalCurrCode]
		  ,[wCapitalCommission]
		  ,[wCapitalRealWinLoss_Org]
		  ,[wCapitalRealWinLoss]
		  ,[wCustCurrCode]
		  ,[wCustCommission]
		  ,[wCustRealWinLoss]
		  ,[wCommissionHKD]
		  ,[wRealWinLossHKD]
		  ,[wRealWinLossDiffHKD]
		  ,[wCommissionDiffHKD]
		  ,[wExchangeDiffHKD]
		  ,[wProfitRatio]
		  ,[wSettleDateTime]
		  ,[wType]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wSettleCurrCode]
		  ,[wSettleCommission]
		  ,[wSettleRealWinLoss]
		  ,[wSettleRealWinLossDiff]
		  ,[wSettleCommissionDiff]
		  ,[wSettleExchangeDiff]
	  FROM [RollsMary].[dbo].[eOperateTranSettle] ots
	  INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = ots.wOperateTranRID ----2017-04-27 只取出需要部分



	SET IDENTITY_INSERT [dbo].[eOperateTranSettle] OFF;
	--[dbo].[eOperateTranSettleDtl]
	--[dbo].[eOperateTranSMS]
	print('--[dbo].[eOperateTranSMS] doing--')
	print(sysDateTime());

	SET IDENTITY_INSERT [dbo].[eOperateTranSMS] ON;
	INSERT INTO [dbo].[eOperateTranSMS](
		  [RowID]
		  ,[wDate]
		  ,[wSMSType]
		  ,[wRecType]
		  ,[wAgentCodeIn]
		  ,[wOperateTranRID]
		  ,[wOperateTranDtlRID]
		  ,[wMessage]
		  ,[wSendDateTime]
		  ,[wStatus]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wNeedNotSend]
		  ,[wSMSRID]
	)
	SELECT [RowID]
		  ,[wDate]
		  ,[wSMSType]
		  ,[wRecType]
		  ,[wAgentCodeIn]
		  ,[wOperateTranRID]
		  ,[wOperateTranDtlRID]
		  ,[wMessage]
		  ,[wSendDateTime]
		  ,[wStatus]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wNeedNotSend]
		  ,[wSMSRID]
	  FROM [RollsMary].[dbo].[eOperateTranSMS];
	SET IDENTITY_INSERT [dbo].[eOperateTranSMS] OFF;
	--[dbo].[eOperateTranStaff]
	--
print('--end sync--')
	print(sysDateTime());

	--[dbo].[eAppsPushNotificationDtl]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eAppsPushNotificationDtl] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eAppsPushNotificationDtl]))> 0
	 BEGIN
		PRINT('[eAppsPushNotificationDtl] Error ')
		SELECT 'eAppsPushNotificationDtl ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eAppsPushNotificationDtl] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eAppsPushNotificationDtl])
	 END

	 --[dbo].[eAppsRegistrationInfo]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eAppsRegistrationInfo] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eAppsRegistrationInfo]))> 0
	 BEGIN
		PRINT('[eAppsRegistrationInfo] Error ')
		SELECT 'eAppsRegistrationInfo ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eAppsRegistrationInfo] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eAppsRegistrationInfo])
	 END


	 --[dbo].[eOperateCompCredit]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eOperateCompCredit] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateCompCredit]))> 0
	 BEGIN
		PRINT('[eOperateCompCredit] Error ')
		SELECT 'eOperateCompCredit ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eOperateCompCredit] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateCompCredit])
	 END

	 --[dbo].[eOperateTran]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eOperateCompCredit] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateCompCredit]))> 0
	 BEGIN
		PRINT('[eOperateCompCredit] Error ')
		SELECT 'eOperateTran ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eOperateCompCredit] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateCompCredit])
	 END

	 --[dbo].[eOperateTranComp]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eOperateTranComp] otc INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = otc.wOperateTranRID WHERE otc.RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranComp]))> 0
	 BEGIN
		PRINT('[eOperateTranComp] ')
		--SELECT 'eOperateTranComp ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eOperateTranComp] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranComp])
	 END

	 --[dbo].[eOperateTranCustHis]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eOperateTranCustHis] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranCustHis]))> 0
	 BEGIN
		PRINT('[eOperateTranCustHis] Error ')
		SELECT 'eOperateTranCustHis ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eOperateTranCustHis] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranCustHis])
	 END

	 --[dbo].[eOperateTranDtl]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eOperateTranDtl] otd INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = otd.wOperateTranRID WHERE otd.RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranDtl]))> 0
	 BEGIN
		PRINT('[eOperateTranDtl] Error ')
		SELECT 'eOperateTranDtl ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eOperateTranDtl] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranDtl])
	 END


	 --[dbo].[eOperateTranDtlPhoto]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eOperateTranDtlPhoto] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranDtlPhoto]))> 0
	 BEGIN
		PRINT('[eOperateTranDtlPhoto] Error ')
		SELECT 'eOperateTranDtlPhoto ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eOperateTranDtlPhoto] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranDtlPhoto])
	 END

	 --[dbo].[eOperateTranDtlSection]

	 --[dbo].[eOperateTranIOU]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eOperateTranIOU] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranIOU]))> 0
	 BEGIN
		PRINT('[eOperateTranIOU] Error ')
		SELECT 'eOperateTranIOU ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eOperateTranIOU] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranIOU])
	 END

	 --[dbo].[eOperateTranSettle]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eOperateTranSettle] ots INNER JOIN #seOperateTranRID otr ON otr.wOperateTranRID = ots.wOperateTranRID WHERE ots.RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranSettle]))> 0
	 BEGIN
		PRINT('[eOperateTranSettle] Error ')
		SELECT 'eOperateTranSettle ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eOperateTranSettle] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranSettle])
	 END

	 --[dbo].[eOperateTranSettleDtl]

	 --[dbo].[eOperateTranSMS]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[eOperateTranSMS] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranSMS]))> 0
	 BEGIN
		PRINT('[eOperateTranSMS] Error ')
		SELECT 'eOperateTranSMS ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[eOperateTranSMS] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[eOperateTranSMS])
	 END

	 --[dbo].[eOperateTranStaff]

	 --[dbo].[eSMS]
	 --[dbo].[eSMSDtl]
	 --[dbo].[eSMSMessage]

	 --[dbo].[eSysRetryProcess]
	 --[dbo].[eSysRetryProcessDone]

	 --[dbo].[eTranLog]

	 --[dbo].[mOperateComp]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[mOperateComp] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[mOperateComp]))> 0
	 BEGIN
		PRINT('[mOperateComp] Error ')
		SELECT 'mOperateComp ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[mOperateComp] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[mOperateComp])
	 END

	 --[dbo].[mOperateCompDtl]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[mOperateCompDtl] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[mOperateCompDtl]))> 0
	 BEGIN
		PRINT('[mOperateCompDtl] Error ')
		SELECT 'mOperateCompDtl ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[mOperateCompDtl] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[mOperateCompDtl])
	 END


	 --[dbo].[mOperateLocationMapping]

	 --[dbo].[mSeqNoOperateDtl]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[mSeqNoOperateDtl] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[mSeqNoOperateDtl]))> 0
	 BEGIN
		PRINT('[mSeqNoOperateDtl] Error ')
		SELECT 'mSeqNoOperateDtl ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[mSeqNoOperateDtl] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[mSeqNoOperateDtl])
	 END

	 --[dbo].[mSeqNoSMSDtl]
	 IF (SELECT COUNT(*) FROM [RollsMary].[dbo].[mSeqNoSMSDtl] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[mSeqNoSMSDtl]))> 0
	 BEGIN
		PRINT('[mSeqNoSMSDtl] Error ')
		SELECT 'mSeqNoSMSDtl ERROR:NOT SYNC',* FROM [RollsMary].[dbo].[mSeqNoSMSDtl] WHERE RowID NOT IN(SELECT RowID FROM [dbo].[mSeqNoSMSDtl])
	 END

	 	SELECT @smLookUp = COUNT(*)  FROM  [dbo].[mLookUp]
		select @seAppsPushNotificationDtl = COUNT(*) from  [dbo].[eAppsPushNotificationDtl]
		select @seAppsRegistrationInfo = COUNT(*) from [dbo].[eAppsRegistrationInfo]
		select @seOperateCompCredit = COUNT(*) from [dbo].[eOperateCompCredit]
		select @seOperateTran = COUNT(*) from [dbo].[eOperateTran]
		select @seOperateTranComp  = COUNT(*) from [dbo].[eOperateTranComp]
		select @seOperateTranCustHis = COUNT(*) from [dbo].[eOperateTranCustHis]
		select @seOperateTranDtl = COUNT(*) from [dbo].[eOperateTranDtl]
		SELECT @seOperateTranDtlPhoto = COUNT(*)  FROM [dbo].[eOperateTranDtlPhoto]
		SELECT @seOperateTranDtlSection = COUNT(*)  FROM [dbo].[eOperateTranDtlSection]
		SELECT @seOperateTranIOU = COUNT(*)  FROM [dbo].[eOperateTranIOU]
		SELECT @seOperateTranSettle = COUNT(*)  FROM [dbo].[eOperateTranSettle]
		SELECT @seOperateTranSettleDtl = COUNT(*)  FROM [dbo].[eOperateTranSettleDtl]
		SELECT @seOperateTranSMS = COUNT(*)  FROM [dbo].[eOperateTranSMS]
		SELECT @seOperateTranStaff = COUNT(*)  FROM [dbo].[eOperateTranStaff]
		SELECT @seSMS = COUNT(*)  FROM [dbo].[eSMS]
		SELECT @seSMSDtl = COUNT(*)  FROM [dbo].[eSMSDtl]
		SELECT @seSMSMessage = COUNT(*)  FROM [dbo].[eSMSMessage]
		SELECT @seSysRetryProcess = COUNT(*) FROM [dbo].[eSysRetryProcess]
		SELECT @seSysRetryProcessDone = COUNT(*) FROM [dbo].[eSysRetryProcessDone]
		SELECT @seTranLog = COUNT(*)  FROM [dbo].[eTranLog]
		SELECT @smOperateComp = COUNT(*)  FROM [dbo].[mOperateComp]
		SELECT @smOperateCompDtl = COUNT(*)  FROM [dbo].[mOperateCompDtl]
		SELECT @smOperateLocationMapping = COUNT(*)  FROM [dbo].[mOperateLocationMapping]
		SELECT @smSeqNoOperateDtl = COUNT(*)  FROM [dbo].[mSeqNoOperateDtl]
		SELECT @smSeqNoSMSDtl = COUNT(*)  FROM [dbo].[mSeqNoSMSDtl]
		SELECT @seOperateTranDtlCapital = COUNT(*) FROM [dbo].[eOperateTranDtlCapital]

		SELECT  'RollsMary      ' AS OrgDbName,'Orig Data',@orgmLookUp AS orgmLookUp, @orgeAppsPushNotificationDtl AS orgeAppsPushNotificationDtl,@orgeAppsRegistrationInfo AS orgeAppsRegistrationInfo, @orgeOperateCompCredit AS orgeOperateCompCredit, 
			@orgeOperateTran AS orgeOperateTran, @orgeOperateTranComp AS orgeOperateTranComp, @orgeOperateTranCustHis AS orgeOperateTranCustHis, @orgeOperateTranDtl AS orgeOperateTranDtl,
			@orgeOperateTranDtlPhoto AS orgeOperateTranDtlPhoto, @orgeOperateTranDtlSection AS orgeOperateTranDtlSection, 
		   @orgeOperateTranIOU AS orgeOperateTranIOU, @orgeOperateTranSettle AS orgeOperateTranSettle, @orgeOperateTranSettleDtl AS orgeOperateTranSettleDtl, @orgeOperateTranSMS AS orgeOperateTranSMS, @orgeOperateTranStaff AS orgeOperateTranStaff,
		   @orgeSMS AS orgeSMS, @orgeSMSDtl AS orgeSMSDtl, @orgeSMSMessage AS orgeSMSMessage, @orgeSysRetryProcess AS orgeSysRetryProcess, @orgeSysRetryProcessDone AS orgeSysRetryProcessDone, @orgeTranLog AS orgeTranLog, @orgmOperateComp AS orgmOperateComp, 
		   @orgmOperateCompDtl AS orgmOperateCompDtl, @orgmOperateLocationMapping AS orgmOperateLocationMapping, @orgmSeqNoOperateDtl AS orgmSeqNoOperateDtl, @orgmSeqNoSMSDtl AS orgmSeqNoSMSDtl, @orgeOperateTranDtlCapital AS orgeOperateTranDtlCapital;

		SELECT  DB_NAME() AS dbName,'After Sync', @smLookUp AS smLookUp, @seAppsPushNotificationDtl AS seAppsPushNotificationDtl,@seAppsRegistrationInfo AS seAppsRegistrationInfo, @seOperateCompCredit AS seOperateCompCredit, 
				@seOperateTran AS seOperateTran, @seOperateTranComp AS seOperateTranComp, @seOperateTranCustHis AS seOperateTranCustHis, @seOperateTranDtl AS seOperateTranDtl,
				@seOperateTranDtlPhoto AS seOperateTranDtlPhoto, @seOperateTranDtlSection AS seOperateTranDtlSection, 
				@seOperateTranIOU AS seOperateTranIOU, @seOperateTranSettle AS seOperateTranSettle, @seOperateTranSettleDtl AS seOperateTranSettleDtl, @seOperateTranSMS AS seOperateTranSMS, @seOperateTranStaff AS seOperateTranStaff,
				@seSMS AS seSMS, @seSMSDtl AS seSMSDtl, @seSMSMessage AS seSMSMessage, @seSysRetryProcess AS seSysRetryProcess, @seSysRetryProcessDone AS seSysRetryProcessDone, @seTranLog AS seTranLog, @smOperateComp AS smOperateComp, 
				@smOperateCompDtl AS smOperateCompDtl, @smOperateLocationMapping AS smOperateLocationMapping, @smSeqNoOperateDtl AS smSeqNoOperateDtl, @smSeqNoSMSDtl AS smSeqNoSMSDtl, @seOperateTranDtlCapital AS seOperateTranDtlCapital;

	--ROLLBACK



		--COMMIT TRAN @TransactionName;

	END TRY
	BEGIN CATCH
	DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)		


  --      IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
  --          ROLLBACK TRAN @TransactionName;
		--END
		PRINT('CATCH')
		PRINT(ERROR_MESSAGE());
		SELECT N'運行有Error' AS wTitle, ERROR_MESSAGE() AS wError

	END CATCH



----------------------------------------------

	 IF OBJECT_ID('tempdb..#sOperateTranDtl') IS NOT NULL
		DROP TABLE #sOperateTranDtl


		--完善營運部分的數據
	DECLARE @pRtnCode INT,@pMsg NVARCHAR(MAX)
	DECLARE @sTbl table(
		RowID  bigint
	);

	DECLARE @sTmpOperateTranDtlRID BIGINT,
			 @sTmpCapitalTempSMSStr VARCHAR(100);


        DECLARE @sOpAmt TABLE(
			RowId INT IDENTITY(1, 1),
			wOperateTranDtlRID BIGINT,
			wAmount NUMERIC(18,4)
		)

		DECLARE @sDtStartDate AS DATETIME;
		SET @sDtStartDate = GETDATE();

		DECLARE @sOpdCapital AS TABLE (
			wRowNum INT IDENTITY(1, 1),
			RowID BIGINT,wOperateTranRID BIGINT,wOperateTranDtlRID BIGINT,wSeqNo INT,wSectionNo INT,wStep INT,wCompNo INT,
	                wCurDateTime DATETIME2(7),wIsFromRollex BIT,wType VARCHAR(15),wOpAmount NUMERIC(18, 4),
					wCurCapital NUMERIC(18, 4),wRemark NVARCHAR(1000),wUpdBy BIGINT,wUpdDt DATETIME2(7)
	)
		
		CREATE TABLE #sOperateTranDtl(
		      wMainRowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
			  wTmpSyncSettleRowID  bigint,
			  RowID BIGINT,
			  wOperateTranRID BIGINT,
			  wCompNo INT,
			  wStatusOperate VARCHAR(4),
			  wUpdBy  BIGINT
		)

		

		DECLARE @sCapitalTempSMSStr VARCHAR(100),
			    @sOpAmount NUMERIC(18,4),
				@sOperateTranDtlCapitalXML XML,
				@sCapitalRowID INT,
				@sWinLossRowID INT,
				@sLastCapital NUMERIC(18,4),
				@sStep        INT,
				@sCurCapital  NUMERIC(18,4),
				@sRecCount				INT = 0,
				@sRuningIndex			INT = 1

		--DECLARE @sBeginTranCount INT = 0
		--SET @sBeginTranCount = @@trancount;

		-- INSERT INTO TABLE
		--IF @sBeginTranCount = 0 BEGIN
	 --       BEGIN TRAN
	 --   END
						
		
		---update eOperateTranDtl 
		---注意：還需要update的字段wTotCapitalTempSMS,需要拆成 ‘+’分開的
		UPDATE otd SET wLastSectionNo = 1,wLastSectionRolling = wRolling, wLastSectionWinLoss = wWinLoss,wLastRolling = wRolling,wLastWinLoss = wWinLoss,wTotCapitalTempSMS = CASE WHEN ISNULL(wCapitalTempSMSStr,'') = '' THEN 0 ELSE (SELECT SUM(CAST(REPLACE(item,',','') AS NUMERIC(18,4))) FROM dbo.fnSplit(wCapitalTempSMSStr,'+')) END
			FROM [dbo].[eOperateTranDtl] AS otd INNER JOIN
				 [dbo].[tmpSyncSettle] AS  tss on otd.wOperateTranRID = tss.wOperateTranRID INNER JOIN
				 #seOperateTranRID AS otr ON otr.wOperateTranRID = otd.wOperateTranRID;  --2017-04-27 只取出需要部分

		--update eOperateTranComp
		UPDATE   otc 
					 SET wSectionNo = 1
		 FROM [dbo].[eOperateTranComp] AS otc INNER JOIN
			  [dbo].[tmpSyncSettle] AS  tss on otc.wOperateTranRID = tss.wOperateTranRID INNER JOIN
			  #seOperateTranRID AS otr ON otr.wOperateTranRID = otc.wOperateTranRID;  --2017-04-27 只取出需要部分


		DECLARE @sOperateTranDtlRID BIGINT,
		        @sOperateTranRID BIGINT,
				@sTmpSyncSettleRowID  BIGINT,
				@sCompNo INT,
				@sStatusOperate VARCHAR(5) = '',
				@sUpdBy BIGINT
				
		DECLARE @sMinTempRowID BIGINT,
				@sMaxTempRowID BIGINT
		


		INSERT INTO #sOperateTranDtl(wTmpSyncSettleRowID, RowID,wOperateTranRID,wCompNo,wStatusOperate,wUpdBy)
		SELECT tss.RowID,otd.RowID, otd.wOperateTranRID, otd.wCompNo, otd.wStatusOperate, otd.wUpdBy
		FROM [dbo].[eOperateTranDtl] otd with(nolock) INNER JOIN
			  [dbo].[tmpSyncSettle] AS  tss ON otd.wOperateTranRID = tss.wOperateTranRID INNER JOIN
			  #seOperateTranRID AS otr ON otr.wOperateTranRID = otd.wOperateTranRID --2017-04-27 只取出需要部分
		--WHERE RowID <1257  --重要這一句要去掉 ***********
		ORDER BY otd.wOperateTranRID

		SELECT @sMinTempRowID = MIN(wMainRowNum),@sMaxTempRowID=MAX((wMainRowNum)) FROM #sOperateTranDtl
	SELECT N'要運行記錄數' +cast(@sMaxTempRowID as nvarchar) +N'Records,開始運行' 

		WHILE @sMinTempRowID <= @sMaxTempRowID
		BEGIN
			IF((@sMinTempRowID/1000)*1000 - @sMinTempRowID) = 0
			BEGIN
				PRINT(@sMinTempRowID);
				DECLARE @sPass int,
						@sRemain  int;
				set @sPass = (DATEDIFF(second,@sDtStartDate,GETDATE()));
				set @sRemain = @sPass * (CAST(@sMaxTempRowID AS float)/@sMinTempRowID) - @sPass;
				--PRINT(N'已經運行' +CAST(@sPass/60 AS NVARCHAR) + N'分鐘');
				--PRINT(N'預計還要運行' +CAST(@sRemain/60 AS NVARCHAR) + N'分鐘');
				SELECT N'已經運行' +cast(@sMinTempRowID as nvarchar) + '/'+ cast(@sMaxTempRowID as nvarchar) +N'Records,已經運行' + +CAST(@sPass/60 AS NVARCHAR) + N'分鐘' AS wMsg,N'預計還要運行' + CAST(@sRemain/60 AS NVARCHAR) + N'分鐘' as wMsg2,GetDate() AS wCurrDateTime;
			END

			SELECT @sTmpSyncSettleRowID = wTmpSyncSettleRowID,
				@sOperateTranDtlRID =RowID , @sOperateTranRID =wOperateTranRID , @sCompNo = wCompNo, @sStatusOperate = wStatusOperate, @sUpdBy = wUpdBy
			FROM #sOperateTranDtl WHERE wMainRowNum = @sMinTempRowID;

			IF (SELECT COUNT(1) FROM [dbo].[eOperateTranSettleDtl] WHERE wOperateTranDtlRID = @sOperateTranDtlRID) = 0
			BEGIN
				INSERT INTO
					[dbo].[eOperateTranSettleDtl](wOperateTranSettleRID,wOperateTranRID,wOperateTranDtlRID,wCurDateTime,
												wSectionNo,wOperateCompRID,wCommRate,wRatio,wMutiplyPercentage,wRolling,
												wWinLoss,wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalTempSMSStr,
												wCapitalCommission,wCommissionHKD,wRealWinLossHKD,wUpdBy,wUpdDt,wSettleDateTime,wRemark)
				SELECT  ISNULL(ots.RowID,0) AS  wOperateTranSettleRID, otd.wOperateTranRID, otc.wOperateTranDtlRID,otd.wCurDateTime AS wCurDateTime, 
						otc.wSectionNo, otc.wOperateCompRID, otd.wCommRate, otc.wRatio, otd.wMutiplyPercentage, otd.wLastSectionRolling AS wRolling, otd.wLastSectionWinLoss AS wWinLoss, 
						wCapital, 0 AS wCapitalTemp, 0 AS wCapitalTempSMS, wCapitalTempSMSStr,0 AS wCapitalCommission,0 AS wCommissionHKD,
						0 AS wRealWinLossHKD, otd.wUpdBy AS wUpdBy, otd.wUpdDt AS wUpdDt, NULL AS wSettleDateTime,otd.wRemark
						FROM [dbo].[eOperateTranComp] AS otc INNER JOIN
							 [dbo].[eOperateTranDtl] AS otd  ON otc.wOperateTranDtlRID = otd.RowID AND otc.wSectionNo = otd.wLastSectionNo LEFT JOIN
							 [dbo].[eOperateTranSettle] AS ots ON ots.wOperateTranRID = otd.wOperateTranRID AND ots.wOperateCompRID = otc.wOperateCompRID
						WHERE  otc.wOperateTranDtlRID = @sOperateTranDtlRID 
			END
		    
			IF (SELECT COUNT(1) FROM [dbo].[eOperateTranDtlSection] WHERE wOperateTranDtlRID = @sOperateTranDtlRID) = 0
			BEGIN
				INSERT INTO 
					[dbo].[eOperateTranDtlSection](wOperateTranRID,wOperateTranDtlRID,wSectionNo,wCurDateTime,
						wCapital,wRolling,wWinLoss,wAmount,wOpenBalance,
						wOnTableCapitalAmt,wMutiplyPercentage,wCapitalTempSMSStr,wUpdBy,wUpdDt,
						wRemark,wGunterPassword,wIntroduceRemark,wStatusSMS)
				SELECT otd.wOperateTranRID, otd.RowID AS wOperateTranDtlRID, otd.wLastSectionNo, otd.wCurDateTime AS wCurDateTime, 
						otd.wCapital, otd.wLastSectionRolling AS wRolling, otd.wLastSectionWinLoss AS wWinLoss, otd.wAmount, otd.wOpenBalance, otd.wOnTableCapitalAmt,
						otd.wMutiplyPercentage, wCapitalTempSMSStr, otd.wUpdBy AS wUpdBy, otd.wUpdDt AS wUpdDt, otd.wRemark, otd.wGunterPassword,NULL,otd.wStatusSMS
						FROM [dbo].[eOperateTranDtl] AS otd
						WHERE  otd.RowID = @sOperateTranDtlRID
			END

			IF (SELECT COUNT(1) FROM [dbo].[eOperateTranDtlCapital] WHERE wOperateTranDtlRID = @sOperateTranDtlRID) = 0
			BEGIN
				SELECT @sCapitalTempSMSStr = wCapitalTempSMSStr
				FROM [dbo].[eOperateTranDtl]
				WHERE RowID = @sOperateTranDtlRID

				SET @sTmpOperateTranDtlRID = @sOperateTranDtlRID;
				SET @sTmpCapitalTempSMSStr =  @sCapitalTempSMSStr;

				DELETE FROM @sOpAmt
				SET @sCapitalRowID = 0
				SET @sLastCapital = 0

				INSERT INTO @sOpAmt( wOperateTranDtlRID,wAmount )
				SELECT @sOperateTranDtlRID AS wOperateTranDtlRID,(CASE WHEN ISNULL(@sCapitalTempSMSStr,'') = '' THEN (SELECT wCapital FROM eOperateTranDtl WHERE RowID = @sOperateTranDtlRID) ELSE CAST(REPLACE(item,',','') AS NUMERIC(18,4)) * 10000 END) AS wAmount FROM dbo.fnSplit(@sCapitalTempSMSStr,'+')

				SELECT TOP 1 @sCapitalRowID = RowID FROM @sOpAmt

				SELECT TOP 1 @sLastCapital = ISNULL(otdc.wCurCapital,0)
				FROM [dbo].[eOperateTranDtlCapital] otdc
				WHERE otdc.wOperateTranRID = @sOperateTranRID
				ORDER BY otdc.wStep DESC

				UPDATE oa SET wAmount = wAmount - ISNULL(@sLastCapital,0) FROM @sOpAmt oa WHERE RowId = @sCapitalRowID

				IF (SELECT ISNULL(wLastSectionWinLoss,0) FROM [dbo].[eOperateTranDtl] WHERE RowID = @sOperateTranDtlRID) <> 0
				BEGIN
					INSERT INTO @sOpAmt( wOperateTranDtlRID,wAmount )
					SELECT @sOperateTranDtlRID AS wOperateTranDtlRID,wLastSectionWinLoss AS wAmount
					FROM [dbo].[eOperateTranDtl]
					WHERE RowID = @sOperateTranDtlRID

					SELECT TOP 1 @sWinLossRowID = RowID FROM @sOpAmt ORDER BY RowId DESC
				END


				SELECT @sOperateTranDtlCapitalXML = (SELECT otd.wOperateTranRID, @sOperateTranDtlRID AS wOperateTranDtlRID, wSeqNo, 
							otd.wLastSectionNo AS wSectionNo, otd.wCompNo, otd.wCurDateTime, 1 AS wIsFromRollex, (CASE WHEN ac.RowID = @sCapitalRowID THEN 'OPEN' ELSE (CASE WHEN ac.RowID = @sWinLossRowID THEN 'WINLOSS' ELSE 'ADDCAPITAL' END) END) AS wType,
							ac.wAmount AS wOpAmount, 0 AS wCurCapital, --wCurCapital已经放在spa.SetOperateTranDtlCapital处理
							otd.wRemark, otd.wUpdBy, otd.wUpdDt AS wUpdDt
					FROM eOperateTranDtl otd
					INNER JOIN @sOpAmt ac ON ac.wOperateTranDtlRID = otd.RowID
					WHERE otd.RowID = @sOperateTranDtlRID
					FOR XML RAW('Record'),ROOT('DataSet'));

					EXEC [test].[Sync_SetOperateTranDtlCapital]
						@pXML	= @sOperateTranDtlCapitalXML,
						@pActionType = 'I',
						@pMainCompNo = @sCompNo,
						@pNonceToken = '',
						@pErrCode	= @pRtnCode OUTPUT,
						@pErrMsg	= @pMsg		OUTPUT

					IF @pMsg <>  '' AND @pMsg <> 'OK'
					BEGIN
						--PRINT('Error------')
						PRINT(@sOperateTranDtlRID)
						PRINT(CAST(@sOperateTranDtlCapitalXML AS NVARCHAR(MAX)))
						UPDATE dbo.tmpSyncSettle set wIsSectionReady = 'N',wUpdSectionDate = GETDATE(),
						       wRemark = @pMsg
							 WHERE RowID = @sTmpSyncSettleRowID;
						--RAISERROR(@pMsg,16,1);
					END
					ELSE
					BEGIN
						UPDATE dbo.tmpSyncSettle set wIsSectionReady = 'Y',wUpdSectionDate = GETDATE() WHERE RowID = @sTmpSyncSettleRowID;
					END
			END

			set @sMinTempRowID = @sMinTempRowID + 1;
		END

	 IF OBJECT_ID('tempdb..#sOperateTranDtl') IS NOT NULL
		DROP TABLE #sOperateTranDtl
		--IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	 --       COMMIT
	 --   END

	 --begin update OperateTranRefNo sequence
	 DECLARE @sSequences TABLE(
		wMainRowNum BIGINT IDENTITY(1,1) PRIMARY KEY,
		wSeqName NVARCHAR(50),
		wSeqValue SQL_VARIANT
	 )

	INSERT INTO @sSequences
	SELECT name,current_value FROM RollsMary.sys.sequences
	WHERE name LIKE N'seqeOperateTranRefNo%' --N'%seqeOperateTranRefNo%'
	
	DECLARE @sMinTempSeqRowID BIGINT,
			@sMaxTempSeqRowID BIGINT,
			@sSeqName NVARCHAR(50),
			@sDynamicSql NVARCHAR(1000),
			@sSeqExists	INT,
			@sSeqCurValue SQL_VARIANT,
			@sNextValue BIGINT


	SELECT @sMinTempSeqRowID = MIN(wMainRowNum),@sMaxTempSeqRowID=MAX((wMainRowNum)) FROM @sSequences

	WHILE @sMinTempSeqRowID <= @sMaxTempSeqRowID
	BEGIN
		SELECT @sSeqName =wSeqName, @sSeqCurValue=wSeqValue
		FROM @sSequences WHERE wMainRowNum = @sMinTempSeqRowID;
		--PRINT(@sSeqName)
	

		SELECT @sSeqExists = COUNT(*)
		FROM sys.objects
		WHERE OBJECT_ID = OBJECT_ID(@sSeqName) AND type = 'SO'
		IF @sSeqExists > 0 BEGIN
    		-- DROP SEQUENCE,如果存在就需要先drop掉，重新Create
			SET @sDynamicSql =CONCAT('DROP SEQUENCE ',@sSeqName)
			EXEC sp_executesql @sDynamicSql;
		END

		--這裡為了current_value,直接Set是有問題,先set minvalue，這樣current_value就會為minvalue，然後再set minvalue就可以了
		SET @sDynamicSql = CONCAT('CREATE SEQUENCE ', @sSeqName, ' START WITH ',CAST(@sSeqCurValue AS VARCHAR(50)), ' INCREMENT BY 1 MINVALUE ',CAST(@sSeqCurValue AS VARCHAR(50)) ,' MAXVALUE 99999999999999');
		EXEC sp_executesql @sDynamicSql;

		SET @sDynamicSql = CONCAT('ALTER SEQUENCE ', @sSeqName, ' MINVALUE ',10000,' RESTART WITH ',CAST(@sSeqCurValue AS VARCHAR(50)));
		EXEC sp_executesql @sDynamicSql;

		--SET @sDynamicSql = CONCAT('select @sNextValue = next value for ', @sSeqName);
	 --  	EXEC sp_executesql @sDynamicSql, N'@sNextValue bigint output', @sNextValue OUTPUT;
		--PRINT(CAST(@sNextValue AS VARCHAR(50)))

		SET @sMinTempSeqRowID = @sMinTempSeqRowID + 1;
	END
	-- end update OperateTranRefNo sequence

	 declare @sDbName nvarchar(50),
		      @sSql  nvarchar(4000),
			  @sRemainSyncCount  int,
			  @sAPILogErrMsg  nvarchar(100);

	  SELECT @sDbName = DB_NAME();
	  
	   --2017-04-27 需要删除已经存在的ApiLog，再重新插入
	  SET @sSql = CONCAT('DELETE FROM ',@sDbName,'_Sync.dbo.eApiLog WHERE wApiName = ''SyncOperateSettle''')
	  EXEC sp_executesql @sSql			

	  SET @sSql =CONCAT('EXEC ',@sDbName,'.','[spa].[WriteApiLog]
				@pCompNo = 0,
				@pApiName = N','''SyncOperateSettle''',
				',@pQueryStr = N','''SYNCOPSETTLE''',
				',@pPostData = ''''',
				',@pTranType =','''O''',
				',@pSrc = ','''SYNC''',
				',@pResponse = ''''',
				',@pFailCnt = 0',
				',@pReferRID = ''''',
				',@pStatus = ','''O''',
				',@pActionDt = NULL',
				',@pType = ''''',
				',@pRtnCode = @sAPILogRtnCode OUTPUT',
				',@pErrMsg = @sAPILogErrMsg OUTPUT'
				);
	
			
	  EXEC sp_executesql @sSql,N'@sAPILogRtnCode int output, @sAPILogErrMsg NVARCHAR(1000) OUTPUT',@sRemainSyncCount OUTPUT ,@sAPILogErrMsg OUTPUT


-------------------------------------------------------


	ALTER TABLE [dbo].[mLookUp] ENABLE TRIGGER ALL
	ALTER TABLE [dbo].[eAppsPushNotificationDtl] ENABLE TRIGGER ALL
	ALTER TABLE [dbo].[eAppsRegistrationInfo] ENABLE TRIGGER ALL
	ALTER TABLE [dbo].[eOperateCompCredit] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTran] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranComp] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranCustHis] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranDtl] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranDtlPhoto] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranDtlSection] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranIOU] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranSettle] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranSettleDtl] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranSMS] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranStaff] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eSMS] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eSMSDtl] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eSMSMessage] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eSysRetryProcess] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eSysRetryProcessDone] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eTranLog]  ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[mOperateComp] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[mOperateCompDtl] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[mOperateLocationMapping] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[mSeqNoOperateDtl] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[mSeqNoSMSDtl] ENABLE  TRIGGER ALL
	ALTER TABLE [dbo].[eOperateTranDtlCapital] ENABLE  TRIGGER ALL


	SELECT @smLookUp = COUNT(*)  FROM  [dbo].[mLookUp]
		select @seAppsPushNotificationDtl = COUNT(*) from  [dbo].[eAppsPushNotificationDtl]
		select @seAppsRegistrationInfo = COUNT(*) from [dbo].[eAppsRegistrationInfo]
		select @seOperateCompCredit = COUNT(*) from [dbo].[eOperateCompCredit]
		select @seOperateTran = COUNT(*) from [dbo].[eOperateTran]
		select @seOperateTranComp  = COUNT(*) from [dbo].[eOperateTranComp]
		select @seOperateTranCustHis = COUNT(*) from [dbo].[eOperateTranCustHis]
		select @seOperateTranDtl = COUNT(*) from [dbo].[eOperateTranDtl]
		SELECT @seOperateTranDtlPhoto = COUNT(*)  FROM [dbo].[eOperateTranDtlPhoto]
		SELECT @seOperateTranDtlSection = COUNT(*)  FROM [dbo].[eOperateTranDtlSection]
		SELECT @seOperateTranIOU = COUNT(*)  FROM [dbo].[eOperateTranIOU]
		SELECT @seOperateTranSettle = COUNT(*)  FROM [dbo].[eOperateTranSettle]
		SELECT @seOperateTranSettleDtl = COUNT(*)  FROM [dbo].[eOperateTranSettleDtl]
		SELECT @seOperateTranSMS = COUNT(*)  FROM [dbo].[eOperateTranSMS]
		SELECT @seOperateTranStaff = COUNT(*)  FROM [dbo].[eOperateTranStaff]
		SELECT @seSMS = COUNT(*)  FROM [dbo].[eSMS]
		SELECT @seSMSDtl = COUNT(*)  FROM [dbo].[eSMSDtl]
		SELECT @seSMSMessage = COUNT(*)  FROM [dbo].[eSMSMessage]
		SELECT @seSysRetryProcess = COUNT(*) FROM [dbo].[eSysRetryProcess]
		SELECT @seSysRetryProcessDone = COUNT(*) FROM [dbo].[eSysRetryProcessDone]
		SELECT @seTranLog = COUNT(*)  FROM [dbo].[eTranLog]
		SELECT @smOperateComp = COUNT(*)  FROM [dbo].[mOperateComp]
		SELECT @smOperateCompDtl = COUNT(*)  FROM [dbo].[mOperateCompDtl]
		SELECT @smOperateLocationMapping = COUNT(*)  FROM [dbo].[mOperateLocationMapping]
		SELECT @smSeqNoOperateDtl = COUNT(*)  FROM [dbo].[mSeqNoOperateDtl]
		SELECT @smSeqNoSMSDtl = COUNT(*)  FROM [dbo].[mSeqNoSMSDtl]
		SELECT @seOperateTranDtlCapital = COUNT(*) FROM [dbo].[eOperateTranDtlCapital]



		SELECT  DB_NAME() AS dbName,'After Sync And Settle', @smLookUp AS smLookUp, @seAppsPushNotificationDtl AS seAppsPushNotificationDtl,@seAppsRegistrationInfo AS seAppsRegistrationInfo, @seOperateCompCredit AS seOperateCompCredit, 
				@seOperateTran AS seOperateTran, @seOperateTranComp AS seOperateTranComp, @seOperateTranCustHis AS seOperateTranCustHis, @seOperateTranDtl AS seOperateTranDtl,
				@seOperateTranDtlPhoto AS seOperateTranDtlPhoto, @seOperateTranDtlSection AS seOperateTranDtlSection, 
				@seOperateTranIOU AS seOperateTranIOU, @seOperateTranSettle AS seOperateTranSettle, @seOperateTranSettleDtl AS seOperateTranSettleDtl, @seOperateTranSMS AS seOperateTranSMS, @seOperateTranStaff AS seOperateTranStaff,
				@seSMS AS seSMS, @seSMSDtl AS seSMSDtl, @seSMSMessage AS seSMSMessage, @seSysRetryProcess AS seSysRetryProcess, @seSysRetryProcessDone AS seSysRetryProcessDone, @seTranLog AS seTranLog, @smOperateComp AS smOperateComp, 
				@smOperateCompDtl AS smOperateCompDtl, @smOperateLocationMapping AS smOperateLocationMapping, @smSeqNoOperateDtl AS smSeqNoOperateDtl, @smSeqNoSMSDtl AS smSeqNoSMSDtl, @seOperateTranDtlCapital AS seOperateTranDtlCapital;

    IF OBJECT_ID('tempdb..#seOperateTranRID') IS NOT NULL
		DROP TABLE #seOperateTranRID

	SELECT @pRtnCode,@pMsg


END