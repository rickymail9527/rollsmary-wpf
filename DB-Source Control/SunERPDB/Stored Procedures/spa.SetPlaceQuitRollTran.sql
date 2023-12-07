SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spa].[SetPlaceQuitRollTran]
	/*
	  版面:場面管理-->離場輸贏
	  remark:這個sp涉及到RollsMary_Operate Db,相關RollsMary sp:GetRollTranDtlOperateByTranNo,RollsMary_Operate sp:OPDB_GetValue_SetPlaceQuitRollTran,
	  如要修改此sp,需要檢查這兩個相關的sp是否需要修改
	*/ 
	@pMainCompNo INT,
	@pCompNo INT,
	@pRollTranTranNo VARCHAR(18),
	@pCustWinLoss NUMERIC(18, 4),
	@pUpdBy BIGINT,
	@pCntProblemOperateStatusFirst INT,
	@pCntProblemOperateStatusSecond INT,
	@pMessage NVARCHAR(MAX),
	@pRtnCode INT = 0 OUTPUT,
	@pErrMessage NVARCHAR(MAX) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCntRollTranOperate INT = 0,
		@sCntProblemOperateStatus INT = 0,
		@sCntRollTranBPlay INT = 0,
		@sCntProblemBPlayStatus INT = 0,
		@sOpNewDbFlow  VARCHAR(1),
		@sAgentCodeIn VARCHAR(14),
		@sRollTranRID BIGINT,
		@sTripRid BIGINT

	SET @sOpNewDbFlow =  RollsMary.[dbo].[fnGetIsOpNewDbFlow]();

	SELECT @sCntRollTranOperate = COUNT(*)
	FROM RollsMary.dbo.eRollTranDtlOperate
	WHERE wTranNo = @pRollTranTranNo

	SELECT @sCntRollTranBPlay = COUNT(*)
	FROM RollsMary.dbo.eRollTranDtlBPlay ertdb
	WHERE wTranNo = @pRollTranTranNo

	-- begin update eTripSMSTrace
	-- 戶口轉碼卡離場的時候需要update eTripSMSTrace的數據 #36728 2017-08-30
	SELECT @sAgentCodeIn = rt.wAgentCodeIn, @sRollTranRID = rt.RowID
	FROM RollsMary.dbo.eRollTran rt
	WHERE wTranNo = @pRollTranTranNo

	CREATE TABLE #sMDAgentLst
		(
		  wAgentCodeIn VARCHAR(14) ,
		  wUpdDt DATETIME2(7)
		);

		INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) EXEC spq.GetMDAgentLst;

	IF ISNULL((SELECT mst.wValue FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'PLACE_MDCONTACT_CHECK'),'N') = 'Y' 
		BEGIN
			IF(SELECT COUNT(1) FROM #sMDAgentLst sml WHERE sml.wAgentCodeIn = @sAgentCodeIn) > 0 
			BEGIN
				DECLARE @sMDFollowBy bigint = 0, @sMDOnSiteContactBy bigint = 0

				SELECT @sMDFollowBy = emn.wFollowBy, @sMDOnSiteContactBy = emn.wOnSiteContactBy FROM RollsMary.dbo.eMDContactNotes emn WHERE emn.wRollTranNo = @pRollTranTranNo

				IF ISNULL(@sMDFollowBy,0) = 0 AND ISNULL(@sMDOnSiteContactBy,0) = 0 
				BEGIN
					SET @pRtnCode = 1
					SET @pErrMessage = N'市場部未做接觸確認'
					--RAISERROR (@pErrMsg, 11, 1)

					RETURN;
				END
			END
		END

	BEGIN TRY
		DECLARE @sMessage NVARCHAR(MAX),
			@sLogRtnCode INT,
			@sLogErrMessage NVARCHAR(MAX)

		-- 有營運綁定
		IF @sCntRollTranOperate > 0
		BEGIN
		    IF(ISNULL(@sOpNewDbFlow,'') <> 'Y')
			BEGIN
				-- 檢查營運狀態
				SELECT @sCntProblemOperateStatus = COUNT(*)
				FROM RollsMary.dbo.eRollTranDtlOperate rtdo WITH (NOLOCK)
				INNER JOIN RollsMary.dbo.eOperateTranDtl otd
					ON rtdo.wOperateTranDtlRID = otd.RowID
				WHERE rtdo.wTranNo = @pRollTranTranNo
					AND (
						(
							otd.wStatusOperate <= 1
							OR otd.wStatusOperate >= 7
							)
						OR (
							otd.wStatusPlace = 1
							AND otd.wStatusOperate = 2
							) --未確定開場
						OR (
							otd.wStatusPlace = 2
							AND otd.wStatusOperate = 6
							) --已確認離場
						)
					AND otd.wStatusOperate <> 9

				IF @sCntProblemOperateStatus > 0
				BEGIN
					SET @sMessage = (
							SELECT wNow = GETDATE(),
								wStaffRID = @pUpdBy,
								rtdo.wOperateTranRefNo,
								rtdo.wOperateTranDtlRID,
								otd.wStatusOperate,
								otd.wStatusPlace,
								otd.wStatusSMS
							FROM RollsMary.dbo.eRollTranDtlOperate rtdo WITH (NOLOCK)
							INNER JOIN RollsMary.dbo.eOperateTranDtl otd
								ON rtdo.wOperateTranDtlRID = otd.RowID
							WHERE rtdo.wTranNo = @pRollTranTranNo
								AND (
									(
										otd.wStatusOperate <= 1
										OR otd.wStatusOperate >= 7
										)
									OR (
										otd.wStatusPlace = 1
										AND otd.wStatusOperate = 2
										) --未確定開場
									OR (
										otd.wStatusPlace = 2
										AND otd.wStatusOperate = 6
										) --已確認離場
									)
							FOR XML AUTO
							)

					EXEC spa.WriteErrorLog @pMainCompNo,
						@pCompNo,
						'SetPlaceQuitRollTran',
						@sMessage,
						@sLogRtnCode,
						@sLogErrMessage
						/*
					SET @pRtnCode = 1
					SET @pErrMessage = '相關營運場次狀態並非進行中, 不能離場, 請聯絡營運同事檢查';
					RETURN;
					*/
				END

				-- 檢查訊息狀態, 是否已發離場訊息
				SELECT @sCntProblemOperateStatus = COUNT(*)
				FROM RollsMary.dbo.eRollTranDtlOperate rtdo WITH (NOLOCK)
				INNER JOIN RollsMary.dbo.eOperateTranDtl otd WITH (NOLOCK)
					ON rtdo.wOperateTranDtlRID = otd.RowID
				WHERE rtdo.wTranNo = @pRollTranTranNo
					AND otd.wStatusSMS < 1
					AND otd.wStatusOperate <> 9

				IF @sCntProblemOperateStatus > 0
				BEGIN
					SET @pRtnCode = 1
					SET @pErrMessage = N'相關營運場次未發開場訊息, 不能離場, 請聯絡營運同事檢查';

					RETURN;
				END
			END
			ELSE
			BEGIN
			   IF @pCntProblemOperateStatusFirst > 0
			   BEGIN
				   EXEC spa.WriteErrorLog @pMainCompNo,
							@pCompNo,
							'SetPlaceQuitRollTran',
							@pMessage,
							@sLogRtnCode,
							@sLogErrMessage
			   END

			   IF @pCntProblemOperateStatusSecond > 0
			   BEGIN
					SET @pRtnCode = 1
					SET @pErrMessage = N'相關營運場次未發開場訊息, 不能離場, 請聯絡營運同事檢查';

					RETURN;
			   END
			END
		END

		-- 有B數綁定
		IF @sCntRollTranBPlay > 0
		BEGIN
			-- 檢查B數狀態
			SELECT @sCntProblemBPlayStatus = COUNT(*)
			FROM RollsMary.dbo.eRollTranDtlBPlay ertdb WITH (NOLOCK)
			INNER JOIN RollsMary.dbo.eBPlayTranDtl ebtd
				ON ertdb.wBPlayTranDtlRID = ebtd.RowID
			WHERE ertdb.wTranNo = @pRollTranTranNo
				AND (
					(
						ebtd.wStatusBPlay <= 1
						OR ebtd.wStatusBPlay >= 7
						)
					OR (
						ebtd.wStatusPlace = 1
						AND ebtd.wStatusBPlay = 2
						) --未確定開場
					OR (
						ebtd.wStatusPlace = 2
						AND ebtd.wStatusBPlay = 6
						) --已確認離場
					)

			IF @sCntProblemBPlayStatus > 0
			BEGIN
				SET @sMessage = (
						SELECT wNow = GETDATE(),
							wStaffRID = @pUpdBy,
							ertdb.wBPlayTranRefNo,
							ertdb.wBPlayTranDtlRID,
							ebtd.wStatusBPlay,
							ebtd.wStatusPlace,
							ebtd.wStatusSMS
						FROM RollsMary.dbo.eRollTranDtlBPlay ertdb WITH (NOLOCK)
						INNER JOIN RollsMary.dbo.eBPlayTranDtl ebtd
							ON ertdb.wBPlayTranDtlRID = ebtd.RowID
						WHERE ertdb.wTranNo = @pRollTranTranNo
							AND (
								(
									ebtd.wStatusBPlay <= 1
									OR ebtd.wStatusBPlay >= 7
									)
								OR (
									ebtd.wStatusPlace = 1
									AND ebtd.wStatusBPlay = 2
									) --未確定開場
								OR (
									ebtd.wStatusPlace = 2
									AND ebtd.wStatusBPlay = 6
									) --已確認離場
								)
						FOR XML AUTO
						)

				EXEC spa.WriteErrorLog @pMainCompNo,
					@pCompNo,
					'SetPlaceQuitRollTran',
					@sMessage,
					@sLogRtnCode,
					@sLogErrMessage
					/*
				SET @pRtnCode = 1
				SET @pErrMessage = '相關B數場次狀態並非進行中, 不能離場, 請聯絡B數同事檢查';
				RETURN;
                */
			END
					-- 檢查訊息狀態, 是否已發離場訊息
					--SELECT
					--	@sCntProblemBPlayStatus = COUNT(*)
					--FROM
					--	eRollTranDtlBPlay ertdb  WITH (NOLOCK)
					--INNER JOIN
					--	dbo.eBPlayTranDtl ebtd  WITH (NOLOCK) ON ertdb.wBPlayTranDtlRID = ebtd.RowID
					--WHERE
					--	ertdb.wTranNo = @pRollTranTranNo
					--AND
					--	ebtd.wStatusSMS < 1
					--IF @sCntProblemBPlayStatus > 0 BEGIN
					--	SET @pRtnCode = 1
					--	SET @pErrMessage = '相關B數場次狀態並非進行中, 不能離場, 請聯絡B數同事檢查';
					--	RETURN;
					--END
		END

		BEGIN TRAN

		IF(ISNULL(@sOpNewDbFlow,'') <> 'Y') BEGIN
			--- Update 營運
			UPDATE otd
			SET wStatusOperate = '10',
				wStatusPlace = '2',
				wRolling = ISNULL(rt.wRolling, 0),
				otd.wWinLoss = ISNULL(@pCustWinLoss, 0),
				otd.wEndBy = @pUpdBy,
				wUpdBy = @pUpdBy,
				wUpdDt = GETDATE()
			FROM RollsMary.dbo.eRollTran rt
			INNER JOIN RollsMary.dbo.eRollTranDtlOperate rtdo
				ON rt.wTranNo = rtdo.wTranNo
			INNER JOIN RollsMary.dbo.eOperateTranDtl otd
				ON rtdo.wOperateTranDtlRID = otd.RowID
			WHERE otd.wStatusOperate IN ('1', '2', '3', '4', '5', '6')
				AND rt.wTranNo = @pRollTranTranNo
		END
		
		--- Update B單
		;WITH cteLastSeq
		AS (
			SELECT ebtd.RowID,
				ebtd.wBPlayTranRID,
				ebtd.wSeqNo - 1 AS wSeqNo
			FROM RollsMary.dbo.eRollTranDtlBPlay ertdb
			INNER JOIN RollsMary.dbo.eBPlayTranDtl ebtd
				ON ebtd.RowID = ertdb.wBPlayTranDtlRID
			WHERE ebtd.wSeqNo != 1
				AND ertdb.wTranNo = @pRollTranTranNo
			),
		cteCapitalAmt
		AS (
			SELECT cls.RowID,
				ebtd.wTableCheckOutAmt AS wCapital
			FROM cteLastSeq cls
			INNER JOIN RollsMary.dbo.eBPlayTranDtl ebtd
				ON cls.wBPlayTranRID = ebtd.wBPlayTranRID
					AND cls.wSeqNo = ebtd.wSeqNo
			
			UNION
			
			SELECT ebtd.RowID,
				wCapital
			FROM RollsMary.dbo.eRollTranDtlBPlay ertdb
			INNER JOIN RollsMary.dbo.eBPlayTranDtl ebtd
				ON ebtd.RowID = ertdb.wBPlayTranDtlRID
			WHERE ebtd.wSeqNo = 1
				AND ertdb.wTranNo = @pRollTranTranNo
			)
		UPDATE ebtd
		SET --ebtd.wStatusBPlay = '10',
			--wStatusPlace = '2',
			wRolling = ISNULL(rt.wRolling, 0),
			--ebtd.wWinLoss = ISNULL(@pCustWinLoss, 0),
			--ebtd.wTableCheckOutAmt = cca.wCapital + ISNULL(@pCustWinLoss, 0),
			--ebtd.wEndBy = @pUpdBy,
			wUpdBy = @pUpdBy,
			wUpdDt = GETDATE()
		FROM RollsMary.dbo.eRollTran rt
		INNER JOIN RollsMary.dbo.eRollTranDtlBPlay ertdb
			ON rt.wTranNo = ertdb.wTranNo
		INNER JOIN RollsMary.dbo.eBPlayTranDtl ebtd
			ON ertdb.wBPlayTranDtlRID = ebtd.RowID
		INNER JOIN cteCapitalAmt cca
			ON ebtd.RowID = cca.RowID
		WHERE ebtd.wStatusBPlay IN ('1', '2', '3', '4', '5', '6')
			AND rt.wTranNo = @pRollTranTranNo

		--- Update RollTran 場面 status
		UPDATE RollsMary.dbo.eRollTran
		SET wStatus_Place = 'C',
			wCustWinLoss = @pCustWinLoss,
			wUpdBy = @pUpdBy,
			wUpdDt = GETDATE()
		WHERE wTranNo = @pRollTranTranNo

		-- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
		--IF(SELECT COUNT(1) FROM dbo.fnGetMDAgentLst() WHERE wAgentCodeIn = @sAgentCodeIn) > 0
		--BEGIN
		DECLARE @sTripXMLStr NVARCHAR(MAX)

		SELECT @sTripXMLStr =
		(SELECT @sAgentCodeIn AS wAgentCodeIn,'MARY' AS wFromType,rt.wInDateTime AS wStartDateTime,rt.wOutDateTime AS wEndDateTime, rt.wCompNo AS wCompNo,'' AS wExtSMSType,
			'PlaceInfoEnd' AS wExtInfoType, rt.wUpdBy AS wUpdBy, rt.wUpdDt AS wUpdDt, 'OnlyUpdateTripSMSTrace' AS wExtFlowAction
		FROM RollsMary.dbo.eRollTran rt
		WHERE rt.wTranNo = @pRollTranTranNo 
		FOR XML RAW('Record'),ROOT('DataSet'));

		EXEC RollsMary.[spa].[SetProcessTripActionFlow] @sTripXMLStr, @pCompNo, 0,'','N','','','',@pRtnCode OUTPUT,@pErrMessage OUTPUT
		IF ISNULL(@pErrMessage,'') <> ''
		BEGIN
			RAISERROR(@pErrMessage, 11, 1);
		END
		--END

		SET @pRtnCode = 0;
		SET @pErrMessage = '';

		COMMIT TRAN
	END TRY

	BEGIN CATCH
		WHILE @@trancount <> 0
		BEGIN
			ROLLBACK TRAN
		END

		DECLARE @vLogInfo NVARCHAR(MAX),
			@sProc VARCHAR(100)
		DECLARE @sRtnCodeLog INT;
		DECLARE @sErrMessageLog NVARCHAR(MAX)

		SELECT @sProc = OBJECT_NAME(@@PROCID)

		SET @pRtnCode = - 1
		SET @pErrMessage = 'UNHANDLED_EXCEPTION';

		EXEC RollsMary.spa.WriteErrorLog @pMainCompNo,
			@pCompNo,
			@sProc,
			@vLogInfo,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT

		SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
	END CATCH

	IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
	   DROP TABLE #sMDAgentLst;
END
GO
