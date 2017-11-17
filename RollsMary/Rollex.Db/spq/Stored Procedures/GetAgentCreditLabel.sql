
CREATE PROCEDURE [spq].[GetAgentCreditLabel] (@pAgentCodeIn VARCHAR(14))
AS
BEGIN
	/*
		 版面: 查數易

		 EXEC [spa].[GetAgentCreditLabel] '1000010180'
*/
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	--SELECT * FROM dbo.mLookUp mlu WHERE wType LIKE 'AGENTCREDITLBL'
	CREATE TABLE #GetAgentLabel_ResultData (
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(20),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
		);

	DECLARE @ResultData TABLE (
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(20),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
		);

		--SELECT * FROM @ResultData
		--RETURN

	IF (
			SELECT COUNT(1)
			FROM mAgent ma
			WHERE wIsDirectCreditAcc = 'Y'
				AND wAgentCodeIn = @pAgentCodeIn
			) > 0
	BEGIN
		DECLARE @sNow DATETIME2 = dbo.fnUTC8Now()
		DECLARE @sLabelLst TABLE (
			wLabel NVARCHAR(20),
			wSeq INT,
			wTextColor VARCHAR(20),
			wBGColor VARCHAR(20)
			);

		------------------------------------------------------------------------------------------------------
		--停M
		--INSERT INTO @sLabelLst SELECT  'STOPM' ,'1' ,'White' ,'Black'; 
		--壞帳
		INSERT INTO @sLabelLst
		SELECT 'BADDEBT',
			'2',
			'White',
			'Black';

		--復M
		INSERT INTO @sLabelLst
		SELECT 'REOWEM',
			'7',
			'White',
			'Black';

		INSERT INTO #GetAgentLabel_ResultData
		SELECT DISTINCT mae.wAgentCodeIn,
			lael.wLabel,
			lael.wSeq,
			lael.wTextColor,
			lael.wBGColor,
			CASE WHEN lael.wLabel = 'REOWEM' THEN CONCAT (
							N'復M ',
							wStopMRecoverCount
							) ELSE lael.wLabel END AS wTitle
		FROM dbo.mAgentExt AS mae
		LEFT JOIN @sLabelLst AS lael
			ON 1 = 1
		WHERE mae.wAgentCodeIn = @pAgentCodeIn
			AND (
				(
					lael.wLabel = 'BADDEBT'
					AND ISNULL(mae.wCreditBlackList, 'N') = 'Y'
					)
				OR (
					lael.wLabel = 'STOPM'
					AND ISNULL(mae.wStopM, 'N') = 'Y'
					AND ISNULL(mae.wCreditBlackList, 'N') = 'N'
					)
				OR (
					lael.wLabel = 'REOWEM'
					AND ISNULL(mae.wStopMRecoverCount, 0) > 0
					AND ISNULL(mae.wCreditBlackList, 'N') = 'N'
					)
				)

		IF (
				SELECT COUNT(*)
				FROM #GetAgentLabel_ResultData
				WHERE wLabel = 'BADDEBT'
				) = 0
		BEGIN
			------------------------------------------------------------------------------------------------------
			DELETE @sLabelLst

			--減M
			INSERT INTO @sLabelLst
			SELECT 'REDUCEM',
				'10',
				'Black',
				'Yellow';

			INSERT INTO #GetAgentLabel_ResultData
			SELECT DISTINCT ect.wAgentCodeIn,
				lctl.wLabel,
				lctl.wSeq,
				lctl.wTextColor,
				lctl.wBGColor,
				lctl.wLabel AS wTitle
			FROM dbo.eCreditTran AS ect
			LEFT JOIN @sLabelLst AS lctl
				ON 1 = 1
			WHERE ect.wAgentCodeIn = @pAgentCodeIn
				AND ect.wStatus = 'O'
				AND (
					lctl.wLabel = 'REDUCEM'
					AND (
						ect.wCreditAmtDiff < 0
						--OR ect.wCapitalAmtDiff < 0
						--OR ect.wMthInterestAmtDiff < 0
						--OR ect.wMasterCasinoCreditAmtDiff < 0
						OR ect.wCreditCapitalAmtDiff < 0
						--OR ect.wCashLoanAmtDiff < 0
						--OR ect.wCreditAmtYellowDiff < 0
						--OR ect.wCreditAmtForeignDiff < 0
						)
					)

			------------------------------------------------------------------------------------------------------
			DELETE @sLabelLst

			--新批額過期  新批額後首次簽碼已出現過期戶口 (如此次簽碼清數後取消標籤)
			INSERT INTO @sLabelLst
			SELECT 'NEWCREDITEXPIRED',
				'11',
				'Black',
				'Yellow';

			DECLARE @IsNewCredit CHAR(1) = 'N',
				@sFirstIOU DATETIME2,
				@sFirstIOUStatus CHAR(1),
				@sFirstIOUOverDue CHAR(1);

			WITH cteFirstCredit
			AS (
				SELECT ect.wCreditAmt,
					ect.wCreateDate
				FROM dbo.eCreditTran ect
				WHERE ect.wAgentCodeIn = @pAgentCodeIn
					AND ect.wCreditAmt > 0
				GROUP BY ect.wCreditAmt,
					ect.wCreateDate
				)
			SELECT @IsNewCredit = CASE WHEN COUNT(*) = 1 THEN 'Y' ELSE 'N' END
			FROM cteFirstCredit

			SELECT TOP 1 @sFirstIOU = eit.wCurDateTime,
				@sFirstIOUStatus = eit.wStatus,
				@sFirstIOUOverDue = CASE WHEN eit.wStatus = 'O'
						AND (DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sNow) - ISNULL(eit.wCreditDay, 0) + 1
							) > 0 THEN 'Y' ELSE 'N' END
			FROM dbo.eIOUTran eit
			WHERE eit.wAgentCodeIn = @pAgentCodeIn
				AND @IsNewCredit = 'Y'
			ORDER BY eit.wCurDateTime

			SELECT TOP 1 @sFirstIOU = ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime),
				@sFirstIOUStatus = eit.wStatus,
				@sFirstIOUOverDue = CASE WHEN eit.wStatus = 'O'
						AND (DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sNow) - ISNULL(eit.wCreditDay, 0) + 1
							) > 0 THEN 'Y' ELSE 'N' END
			FROM dbo.eSpecialIOUTran eit
			WHERE eit.wAgentCodeIn = @pAgentCodeIn
				AND ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) < ISNULL(@sFirstIOU,GETDATE())
				AND @IsNewCredit = 'Y'
			ORDER BY eit.wCheckOutDateTime

			INSERT INTO #GetAgentLabel_ResultData
			SELECT DISTINCT @pAgentCodeIn,
				lctl.wLabel,
				lctl.wSeq,
				lctl.wTextColor,
				lctl.wBGColor,
				lctl.wLabel AS wTitle
			FROM @sLabelLst lctl
			WHERE @sFirstIOUStatus = 'O'
				AND @sFirstIOUOverDue = 'Y'
				AND @IsNewCredit = 'Y'
				AND lctl.wLabel = 'NEWCREDITEXPIRED'

			------------------------------------------------------------------------------------------------------
			CREATE TABLE #tmpDownLineAgent (wAgentCodeIn VARCHAR(14));

			;WITH cteDirectLevel AS (
				SELECT mal.wAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
				FROM dbo.mAgentLevel mal 				
				INNER JOIN dbo.mAgentLevel mal2
				ON mal.wAgentCodeIn = mal2.wAgentCodeIn
				AND ISNULL(mal2.wExpireYearMth,'') = ''
				INNER JOIN dbo.mAgent ma2 
				ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn 		
				AND ma2.wIsDirectCreditAcc = 'Y'
				WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn
				AND ISNULL(mal.wExpireYearMth,'') = ''
				GROUP BY mal.wAgentCodeIn			
			)
		
			--直接授信Agent的下線,排除其他直接授信或其下線...
			INSERT INTO #tmpDownLineAgent												
			SELECT dl.wAgentCodeIn
			FROM cteDirectLevel dl
			INNER JOIN mAgentLevel mal
			ON dl.wAgentCodeIn = mal.wAgentCodeIn
			AND dl.wDirectLevel = mal.wAgentLevel
			AND ISNULL(mal.wExpireYearMth,'') = ''

			IF (
					SELECT COUNT(1)
					FROM dbo.mAgentIOU iou
					INNER JOIN #tmpDownLineAgent dla
						ON iou.wAgentCodeIn = dla.wAgentCodeIn
					WHERE iou.wOutstanding - iou.wFreezeAmt > 0 --扣除凍結數後仲有餘數的話
					AND iou.wOverdue = 'Y'
					) > 0
			BEGIN

				DECLARE @sDayPassed INT = 0

				SELECT @sDayPassed = MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1)
						FROM dbo.mAgentIOU iou
						INNER JOIN #tmpDownLineAgent dla
							ON iou.wAgentCodeIn = dla.wAgentCodeIn
						WHERE iou.wOutstanding - iou.wFreezeAmt > 0
							

				-- 欠M100天或以上：過期天數已超過100天或以上戶口
				IF ( @sDayPassed >= 100)						
				BEGIN
					INSERT INTO #GetAgentLabel_ResultData
					SELECT @pAgentCodeIn,
						'IOU_OVER100DAYS',
						'4',
						'White',
						'Black',
						'IOU_OVER100DAYS';
				END

				------------------------------------------------------------------------------------------------------
				DECLARE @sSIOUCMinDateDiff INT,
					@sIOUCMinDateDiff INT;							

				SELECT @sSIOUCMinDateDiff = ISNULL(MIN(DATEDIFF(DAY, esit.wCurDateTime, @sNow)),9999)
				FROM dbo.eSpecialIOUTran AS esit
				INNER JOIN #tmpDownLineAgent dla
					ON esit.wAgentCodeIn = dla.wAgentCodeIn
				WHERE RIGHT(esit.wTranType, 1) = 'R'
					AND esit.wLastSettleDate IS NOT NULL
					AND ISNULL(esit.wIsVoid, 'N') = 'N'
					AND esit.wReturnType = 'C'

				SELECT @sIOUCMinDateDiff = ISNULL(MIN(DATEDIFF(DAY, eit.wCurDateTime, @sNow)),9999)
				FROM dbo.eIOUTran AS eit
				INNER JOIN #tmpDownLineAgent dla
					ON eit.wAgentCodeIn = dla.wAgentCodeIn
				WHERE RIGHT(eit.wTranType, 1) = 'R'
					AND eit.wLastSettleDate IS NOT NULL
					AND ISNULL(eit.wIsVoid, 'N') = 'N'
					AND eit.wReturnType = 'C'

				--最後回數日期
				DECLARE @sMinDateDiff INT = CASE WHEN @sSIOUCMinDateDiff > @sIOUCMinDateDiff THEN @sIOUCMinDateDiff ELSE @sSIOUCMinDateDiff END 
			
				-- 欠M60天無回數：有欠M戶口, 超過60天無現碼回M戶口
				IF (@sMinDateDiff > 60 AND @sDayPassed >= 60)
				BEGIN
					INSERT INTO #GetAgentLabel_ResultData
					SELECT @pAgentCodeIn,
						'60NORETURN',
						'3',
						'White',
						'Black',
						'60NORETURN';
				END;

				------------------------------------------------------------------------------------------------------
				
				DECLARE @Rolling CHAR(1) = 'N';

				SELECT @Rolling = CASE WHEN SUM(ertd.wRolling) > 0 THEN 'Y' ELSE 'N' END
				FROM dbo.eRollTranDtl ertd
				INNER JOIN #tmpDownLineAgent dla
				ON ertd.wAgentCodeIn = dla.wAgentCodeIn
				WHERE DATEDIFF(DAY, ertd.wDate, @sNow) <= @sDayPassed

				--SELECT N'最後回數日期',@sMinDateDiff,N'最長天期',@sDayPassed,N'最長天期內有冇轉碼',@Rolling

				--OP#4283
				--3) 欠M+有轉碼且30天有回數：有欠M戶口, 30天內有轉碼而且有現碼回M
				--4) 欠M+有轉碼且30天無回數：有欠M戶口, 30天內有轉碼而且無現碼回M
				--5) 欠M+無轉碼且30天無回數：有欠M戶口, 30天內無轉碼而且無現碼回M
				--6) 欠M+無轉碼且30天有回數：有欠M戶口, 30天內無轉碼而且有現碼回M

				--OP#4730 
				--補充定義: 欠M為30天或以上,過期期間沒有轉碼,及無安排回數。睇最長天期 (數據需扣除本戶及連下線的凍結)
				
				IF (@sDayPassed >= 30)
				BEGIN
					IF (@sMinDateDiff > @sDayPassed)
						--30天無回

						--過期期間無回數
					BEGIN
						INSERT INTO #GetAgentLabel_ResultData
						SELECT @pAgentCodeIn,
							IIF(@Rolling = 'Y', '30NORETURNROLLING', --有轉碼
								'30NORETURNNOROLLING'), --冇轉碼
							'5',
							'White',
							'Red',
							IIF(@Rolling = 'Y', '30NORETURNROLLING', --有轉碼
								'30NORETURNNOROLLING') --冇轉碼
					END;
					ELSE
					BEGIN
						--30天有回

						--過期期間有回數
						INSERT INTO #GetAgentLabel_ResultData
						SELECT @pAgentCodeIn,
							IIF(@Rolling = 'Y', '30RETURNROLLING', --有轉碼
								'30RETURNNOROLLING'), --冇轉碼
							'8',
							'Black',
							'Yellow',
							IIF(@Rolling = 'Y', '30RETURNROLLING', --有轉碼
								'30RETURNNOROLLING') --冇轉碼												
					END;
				END
					
			END;
					------------------------------------------------------------------------------------------------------
		END

		--Convert Lang
		UPDATE rd
		SET rd.wTitle = lu.wTitle
		FROM #GetAgentLabel_ResultData rd
		INNER JOIN dbo.mLookUp lu
			ON rd.wLabel = lu.wCode
				AND lu.wType = 'AGENTCREDITLBL'
				AND lu.wCode != 'REOWEM'

		--Update Color when null
		UPDATE rd
		SET rd.wTextColor = 'White'
		FROM #GetAgentLabel_ResultData rd
		WHERE ISNULL(wTextColor, '') = '';

		UPDATE rd
		SET rd.wBGColor = '#D61300'
		FROM #GetAgentLabel_ResultData rd
		WHERE ISNULL(wBGColor, '') = '';
		
	END;

		SELECT DISTINCT *
		FROM #GetAgentLabel_ResultData
		ORDER BY wSeq;

	IF OBJECT_ID('tempdb..#GetAgentLabel_ResultData') IS NOT NULL
		DROP TABLE #GetAgentLabel_ResultData;

	IF OBJECT_ID('tempdb..#tmpDownLineAgent') IS NOT NULL
		DROP TABLE #tmpDownLineAgent;
END;