SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsDaily_S01_IOUOverdue100Days] (
	/*
		版面：需要用job去call,每日早上8點call一次
		Remark: OP#36540,OP#34339 這個需要每天check 一次所有的戶口, 如果欠M單 >= 100 天跟上次SyncLog對比不一致, 每天早上 8點 sync 過去一次
				參考sp:[RollsMary].[spa].[CalAgentAccountTypeUpDownV4]
		
		2020-01-23_15:13:11  OP#36540.P6. Limo也需要Sync([spa].[SetQueProcsDaily_S01_IOUOverdue100Days] 也加上Limo的)
		2020-01-23_11:46:06 OP#36540.P4. AgentAccTypeSynLog 新建Table, Sync的Record要Save下來/ OP#36540.P5.每天RUN時, Check跟Save下來的Table對比, 不一致的就Sync
		2020-01-23_09:33:04 OP#36540.P2. [spa].[SetQueProcsDaily_S01_IOUOverdue100Days]  扣除個人借貸 
		2019-12-27 OP#35026,欠M100天, 所有會籍都不會派放禮遇,所有N01之外的會籍欠M100都要Sync
		2019-12-27 OP#35026,欠M100天, 所有會籍都不會派放禮遇，2019-12-31生效
			--2019-11-22 OP#34871,[新會籍] 欠M label 問題更新，参考sp:GetSMSAgentCreditLabel call fnGetDirectCreditAccAgentList
		exec [spa].[SetQueProcsDaily_S01_IOUOverdue100Days] 0, ''
		
		exec [Rollsmary].[spa].[SetQueProcsDaily_S01_IOUOverdue100Days] 0,'', 10 --Try RUN
		exec [Rollsmary].[spa].[SetQueProcsDaily_S01_IOUOverdue100Days] 0,'', 1 --Try RUN
		exec [Rollsmary].[spa].[SetQueProcsDaily_S01_IOUOverdue100Days] 0,'', 0 -- RUN

	
	*/
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT, 
	@pTestModel		INT = 0 --0/1/Other,  0 run  1 TestModel
)
AS
BEGIN
	SET NOCOUNT ON;
	/*OP#36540.P4. AgentAccTypeSynLog 新建Table, Sync的Record要Save下來
	  OP#36540.P5.每天RUN時, Check跟Save下來的Table對比, 不一致的才需要Sync*/
	DECLARE @sCurDateTime DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
		    @sRecIndex INT = 1,------------------------
			@sRecCount INT = 0,
			@sSpParam NVARCHAR(MAX),
			@sRowID BIGINT,
			@sMainCompNo INT = 10,
			@sAgentCodeIn VARCHAR(14),
		    @sIsPass INT = 0;

	DECLARE @sLastMaxReferRID BIGINT = 0, 
		@sCurrentMaxReferRID BIGINT = 0,
		@sSeqNoTableCode VARCHAR(50) = 'AgentAccTypeSynLog_MaxReferRID',
	    @sApiName VARCHAR(50) = 'SUNAppAgent'

    --所有會籍都不會派放禮遇，2019-12-31生效
    IF DATEDIFF(DAY,'2019-12-31',@sCurDateTime) > 0  
	BEGIN
		SET @sIsPass = 1;
	END
	ELSE IF DATEDIFF(DAY,'2019-12-31',@sCurDateTime) = 0 
	BEGIN
		DECLARE @sDailyAllAgentLogUpdDataAction VARCHAR(30) = '';
		SET @sDailyAllAgentLogUpdDataAction = CONCAT('DAILY_ALL_AGENT_DONE_',FORMAT(@sCurDateTime, 'yyyyMMdd'));
		IF EXISTS(SELECT 1 FROM SUNERP.dbo.AgentAccTypeLog AS aatl WHERE aatl.AgentCodeIn = '' AND aatl.UpdDataAction = @sDailyAllAgentLogUpdDataAction)
		BEGIN
			SET @sIsPass = 1;
		END
	END
	
	--用於算欠M, 查股東沒有壞賬的戶口List
	CREATE TABLE #sShareNonBadDebtLst(
		wAgentCodeIn		VARCHAR(14),
	);

	--用於算欠M不超過xx天
	CREATE TABLE #sShareMarkerDownLineAgent(
		wAgentCodeIn		VARCHAR(14),
		wLvlAgentCodeIn		VARCHAR(14)
	);

	--欠M多少天, 用於查是否"欠M大於等於100天"
	CREATE TABLE #sIOUOverdue100DaysLst (
		wRowNum BIGINT,
		wAgentCodeIn	VARCHAR(14),
		wIOUOverDay	   INT
	);

	--Sync過去的是IsArrears100Days='Y', 現時Check到IsArrears100Days='N', 要重新Sync
	CREATE TABLE #sSyncArrears100DaysHasReturnLst (
		wAgentCodeIn	VARCHAR(14)
	);
	--Sync過去的是IsArrears100Days='N'或未Sync, 現時Check到IsArrears100Days='Y', 要重新Sync
	CREATE TABLE #sNewArrears100DaysList (
		wAgentCodeIn	VARCHAR(14)
	);

	--要Sync的AgentList:  #sIOUOverdue100DaysLst +  #sSyncArrears100DaysHasReturnLst
	CREATE TABLE #sSyncAgentList (
		wRowNum BIGINT IDENTITY(1,1),
		wAgentCodeIn	VARCHAR(14)
	);
	

	BEGIN TRY
		SET @pTestModel = ISNULL(@pTestModel, 0);

		IF @pTestModel IN(0,1)	
			BEGIN TRAN

		---------AgentAccTypeSynLog 記錄SUNAppAgent最新Sync過去的Log----------------
		BEGIN

			--每天RUN時記錄最大的eAPILogDone.RowID, 下次RUN時, 僅需要找比這個大的, 經提高RUN的效率
		IF NOT EXISTS(SELECT 1 FROM SUNERP.dbo.SeqNo AS sn WHERE sn.TableCode = @sSeqNoTableCode) AND @pTestModel IN(0,1)
		BEGIN
		
			INSERT INTO SUNERP.dbo.SeqNo(CompNo, CageCodeIn, TableCode, SeqNo, Prefix, SeqYear)
			VALUES(0, -- CompNo - int
			''  , -- CageCodeIn - varchar(14)
			@sSeqNoTableCode  , -- TableCode - varchar(50)
			0   , -- SeqNo - bigint
			''  , -- Prefix - varchar(5)
			''  -- SeqYear - varchar(4)
				)
		END

		SELECT @sLastMaxReferRID = sn.SeqNo FROM SUNERP.dbo.SeqNo AS sn WHERE sn.TableCode = @sSeqNoTableCode;

			 SELECT * 
			   into #sAPILogDoneOrg
			   FROM  RollsMary_Sync.dbo.eAPILogDone api
			   where api.wApiName = @sApiName AND api.RowID > @sLastMaxReferRID
				
			  ;WITH cteAPI AS (
					SELECT 
					  APIRank =RANK () OVER (PARTITION BY api.wReferRID ORDER BY api.wCurDateTime DESC, api.RowID desc ),
							api.wCurDateTime, api.wApiName, api.wQueryStr, api.wPostData, CAST(api.wReferRID AS VARCHAR(14)) AS wAgentCodeIn,  api.wUpdDt, api.RowID
						FROM #sAPILogDoneOrg AS  api

			   ),cteApiUpd AS (
				SELECT api.APIRank,
						 IsArrears100Days = IIF(CHARINDEX('arrears_100_days',api.wPostData) > 0, SUBSTRING(api.wPostData,CHARINDEX('arrears_100_days',api.wPostData) +19,1), 'N') , 
						AccountType = IIF(CHARINDEX('agent_tiers',api.wPostData) > 0, SUBSTRING(api.wPostData,CHARINDEX('agent_tiers',api.wPostData) +14,3), ''), 
						api.wCurDateTime, api.wApiName, api.wQueryStr, api.wPostData, api.wAgentCodeIn, ISNULL(api.wUpdDt,api.wCurDateTime) AS wUpdDt, api.RowID
						FROM  cteAPI api
					WHERE api.APIRank = 1
				)
				SELECT api.APIRank, api.IsArrears100Days, 
						AccountType = IIF(ISNULL(api.AccountType,'') IN('N01','A01','A02','A03','A04','G01','G02','G03','G04','G05','G06','S01','S02'),api.AccountType,''), 
						api.wCurDateTime, api.wApiName, 
						api.wQueryStr, api.wPostData, api.wAgentCodeIn, api.wUpdDt, api.RowID
					INTO #sSyncApiLog	
					FROM cteApiUpd	api

			--當前最大的ReferRID
				SELECT @sCurrentMaxReferRID = MAX(RowID) 
					FROM #sSyncApiLog;
				
				IF @sCurrentMaxReferRID IS NOT NULL  AND @pTestModel in(0,1)
				BEGIN
					UPDATE sn
						  SET sn.SeqNo = @sCurrentMaxReferRID
						FROM SUNERP.dbo.SeqNo AS sn
						WHERE sn.TableCode = @sSeqNoTableCode
				END

				IF @pTestModel IN(0,1)
				BEGIN 
					--Update AgentAccTypeSynLog
					UPDATE aatsl
						SET aatsl.UpdDT = @sCurDateTime,
							aatsl.SyncCrtTimestamp = ssal.wCurDateTime,
							aatsl.SyncDoneDT = ssal.wUpdDt,
							aatsl.AccountType = ssal.AccountType,
							aatsl.IsArrears100Days = ssal.IsArrears100Days,
							aatsl.ReferRID = ssal.RowID,
							aatsl.PostData = ssal.wPostData,
							aatsl.QueryStr = ssal.wQueryStr
					FROM SUNERP.dbo.AgentAccTypeSynLog AS aatsl
					INNER JOIN #sSyncApiLog AS ssal ON aatsl.AgentCodeIn = ssal.wAgentCodeIn AND aatsl.ApiName = ssal.wApiName

				 --Insert AgentAccTypeSynLog 
				 INSERT INTO SUNERP.dbo.AgentAccTypeSynLog(AgentCodeIn, APIName, UpdDT, SyncCrtTimestamp, SyncDoneDT, AccountType, IsArrears100Days, 
						ReferRID, QueryStr, PostData, CrtTimestamp)
					 SELECT ssal.wAgentCodeIn,ssal.wApiName, @sCurDateTime, ssal.wCurDateTime, ssal.wUpdDt, ssal.AccountType,ssal.IsArrears100Days,
						ssal.RowID,ssal.wQueryStr,ssal.wPostData, @sCurDateTime
						FROM #sSyncApiLog AS ssal
						LEFT JOIN SUNERP.dbo.AgentAccTypeSynLog AS aatsl ON aatsl.AgentCodeIn = ssal.wAgentCodeIn AND aatsl.ApiName = ssal.wApiName
						WHERE aatsl.AgentCodeIn IS NULL;
							   
				UPDATE sn
					  SET sn.SeqNo = @sCurrentMaxReferRID
					FROM SUNERP.dbo.SeqNo AS sn
					WHERE sn.TableCode = @sSeqNoTableCode
			END

		END
		----------END AgentAccTypeSynLog 記錄SUNAppAgent最新Sync過去的Log------------------------


		;WITH cteDirectCreditAccLst AS (
			SELECT ma.wAgentCodeIn
			FROM dbo.mAgent ma
			WHERE ma.wIsDirectCreditAcc = 'Y' 
			 -- AND ma.wAccountType NOT IN('N01')
			  AND (ma.wAccountType = 'S01' OR @sIsPass = 1) --尊皇-股東 S01   --2019-12-26 OP#35026,欠M100天, 所有會籍都不會派放禮遇,所有會籍欠M100都要Sync
		),
		cteBadDebtLst AS (
			SELECT mae.wAgentCodeIn
			FROM dbo.mAgentExt AS mae
			INNER JOIN cteDirectCreditAccLst cdca ON mae.wAgentCodeIn =  cdca.wAgentCodeIn
			WHERE ISNULL(mae.wCreditBlackList, '') = 'Y'
		)
		INSERT INTO #sShareNonBadDebtLst(wAgentCodeIn)
		SELECT cdca.wAgentCodeIn 
		FROM cteDirectCreditAccLst AS cdca
		LEFT JOIN cteBadDebtLst cbd ON cdca.wAgentCodeIn = cbd.wAgentCodeIn
		WHERE cbd.wAgentCodeIn IS  NULL  --股東-- 除了信貸黑名單的股東

		;WITH cteDirectLevel AS (
			SELECT mal.wAgentCodeIn, snbdl.wAgentCodeIn AS wLvlAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
			FROM dbo.mAgentLevel mal
			INNER JOIN #sShareNonBadDebtLst snbdl ON snbdl.wAgentCodeIn = mal.wLvlAgentCodeIn
			INNER JOIN dbo.mAgentLevel mal2 ON mal.wAgentCodeIn = mal2.wAgentCodeIn AND ISNULL(mal2.wExpireYearMth,'') = ''
			INNER JOIN dbo.mAgent ma2 ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn AND (ISNULL(ma2.wIsDirectCreditAcc,'N') = 'Y' OR ma2.wAgentLevel = 1)
			WHERE ISNULL(mal.wExpireYearMth,'') = ''
			GROUP BY mal.wAgentCodeIn, snbdl.wAgentCodeIn
		)		
		--直接授信Agent的下線,排除其他直接授信或其下線...
		--2019-11-22 OP#34871,[新會籍] 欠M label 問題更新，参考sp:GetSMSAgentCreditLabel call fnGetDirectCreditAccAgentList
		INSERT INTO #sShareMarkerDownLineAgent(wAgentCodeIn, wLvlAgentCodeIn)
		SELECT dl.wAgentCodeIn, dl.wLvlAgentCodeIn
		FROM cteDirectLevel dl	
		INNER JOIN mAgentLevel mal ON dl.wAgentCodeIn = mal.wAgentCodeIn AND ISNULL(mal.wExpireYearMth,'') = '' AND (dl.wDirectLevel <= mal.wAgentLevel AND mal.wLvlAgentCodeIn = dl.wLvlAgentCodeIn)

		--欠M天數
		INSERT INTO #sIOUOverdue100DaysLst(wRowNum, wAgentCodeIn, wIOUOverDay)
		SELECT ROW_NUMBER() OVER(ORDER BY dla.wLvlAgentCodeIn) AS wRowNum, 
			   dla.wLvlAgentCodeIn,
			   MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sCurDateTime) - ISNULL(iou.wCreditDay, 0) + 1) AS wDayPassed
		FROM dbo.mAgentIOU iou	
		INNER JOIN #sShareMarkerDownLineAgent dla ON iou.wAgentCodeIn = dla.wAgentCodeIn
		WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) AND
			  iou.wOverdue = 'Y' AND iou.wMType <> 'CH' --OP#36540.P2. [spa].[SetQueProcsDaily_S01_IOUOverdue100Days]  扣除個人借貸 
		GROUP BY dla.wLvlAgentCodeIn
		HAVING MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sCurDateTime) - ISNULL(iou.wCreditDay, 0) + 1) >= 100

		INSERT INTO #sIOUOverdue100DaysLst(wRowNum, wAgentCodeIn, wIOUOverDay)
			 SELECT  0,ma.wAgentCodeIn, 1
				FROM   dbo.mAgent ma 
				INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn 
					AND  (( ISNULL(mae.wCreditBlackList,'') = 'Y' AND ma.wIsDirectCreditAcc = 'Y') OR  ISNULL(mae.wStopM,'') = 'Y' ) 
				WHERE ma.wAccountType NOT IN('N01') AND ma.wType = 'AGENT'

		IF @pTestModel = 10
		BEGIN
			SELECT @sIsPass AS '@sIsPass'
			SELECT '##AgentAccTypeSynLog',aatsl.*
				FROM SUNERP.dbo.AgentAccTypeSynLog AS aatsl
				WHERE aatsl.IsArrears100Days = 'Y' AND aatsl.ApiName = @sApiName AND aatsl.AgentCodeIn = '1000010206'

			SELECT '##sIOUOverdue100DaysLst',*
				FROM #sIOUOverdue100DaysLst sIou
				WHERE sIou.wAgentCodeIn = '1000010206'
		END

		;WITH cteIOUOverduSync AS (
			SELECT aatsl.AgentCodeIn
				FROM SUNERP.dbo.AgentAccTypeSynLog AS aatsl
				WHERE aatsl.IsArrears100Days = 'Y' AND aatsl.ApiName = @sApiName
		), cteSyncArrears100DaysReturn AS (
			SELECT civ.AgentCodeIn
				FROM cteIOUOverduSync civ
			EXCEPT
			SELECT sIou.wAgentCodeIn
				FROM #sIOUOverdue100DaysLst sIou
		)
		INSERT INTO #sSyncArrears100DaysHasReturnLst(wAgentCodeIn)
			SELECT csa.AgentCodeIn
				FROM cteSyncArrears100DaysReturn csa
				INNER JOIN sunerp.dbo.AgentAccType AS aat  ON csa.AgentCodeIn = aat.AgentCodeIn
				WHERE aat.AccountType NOT IN('N01')
	
		--Sync過去的是IsArrears100Days='N'或未Sync, 現時Check到IsArrears100Days='Y', 要重新Sync
		;WITH cteNewArrears100DaysList AS(
			SELECT sIou.wAgentCodeIn
				FROM #sIOUOverdue100DaysLst sIou
			EXCEPT
			 SELECT wAgentCodeIn = aatsl.AgentCodeIn
				FROM SUNERP.dbo.AgentAccTypeSynLog AS aatsl
				WHERE aatsl.IsArrears100Days = 'Y' AND aatsl.ApiName = @sApiName
		)
		INSERT INTO #sNewArrears100DaysList(wAgentCodeIn)
			SELECT cna.wAgentCodeIn
				FROM  cteNewArrears100DaysList cna
				INNER JOIN sunerp.dbo.AgentAccType AS aat  ON cna.wAgentCodeIn = aat.AgentCodeIn
				WHERE aat.AccountType NOT IN('N01')


		;WITH cteSyncAgentList AS(
			SELECT siodl.wAgentCodeIn
				FROM #sNewArrears100DaysList AS siodl
			 UNION
			 SELECT ssa.wAgentCodeIn
				FROM #sSyncArrears100DaysHasReturnLst AS ssa
		)
		INSERT INTO #sSyncAgentList(wAgentCodeIn)
			 SELECT csal.wAgentCodeIn
				FROM cteSyncAgentList csal
				ORDER BY csal.wAgentCodeIn;


		--2020-01-23_15:13:11  OP#36540.P6. Limo也需要Sync
		IF @pTestModel IN(0,1)
		BEGIN		
			UPDATE ma
				  SET ma.wUpdDt = @sCurDateTime
				FROM Rollsmary.dbo.mAgent AS ma
				INNER JOIN #sSyncAgentList AS ssal ON ma.wAgentCodeIn = ssal.wAgentCodeIn
		END

		IF @pTestModel <> 0
		BEGIN
			SELECT '###sNewArrears100DaysList',* FROM #sNewArrears100DaysList;
			SELECT '###sSyncArrears100DaysHasReturnLst', sa.wAgentCodeIn, ma.wAgentCode_Old, ma.wAccountType,Arrears100Days = 'N',ma.wUpdDt
				FROM #sSyncArrears100DaysHasReturnLst sa
				INNER JOIN Rollsmary.dbo.mAgent AS ma ON sa.wAgentCodeIn = ma.wAgentCodeIn
			SELECT '##sSyncAgentList',* FROM #sSyncAgentList
		END

		SELECT @sRecCount = COUNT(*) FROM #sSyncAgentList
		IF @pTestModel IN(0,1)
		BEGIN
			WHILE @sRecIndex <= @sRecCount 
			BEGIN
				SELECT @sAgentCodeIn = wAgentCodeIn FROM #sSyncAgentList WHERE wRowNum = @sRecIndex

				SET @sSpParam = '@pCompMainNo=''' + CONVERT(VARCHAR(4), @sMainCompNo) + '''' +
								', @pActionName=''' + 'AGENT' + '''' +
								', @pSyncRefRowID=''' + @sAgentCodeIn + '''' +
								', @pSyncData=NULL' +
								', @pActionType=''' + 'U' + '''' +
								', @pErrCode=@pErrCode OUTPUT' +
								', @pErrMsg=@pErrMsg OUTPUT';

				EXEC spa.GetRowID @sMainCompNo, 'eQueProcs',
								  @sRowID OUTPUT;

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
					@sRowID ,
					@sMainCompNo ,
					'SYN_RECTO_OTHER_PARTIES' ,
					'spa.SynRecToOtherParties' ,
					@sSpParam ,
					'O' ,
					1000000000 ,
					@sCurDateTime ,
					1000000000 ,
					@sCurDateTime
				);

				SET @sRecIndex = @sRecIndex + 1
			END
		END

		IF @pTestModel = 0
			COMMIT
		ELSE IF @pTestModel = 1
			ROLLBACK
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

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END

	    -- Write Log
	  	EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	IF OBJECT_ID('tempdb..#sShareNonBadDebtLst') IS NOT NULL
		DROP TABLE #sShareNonBadDebtLst;
	IF OBJECT_ID('tempdb..#sShareMarkerDownLineAgent') IS NOT NULL
		DROP TABLE #sShareMarkerDownLineAgent;
	IF OBJECT_ID('tempdb..#sIOUOverdue100DaysLst') IS NOT NULL
		DROP TABLE #sIOUOverdue100DaysLst;
	IF OBJECT_ID('tempdb..#sSyncArrears100DaysHasReturnLst') IS NOT NULL
		DROP TABLE #sSyncArrears100DaysHasReturnLst;
	IF OBJECT_ID('tempdb..#sSyncAgentList') IS NOT NULL
		DROP TABLE #sSyncAgentList;
	IF OBJECT_ID('tempdb..#sNewArrears100DaysList') IS NOT NULL
		DROP TABLE #sNewArrears100DaysList
	IF OBJECT_ID('tempdb..#sAPILogDoneOrg') is not	 null
		DROP table #sAPILogDoneOrg;
	IF OBJECT_ID('tempdb..#sSyncApiLog') IS NOT NULL
		DROP TABLE #sSyncApiLog;
		
END
GO
