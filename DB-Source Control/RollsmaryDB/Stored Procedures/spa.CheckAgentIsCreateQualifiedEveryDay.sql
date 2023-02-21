SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[CheckAgentIsCreateQualifiedEveryDay]
/*
	版面:每日08:00都會call一次,判斷 會籍開戶條件是否滿足
	Remark:2018-07-23 OP#20576,會籍開戶條件
		 改這個sp需要check一下相關的sp是否需要修改：
				    (1)[spa].[CheckAgentIsCreateQualified]
				    (2)[spq].[GetAgentIsCreateQualified]
					(3)[spq].[CheckAgentIsCanCancelCredit]

	4. 開戶條件: 於開戶45天期內未能滿足條件(1) & 條件(2) 要求, 系統會被標籤為[開戶條件不達標停用]
		條件 1:
		澳門: 開戶24小時內 >=HKD 10萬轉碼 或 >=HK100萬存款 45天
		菲律賓: 開戶24小時內 >= PHP 50萬轉碼 或 >= PHP 500萬存款 45天
		柬埔寨: 開戶24小時內 >= USD 1萬 或 >= 1萬存款 45天
		OR
		條件 2:
		澳門 / 菲律賓 / 柬埔寨 地區開戶 24小時內上線批額 >=HKD 100萬 (需要有條件1 轉碼數才可以取消批額)

		EXCEPTION CASE:
		澳洲 / 韓國 / 越南 地區開戶並沒有任何開戶條件

	5. "特批戶口"於開戶後第30天才檢查 (4); 特批戶口亦需要於頭30天內完成開戶條件 (存款條件只需要維持到開戶45天)
	- 如特批開戶第30天仍未乎合(4) 開戶條件, 系統會發送訊息給戶主 "通知新開戶特批免開戶條件第30日未達開戶條件SMS" (attachment: 開戶條款SMS20180713.xlsx)
	- 如特批開戶第45天仍未乎合(4) 開戶條件, 系統會發送訊息給戶主 "通知新開戶特批免開戶條件45日未達開戶條件停用戶口時SMS" (attachment: 開戶條款SMS20180713.xlsx)

	6. 如不乎合(4)開戶條件而被標籤為[開戶條件不達標停用], 系統需要停用該戶口 (如果戶口沒有存款)
*/
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #tmpCurrRate(
		wCurrCode	 VARCHAR(3),
		wToCurrCode  VARCHAR(3),
		wFxRate		 DECIMAL(18, 6)
	);

	CREATE TABLE #sAgentSpecialCreate(	
		wAgentCodeIn				VARCHAR(14),
		wIsSpecialCreateAcct		VARCHAR(1),
		wOneDayDateTimeEnd			DATETIME2(7),
		wIs1Day						VARCHAR(1), --開戶到現在已經過了一天了
		wIs30Day					VARCHAR(1), --開戶到現在已經過了30天了
		wIs45Day					VARCHAR(1), --最後一次check，即是到第45天了
		wIsSpecialCreateQualified	VARCHAR(1), --默認I
		wRollingQualified			VARCHAR(1), --24小時內轉碼是否滿足條件 Y/N
		wCashChipQualified			VARCHAR(1), --存款是否滿足條件 Y/N，存款要求45天內每一分鐘都需要滿足條件
		wCreditTranQualified		VARCHAR(1), --24小時內批額是否滿足條件 Y/N
	)

	CREATE TABLE #sAgentSMS(
		wAgentCodeIn		VARCHAR(14),
		wRemindAgentType	VARCHAR(15),
		wRemindType			VARCHAR(15)
	);

	CREATE TABLE #sAgentRec
    (		
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),     
	    wAgentCodeIn varchar(14),
		wType nvarchar(15),
		wCurrCode varchar(3),
		wAmount numeric (18,6) default 0,
		wCanMove varchar(1)
    );

	DECLARE @sDateTime						DATETIME2(7) = dbo.fnUTC8Now(),
			@sAgentCreateCheckStartDateTime DATETIME2(7) = '2018-09-01 00:00:00',
			@sTable							VARCHAR(50),
			@sUseArchCreditTran				VARCHAR(1),
			@sUseArchRollTran				VARCHAR(1),
			@sXML							XML,
			@sBeginTranCount				INT,
			@sLowerAgentCount				INT,
			@sAgentCodeIn					VARCHAR(14)

	SET @sBeginTranCount = @@trancount

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SPECIALCREATEACCT' AND wValue = 'Y')
		BEGIN
			
			SELECT @sAgentCreateCheckStartDateTime = CONVERT(DATETIME2,ISNULL(mst.wValue,'2018-09-01 00:00:00'))
			FROM dbo.mSysTable mst WITH(NOLOCK)
			WHERE mst.wItemCode = 'AGENTCREATECHECK_DATE'

			INSERT INTO #sAgentSpecialCreate (wAgentCodeIn,wIsSpecialCreateAcct,wOneDayDateTimeEnd,wIs1Day,wIs30Day,wIs45Day,wIsSpecialCreateQualified,wRollingQualified,wCashChipQualified,wCreditTranQualified)
			SELECT ma.wAgentCodeIn,wIsSpecialCreateAcct,DATEADD(DAY,1,ma.wCreateDate),IIF(DATEDIFF(DAY,ma.wCreateDate,@sDateTime) >= 1,'Y','N'),IIF(DATEDIFF(DAY,ma.wCreateDate,@sDateTime) = 30,'Y','N'),IIF(DATEDIFF(DAY,ma.wCreateDate,@sDateTime) = 45,'Y','N'),'I','N','N','N'
			FROM dbo.mAgent ma WITH(NOLOCK)
			INNER JOIN dbo.mAgentExt mae WITH(NOLOCK) ON mae.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ma.wType = 'AGENT' AND
				  ma.wStatus IN ('A','I') AND
				  mae.wIsSpecialCreateQualified = 'I' AND
				  DATEDIFF(DAY,ma.wCreateDate,@sDateTime) <= 45 AND
				  ma.wCreateDate >= @sAgentCreateCheckStartDateTime

			IF EXISTS(SELECT 1 FROM #sAgentSpecialCreate)
			BEGIN
				INSERT INTO #tmpCurrRate (wCurrCode, wToCurrCode, wFxRate)
				SELECT wCurrCode,wToCurrCode,wFxRate
				FROM dbo.fnGetCurrList_All('','','','')

				SET @sTable = 'eCreditTran';
				EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
											@pDateTime = @sDateTime, -- varchar(20)
											@pUseArch = @sUseArchCreditTran OUTPUT;	--varchar(1)

				SET @sTable = 'eRollTran';
				EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
											@pDateTime = @sDateTime, -- varchar(20)
											@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
		
				--判斷轉碼數
				;WITH cteRollTranDtl AS(
					SELECT RowID, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollDateTime FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
					UNION ALL
					SELECT RowID, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollDateTime  FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
				),cteAgentRolling AS(
					SELECT sasc.wAgentCodeIn,mc.wLocation,crtd.wCurrCode,SUM(crtd.wRolling) AS wRolling,
							(CASE mc.wLocation WHEN 'macau' THEN 'HKD'
												WHEN 'philippines' THEN 'PHP'
												WHEN 'cambodia' THEN 'USD' END) AS wToCurrCode
					FROM #sAgentSpecialCreate sasc
					INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = sasc.wAgentCodeIn
					INNER JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = ma.wCompNo
					INNER JOIN cteRollTranDtl crtd WITH(NOLOCK) ON crtd.wAgentCodeIn = sasc.wAgentCodeIn
					WHERE crtd.wRollDateTime <= sasc.wOneDayDateTimeEnd AND
							mc.wLocation IN ('macau','philippines','cambodia')
					GROUP BY sasc.wAgentCodeIn,mc.wLocation,crtd.wCurrCode
				),cteRollingToCurrCode AS(
					SELECT crtd.wAgentCodeIn, crtd.wLocation, crtd.wToCurrCode, SUM(crtd.wRolling * tcr.wFxRate) AS wRollingAmt
					FROM cteAgentRolling crtd 
					LEFT JOIN #tmpCurrRate tcr ON tcr.wCurrCode = crtd.wCurrCode AND tcr.wToCurrCode = crtd.wToCurrCode
					GROUP BY crtd.wAgentCodeIn, crtd.wLocation, crtd.wToCurrCode
				),cteRollingQualified AS(
					SELECT crtc.wAgentCodeIn
					FROM cteRollingToCurrCode crtc
					WHERE (crtc.wLocation = 'macau' AND crtc.wRollingAmt >= 100000) OR
						  (crtc.wLocation = 'philippines' AND crtc.wRollingAmt >= 500000) OR
						  (crtc.wLocation = 'cambodia' AND crtc.wRollingAmt >= 10000)
					GROUP BY crtc.wAgentCodeIn
				)
		
				UPDATE sasc
				SET sasc.wRollingQualified = 'Y'
				FROM #sAgentSpecialCreate sasc
				INNER JOIN cteRollingQualified crq ON crq.wAgentCodeIn = sasc.wAgentCodeIn

				--判斷存款
				;WITH cteAgentStoreCashChip AS(
					SELECT sasc.wAgentCodeIn,mc.wLocation,mab.wCurrCode,SUM(mab.wStoreCashChip) AS wStoreCashChip,
						   (CASE mc.wLocation WHEN 'macau' THEN 'HKD'
											  WHEN 'philippines' THEN 'PHP'
											  WHEN 'cambodia' THEN 'USD' END) AS wToCurrCode
					FROM #sAgentSpecialCreate sasc
					INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = sasc.wAgentCodeIn
					INNER JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = ma.wCompNo
					INNER JOIN dbo.mAgentBal mab WITH (NOLOCK) ON mab.wAgentCodeIn = sasc.wAgentCodeIn
					WHERE mc.wLocation IN ('macau','philippines','cambodia')
					GROUP BY sasc.wAgentCodeIn,mc.wLocation,mab.wCurrCode 
				),cteCashChipToCurrCode AS(
					SELECT cascc.wAgentCodeIn, cascc.wLocation, cascc.wToCurrCode, SUM(cascc.wStoreCashChip * tcr.wFxRate) AS wCashChipAmt
					FROM cteAgentStoreCashChip cascc 
					LEFT JOIN #tmpCurrRate tcr ON tcr.wCurrCode = cascc.wCurrCode AND tcr.wToCurrCode = cascc.wToCurrCode
					GROUP BY cascc.wAgentCodeIn, cascc.wLocation, cascc.wToCurrCode
				),cteCashChipQualified AS(
					SELECT ccctc.wAgentCodeIn
					FROM cteCashChipToCurrCode ccctc
					WHERE (ccctc.wLocation = 'macau' AND ccctc.wCashChipAmt >= 1000000) OR
						  (ccctc.wLocation = 'philippines' AND ccctc.wCashChipAmt >= 5000000) OR
						  (ccctc.wLocation = 'cambodia' AND ccctc.wCashChipAmt >= 10000)
					GROUP BY ccctc.wAgentCodeIn
				)
				UPDATE sasc
				SET sasc.wCashChipQualified = 'Y'
				FROM #sAgentSpecialCreate sasc
				INNER JOIN cteCashChipQualified cccq ON cccq.wAgentCodeIn = sasc.wAgentCodeIn

				--批額
				;WITH cteCreditTran AS(
					SELECT RowID, wAgentCodeIn, wCompNo, wCurrCode, wCreditAmtDiff, wCreditCapitalAmtDiff, wCurDateTime FROM dbo.eCreditTran AS ect WITH (NOLOCK)
					UNION ALL
					SELECT RowID, wAgentCodeIn, wCompNo, wCurrCode, wCreditAmtDiff, wCreditCapitalAmtDiff, wCurDateTime  FROM arch.vwCreditTran AS vct WITH (NOLOCK) WHERE @sUseArchCreditTran = 'Y'
				),cteAgentCreditTran AS(
					SELECT sasc.wAgentCodeIn,mc.wLocation,cct.wCurrCode,SUM(cct.wCreditAmtDiff + cct.wCreditCapitalAmtDiff) AS wCreditAmount,
						   'HKD' AS wToCurrCode
					FROM #sAgentSpecialCreate sasc
					INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = sasc.wAgentCodeIn
					INNER JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = ma.wCompNo
					INNER JOIN cteCreditTran cct WITH(NOLOCK) ON cct.wAgentCodeIn = sasc.wAgentCodeIn
					WHERE cct.wCurDateTime <= sasc.wOneDayDateTimeEnd AND
						  mc.wLocation IN ('macau','philippines','cambodia')
					GROUP BY sasc.wAgentCodeIn,mc.wLocation,cct.wCurrCode
				),cteCreditAmtToCurrCode AS(
					SELECT cact.wAgentCodeIn, cact.wLocation, cact.wToCurrCode, SUM(cact.wCreditAmount * tcr.wFxRate) AS wCreditAmt
					FROM cteAgentCreditTran cact 
					LEFT JOIN #tmpCurrRate tcr ON tcr.wCurrCode = cact.wCurrCode AND tcr.wToCurrCode = cact.wToCurrCode
					GROUP BY cact.wAgentCodeIn, cact.wLocation, cact.wToCurrCode
				),cteCreditAmtQualified AS(
					SELECT ccatc.wAgentCodeIn
					FROM cteCreditAmtToCurrCode ccatc
					WHERE (ccatc.wLocation = 'macau' AND ccatc.wCreditAmt >= 3000000) OR
						  (ccatc.wLocation = 'philippines' AND ccatc.wCreditAmt >= 3000000) OR
						  (ccatc.wLocation = 'cambodia' AND ccatc.wCreditAmt >= 3000000)
					GROUP BY ccatc.wAgentCodeIn
				)

				UPDATE sasc
				SET sasc.wCreditTranQualified = 'Y'
				FROM #sAgentSpecialCreate sasc
				INNER JOIN cteCreditAmtQualified ccaq ON ccaq.wAgentCodeIn = sasc.wAgentCodeIn

				UPDATE sasc
				SET sasc.wIsSpecialCreateQualified = CASE WHEN sasc.wRollingQualified = 'Y' OR sasc.wCreditTranQualified = 'Y' OR (wIs45Day = 'Y' AND wCashChipQualified = 'Y') THEN 'S'
															WHEN sasc.wIsSpecialCreateAcct = 'N' AND (wIs1Day = 'Y' OR wIs45Day = 'Y') AND sasc.wRollingQualified = 'N' AND sasc.wCreditTranQualified = 'N' AND sasc.wCashChipQualified = 'N' THEN 'F'
															WHEN sasc.wIsSpecialCreateAcct = 'Y' AND sasc.wIs45Day = 'Y' THEN 'F'
															ELSE 'I' END 
				FROM #sAgentSpecialCreate sasc

				UPDATE mae
				SET mae.wIsSpecialCreateQualified = sasc.wIsSpecialCreateQualified
				FROM dbo.mAgentExt mae
				INNER JOIN #sAgentSpecialCreate sasc ON sasc.wAgentCodeIn = mae.wAgentCodeIn
				WHERE sasc.wIsSpecialCreateQualified IN ('S','F')

				--如果Agent全部是空白,需要update wStatus,參考sp:[util].[spzTerminateAgent]
				IF EXISTS(SELECT 1 FROM #sAgentSpecialCreate sasc WHERE sasc.wIsSpecialCreateQualified = 'F')
				BEGIN
					DECLARE @updBy varchar(20),
							@vXML XML,
							@mainCompNo INT,
							@rowId BIGINT,
							@agentLineGrp VARCHAR(5),
							@vSync_ErrCode INT, 
							@vSync_ErrMsg NVARCHAR(200)	

					SET @updBy = (SELECT wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYSTEM_USER_RID')

					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT sasc.wAgentCodeIn FROM #sAgentSpecialCreate sasc WHERE sasc.wIsSpecialCreateQualified = 'F'

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sAgentCodeIn;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @sLowerAgentCount = 0;
						TRUNCATE TABLE #sAgentRec

						SELECT @sLowerAgentCount = COUNT(*) 
						FROM mAgentLevel al
						INNER JOIN mAgent a on a.wAgentCodeIn = al.wAgentCodeIn and a.wStatus in ('A','I')
						WHERE al.wLvlAgentCodeIn = @sAgentCodeIn AND
							  a.wAgentCodeIn != @sAgentCodeIn AND
							  al.wExpireYearMth = ''

						IF(@sLowerAgentCount <= 1) BEGIN
							INSERT INTO #sAgentRec
							EXEC [util].[spzCheckAgentOutstanding] @sAgentCodeIn

							IF (SELECT COUNT(*) FROM #sAgentRec) = 0 
							BEGIN
								BEGIN
								-- Terminate the agent
								UPDATE mAgent SET wStatus = 'T',wUpdDt = GETDATE(), wUpdBy = @updBy WHERE wAgentCodeIn = @sAgentCodeIn
								-- Terminate the agent's auth
								UPDATE mAgent SET wStatus = 'T',wUpdDt = GETDATE(), wUpdBy = @updBy WHERE wUpLvlAgentCodeIn = @sAgentCodeIn and wType = 'AUTH'

								SELECT @mainCompNo = wCompNo ,@rowId = RowId , @agentLineGrp = wLineGrp FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn

								-- Process Sync Api	
								EXEC [spa].[SynRecToOtherParties]
										@pCompMainNo = 95,
										@pActionName = N'AGENT',
										@pSyncRefRowID = @rowId,
										@pSyncData = NULL,
										@pActionType = N'U',
										@pErrCode = @vSync_ErrCode OUTPUT,
										@pErrMsg = @vSync_ErrMsg OUTPUT				
								END
							END
						END
					

						FETCH NEXT FROM vRecCursor
						INTO @sAgentCodeIn;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
				END

				--特批開戶才需要發SMS提醒
				IF EXISTS(SELECT 1 FROM #sAgentSpecialCreate WHERE (wIs30Day = 'Y' OR wIs45Day = 'Y') AND wIsSpecialCreateQualified IN ('I','F') AND wIsSpecialCreateAcct = 'Y')
				BEGIN
					;WITH cteMDAndVIPFollow AS(
						SELECT mf.wAgentCodeIn
						FROM dbo.mAgentFollow mf WITH (NOLOCK)
						INNER JOIN dbo.mAgentFollowDtl mfd WITH (NOLOCK) ON mfd.wAgentFollowRid = mf.RowID 
						INNER JOIN dbo.mUsr mu WITH (NOLOCK) ON mu.RowID = mfd.wUsrRid 
						INNER JOIN dbo.mDepartment md WITH (NOLOCK) ON md.RowID = mf.wDeptRid
						WHERE 
								mf.wStatus = 'A' AND 
								mfd.wStatus = 'A' AND 
								md.wActive = 'A' AND
								mfd.wYearMth = '' AND 
								mf.wYearMth = '' AND 
								md.wCode IN ('DEVELOP', 'HOUSEKEEPER')
						GROUP BY mf.wAgentCodeIn
					),cteAgentCodeIn AS(
						SELECT sasc.wAgentCodeIn, 'AGENT' AS wRemindAgentType, IIF(sasc.wIs30Day = 'Y','30Day','45Day') AS wRemindType
						FROM #sAgentSpecialCreate sasc
						INNER JOIN cteMDAndVIPFollow mavf ON mavf.wAgentCodeIn = sasc.wAgentCodeIn
						WHERE (wIs30Day = 'Y' OR wIs45Day = 'Y') AND wIsSpecialCreateQualified IN ('I','F') AND wIsSpecialCreateAcct = 'Y'
					),cteUpLvlAgentCodeIn AS(
						SELECT caci.wAgentCodeIn, 'UPLVLAGENT' AS wRemindAgentType, caci.wRemindType
						FROM cteAgentCodeIn caci
						INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON caci.wAgentCodeIn = ma.wAgentCodeIn
						INNER JOIN dbo.mAgent mauplvl WITH(NOLOCK) ON mauplvl.wAgentCodeIn = ma.wUpLvlAgentCodeIn
						INNER JOIN cteMDAndVIPFollow mavf ON mavf.wAgentCodeIn = mauplvl.wAgentCodeIn
						WHERE mauplvl.wStatus = 'A'
					),cteAll AS(
						SELECT caci.wAgentCodeIn, caci.wRemindAgentType, caci.wRemindType
						FROM cteAgentCodeIn caci

						UNION ALL

						SELECT culaci.wAgentCodeIn, culaci.wRemindAgentType, culaci.wRemindType
						FROM cteUpLvlAgentCodeIn culaci
					)

					INSERT INTO #sAgentSMS (wAgentCodeIn, wRemindAgentType, wRemindType)
					SELECT ca.wAgentCodeIn,ca.wRemindAgentType,ca.wRemindType
					FROM cteAll ca

					--提醒的SMS
					IF EXISTS(SELECT 1 FROM #sAgentSMS)
					BEGIN
						SELECT @sXML = (SELECT sas.wAgentCodeIn,sas.wRemindAgentType,sas.wRemindType
										FROM #sAgentSMS sas
										FOR XML RAW('Record'), ROOT('DataSet'));

						EXEC [spa].[SetQueProcs] 'AGENTSPECIALCREATEREMINDSMS', @sXML, 0, '';
					END
				END
			END
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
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

		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END

		PRINT('CATCH')
		PRINT(ERROR_MESSAGE());
		SELECT N'運行有Error' AS wTitle, ERROR_MESSAGE() AS wError

	END CATCH

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	DROP TABLE #tmpCurrRate

	IF OBJECT_ID('tempdb..#sAgentSpecialCreate') IS NOT NULL
	DROP TABLE #sAgentSpecialCreate

	IF OBJECT_ID('tempdb..#sAgentSMS') IS NOT NULL
	DROP TABLE #sAgentSMS

	IF OBJECT_ID('tempdb..#sAgentRec') IS NOT NULL
	DROP TABLE #sAgentRec
END 
GO
