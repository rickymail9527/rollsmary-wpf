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


	DECLARE @sReturnRowID TABLE (RowID BIGINT)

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
			wCapitalRemark NVARCHAR(200),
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
			wAgentStaffName	NVARCHAR(100)
			)

		DECLARE @sOrgCustWinLossTranData AS TABLE(
			RowID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wRollTranNo VARCHAR(14),
			wDate DATE,
			wCustName NVARCHAR(50),
			wCapitalRemark NVARCHAR(200),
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
			wAgentStaffName	NVARCHAR(100)
	)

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
			FROM dbo.eRollTran ert
		),
		cteCwl AS (
				SELECT cwl.RowID AS wCustWinLossTranRID,cwl.wCustomerRid,rt.wAgentStaffName,cwl.wTableCodeIn,cwl.wSeatType,cwld.wSeatID,
				cwl.wOccupiedTable,cwl.wCapitalRemark,cwl.wLeaveRemark,cwl.wCustRemark,cwl.wLikeRemark,cwl.wOperateType,cwl.wPlayType
				FROM dbo.eCustWinLossTran AS cwl
				LEFT JOIN dbo.eCustWinLossDtl AS cwld ON cwl.RowID = cwld.wCustWinLossTranRID
				LEFT OUTER JOIN cteAllRollTran AS rt ON cwl.wRollTranNo = rt.wTranNo	
				INNER JOIN #sSetCustWinLossTranDataSet AS data ON cwl.RowID = data.RowID and data.wRowNum = @sLoopStart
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
		          wOccupiedTable ,
		          wAgentStaffName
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
		          wOccupiedTable ,
		          wAgentStaffName
		FROM cteCwl


		SET @sLoopStart = 1

		WHILE (
				@sLoopStart <= (
					SELECT COUNT(*)
					FROM #sSetCustWinLossTranDataSet
					)
				)
		BEGIN
			IF @pActionType = 'I'
			BEGIN
				IF (
						SELECT RowID
						FROM #sSetCustWinLossTranDataSet
						WHERE wRowNum = @sLoopStart
						) <= 0
				BEGIN
					EXEC spa.GetRowId @pMainCompNo,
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

				INSERT INTO [dbo].[eCustWinLossTran] (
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
					wShowSMSRemark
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
					ISNULL(wShowSMSRemark,'')
				FROM #sSetCustWinLossTranDataSet
				WHERE wRowNum = @sLoopStart

				SET @sNewSeatID = - 1
				SET @sNewTableCodeIn = ''

				SELECT @sNewSeatID = tmp.wSeatID,
					@sNewTableCodeIn = tmp.wTableCodeIn
				FROM #sSetCustWinLossTranDataSet tmp
				WHERE tmp.wRowNum = @sLoopStart

				IF @sNewSeatID > 0
					AND ISNULL(@sNewTableCodeIn, '') <> ''
				BEGIN
					INSERT INTO [dbo].[eCustWinLossDtl] (
						--RowID - this column value is auto-generated
						wCustWinLossTranRID,
						wTableCodeIn,
						wSeatID,
						wCapital,
						wWinLoss,
						wRolling,
						wUpdBy,
						wUpdDt
						)
					SELECT
						-- RowID - bigint
						@sRowID, -- wCustWinLossTranRID - bigint
						wTableCodeIn, -- varchar
						wSeatID, -- int
						wCapitalAmt, -- numeric
						wWinLoss, -- numeric
						wRollingAmt, -- numeric
						wUpdBy, -- bigint
						@sUpdDt -- datetime2
					FROM #sSetCustWinLossTranDataSet
					WHERE wRowNum = @sLoopStart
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
					wPotentialSMS = tmp.wPotentialSMS,
					wSeatType = ISNULL(tmp.wSeatType, 'SIT'),
					wOccupiedTable = ISNULL(tmp.wOccupiedTable, 'N'),
					cwl.wGunterLogin = ISNULL(tmp.wGunterLogin, ''),
					cwl.wGunterPassword = ISNULL(tmp.wGunterPassword, ''),
					cwl.wSMSRemark = ISNULL(tmp.wSMSRemark,''),
					cwl.wShowSMSRemark = ISNULL(tmp.wShowSMSRemark,'')
				FROM [dbo].[eCustWinLossTran] cwl
				INNER JOIN #sSetCustWinLossTranDataSet tmp
					ON tmp.wRowNum = @sLoopStart
						AND cwl.RowID = tmp.RowID

				UPDATE cwl
				SET
					wCustName = tmp.wCustName,
					wCustomerRid = tmp.wCustomerRid
				FROM [dbo].[eCustWinLossTran] cwl
				INNER JOIN #sSetCustWinLossTranDataSet tmp
					ON tmp.wRowNum = @sLoopStart
						AND cwl.wRelateCustWLTranRID = tmp.RowID

				SET @sCurrSeatID = - 1
				SET @sCurrTableCodeIn = ''

				SELECT TOP 1 @sCurrSeatID = ecwld.wSeatID
				FROM dbo.eCustWinLossDtl ecwld
				INNER JOIN #sSetCustWinLossTranDataSet tmp
					ON tmp.wRowNum = @sLoopStart
						AND ecwld.wCustWinLossTranRID = tmp.RowID
				ORDER BY ecwld.RowID DESC

				SELECT TOP 1 @sCurrTableCodeIn = ecwt.wTableCodeIn
				FROM dbo.eCustWinLossTran ecwt
				INNER JOIN #sSetCustWinLossTranDataSet tmp
					ON tmp.wRowNum = @sLoopStart
						AND ecwt.RowID = tmp.RowID
				ORDER BY ecwt.RowID DESC				

				SET @sNewSeatID = - 1
				SET @sNewTableCodeIn = ''

				SELECT @sNewSeatID = tmp.wSeatID,
					@sNewTableCodeIn = tmp.wTableCodeIn
				FROM [dbo].[eCustWinLossTran] cwl
				INNER JOIN #sSetCustWinLossTranDataSet tmp
					ON tmp.wRowNum = @sLoopStart
						AND cwl.RowID = tmp.RowID

				SET @sCurrCustWinLossRID = - 1

				SELECT @sCurrCustWinLossRID = cwl.RowID
				FROM [dbo].[eCustWinLossTran] cwl
				INNER JOIN #sSetCustWinLossTranDataSet tmp
					ON tmp.wRowNum = @sLoopStart
						AND cwl.RowID = tmp.RowID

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
					FROM [dbo].[eCustWinLossDtl] cwd
					INNER JOIN #sSetCustWinLossTranDataSet tmp
						ON tmp.wRowNum = @sLoopStart
							AND cwd.wCustWinLossTranRID = tmp.RowID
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
					FROM dbo.eCustWinLossDtl cwd
					INNER JOIN #sSetCustWinLossTranDataSet tmp
						ON tmp.wRowNum = @sLoopStart
							AND cwd.wCustWinLossTranRID = tmp.RowID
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
					INSERT INTO dbo.eCustWinLossDtl (
						--RowID - this column value is auto-generated
						wCustWinLossTranRID,
						wTableCodeIn,
						wSeatID,
						wCapital,
						wWinLoss,
						wRolling,
						wUpdBy,
						wUpdDt
						)
					SELECT
						--RowID, -- bigint
						RowID, -- bigint
						wTableCodeIn, -- varchar
						wSeatID, -- int
						wCapitalAmt, -- numeric
						wWinLoss, -- numeric
						wRollingAmt, -- numeric
						wUpdBy, -- bigint
						wUpdDt -- datetime2
					FROM #sSetCustWinLossTranDataSet tmp
					WHERE tmp.wRowNum = @sLoopStart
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
					FROM dbo.eCustWinLossStaff ecwls
					INNER JOIN #sSetCustWinLossTranDataSet scwt
						ON ecwls.wCustWinLossTranRID = scwt.RowID
					) AS tempXML
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)

				EXEC [spa].[SetCustWinLossStaff] @sFollowStaffXMLStr,
				'U',
				@pMainCompNo,
				@pNonceToken,
				@sRtnRowID OUTPUT,			
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT

				DELETE
				FROM dbo.eCustWinLossRemark
				WHERE wCustWinLossTranRID IN (SELECT wCustWinLossTranRID FROM #sSetCustWinLossTranDataSet)

				DELETE cwl
				FROM [dbo].[eCustWinLossTran] cwl
				INNER JOIN #sSetCustWinLossTranDataSet tmp
					ON tmp.wRowNum = @sLoopStart
						AND cwl.RowID = tmp.RowID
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
					inner join eRollTran AS b WITH (nolock)
						ON a.wRollTranNo = b.wTranNo
					WHERE 
						wRowNum=@sRuningIndex;

					SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
					SET @dAgentLineGrp  = ISNULL(@dAgentLineGrp, '');

					SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;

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

						EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
					END

					SET @sRuningIndex = @sRuningIndex + 1;

					-- Recal Day staging table
					 EXEC util.RecalAgentBalRollingDay @pAgentCodeIn = @dAgentCodeIn, -- varchar(14)
						@pFmDate = @dDate, -- date
						@pToDate = @dDate, -- date
						@pCompNo = @dCompNo, -- int
						@pCageCodeIn = @dCageCodeIn, -- varchar(14)
						@pPreview = 'N', -- varchar(1)
						@pUpdate = 'Y' -- varchar(1)
			    END
			    IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

				------------Task #35630 日誌log2017年7月26日 begin-----------------
				SET @sOperationType = IIF(@pActionType = 'D','17','');
				
				SELECT @sTableFollowBy = wFollowBy 
					FROM dbo.eCustWinLossTableStaff 
				WHERE wTableRID IN (SELECT CAST(wTableCodeIn AS BIGINT) FROM #sSetCustWinLossTranDataSet)
							AND wStatus = 'O';

				IF @pActionType = 'I' OR @pActionType = 'D' BEGIN
					SET @sXMLStr = (SELECT
						RowID AS  wCustWinLossTranRID,		
						@sOperationType AS wOperationType,							
						wCustomerRid,
						wAgentStaffName,
						wTableCodeIn,
						wSeatType,
						wSeatID,
						wOccupiedTable,
						wCapitalRemark,
						wLeaveRemark,
						wCustRemark,
						wLikeRemark,
						wOperateType,
						wPlayType,
						@sTableFollowBy AS wTableFollowBy,
						wUpdBy,
						@sUpdDt	 AS wUpdDt
					FROM #sSetCustWinLossTranDataSet AS tempXML
								FOR XML RAW('Record'),
									ROOT('DataSet')					

					);
					EXEC spa.SetCustWinLossTranLog 
						 @pXML = @sXMLStr, -- xml
						 @pActionType = 'I', -- char(1)
						 @pMainCompNo = @pMainCompNo, -- int
						 @pNonceToken = @pNonceToken, -- varchar(64)
						 @pErrCode = @pErrCode OUTPUT, -- int
						 @pErrMsg = @pErrMsg OUTPUT  -- nvarchar(200)
				END
				ELSE BEGIN
					SET @sOldXMLStr = (	SELECT
						RowID AS  wCustWinLossTranRID,					
						wCustomerRid,
						wAgentStaffName,
						wTableCodeIn,
						wSeatType,
						wSeatID,
						wOccupiedTable,
						wCapitalRemark,
						wLeaveRemark,
						wCustRemark,
						wLikeRemark,
						wOperateType,
						wPlayType,
						@sTableFollowBy AS wTableFollowBy,
						wUpdBy,
						@sUpdDt	 AS wUpdDt
					FROM @sOrgCustWinLossTranData AS tempXML
								FOR XML RAW('Record'),
									ROOT('DataSet')				
				  );
					SET @sXMLStr = (SELECT
						RowID AS  wCustWinLossTranRID,											
						wCustomerRid,
						wAgentStaffName,
						wTableCodeIn,
						wSeatType,
						wSeatID,
						wOccupiedTable,
						wCapitalRemark,
						wLeaveRemark,
						wCustRemark,
						wLikeRemark,
						wOperateType,
						wPlayType,
						@sTableFollowBy AS wTableFollowBy,
						wUpdBy,
						@sUpdDt	 AS wUpdDt
					FROM #sSetCustWinLossTranDataSet AS tempXML
								FOR XML RAW('Record'),
									ROOT('DataSet')
					
					);
					 EXEC [spa].[ProcessCustWinLossTranLog]
						 @pXML = @sXMLStr, -- xml
						 @pOldXML = @sOldXMLStr,
						 @pActionType = 'I', -- char(1)
						 @pMainCompNo = @pMainCompNo, -- int
						 @pNonceToken = @pNonceToken, -- varchar(64)
						 @pRtnRowID	= 0,
						 @pErrCode = @pErrCode OUTPUT, -- int
						 @pErrMsg = @pErrMsg  OUTPUT-- nvarchar(200)
				END

				------------Task #35630 日誌log2017年7月26日 end-----------------

			END	   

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
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
END




GO


