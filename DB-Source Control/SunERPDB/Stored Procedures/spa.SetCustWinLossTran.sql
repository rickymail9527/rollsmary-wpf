SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- Stored Procedure

CREATE PROCEDURE [spa].[SetCustWinLossTran] (
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'eCustWinLossTran', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sRuningIndex INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sLoopStart INT = 1,
		@sUpdDt DATETIME2 = dbo.fnUTC8Now(),
		@sCurrCustWinLossRID BIGINT = - 1,
		@sCurrSeatID INT = - 1,
		@sNewSeatID INT = - 1,
		@sCurrTableCodeIn VARCHAR(14),
		@sNewTableCodeIn VARCHAR(14),
		@sXMLStr NVARCHAR(MAX),
		@sOldXMLStr NVARCHAR(MAX),
		@dXmlRowId BIGINT,
		@dAgentLineGrp AS nvarchar(10),
		@dAgentCodeIn AS varchar(14),
		@dDate DATE,
		@dCompNo INT,
		@dCageCodeIn VARCHAR(14),	
		@sOperationType VARCHAR(400),
		@sTableFollowBy BIGINT,
		@vXML XML;


	DECLARE @sReturnRowID TABLE (RowID BIGINT);

	DECLARE @spLogXml xml,
	@tmpGuid varchar(30) = CONCAT(FORMAT(DATEADD(HOUR, 8, dbo.fnUTC8Now()), 'yyyyMMddHHmmssfff'), '_', @pMainCompNo,'00_SCWL'),
	@custWinLossTranRid bigint,
	@spLogRemark varchar(255),
	@spLogUpdBy bigint,
	@spLogUpdDt datetime = @sUpdDt,
	@currSPName varchar(255) = (SELECT OBJECT_NAME(@@PROCID));

	SELECT @spLogXml = (select @tmpGuid as wGuid, dbo.fnUTC8Now() as wExecDateTime, @currSPName as wSPName, 'Start of ' + @currSPName as wRemark,
	@spLogUpdDt as wUpdDt, 'I' as RecordState 
	FOR XML RAW('Record'), ROOT('DataSet'));
	EXEC RollsMary.[spa].[SetSPExecutionLog] @spLogXml, @pMainCompNo, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT;

	--SELECT * FROM @sReturnRowID RETURN;

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sSetCustWinLossTranDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wRollTranNo VARCHAR(14),
			wDate DATE,
			wCustName NVARCHAR(50),
			wCapitalRemark NVARCHAR(1000),
			wLeaveRemark NVARCHAR(200),
			wCustRemark NVARCHAR(200),
			wLikeRemark NVARCHAR(200),
			wStartTime DATETIME2(7),
			wEndTime DATETIME2(7),
			wWinLoss NUMERIC(18, 4),
			wTableCodeIn VARCHAR(14),
			wRealStartTime DATETIME2(7),
			wRealEndTime DATETIME2(7),
			wStatus CHAR(1),
			wRemark NVARCHAR(200),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wCapitalAmt NUMERIC(18, 4),
			wCustomerRid BIGINT,
			wRollingAmt NUMERIC(18, 4),
			wBatchNo VARCHAR(14),
			wCurrCode VARCHAR(3),
			wFxRate NUMERIC(12, 6),
			wOperateType VARCHAR(5),
			wPlayType VARCHAR(10),
			wRouteUsrID VARCHAR(50),
			wRouteSessionID VARCHAR(50),
			wAgentType VARCHAR(15),
			wSeatID INT,
			wRelateCustWLTranRID BIGINT,
			wIsShareGame CHAR(1),
			wIsGambleTableUp CHAR(1),
			wGambleTableUpAmt NUMERIC(18,4),
			wPotentialSMS CHAR(1),
			wSeatType VARCHAR(5),
			wOccupiedTable CHAR(1),
			wGunterLogin VARCHAR(30),
			wGunterPassword VARCHAR(30),
			wSMSRemark nvarchar(200),
			wShowSMSRemark char(1),
			wAgentStaffName	NVARCHAR(50),
			wAgentNickName NVARCHAR(80),

			--20171010 客人詳細 新修改
			wIpadWinLoss NUMERIC(18,4),
			wIpadStatus CHAR(1),
			wIpadEndTime datetime2,
			wIpadRemark NVARCHAR(800),
			wIpadCapitalRemark NVARCHAR(2000),
			wIpadLeaveRemark NVARCHAR(400),

			wMDAgentType NVARCHAR(15),
			wOpenSMSStatus CHAR(1),

			--2018-04-17 Solution of OP#18208 [場面IPAD] 重複顯示記錄問題
			wGuid VARCHAR(30),

			wAgentCodeIn	VARCHAR(14),

			wAdmissionID	BIGINT
		)

		DECLARE @sOrgCustWinLossTranData AS TABLE(
			RowID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wRollTranNo VARCHAR(14),
			wDate DATE,
			wCustName NVARCHAR(50),
			wCapitalRemark NVARCHAR(1000),
			wLeaveRemark NVARCHAR(200),
			wCustRemark NVARCHAR(200),
			wLikeRemark NVARCHAR(200),
			wStartTime DATETIME2(7),
			wEndTime DATETIME2(7),
			wWinLoss NUMERIC(18, 4),
			wTableCodeIn VARCHAR(14),
			wRealStartTime DATETIME2(7),
			wRealEndTime DATETIME2(7),
			wStatus CHAR(1),
			wRemark NVARCHAR(200),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wCapitalAmt NUMERIC(18, 4),
			wCustomerRid BIGINT,
			wRollingAmt NUMERIC(18, 4),
			wBatchNo VARCHAR(14),
			wCurrCode VARCHAR(3),
			wFxRate NUMERIC(12, 6),
			wOperateType VARCHAR(5),
			wPlayType VARCHAR(10),
			wRouteUsrID VARCHAR(50),
			wRouteSessionID VARCHAR(50),
			wAgentType VARCHAR(15),
			wSeatID INT,
			wRelateCustWLTranRID BIGINT,
			wIsShareGame CHAR(1),
			wIsGambleTableUp CHAR(1),
			wGambleTableUpAmt NUMERIC(18,4),
			wPotentialSMS CHAR(1),
			wSeatType VARCHAR(5),
			wOccupiedTable CHAR(1),
			wGunterLogin VARCHAR(30),
			wGunterPassword VARCHAR(30),
			wSMSRemark nvarchar(200),
			wShowSMSRemark char(1),
			wAgentStaffName	NVARCHAR(100),
			wAgentNickName NVARCHAR(80),

			--20171010 客人詳細 新修改
			wIpadWinLoss NUMERIC(18,4),
			wIpadStatus CHAR(1),
			wIpadEndTime datetime2,
			wIpadRemark NVARCHAR(800),
			wIpadCapitalRemark NVARCHAR(2000),
			wIpadLeaveRemark NVARCHAR(400),

			wMDAgentType NVARCHAR(15),

			wPlayRatio NUMERIC(18,4), 
			wTopAmt NUMERIC(18,4),
			wRefNoBPlay VARCHAR(200),
			wOpenSMSStatus CHAR(1),

			--2018-04-17 Solution of OP#18208 [場面IPAD] 重複顯示記錄問題
			wGuid VARCHAR(30),

			wAgentCodeIn	VARCHAR(14),

			wAdmissionID	BIGINT
	)

		DECLARE @sLogTraceTime NVARCHAR(MAX), @sLogTracePrevTime DATETIME2, @sLogTraceCurTime DATETIME2, @sLogTraceBeginTranTime DATETIME2, @sLogTraceDuration numeric(12,3), @sLogStartTime datetime
		DECLARE @sLogRtnCode int, @sLogErrMsg nvarchar(2000)
		--DECLARE @sProcessGuid uniqueidentifier
		--SET @sProcessGuid=newid()

		/* Trace Time */
		SET @sLogStartTime =getdate()
		SET @sLogTraceCurTime = @sLogStartTime
		SELECT TOP 1 @sLogTraceTime = (' Begin of SP (RollTranNo' + ds.wRollTranNo + ',CWLRID' + CAST(ds.RowID AS varchar(20)) + ') : ' 
								+ CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + char(13) + char(10)) -- trace time
							FROM #sSetCustWinLossTranDataSet ds

	-- Get param from select dbo.fnGetAllFieldNameInTable('eCustWinLossTran','','Y','N','N','')
	-- better don't put everything within try, for example
	-- getting mSysTable value
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		;WITH cteAllRollTran AS
		(
			SELECT 
				ert.wAgentCodeIn,
				ert.wTranNo,
				ert.wCardCode,
				ISNULL(ert.wShowType, '') AS wShowType,
				ert.wAgentStaffName,
				ert.wRefNoBPlay
			FROM RollsMary.dbo.eRollTran ert WITH (NOLOCK) 
		),
		cteCwl AS (
				SELECT cwl.RowID AS wCustWinLossTranRID,cwl.wCustomerRid,rt.wAgentStaffName,ma.wNickName AS wAgentNickName,cwl.wTableCodeIn,cwl.wSeatType,cwld.wSeatID,
				cwl.wOccupiedTable,cwl.wCapitalRemark,cwl.wLeaveRemark,cwl.wCustRemark,cwl.wLikeRemark,cwl.wOperateType,cwl.wPlayType,cwl.wStatus,
				drf.wRemark AS wRemark_IPad,drf.wWinLoss AS wWinLoss_IPad,drf.wStatus AS wStatus_IPad ,drf.wEndTime AS  wEndTime_IPad ,drf.wCapitalRemark_IPad,drf.wLeaveRemark_IPad,
				tmp.wMDAgentType, tmp.wUpdBy,
				--ISNULL(ebpta.wRatio, 0.0000) AS wPlayRatio,
				--ISNULL(ebpt.wCapLimitAmt, 0.0000) AS wTopAmt,
				cwl.wRemark,
				cwl.wRealStartTime AS wStartTime,
				cwl.wRealEndTime AS wEndTime,
				cwl.wCurrCode,
				cwl.wWinLoss,
				cwl.wRollingAmt,
				rt.wRefNoBPlay,
				cwl.wCustName,
				tmp.wOpenSMSStatus,
				tmp.wGuid,
				tmp.wAgentCodeIn,
				cwl.wAdmissionID
				FROM #sSetCustWinLossTranDataSet AS tmp 
				INNER JOIN RollsMary.dbo.eCustWinLossTran AS cwl WITH (NOLOCK) ON cwl.RowID = tmp.RowID  
				LEFT JOIN RollsMary.dbo.eCustWinLossDtl AS cwld WITH (NOLOCK) ON cwl.RowID = cwld.wCustWinLossTranRID
				LEFT JOIN cteAllRollTran AS rt ON cwl.wRollTranNo = rt.wTranNo	
				--LEFT JOIN dbo.eBPlayTran AS ebpt ON ebpt.wRefNo = rt.wRefNoBPlay
				--LEFT JOIN dbo.eBPlayTranAgent AS ebpta ON ebpta.wBPlayTranRID = ebpt.RowID				
				LEFT JOIN RollsMary.dbo.mAgent AS ma WITH (NOLOCK)  ON rt.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.eCustWinLossDtl_Draft AS drf WITH (NOLOCK) ON cwl.RowID = drf.wCustWinLossTranRID
				WHERE tmp.wRowNum = @sLoopStart

		)			
		INSERT INTO @sOrgCustWinLossTranData
		        ( RowID ,
		          wCapitalRemark ,
		          wLeaveRemark ,
		          wCustRemark ,
		          wLikeRemark ,
		          wTableCodeIn ,
		          wCustomerRid ,
		          wOperateType ,
		          wPlayType ,
		          wSeatID ,
		          wSeatType ,
				  wStatus,
		          wOccupiedTable ,
		          wAgentStaffName,
				  wAgentNickName,
				  wIpadWinLoss ,
				  wIpadStatus,
				  wIpadEndTime,
				  wIpadRemark ,
				  wIpadCapitalRemark ,
				  wIpadLeaveRemark,
				  wMDAgentType,
				  wUpdBy,
				  wUpdDt,
				  wRemark,
				  wStartTime,
				  wEndTime,
				  wCurrCode,
				  wWinLoss,
				  wRollingAmt,
				  wRefNoBPlay,
				  wCustName,
				  wOpenSMSStatus,
				  wGuid,
				  wAgentCodeIn,
				  wAdmissionID
		        )
		SELECT    wCustWinLossTranRID ,
		          wCapitalRemark ,
		          wLeaveRemark ,
		          wCustRemark ,
		          wLikeRemark ,
		          wTableCodeIn ,
		          wCustomerRid ,
		          wOperateType ,
		          wPlayType ,
		          wSeatID ,
		          wSeatType ,
				  wStatus,
		          wOccupiedTable ,
		          wAgentStaffName,
				  wAgentNickName,
				  wWinLoss_IPad,
				  wStatus_IPad,
				  wEndTime_IPad,
				  wRemark_IPad,
				  wCapitalRemark_IPad,
				  wLeaveRemark_IPad,
				  wMDAgentType,
				  wUpdBy,
				  dbo.fnUTC8Now(),
				  wRemark,
				  wStartTime,
				  wEndTime,
				  wCurrCode,
				  wWinLoss,
				  wRollingAmt,
				  wRefNoBPlay,
				  wCustName,
				  wOpenSMSStatus,
				  wGuid,
				  wAgentCodeIn,
				  wAdmissionID
		FROM cteCwl

		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossTran Action Line336(Start) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		DECLARE @vCntRec INT;
		SELECT @vCntRec = COUNT(*) FROM #sSetCustWinLossTranDataSet;


		SET @sLoopStart = 1

		WHILE (@sLoopStart <= @vCntRec)
		BEGIN
			IF @pActionType = 'I'
			BEGIN
				IF (
						SELECT RowID
						FROM #sSetCustWinLossTranDataSet
						WHERE wRowNum = @sLoopStart
						) <= 0
				BEGIN
					EXEC RollsMary.spa.GetRowId @pMainCompNo,
						@sThisTableName,
						@sRowID OUTPUT
				END
				ELSE
				BEGIN
					SET @sRowID = (
							SELECT RowID
							FROM #sSetCustWinLossTranDataSet
							WHERE wRowNum = @sLoopStart
							)
				END

				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' Insert eCustWinLossTran Line367(Start) : ' + CAST(@sRowID AS varchar(20)) + ' ,' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time


				INSERT INTO RollsMary.[dbo].[eCustWinLossTran] (
					RowID,
					wCompNo,
					wCageCodeIn,
					wRollTranNo,
					wDate,
					wCustName,
					wCapitalRemark,
					wLeaveRemark,
					wCustRemark,
					wLikeRemark,
					wStartTime,
					wEndTime,
					wWinLoss,
					wTableCodeIn,
					wRealStartTime,
					wRealEndTime,
					wStatus,
					wRemark,
					wUpdBy,
					wUpdDt,
					wCapitalAmt,
					wCustomerRid,
					wRollingAmt,
					wBatchNo,
					wCurrCode,
					wFxRate,
					wOperateType,
					wPlayType,
					wRouteUsrID,
					wRouteSessionID,
					wAgentType,
					wRelateCustWLTranRID,
					wIsShareGame,
					wIsGambleTableUp,
					wGambleTableUpAmt,
					wPotentialSMS,
					wSeatType,
					wOccupiedTable,
					wGunterLogin,
					wGunterPassword,
					wSMSRemark,
					wShowSMSRemark,
					wMDAgentType,
					wOpenSMSStatus,
					wGuid,
					wAgentCodeIn,
					wAgentStaffName,
					wAdmissionID
					)
				SELECT @sRowID,
					wCompNo,
					wCageCodeIn,
					wRollTranNo,
					wDate,
					wCustName,
					wCapitalRemark,
					wLeaveRemark,
					wCustRemark,
					wLikeRemark,
					wStartTime,
					wEndTime,
					wWinLoss,
					wTableCodeIn,
					wRealStartTime,
					wRealEndTime,
					wStatus,
					wRemark,
					wUpdBy,
					@sUpdDt,
					wCapitalAmt,
					wCustomerRid,
					wRollingAmt,
					wBatchNo,
					wCurrCode,
					wFxRate,
					wOperateType,
					wPlayType,
					wRouteUsrID,
					wRouteSessionID,
					wAgentType,
					wRelateCustWLTranRID,
					ISNULL(wIsShareGame, 'N'),
					ISNULL(wIsGambleTableUp, 'N'),
					wGambleTableUpAmt,
					wPotentialSMS,
					ISNULL(wSeatType, 'SIT'),
					ISNULL(wOccupiedTable, 'N'),
					ISNULL(wGunterLogin, ''),
					ISNULL(wGunterPassword, ''),
					ISNULL(wSMSRemark,''),
					ISNULL(wShowSMSRemark,''),
					ISNULL(wMDAgentType, ''),
					ISNULL(wOpenSMSStatus, 'Y'),
					ISNULL(wGuid, ''),
					wAgentCodeIn,
					wAgentStaffName,
					wAdmissionID
				FROM #sSetCustWinLossTranDataSet
				WHERE wRowNum = @sLoopStart

				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' Insert eCustWinLossTran Line466(End) : ' + CAST(@sRowID AS varchar(20)) + ' ,' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				--Log SP Execution
				SET @spLogUpdBy = 				
				(SELECT wUpdBy FROM #sSetCustWinLossTranDataSet
				WHERE wRowNum = @sLoopStart)
				SELECT @spLogXml = (select @tmpGuid as wGuid,
				@sRowID as wReferRid,
				dbo.fnUTC8Now() as wExecDateTime,
				@currSPName as wSPName, 
				'Insert ' + @currSPName as wRemark,
				@spLogUpdBy as wUpdBy,
				@spLogUpdDt as wUpdDt,
				'I' as RecordState
				FOR XML RAW('Record'), ROOT('DataSet'));
				EXEC RollsMary.[spa].[SetSPExecutionLog] @spLogXml, @pMainCompNo, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT;
				--End Log Sp Execution

				SET @sNewSeatID = - 1
				SET @sNewTableCodeIn = ''

				SELECT @sNewSeatID = tmp.wSeatID,
					@sNewTableCodeIn = tmp.wTableCodeIn
				FROM #sSetCustWinLossTranDataSet tmp
				WHERE tmp.wRowNum = @sLoopStart

				IF @sNewSeatID > 0
					AND ISNULL(@sNewTableCodeIn, '') <> ''
				BEGIN
					--INSERT INTO [dbo].[eCustWinLossDtl] (
					--	--RowID - this column value is auto-generated
					--	wCustWinLossTranRID,
					--	wTableCodeIn,
					--	wSeatID,
					--	wCapital,
					--	wWinLoss,
					--	wRolling,
					--	wUpdBy,
					--	wUpdDt
					--	)
				SET @sXMLStr = (   SELECT
								   -- RowID - bigint
								   @sRowID AS wCustWinLossTranRID,	  -- wCustWinLossTranRID - bigint
								   wTableCodeIn, -- varchar
								   wSeatID,	  -- int
								   wCapitalAmt,  -- numeric
								   wWinLoss,	  -- numeric
								   wRollingAmt,  -- numeric
								   wUpdBy,	  -- bigint
								   @sUpdDt AS wUpdDt,	  -- datetime2
								   RecordState = 'I'
							    FROM #sSetCustWinLossTranDataSet
							    WHERE wRowNum = @sLoopStart
							    FOR XML RAW('Record'), ROOT('DataSet')
							);

				IF (@sXMLStr <> '')
				BEGIN

					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossDtl Line510(Start) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				    EXEC RollsMary.spa.SetCustWinLossDtl
					   @pXML = @sXMLStr,		   -- xml
					   @pMainCompNo = @pMainCompNo,  -- int
					   @pNonceToken = @pNonceToken,  -- varchar(64)
					   @pErrCode = @pErrCode OUTPUT, -- int
					   @pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)				    

					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossDtl Line520(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time

				END;

				END		

				--20171010 客人詳細 新修改
				SET @sXMLStr = (
					SELECT *
					FROM (
						SELECT @sRowID AS wCustWinLossTranRID,
							wIpadWinLoss AS  wWinLoss,
							wIpadStatus AS  wStatus,
							wIpadEndTime AS wEndTime,
							wIpadRemark AS  wRemark,
							wIpadCapitalRemark AS wCapitalRemark_IPad,
							wIpadLeaveRemark AS wLeaveRemark_IPad,
							wUpdBy AS  wUpdBy,
							@sUpdDt AS  wUpdDt
							FROM #sSetCustWinLossTranDataSet
							WHERE ISNULL(wIpadStatus,'') <> ''	AND wRowNum = @sLoopStart
						) AS tempXML
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

				IF (@sXMLStr <> '') BEGIN	

					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossDtl_Draft Line549(Start) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

					EXEC RollsMary.[spa].[SetCustWinLossDtl_Draft]
						@sXMLStr,
						'I',
						@pMainCompNo,
						@pNonceToken,
						0,
						@pErrCode OUTPUT,
						@pErrMsg OUTPUT

					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossDtl_Draft Line561(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time

				END
			END
			ELSE IF @pActionType = 'U'
			BEGIN
				-- Comment field(s) not allow to update
				-- For exmaple Here, wCashChip & wNNChip is not allowed to update

				UPDATE cwl
				SET
					-- Can use select dbo.fnGetAllFieldNameInTable('eCustWinLossTran','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo,
					wCageCodeIn = tmp.wCageCodeIn,
					wRollTranNo = tmp.wRollTranNo,
					wDate = tmp.wDate,
					wCustName = tmp.wCustName,
					wCapitalRemark = tmp.wCapitalRemark,
					wLeaveRemark = tmp.wLeaveRemark,
					wCustRemark = tmp.wCustRemark,
					wLikeRemark = tmp.wLikeRemark,
					wStartTime = tmp.wStartTime,
					wEndTime = tmp.wEndTime,
					wWinLoss = tmp.wWinLoss,
					wTableCodeIn = tmp.wTableCodeIn,
					wRealStartTime = tmp.wRealStartTime,
					wRealEndTime = tmp.wRealEndTime,
					wStatus = tmp.wStatus,
					wRemark = tmp.wRemark,
					wUpdBy = tmp.wUpdBy,
					wUpdDt = @sUpdDt,
					wCapitalAmt = tmp.wCapitalAmt,
					wCustomerRid = tmp.wCustomerRid,
					wRollingAmt = tmp.wRollingAmt,
					wBatchNo = tmp.wBatchNo,
					wCurrCode = tmp.wCurrCode,
					wFxRate = tmp.wFxRate,
					wOperateType = tmp.wOperateType,
					wPlayType = tmp.wPlayType,
					wRouteUsrID = tmp.wRouteUsrID,
					wRouteSessionID = tmp.wRouteSessionID,
					wAgentType = tmp.wAgentType,
					wIsShareGame = ISNULL(tmp.wIsShareGame,'N'),
					wIsGambleTableUp = ISNULL(tmp.wIsGambleTableUp,'N'),
					wGambleTableUpAmt = tmp.wGambleTableUpAmt,
					wPotentialSMS = (CASE WHEN cwl.wPotentialSMS <> 'N' AND cwl.wPotentialSMS <> '' THEN (CASE WHEN ISNULL(tmp.wPotentialSMS,'N') = 'N' THEN cwl.wPotentialSMS ELSE tmp.wPotentialSMS END) ELSE tmp.wPotentialSMS END),
					wSeatType = ISNULL(tmp.wSeatType, 'SIT'),
					wOccupiedTable = ISNULL(tmp.wOccupiedTable, 'N'),
					cwl.wGunterLogin = ISNULL(tmp.wGunterLogin, ''),
					cwl.wGunterPassword = ISNULL(tmp.wGunterPassword, ''),
					cwl.wSMSRemark = ISNULL(tmp.wSMSRemark,''),
					cwl.wShowSMSRemark = ISNULL(tmp.wShowSMSRemark,''),
					cwl.wMDAgentType = ISNULL(tmp.wMDAgentType, ''),
					cwl.wOpenSMSStatus = ISNULL(tmp.wOpenSMSStatus,'Y'),
					cwl.wAgentCodeIn = tmp.wAgentCodeIn,
					cwl.wAgentStaffName = tmp.wAgentStaffName,
					cwl.wAdmissionID = tmp.wAdmissionID					
				FROM #sSetCustWinLossTranDataSet tmp 
				INNER JOIN RollsMary.[dbo].[eCustWinLossTran] cwl
					ON cwl.RowID = tmp.RowID
				WHERE tmp.wRowNum = @sLoopStart
						AND cwl.RowID = tmp.RowID
						
				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' UPDATE eCustWinLossTran Line621(End) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				--Log SP Execution
				SET @spLogUpdBy = 				
				(SELECT wUpdBy FROM #sSetCustWinLossTranDataSet
				WHERE wRowNum = @sLoopStart)
				SET @sRowID = (SELECT cwl.RowID FROM RollsMary.[dbo].[eCustWinLossTran] cwl
				INNER JOIN #sSetCustWinLossTranDataSet tmp
				ON tmp.wRowNum = @sLoopStart
				AND cwl.RowID = tmp.RowID)
				SELECT @spLogXml = (select @tmpGuid as wGuid,
				@sRowID as wReferRid,
				dbo.fnUTC8Now() as wExecDateTime,
				@currSPName as wSPName, 
				'Update ' + @currSPName as wRemark,
				@spLogUpdBy as wUpdBy,
				@spLogUpdDt as wUpdDt,
				'I' as RecordState
				FOR XML RAW('Record'), ROOT('DataSet'));
				EXEC RollsMary.[spa].[SetSPExecutionLog] @spLogXml, @pMainCompNo, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT;
				--End Log Sp Execution

				UPDATE cwl
				SET
					wCustName = tmp.wCustName,
					wCustomerRid = tmp.wCustomerRid
				FROM #sSetCustWinLossTranDataSet tmp
				INNER JOIN RollsMary.[dbo].[eCustWinLossTran] cwl
					ON cwl.wRelateCustWLTranRID = tmp.RowID
				WHERE tmp.wRowNum = @sLoopStart AND (cwl.wCustName <> tmp.wCustName OR cwl.wCustomerRid = tmp.wCustomerRid)

				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' UPDATE eCustWinLossTran Line633(End) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				SET @sCurrSeatID = - 1
				SET @sCurrTableCodeIn = ''

				SELECT TOP 1 @sCurrSeatID = ecwld.wSeatID
				FROM #sSetCustWinLossTranDataSet tmp
				INNER JOIN RollsMary.dbo.eCustWinLossDtl ecwld WITH (NOLOCK)
					ON ecwld.wCustWinLossTranRID = tmp.RowID
				WHERE tmp.wRowNum = @sLoopStart
				ORDER BY ecwld.RowID DESC

				SELECT TOP 1 @sCurrTableCodeIn = ecwt.wTableCodeIn
				FROM #sSetCustWinLossTranDataSet tmp
				INNER JOIN RollsMary.dbo.eCustWinLossTran ecwt WITH (NOLOCK)
					ON ecwt.RowID = tmp.RowID
				WHERE tmp.wRowNum = @sLoopStart
				ORDER BY ecwt.RowID DESC				

				SET @sNewSeatID = - 1
				SET @sNewTableCodeIn = ''

				SELECT @sNewSeatID = tmp.wSeatID,
					@sNewTableCodeIn = tmp.wTableCodeIn
				FROM #sSetCustWinLossTranDataSet tmp 
				INNER JOIN RollsMary.[dbo].[eCustWinLossTran] cwl WITH (NOLOCK)
					ON cwl.RowID = tmp.RowID
				WHERE tmp.wRowNum = @sLoopStart

				SET @sCurrCustWinLossRID = - 1

				SELECT @sCurrCustWinLossRID = cwl.RowID
				FROM #sSetCustWinLossTranDataSet tmp 
				INNER JOIN RollsMary.[dbo].[eCustWinLossTran] cwl WITH (NOLOCK)
					ON cwl.RowID = tmp.RowID
				WHERE tmp.wRowNum = @sLoopStart

				--SET @pErrMsg = CAST(@sCurrTableCodeIn AS nvarchar)
				--RAISERROR(@pErrMsg, 11,1)

				IF ISNULL(@sCurrTableCodeIn, '') = ''
					AND @sCurrCustWinLossRID > 0
				BEGIN --離座
					--RAISERROR (
					--		'a',
					--		11,
					--		1
					--		)
					DELETE cwd
					FROM #sSetCustWinLossTranDataSet tmp 
					INNER JOIN RollsMary.[dbo].[eCustWinLossDtl] cwd WITH (NOLOCK)
						ON cwd.wCustWinLossTranRID = tmp.RowID
						WHERE tmp.wRowNum = @sLoopStart

					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' DELETE eCustWinLossDtl Line688(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time

							--INSERT INTO dbo.eCustWinLossDtl (
							--	--RowID - this column value is auto-generated
							--	wCustWinLossTranRID,
							--	wTableCodeIn,
							--	wSeatID,
							--	wCapital,
							--	wWinLoss,
							--	wRolling,
							--	wUpdBy,
							--	wUpdDt
							--	)
							--SELECT
							--	--RowID, -- bigint
							--	RowID, -- bigint
							--	wTableCodeIn, -- varchar
							--	wSeatID, -- int
							--	wCapitalAmt, -- numeric
							--	wWinLoss, -- numeric
							--	wRollingAmt, -- numeric
							--	wUpdBy, -- bigint
							--	wUpdDt -- datetime2
							--FROM #sSetCustWinLossTranDataSet tmp
							--WHERE tmp.wRowNum = @sLoopStart
				END
				ELSE IF (
						(
							@sCurrSeatID > 0
							AND @sNewSeatID > 0
							AND @sCurrSeatID <> @sNewSeatID
							)
						OR (
							ISNULL(@sCurrTableCodeIn, '') <> ''
							AND ISNULL(@sNewTableCodeIn, '') <> ISNULL(@sCurrTableCodeIn, '')
							)
						)
					AND @sCurrCustWinLossRID > 0
				BEGIN -- 轉枱/轉座
					--RAISERROR (
					--		'b',
					--		11,
					--		1
					--		)
					--DELETE cwd
					--FROM [dbo].[eCustWinLossDtl] cwd
					--INNER JOIN #sSetCustWinLossTranDataSet tmp
					--	ON tmp.wRowNum = @sLoopStart
					--		AND cwd.wCustWinLossTranRID = tmp.RowID

					--SET @pErrMsg = CAST((SELECT cwd.wSeatID
					--		FROM #sSetCustWinLossTranDataSet tmp
					--		WHERE tmp.wRowNum = @sLoopStart) AS nvarchar)
					--RAISERROR(@pErrMsg, 11,1)

					UPDATE cwd
					SET cwd.wSeatID = (
							SELECT tmp.wSeatID
							FROM #sSetCustWinLossTranDataSet tmp
							WHERE tmp.wRowNum = @sLoopStart
							),
						cwd.wTableCodeIn = (
							SELECT tmp.wTableCodeIn
							FROM #sSetCustWinLossTranDataSet tmp
							WHERE tmp.wRowNum = @sLoopStart
							)
					FROM #sSetCustWinLossTranDataSet tmp 
					INNER JOIN RollsMary.dbo.eCustWinLossDtl cwd WITH (NOLOCK)
						ON cwd.wCustWinLossTranRID = tmp.RowID
					WHERE tmp.wRowNum = @sLoopStart

					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' UPDATE eCustWinLossDtl Line760(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time

				END
				ELSE IF ISNULL(@sCurrTableCodeIn, '') <> ''
					AND ISNULL(@sCurrSeatID, 0) <= 0
					AND @sNewSeatID > 0
					AND @sCurrCustWinLossRID > 0
				BEGIN --入座		
					--RAISERROR (
					--		'c',
					--		11,
					--		1
					--		)
					--INSERT INTO dbo.eCustWinLossDtl (
					--	--RowID - this column value is auto-generated
					--	wCustWinLossTranRID,
					--	wTableCodeIn,
					--	wSeatID,
					--	wCapital,
					--	wWinLoss,
					--	wRolling,
					--	wUpdBy,
					--	wUpdDt
					--	)
					--SELECT
					--	--RowID, -- bigint
					--	RowID, -- bigint
					--	wTableCodeIn, -- varchar
					--	wSeatID, -- int
					--	wCapitalAmt, -- numeric
					--	wWinLoss, -- numeric
					--	wRollingAmt, -- numeric
					--	wUpdBy, -- bigint
					--	wUpdDt -- datetime2
					--FROM #sSetCustWinLossTranDataSet tmp
					--WHERE tmp.wRowNum = @sLoopStart

					SET @sXMLStr = (   SELECT
								   -- RowID - bigint
								   RowID AS wCustWinLossTranRID,	  -- wCustWinLossTranRID - bigint
								   wTableCodeIn, -- varchar
								   wSeatID,	  -- int
								   wCapitalAmt,  -- numeric
								   wWinLoss,	  -- numeric
								   wRollingAmt,  -- numeric
								   wUpdBy,	  -- bigint
								   wUpdDt = @sUpdDt,	  -- datetime2
								   RecordState = 'I'
							    FROM #sSetCustWinLossTranDataSet
							    WHERE wRowNum = @sLoopStart
							    FOR XML RAW('Record'), ROOT('DataSet')
							);

				IF (@sXMLStr <> '')
				BEGIN
				    EXEC RollsMary.spa.SetCustWinLossDtl
					   @pXML = @sXMLStr,		   -- xml
					   @pMainCompNo = @pMainCompNo,  -- int
					   @pNonceToken = @pNonceToken,  -- varchar(64)
					   @pErrCode = @pErrCode OUTPUT, -- int
					   @pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)				    

					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossDtl Line823(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time

				END;
				END

				--20171010 客人詳細 新修改
				SET @sXMLStr = (
					SELECT *
					FROM (
						SELECT RowID AS wCustWinLossTranRID,
							wIpadWinLoss AS  wWinLoss,
							wIpadStatus AS  wStatus,
							wIpadEndTime AS wEndTime,
							wIpadRemark AS  wRemark,
							wIpadCapitalRemark AS wCapitalRemark_IPad,
							wIpadLeaveRemark AS wLeaveRemark_IPad,
							wUpdBy AS  wUpdBy,
							@sUpdDt AS  wUpdDt
							FROM #sSetCustWinLossTranDataSet	
							WHERE ISNULL(wIpadStatus,'') <> ''	AND wRowNum = @sLoopStart
						) AS tempXML
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

				IF (@sXMLStr <> '') BEGIN		
					EXEC RollsMary.[spa].[SetCustWinLossDtl_Draft]
						@sXMLStr,
						'U',
						@pMainCompNo,
						@pNonceToken,
						0,
						@pErrCode OUTPUT,
						@pErrMsg OUTPUT

					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossDtl_Draft Line859(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time

				END

			END
			ELSE IF @pActionType = 'D'
			BEGIN
				DECLARE @sFollowStaffXMLStr xml, @sRtnRowID bigint
					SET @sFollowStaffXMLStr = (
				SELECT *
				FROM (
					SELECT ecwls.RowID AS RowID,
					ecwls.wCustWinLossTranRID AS wCustWinLossTranRID,
					ecwls.wOperateTranDtlRID AS wOperateTranDtlRID,
					ecwls.wFollowBy AS wFollowBy,
					ecwls.wStartDt AS wStartDt,
					ecwls.wEndDt AS wEndDt,
					'D' as wStatus,
					ecwls.wUpdDt AS wUpdDt,
					ecwls.wAuthBy AS wAuthBy
					FROM #sSetCustWinLossTranDataSet scwt 
					INNER JOIN RollsMary.dbo.eCustWinLossStaff ecwls WITH (NOLOCK)
						ON ecwls.wCustWinLossTranRID = scwt.RowID
					) AS tempXML
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)

				EXEC RollsMary.[spa].[SetCustWinLossStaff] @sFollowStaffXMLStr,
				'U',
				@pMainCompNo,
				@pNonceToken,
				@sRtnRowID OUTPUT,			
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT

				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossStaff Line896(End) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				--DELETE
				--FROM dbo.eCustWinLossRemark
				--WHERE wCustWinLossTranRID IN (SELECT wCustWinLossTranRID FROM #sSetCustWinLossTranDataSet)

				DELETE cwl
				FROM #sSetCustWinLossTranDataSet tmp 
				INNER JOIN RollsMary.[dbo].[eCustWinLossRemark] cwl WITH (NOLOCK)
					ON cwl.wCustWinLossTranRID = tmp.RowID
				WHERE tmp.wRowNum = @sLoopStart

				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' DELETE eCustWinLossRemark Line909(End) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				DELETE cwl
				FROM #sSetCustWinLossTranDataSet tmp 
				INNER JOIN RollsMary.[dbo].[eCustWinLossTran] cwl WITH (NOLOCK)
					ON cwl.RowID = tmp.RowID
				WHERE tmp.wRowNum = @sLoopStart

				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' DELETE eCustWinLossTran Line918(End) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				--20171010 客人詳細 新修改
				SET @sXMLStr = (
					SELECT *
					FROM (
						SELECT RowID AS wCustWinLossTranRID,
							wIpadWinLoss AS  wWinLoss,
							wIpadStatus AS  wStatus,
							wIpadEndTime AS wEndTime,
							wIpadRemark AS  wRemark,
							wIpadCapitalRemark AS wCapitalRemark_IPad,
							wIpadLeaveRemark AS wLeaveRemark_IPad,
							wUpdBy AS  wUpdBy,
							@sUpdDt AS  wUpdDt
						 FROM #sSetCustWinLossTranDataSet	
						) AS tempXML
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

				EXEC RollsMary.[spa].[SetCustWinLossDtl_Draft]
					@sXMLStr,
					'D',
					@pMainCompNo,
					@pNonceToken,
					0,
					@pErrCode OUTPUT,
					@pErrMsg OUTPUT	

				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossDtl_Draft Line949(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time

			END

			SET @sLoopStart = @sLoopStart + 1
		END


		IF @pActionType IN('I','U','D') BEGIN
			    SELECT @sRecCount = COUNT(*) FROM #sSetCustWinLossTranDataSet
			    SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);

	            WHILE @sRuningIndex <= @sRecCount BEGIN
					SET @dSyncUrl = NULL;

					SELECT 
						@dAgentCodeIn = b.wAgentCodeIn,@dXmlRowId=a.RowID, @dDate = a.wDate, @dCompNo = a.wCompNo, @dCageCodeIn = a.wCageCodeIn 
					FROM #sSetCustWinLossTranDataSet a
					inner join RollsMary.dbo.eRollTran AS b WITH (nolock)
						ON a.wRollTranNo = b.wTranNo
					WHERE 
						wRowNum=@sRuningIndex;

					SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM RollsMary.dbo.mAgent WITH (nolock) WHERE wAgentCodeIn = @dAgentCodeIn;
					SET @dAgentLineGrp  = ISNULL(@dAgentLineGrp, '');

					SELECT TOP 1 @dSyncUrl = wValue FROM RollsMary.dbo.mSysTable WITH (nolock) WHERE wItemCode = 'SYNC_URL_' + CONVERT(VARCHAR(10),@dAgentLineGrp);

					IF @dSyncUrl IS NOT NULL
					BEGIN
						--EXEC spa.SynRecToOthLineGrp
						--(
							/*
							@pCompMainNo	 = @pMainCompNo,
							@pTableName		 = 'eChipTran',
							@pRowId			 = @dXmlRowId,
							@pActionType	 = @pActionType, -- I/U/D
							@pAgentLineGrp	 = @dAgentLineGrp,
							@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
							@pIsPostNow		 = 0,
							@pErrCode		 = @pErrCode OUTPUT,
							@pErrMsg		 = @pErrMsg OUTPUT
							*/
						--)
						SELECT @vXML=
							(SELECT @pMainCompNo		AS pCompMainNo,
									'eCustWinLossTran'	AS pTableName,
									@dXmlRowId			AS pRowId,
									@pActionType		AS pActionType,
									@dAgentLineGrp		AS pAgentLineGrp,
									'DEFAULT'			AS pSyncType,
									0					AS pIsPostNow
							FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC RollsMary.[spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT

						SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
						SET @sLogTraceTime = @sLogTraceTime +' SetQueProcs Line1007(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time
					END

					SET @sRuningIndex = @sRuningIndex + 1;

					-- Recal Day staging table
					--2018-03-16 14:50 CALL UTIL.RecalAgentBalRollingDay改為Queue
					 EXEC RollsMary.spa.SetQueProcsRecalRollDay
					   @pAgentCodeIn = @dAgentCodeIn, -- varchar(14)
					   @pFmDate = @dDate,			-- date
					   @pToDate =@dDate,			-- date
					   @pCompNo = @dCompNo,			-- int
					   @pCageCodeIn = @dCageCodeIn; -- varchar(14)

					   SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					   SET @sLogTraceTime = @sLogTraceTime +' SetQueProcsRecalRollDay Line1022(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time
					/*
					2018-03-16 14:50 改為Queue
					 EXEC util.RecalAgentBalRollingDay @pAgentCodeIn = @dAgentCodeIn, -- varchar(14)
						@pFmDate = @dDate, -- date
						@pToDate = @dDate, -- date
						@pCompNo = @dCompNo, -- int
						@pCageCodeIn = @dCageCodeIn, -- varchar(14)
						@pPreview = 'N', -- varchar(1)
						@pUpdate = 'Y' -- varchar(1)
					*/
			    END
			    IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

				------------Task #35630 日誌log2017年7月26日 begin-----------------
				SET @sOperationType = (CASE WHEN @pActionType = 'I' THEN '18' WHEN @pActionType = 'D' THEN '17' ELSE '' END) --IIF(@pActionType = 'D','17','');

				SELECT @sTableFollowBy = wFollowBy 
					FROM RollsMary.dbo.eCustWinLossTableStaff WITH (NOLOCK)
				WHERE wTableRID IN (SELECT CAST(wTableCodeIn AS BIGINT) FROM #sSetCustWinLossTranDataSet)
							AND wStatus = 'O';

				IF @pActionType = 'I' OR @pActionType = 'D' BEGIN
					SET @sXMLStr = (SELECT
						tempXML.RowID AS  wCustWinLossTranRID,		
						@sOperationType AS wOperationType,							
						tempXML.wCustomerRid,
						tempXML.wAgentStaffName,
						tempXML.wAgentNickName,
						tempXML.wTableCodeIn,
						tempXML.wSeatType,
						tempXML.wSeatID,
						tempXML.wOccupiedTable,
						tempXML.wCapitalRemark,
						tempXML.wLeaveRemark,
						tempXML.wCustRemark,
						tempXML.wLikeRemark,
						tempXML.wOperateType,
						tempXML.wPlayType,
						tempXML.wStatus,
						@sTableFollowBy AS wTableFollowBy,
						tempXML.wIpadWinLoss AS wWinLoss_IPad,
					    tempXML.wIpadStatus AS wStatus_IPad,
						tempXML.wIpadEndTime AS wEndTime_IPad,
						tempXML.wIpadRemark AS wRemark_IPad,
						tempXML.wIpadCapitalRemark AS wCapitalRemark_IPad,
						tempXML.wIpadLeaveRemark AS wLeaveRemark_IPad,
						tempXML.wMDAgentType,
						tempXML.wUpdBy,
						@sUpdDt	 AS wUpdDt,
						ISNULL(ebpta.wRatio, 0.0000) AS wPlayRatio,
						ISNULL(ebpt.wCapLimitAmt, 0.0000) AS wTopAmt,
						tempXML.wRemark,
						tempXML.wRealStartTime AS wStartTime,
						tempXML.wRealEndTime AS wEndTime,
						tempXML.wCurrCode,
						tempXML.wWinLoss,
						tempXML.wRollingAmt,
						ert.wRefNoBPlay AS wRefNoBPlay,
						tempXML.wCustName,
						tempXML.wOpenSMSStatus
					FROM #sSetCustWinLossTranDataSet AS tempXML
					LEFT JOIN RollsMary.dbo.eRollTran AS ert WITH(NOLOCK) ON ert.wTranNo = tempXML.wRollTranNo
					LEFT JOIN RollsMary.dbo.eBPlayTran AS ebpt WITH(NOLOCK) ON ebpt.wRefNo = ert.wRefNoBPlay
					LEFT JOIN RollsMary.dbo.eBPlayTranAgent AS ebpta WITH(NOLOCK) ON ebpta.wAgentCodeIn = ert.wAgentCodeIn AND ebpta.wBPlayTranRID = ebpt.RowID
								FOR XML RAW('Record'),
									ROOT('DataSet')					

					);
					EXEC RollsMary.spa.SetCustWinLossTranLog 
						 @pXML = @sXMLStr, -- xml
						 @pActionType = 'I', -- char(1)
						 @pMainCompNo = @pMainCompNo, -- int
						 @pNonceToken = @pNonceToken, -- varchar(64)
						 @pErrCode = @pErrCode OUTPUT, -- int
						 @pErrMsg = @pErrMsg OUTPUT  -- nvarchar(200)

					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossTranLog Line1100(End) : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + CHAR(13) + CHAR(10) -- trace time
				END
				ELSE BEGIN				    
					SET @sOldXMLStr = (	SELECT
						tempXML.RowID AS  wCustWinLossTranRID,					
						tempXML.wCustomerRid,
						tempXML.wAgentStaffName,
						tempXML.wAgentNickName,
						tempXML.wTableCodeIn,
						tempXML.wSeatType,
						tempXML.wSeatID,
						tempXML.wOccupiedTable,
						tempXML.wCapitalRemark,
						tempXML.wLeaveRemark,
						tempXML.wCustRemark,
						tempXML.wLikeRemark,
						tempXML.wOperateType,
						tempXML.wPlayType,
						tempXML.wStatus,
						@sTableFollowBy AS wTableFollowBy,
						tempXML.wIpadWinLoss AS  wWinLoss_IPad,
						tempXML.wIpadStatus AS  wStatus_IPad,
						tempXML.wIpadEndTime AS  wEndTime_IPad,
						tempXML.wIpadRemark AS  wRemark_IPad,
						tempXML.wIpadCapitalRemark AS  wCapitalRemark_IPad,
						tempXML.wIpadLeaveRemark AS  wLeaveRemark_IPad,
						tempXML.wMDAgentType,
						tempXML.wUpdBy,
						@sUpdDt	 AS wUpdDt,
						ISNULL(ebpta.wRatio, 0.0000) AS wPlayRatio,
						ISNULL(ebpt.wCapLimitAmt, 0.0000) AS wTopAmt,
						tempXML.wRemark,
						tempXML.wStartTime,
						tempXML.wEndTime,
						tempXML.wCurrCode,
						tempXML.wWinLoss,
						tempXML.wRollingAmt,
						ert.wRefNoBPlay AS wRefNoBPlay,
						tempXML.wCustName,
						tempXML.wOpenSMSStatus
					FROM @sOrgCustWinLossTranData AS tempXML
					LEFT JOIN RollsMary.dbo.eRollTran AS ert WITH(NOLOCK) ON ert.wTranNo = tempXML.wRollTranNo
					LEFT JOIN RollsMary.dbo.eBPlayTran AS ebpt WITH(NOLOCK) ON ebpt.wRefNo = ert.wRefNoBPlay
					LEFT JOIN RollsMary.dbo.eBPlayTranAgent AS ebpta WITH(NOLOCK) ON ebpta.wAgentCodeIn = ert.wAgentCodeIn AND ebpta.wBPlayTranRID = ebpt.RowID
								FOR XML RAW('Record'),
									ROOT('DataSet')				
				  );
					SET @sXMLStr = (SELECT
						tempXML.RowID AS  wCustWinLossTranRID,											
						tempXML.wCustomerRid,					
						tempXML.wAgentStaffName,
						tempXML.wAgentNickName,
						tempXML.wTableCodeIn,
						tempXML.wSeatType,
						tempXML.wSeatID,
						tempXML.wOccupiedTable,
						tempXML.wCapitalRemark,
						tempXML.wLeaveRemark,
						tempXML.wCustRemark,
						tempXML.wLikeRemark,
						tempXML.wOperateType,
						tempXML.wPlayType,
						tempXML.wStatus,
						@sTableFollowBy AS wTableFollowBy,
						tempXML.wIpadWinLoss AS  wWinLoss_IPad,
						tempXML.wIpadStatus AS  wStatus_IPad,
						tempXML.wIpadEndTime AS  wEndTime_IPad,
						tempXML.wIpadRemark AS  wRemark_IPad,
						tempXML.wIpadCapitalRemark AS  wCapitalRemark_IPad,
						tempXML.wIpadLeaveRemark AS  wLeaveRemark_IPad,
						tempXML.wMDAgentType,
						tempXML.wUpdBy,
						@sUpdDt	 AS wUpdDt,
						ISNULL(ebpta.wRatio, 0.0000) AS wPlayRatio,
						ISNULL(ebpt.wCapLimitAmt, 0.0000) AS wTopAmt,
						tempXML.wRemark,
						tempXML.wRealStartTime AS wStartTime,
						tempXML.wRealEndTime AS wEndTime,
						tempXML.wCurrCode,
						tempXML.wWinLoss,
						tempXML.wRollingAmt,
						ert.wRefNoBPlay AS wRefNoBPlay,
						tempXML.wCustName,
						tempXML.wOpenSMSStatus
					FROM #sSetCustWinLossTranDataSet AS tempXML
					LEFT JOIN RollsMary.dbo.eRollTran AS ert WITH(NOLOCK) ON ert.wTranNo = tempXML.wRollTranNo
					LEFT JOIN RollsMary.dbo.eBPlayTran AS ebpt WITH(NOLOCK) ON ebpt.wRefNo = ert.wRefNoBPlay
					LEFT JOIN RollsMary.dbo.eBPlayTranAgent AS ebpta WITH(NOLOCK) ON ebpta.wAgentCodeIn = ert.wAgentCodeIn AND ebpta.wBPlayTranRID = ebpt.RowID
								FOR XML RAW('Record'),
									ROOT('DataSet')

					);
					 --EXEC [spa].[ProcessCustWinLossTranLog]
						-- @pXML = @sXMLStr, -- xml
						-- @pOldXML = @sOldXMLStr,
						-- @pActionType = 'I', -- char(1)
						-- @pMainCompNo = @pMainCompNo, -- int
						-- @pNonceToken = @pNonceToken, -- varchar(64)
						-- @pRtnRowID	= 0,
						-- @pErrCode = @pErrCode OUTPUT, -- int
						-- @pErrMsg = @pErrMsg  OUTPUT-- nvarchar(200)

					SELECT @vXML=
						(SELECT @sXMLStr		AS wXML,
								@sOldXMLStr		AS wOldXML,
								'I'				AS wActionType,
								@pMainCompNo	AS wMainCompNo,
								@pNonceToken	AS wNonceToken,
								0				AS wRtnRowID
						FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC RollsMary.[spa].[SetQueProcs] 'PROSSCUSTWINLOSSTRANLOG', @vXML, @pErrCode OUTPUT, @pErrMsg OUTPUT
				END

				------------Task #35630 日誌log2017年7月26日 end-----------------

			END	   

			--Log SP Execution
			SELECT @spLogXml = (select @tmpGuid as wGuid,
			@sRowID as wReferRid,
			dbo.fnUTC8Now() as wExecDateTime,
			@currSPName as wSPName, 
			'End of ' + @currSPName as wRemark,
			@spLogUpdDt as wUpdDt,
			@spLogUpdBy as wUpdBy,
			'I' as RecordState
			FOR XML RAW('Record'), ROOT('DataSet'));
			EXEC RollsMary.[spa].[SetSPExecutionLog] @spLogXml, @pMainCompNo, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			--End Log Sp Execution

		-- Return RowID affected
		--SELECT RowID = RowID
		--FROM #sSetCustWinLossTranDataSet
		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC RollsMary.spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogStartTime;
	SET @sLogTraceCurTime = GETDATE();
	SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = 'Total Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15))
							+ (CASE WHEN @sLogTraceBeginTranTime IS NOT NULL THEN ' , Update Duration (s):' + CAST((DATEDIFF(ms, @sLogTraceBeginTranTime, @sLogTraceCurTime) * 0.001) AS VARCHAR(15)) ELSE '' END) + CHAR(13) + CHAR(10)
							+ @sLogTraceTime +' resultHandle : ' + CAST(CONVERT(VARCHAR(30), @sLogTraceCurTime,121) AS VARCHAR(100)) -- trace time
	BEGIN TRY
		IF @sLogTraceDuration > 10 BEGIN
			EXEC RollsMary.spa.RmTempDb_WriteLog 0, 0,N'spa.SetCustWinLossTran', @sLogTraceTime, @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
		END
	END TRY
	BEGIN CATCH
	END CATCH
END






GO
