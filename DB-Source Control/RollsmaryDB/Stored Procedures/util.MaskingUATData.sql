SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[MaskingUATData]
/*
	exec [util].[MaskingUATData]

	Remark:
	OP#19713  UAT Data Masking
	1. Clear all SMS history (SMS查詢)
	2. Clear all Audit Log (資料日誌)
	3. 戶口資料 (mAgent)
	- wShareGrp & wGroupNo 要random 咁轉, 其他顯示既AgentCode & AgentCode_Display都要跟住轉 (wAgentCodeIn 可以唔郁)
	- wCName (中文keep 第一個字其他字REPLACE w/ "X"; 英文keep頭三個字母其他字REPLACE w/ "X")
	- wEName (中文keep 第一個字其他字REPLACE w/ "X"; 英文keep頭三個字母其他字REPLACE w/ "X")
	- wNickName (中文keep 第一個字其他字REPLACE w/ "X"; 英文keep頭三個字母其他字REPLACE w/ "X")
	- wAddress (全部REPLACE "XXXXX")
	- wTel (Clear ALL)
	- wTelSMS (Clear ALL)
	- wTelSMS_Roll (Clear ALL)
	- wTelSMS_IOU (Clear ALL)
	- wTelSMS_Exp (Clear ALL)
	- wTelSMS_OpIntroducer (Clear ALL)
	- wIDNo (Keep 頭三個字其他REPLACE w/ "X")
	- wIOUContractNo (跟返新wGroupNo + wAgentNo)
	4. SMS發送電話 (eUsrSMSTel)
	- wTel (keep頭4個digit; 後面全部REPLACE w/ "0")

	2019-10-08 truncate dbo.eCustWinLossTranLog 和 dbo.eServiceLog 
*/
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount			INT,
			@sCount						INT = 0,

			@s2ndShareGrpIndex			INT = 1,
			@s2ndShareGrpCnt			INT = 0, 
			@sAgentCodeIn				VARCHAR(14),
			@sUpLvlAgentCodeIn			VARCHAR(14),
			@sAgentLevel				INT,
			@sUpShareGrp				NVARCHAR(10),

			@sShareGrpCount				INT = 0,
			@sShareGrpIndex				INT = 1,
			@sShareGrpTemp				NVARCHAR(10),
			@sShareGrpTempLen			INT,
			@sShareGrpTempIndex			INT = 0,

			@sShareGrpTempStartIndex	INT = 0,
			@sShareGrpTempStart			NVARCHAR(15),
			@sUpShareGrpTemp			NVARCHAR(15),
			@sUpShareGrpTempLen			INT,
			@sAgentLevelTemp			INT,
			@sLineGrpTemp				NVARCHAR(10),
			@sOrgShareGrp				NVARCHAR(15),
			@sCharTempIndex				INT = 0,
			@sCharTempCnt				INT = 25,
			@sIsCharTempBreak			CHAR(1) = 'N',
			@sIsShareGrpTempBreak		CHAR(1) = 'N'

	CREATE TABLE #sLineGrp(
		wRowNum			INT PRIMARY KEY IDENTITY(1,1),
		wOrgLineGrp		NVARCHAR(10),
		wNewLineGrp		NVARCHAR(10)
	)

	CREATE TABLE #s2ndShareGrp(
		wRowNum			INT PRIMARY KEY IDENTITY(1,1),
		wAgentCodeIn	VARCHAR(14),
		wAgentLevel		INT,
		wShareGrp		NVARCHAR(10),
		wLineGrp		NVARCHAR(10),
		wGroupNo		NVARCHAR(15)
	)

	CREATE TABLE #sShareGrp(
		wRowNum			INT PRIMARY KEY IDENTITY(1,1),
		wAgentCodeIn	VARCHAR(14),
		wAgentLevel		INT,
		wOrgShareGrp	NVARCHAR(10),
		wOrgLineGrp		NVARCHAR(10),
		wOrgGroupNo		NVARCHAR(15),
		wOrgUpShareGrp	NVARCHAR(10),
		wNewShareGrp	NVARCHAR(10),
		wNewLineGrp		NVARCHAR(10),
		wNewGroupNo		NVARCHAR(15),
		wNewUpShareGrp	NVARCHAR(10),
	)

	CREATE TABLE #sForeignLineGrp(
		wLineGrp NVARCHAR(10)
	)

	INSERT INTO #sForeignLineGrp (wLineGrp)
	SELECT wLineGrp
	FROM dbo.mCompanyLineGrp mclg
	WHERE mclg.wHaveCounter IN (1, -2)
		AND mclg.wLineGrp <> ''
		AND mclg.wExpireYearMth = ''
	GROUP BY wLineGrp

	SET @sBeginTranCount = @@trancount;

	BEGIN TRY

	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step1:Start clear all SMS history')

		-------------------------------------------------

		ALTER TABLE [dbo].[eSMSDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSMSDtl]

		PRINT(CONCAT('Clear dbo.eSMSDtl Record:',@sCount))

		TRUNCATE TABLE [dbo].[eSMSDtl]

		ALTER TABLE [dbo].[eSMSDtl] ENABLE TRIGGER ALL

		-------------------------------------------------

		ALTER TABLE [dbo].[eSMS] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSMS]

		PRINT(CONCAT('Clear dbo.eSMS Record:',@sCount))

		TRUNCATE TABLE [dbo].[eSMS]

		ALTER TABLE [dbo].[eSMS] ENABLE TRIGGER ALL

		-------------------------------------------------

		ALTER TABLE [dbo].[eSMSMessage] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSMSMessage]

		PRINT(CONCAT('Clear dbo.eSMSMessage Record:',@sCount))

		TRUNCATE TABLE [dbo].[eSMSMessage]

		ALTER TABLE [dbo].[eSMSMessage] ENABLE TRIGGER ALL
		-------------------------------------------------

		PRINT('Step1:End clear all SMS history')

		----------------------------------------------------------------------------------------------------------------------------
		
		PRINT('Step2:Start clear all Audit Log')

		ALTER TABLE [dbo].[eTranLog] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eTranLog]

		PRINT(CONCAT('Clear dbo.eTranLog Record:',@sCount))

		TRUNCATE TABLE [dbo].[eTranLog]

		ALTER TABLE [dbo].[eTranLog] ENABLE TRIGGER ALL

		PRINT('Step2:End clear all Audit Log')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT(N'Step3:Start update mAgent')

		ALTER TABLE [dbo].[mAgent] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[mAgent] WHERE wType NOT IN ('STORE', 'STOREC') AND wAgentLevel >= 3

		PRINT(CONCAT('Update dbo.mAgent Record:',@sCount))

		--先將數據放到臨時表裡面處理，最後再update會mAgent
		SELECT *
		INTO #sTempAgentNew
		FROM dbo.mAgent ma WITH(NOLOCK)

		--有改變wLineGrp和wShareGrp的
		/*

		---------------------------------------------------處理線組的問題 Begin------------------------------------------------------------------
		/*
			思路：因為有些線組是外線，是固定的，不可以修改，所以用了交換除外線之外的線組
		*/

		INSERT INTO #sLineGrp(wOrgLineGrp,wNewLineGrp)
		SELECT ta.wLineGrp,N''
		FROM #sTempAgentNew ta
		LEFT JOIN #sForeignLineGrp sflg ON sflg.wLineGrp = ta.wLineGrp
		WHERE wAgentLevel = 1 AND wType = 'AGENT' AND sflg.wLineGrp IS NULL AND ta.wStatus = 'A'

		;WITH cteNewLineGrp AS(
			SELECT ROW_NUMBER() OVER(ORDER BY NEWID()) AS wNewRowNum,wRowNum,wOrgLineGrp
			FROM #sLineGrp
		)
		UPDATE slg
		SET slg.wNewLineGrp = cnlg.wOrgLineGrp
		FROM #sLineGrp slg
		INNER JOIN cteNewLineGrp cnlg ON cnlg.wNewRowNum = slg.wRowNum

		INSERT INTO #sLineGrp(wOrgLineGrp,wNewLineGrp)
		SELECT sflg.wLineGrp,sflg.wLineGrp
		FROM #sForeignLineGrp sflg

		---------------------------------------------------處理線組的問題 End--------------------------------------------------------------------

		---------------------------------------------------處理股東組的問題 Begin--------------------------------------------------------------------
		/*	
			1.第二層之外才會有股東組的概念，所以先找到所有的wIsShareGrp 對應的wShareGrp，之後再根據線組轉成對應的新的wShareGrp
			2.為了保證的wShareGrp不重複和不需要處理太久，就用了random + 遍歷最後一位的辦法，
			  二線線組的前幾個位跟mAgentLevel中所有上線是wIsShareGrp = 'Y'的最近上線的wShareGrp，后面位數Random,
			  如果最後只有1位是動態變化的，遍歷26種情況之後不滿足條件很正常，這種情況下就會考慮擴展wShareGrp長度
		*/
		--第二層有重複的wShareGrp,所以要判斷wStatus = 'A'
		INSERT INTO #sShareGrp(wAgentCodeIn,wAgentLevel,wOrgShareGrp,wOrgLineGrp, wOrgGroupNo,wOrgUpShareGrp,wNewShareGrp,wNewLineGrp,wNewGroupNo,wNewUpShareGrp)
		SELECT ta.wAgentCodeIn, ta.wAgentLevel, ta.wShareGrp, ta.wLineGrp, ta.wGroupNo, N'', N'', N'', N'',N''
		FROM #sTempAgentNew ta
		WHERE ta.wAgentLevel = 2 AND
			  ta.wShareGrp IS NOT NULL AND
			  ta.wShareGrp <> '' AND
			  ta.wType = 'AGENT' AND
			  ta.wStatus IN ('A','I')

		INSERT INTO #s2ndShareGrp (wAgentCodeIn,wAgentLevel,wShareGrp,wLineGrp,wGroupNo)
		SELECT ta.wAgentCodeIn, ta.wAgentLevel, ta.wShareGrp, ta.wLineGrp, ta.wGroupNo
		FROM #sTempAgentNew ta
		WHERE ta.wIsShareGrp = 'Y' AND
			  ta.wAgentLevel > 2 AND
			  ta.wShareGrp IS NOT NULL AND
			  ta.wShareGrp <> '' AND
			  ta.wType = 'AGENT' AND
			  ta.wStatus IN ('A','I')
		ORDER BY wAgentLevel

		SELECT @s2ndShareGrpCnt = COUNT(1)
		FROM #s2ndShareGrp

		WHILE @s2ndShareGrpIndex <= @s2ndShareGrpCnt
		BEGIN
			SELECT @sAgentCodeIn = wAgentCodeIn, @sAgentLevel = wAgentLevel
			FROM #s2ndShareGrp
			WHERE wRowNum = @s2ndShareGrpIndex

			--找最近上線中wIsShareGrp = 'Y'的，用於二線線組變化過程中，前幾位跟回最近上線
			SELECT TOP 1 @sUpLvlAgentCodeIn = mal.wLvlAgentCodeIn
			FROM dbo.mAgentLevel mal WITH(NOLOCK)
			WHERE mal.wAgentCodeIn = @sAgentCodeIn AND
				  mal.wAgentLevel < @sAgentLevel AND 
				  mal.wIsShareGrp = 'Y' AND
				  mal.wExpireYearMth = ''
			ORDER BY mal.wAgentLevel DESC

			SELECT @sUpShareGrp = ssg.wOrgShareGrp
			FROM #sShareGrp ssg
			WHERE ssg.wAgentCodeIn = @sUpLvlAgentCodeIn

			INSERT INTO #sShareGrp(wAgentCodeIn,wAgentLevel,wOrgShareGrp,wOrgLineGrp, wOrgGroupNo,wOrgUpShareGrp,wNewShareGrp,wNewLineGrp,wNewGroupNo,wNewUpShareGrp)
			SELECT sg.wAgentCodeIn, sg.wAgentLevel, sg.wShareGrp, sg.wLineGrp, sg.wGroupNo, @sUpShareGrp, N'',N'',N'',N''
			FROM #s2ndShareGrp sg
			WHERE sg.wRowNum = @s2ndShareGrpIndex

			SET @s2ndShareGrpIndex = @s2ndShareGrpIndex + 1
		END

		UPDATE ssg
		SET ssg.wNewLineGrp = slg.wNewLineGrp
		FROM #sShareGrp ssg
		LEFT JOIN #sLineGrp slg ON slg.wOrgLineGrp = ssg.wOrgLineGrp

		SELECT @sShareGrpCount = COUNT(1)
		FROM #sShareGrp
		
		WHILE(@sShareGrpIndex <= @sShareGrpCount)
		BEGIN
			SET @sShareGrpTempLen = 0

			SELECT @sShareGrpTempLen = LEN(ssg.wOrgShareGrp), @sOrgShareGrp = ssg.wOrgShareGrp, @sAgentLevelTemp = ssg.wAgentLevel, @sLineGrpTemp = ssg.wNewLineGrp,
				   @sUpShareGrpTemp = ssg.wNewUpShareGrp, @sUpShareGrpTempLen = LEN(ssg.wNewUpShareGrp),@sAgentCodeIn = ssg.wAgentCodeIn
			FROM #sShareGrp ssg
			WHERE ssg.wRowNum = @sShareGrpIndex

			--第二層是沒有wUpShareGrp的
			IF @sAgentLevelTemp = 2
			BEGIN
				--第二層的股東組，默認前幾個字母是跟線組的
				SET @sShareGrpTempStartIndex = LEN(@sLineGrpTemp)
				SET @sShareGrpTempStart = @sLineGrpTemp
			END
			ELSE
			BEGIN
				IF(@sShareGrpTempLen > @sUpShareGrpTempLen)
				BEGIN
					--第二層的股東組，默認前幾個字母是跟線組的
					SET @sShareGrpTempStartIndex = LEN(@sUpShareGrpTemp)
					SET @sShareGrpTempStart = @sUpShareGrpTemp
				END
				ELSE
				BEGIN
					--如果上線的股東組長度和當前股東組的長度一樣，那用線組名開始
					SET @sShareGrpTempStartIndex = LEN(@sLineGrpTemp)
					SET @sShareGrpTempStart = @sLineGrpTemp
				END
			END

			SET @sShareGrpTemp = @sShareGrpTempStart
			SET @sShareGrpTempIndex = @sShareGrpTempStartIndex
			SET @sIsShareGrpTempBreak = 'N'

			WHILE (@sShareGrpTempIndex <= @sShareGrpTempLen AND @sIsShareGrpTempBreak = 'N')
			BEGIN
				SET @sShareGrpTemp = CONCAT(@sShareGrpTemp,CHAR(CONVERT(NVARCHAR,CONVERT(INT,26 * RAND())+65)))
				SET @sShareGrpTempIndex = @sShareGrpTempIndex + 1
				IF(@sShareGrpTempIndex = @sShareGrpTempLen)
				BEGIN
					--如果新生成的wShareGrp滿足條件，就update 對應的Data
					IF NOT EXISTS(SELECT 1 FROM #sShareGrp WHERE wNewShareGrp = @sShareGrpTemp)
					BEGIN
						UPDATE #sShareGrp
						SET wNewShareGrp = @sShareGrpTemp
						WHERE wRowNum = @sShareGrpIndex

						--更新二線股東的所有wNewUpShareGrp
						IF EXISTS(SELECT 1 FROM #sShareGrp WHERE wOrgUpShareGrp = @sOrgShareGrp AND wAgentLevel >2 AND ISNULL(wNewUpShareGrp,'') = '')
						BEGIN
							UPDATE ssg
							SET ssg.wNewUpShareGrp = @sShareGrpTemp
							FROM #sShareGrp ssg
							WHERE ssg.wOrgUpShareGrp = @sOrgShareGrp AND 
								  ssg.wAgentLevel >2 AND 
								  ISNULL(ssg.wNewUpShareGrp,'') = ''
						END

						SET @sIsShareGrpTempBreak = 'Y' 
					END
					ELSE BEGIN
						SET @sCharTempIndex = 0
						SET @sCharTempCnt =25 --因為是有2個字母，從0開始，所以這裡是25
						SET @sIsCharTempBreak = 'N'

						WHILE (@sCharTempIndex <= @sCharTempCnt AND @sIsCharTempBreak = 'N')
						BEGIN
							SET @sShareGrpTemp = CONCAT(LEFT(@sShareGrpTemp,LEN(@sShareGrpTemp)-1),CHAR(CONVERT(NVARCHAR,@sCharTempIndex)+65))
							--PRINT(@sCharTempIndex)
							--PRINT(@sShareGrpTemp)
							--PRINT(@sIsCharTempBreak)
							--PRINT(CONCAT('@sShareGrpTempIndex:',@sShareGrpTempIndex))
							--PRINT(CONCAT('@sShareGrpTempLen:',@sShareGrpTempLen))
							--PRINT(CONCAT('@sAgentLevelTemp:',@sAgentLevelTemp))
							--PRINT(CONCAT('@sOrgShareGrp:',@sOrgShareGrp))
							--PRINT(CONCAT('@sShareGrpTempStart:',@sShareGrpTempStart))
							--PRINT(CONCAT('@sShareGrpTempStartIndex:',@sShareGrpTempStartIndex))
							--PRINT(CONCAT('@sUpShareGrpTemp:',@sUpShareGrpTemp))
							IF NOT EXISTS(SELECT 1 FROM #sShareGrp WHERE wNewShareGrp = @sShareGrpTemp)
							BEGIN
								UPDATE #sShareGrp
								SET wNewShareGrp = @sShareGrpTemp
								WHERE wRowNum = @sShareGrpIndex

								--更新二線股東的所有wNewUpShareGrp
								IF EXISTS(SELECT 1 FROM #sShareGrp WHERE wOrgUpShareGrp = @sOrgShareGrp AND wAgentLevel >2 AND ISNULL(wNewUpShareGrp,'') = '')
								BEGIN
									UPDATE ssg
									SET ssg.wNewUpShareGrp = @sShareGrpTemp
									FROM #sShareGrp ssg
									WHERE ssg.wOrgUpShareGrp = @sOrgShareGrp AND 
										  ssg.wAgentLevel >2 AND 
										  ISNULL(ssg.wNewUpShareGrp,'') = ''
								END

								SET @sIsCharTempBreak = 'Y'
							END

							SET @sCharTempIndex = @sCharTempIndex + 1
						END

						IF @sIsCharTempBreak = 'Y'
						BEGIN
							SET @sIsShareGrpTempBreak = 'Y'
						END
						ELSE
						BEGIN
							--出現最後一個字母的情況都不滿足，並且變化的長度只有一位的時候延長長度
							IF(@sShareGrpTempStartIndex + 1 = @sShareGrpTempLen)
							BEGIN
								SET @sShareGrpTempLen = @sShareGrpTempLen + 1
							END

							SET @sShareGrpTemp = @sShareGrpTempStart
							SET @sShareGrpTempIndex = @sShareGrpTempStartIndex
						END
					END
				END
			END

			SET @sShareGrpIndex = @sShareGrpIndex + 1
		END

		---------------------------------------------------處理股東組的問題 End--------------------------------------------------------------------

		---------------------------------------------------處理wGroupNo的問題 Begin--------------------------------------------------------------------
		/*
			思路：排序之後，三位數內的格式用“000”，三位數之外的不需要變，用打亂順序的wRowNum當做wGroupNo
		*/
		;WITH cteNewGroupNo AS(
			SELECT ROW_NUMBER() OVER(ORDER BY NEWID()) AS wNewRowNum,wRowNum,wOrgGroupNo
			FROM #sShareGrp
		)
		UPDATE ssg
		SET ssg.wNewGroupNo =  FORMAT(cnlg.wNewRowNum, '000')
		FROM #sShareGrp ssg
		INNER JOIN cteNewGroupNo cnlg ON cnlg.wRowNum = ssg.wRowNum
		---------------------------------------------------處理wGroupNo的問題 End--------------------------------------------------------------------

		UPDATE ta
		SET ta.wLineGrp = slg.wNewLineGrp,
			ta.wCName =  IIF(ta.wAgentLevel = 1 AND ta.wType = 'AGENT' AND ta.wShareGrp IS NULL AND ta.wCName = ta.wLineGrp, slg.wNewLineGrp, ta.wCName),
			ta.wEName =  IIF(ta.wAgentLevel = 1 AND ta.wType = 'AGENT' AND ta.wShareGrp IS NULL AND ta.wEName = ta.wLineGrp, slg.wNewLineGrp, ta.wEName),
			ta.wSort1 =  IIF(ta.wAgentLevel = 1 AND ta.wType = 'AGENT' AND ta.wShareGrp IS NULL AND ta.wSort1 = ta.wLineGrp, slg.wNewLineGrp, ta.wSort1),
			ta.wAgentNo =  IIF(ta.wAgentLevel = 1 AND ta.wType = 'AGENT' AND ta.wShareGrp IS NULL AND ta.wAgentNo = ta.wLineGrp, slg.wNewLineGrp, ta.wAgentNo),
			ta.wAgentCode_Src =  IIF(ta.wAgentLevel = 1 AND ta.wType = 'AGENT' AND ta.wShareGrp IS NULL AND ta.wAgentCode_Src = ta.wLineGrp, slg.wNewLineGrp, ta.wAgentCode_Src),
			ta.wAgentCode_Old =  IIF(ta.wAgentLevel = 1 AND ta.wType = 'AGENT' AND ta.wShareGrp IS NULL AND ta.wAgentCode_Old = ta.wLineGrp, slg.wNewLineGrp, ta.wAgentCode_Old),
			ta.wAgentCode_Display =  IIF(ta.wAgentLevel = 1 AND ta.wType = 'AGENT' AND ta.wShareGrp IS NULL AND ta.wAgentCode_Display = ta.wLineGrp, slg.wNewLineGrp, ta.wAgentCode_Display)
		FROM #sTempAgentNew ta
		INNER JOIN #sLineGrp slg ON slg.wOrgLineGrp = ta.wLineGrp


		UPDATE ta
		SET ta.wShareGrp = ssg.wNewShareGrp, 
			ta.wGroupNo = ssg.wNewGroupNo,
			ta.wAgentCode_Old = CONCAT(ssg.wNewShareGrp,ta.wAgentNo),
			ta.wAgentCode_Src = CONCAT(ssg.wNewGroupNo,ta.wAgentNo),
			ta.wAgentCode = IIF(LEN(ta.wAgentNo) <= 15,CONCAT(ssg.wNewGroupNo,IIF(ssg.wNewGroupNo IS NOT NULL AND ssg.wNewGroupNo <> '',N'組 ',''),ta.wAgentNo),ta.wAgentNo), --uat有存在一條wAgentNo的長度>15的,加起來就大於20,暫時就不處理它
			ta.wAgentCode_Display = CONCAT('(',ssg.wNewShareGrp,') ',ssg.wNewGroupNo,IIF(ssg.wNewGroupNo IS NOT NULL AND ssg.wNewGroupNo <> '',N'組 ',''),ta.wAgentNo),
			ta.wCName = IIF(LEFT(ta.wCName,1) LIKE '[^a-z, .-™]',CONCAT(LEFT(ta.wCName,1),REPLICATE('X',LEN(ta.wCName)-1)),CONCAT(LEFT(ta.wCName,3),REPLICATE('X',LEN(ta.wCName)-3))),
			ta.wEName = IIF(LEFT(ta.wEName,1) LIKE '[^a-z, .-™]',CONCAT(LEFT(ta.wEName,1),REPLICATE('X',LEN(ta.wEName)-1)),CONCAT(LEFT(ta.wEName,3),REPLICATE('X',LEN(ta.wEName)-3))), 
			ta.wNickName = IIF(LEFT(ta.wNickName,1) LIKE '[^a-z, .-™]',CONCAT(LEFT(ta.wNickName,1),REPLICATE('X',LEN(ta.wNickName)-1)),CONCAT(LEFT(ta.wNickName,3),REPLICATE('X',LEN(ta.wNickName)-3))),
			ta.wAddress = N'XXXXX',
			ta.wTel = N'',
			ta.wTelSMS = N'',
			ta.wTelSMS_Roll = N'',
			ta.wTelSMS_IOU = N'',
			ta.wTelSMS_Exp = N'',
			ta.wTelSMS_OpIntroducer = N'',
			ta.wIDNo = CONCAT(LEFT(ta.wIDNo,3),REPLICATE('X',LEN(ta.wIDNo)-3)),
			ta.wIOUContractNo = CONCAT(ssg.wNewGroupNo,ta.wAgentNo,'-LANCM-001')
		FROM #sTempAgentNew ta
		INNER JOIN #sShareGrp ssg ON ssg.wOrgShareGrp = ta.wShareGrp
		WHERE ta.wType NOT IN ('STORE', 'STOREC','OTHER') AND ta.wShareGrp IS NOT NULL AND ta.wShareGrp <> ''

		UPDATE ma
		SET ma.wLineGrp = ta.wLineGrp, --第一層會修改到
			ma.wSort1 = ta.wSort1, --第一層會修改到
			ma.wAgentNo = ta.wAgentNo, --第一層會修改到

			ma.wShareGrp = ta.wShareGrp, 
			ma.wGroupNo = ta.wGroupNo,
			ma.wAgentCode_Old = ta.wAgentCode_Old,
			ma.wAgentCode_Src = ta.wAgentCode_Src,
			ma.wAgentCode = ta.wAgentCode, --uat有存在一條wAgentNo的長度>15的,加起來就大於20,暫時就不處理它
			ma.wAgentCode_Display = ta.wAgentCode_Display,
			ma.wCName = ta.wCName,
			ma.wEName = ta.wEName, 
			ma.wNickName = ta.wNickName,
			ma.wAddress = ta.wAddress,
			ma.wTel = ta.wTel,
			ma.wTelSMS = ta.wTelSMS,
			ma.wTelSMS_Roll = ta.wTelSMS_Roll,
			ma.wTelSMS_IOU = ta.wTelSMS_IOU,
			ma.wTelSMS_Exp = ta.wTelSMS_Exp,
			ma.wTelSMS_OpIntroducer = ta.wTelSMS_OpIntroducer,
			ma.wIDNo = ta.wIDNo,
			ma.wIOUContractNo = ta.wIOUContractNo
		FROM dbo.mAgent ma
		INNER JOIN #sTempAgentNew ta ON ta.RowID = ma.RowID
		*/

		UPDATE ta
		SET ta.wCName = IIF(LEFT(ta.wCName,1) LIKE '[^a-z, .-™]',CONCAT(LEFT(ta.wCName,1),REPLICATE('X',LEN(ta.wCName)-1)),CONCAT(LEFT(ta.wCName,3),REPLICATE('X',LEN(ta.wCName)-3))),
			ta.wEName = IIF(LEFT(ta.wEName,1) LIKE '[^a-z, .-™]',CONCAT(LEFT(ta.wEName,1),REPLICATE('X',LEN(ta.wEName)-1)),CONCAT(LEFT(ta.wEName,3),REPLICATE('X',LEN(ta.wEName)-3))), 
			ta.wNickName = IIF(LEFT(ta.wNickName,1) LIKE '[^a-z, .-™]',CONCAT(LEFT(ta.wNickName,1),REPLICATE('X',LEN(ta.wNickName)-1)),CONCAT(LEFT(ta.wNickName,3),REPLICATE('X',LEN(ta.wNickName)-3))),
			ta.wAddress = N'XXXXX',
			ta.wTel = N'',
			ta.wTelSMS = N'',
			ta.wTelSMS_Roll = N'',
			ta.wTelSMS_IOU = N'',
			ta.wTelSMS_Exp = N'',
			ta.wTelSMS_OpIntroducer = N'',
			ta.wIDNo = CONCAT(LEFT(ta.wIDNo,3),REPLICATE('X',LEN(ta.wIDNo)-3)),
			ta.wIOUContractNo = CONCAT(ta.wGroupNo,ta.wAgentNo,'-LANCM-001')
		FROM #sTempAgentNew ta
		WHERE ta.wType NOT IN ('STORE', 'STOREC','OTHER') AND ta.wShareGrp IS NOT NULL AND ta.wShareGrp <> ''

		UPDATE ma
		SET ma.wCName = ta.wCName,
			ma.wEName = ta.wEName, 
			ma.wNickName = ta.wNickName,
			ma.wAddress = ta.wAddress,
			ma.wTel = ta.wTel,
			ma.wTelSMS = ta.wTelSMS,
			ma.wTelSMS_Roll = ta.wTelSMS_Roll,
			ma.wTelSMS_IOU = ta.wTelSMS_IOU,
			ma.wTelSMS_Exp = ta.wTelSMS_Exp,
			ma.wTelSMS_OpIntroducer = ta.wTelSMS_OpIntroducer,
			ma.wIDNo = ta.wIDNo,
			ma.wIOUContractNo = ta.wIOUContractNo
		FROM dbo.mAgent ma
		INNER JOIN #sTempAgentNew ta ON ta.RowID = ma.RowID


		ALTER TABLE [dbo].[mAgent] ENABLE TRIGGER ALL

		PRINT(N'Step3:End update mAgent')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step4:Start update eUsrSMSTel')

		ALTER TABLE [dbo].[eUsrSMSTel] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eUsrSMSTel]

		PRINT(CONCAT('Update dbo.eUsrSMSTel Record:',@sCount))

		UPDATE dbo.eUsrSMSTel
		SET wTel = CONCAT(LEFT(wTel,4),REPLICATE('0',LEN(wTel)-4))

		ALTER TABLE [dbo].[eUsrSMSTel]  ENABLE TRIGGER ALL

		PRINT('Step4:End update eUsrSMSTel')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step5:Start update eBFTran')

		ALTER TABLE [dbo].[eBFTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eBFTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eBFTran Record:',@sCount))

		UPDATE dbo.eBFTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eBFTran]  ENABLE TRIGGER ALL

		PRINT('Step5:End update eBFTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step6:Start update eBFTranTransfer')

		ALTER TABLE [dbo].[eBFTranTransfer] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eBFTranTransfer] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eBFTranTransfer Record:',@sCount))

		UPDATE dbo.eBFTranTransfer
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eBFTranTransfer]  ENABLE TRIGGER ALL

		PRINT('Step6:End update eBFTranTransfer')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step7:Start update eBPlaySettleItemSet')

		ALTER TABLE [dbo].[eBPlaySettleItemSet] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eBPlaySettleItemSet] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eBPlaySettleItemSet Record:',@sCount))

		UPDATE dbo.eBPlaySettleItemSet
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eBPlaySettleItemSet]  ENABLE TRIGGER ALL

		PRINT('Step7:End update eBPlaySettleItemSet')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step8:Start update eBPlayTranDtl')

		ALTER TABLE [dbo].[eBPlayTranDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eBPlayTranDtl] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eBPlayTranDtl Record:',@sCount))

		UPDATE dbo.eBPlayTranDtl
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eBPlayTranDtl]  ENABLE TRIGGER ALL

		PRINT('Step8:End update eBPlayTranDtl')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step9:Start update eBPlayTranDtlInOut')

		ALTER TABLE [dbo].[eBPlayTranDtlInOut] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eBPlayTranDtlInOut] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eBPlayTranDtlInOut Record:',@sCount))

		UPDATE dbo.eBPlayTranDtlInOut
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eBPlayTranDtlInOut]  ENABLE TRIGGER ALL

		PRINT('Step9:End update eBPlayTranDtlInOut')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step10:Start update eBPlayTranSettle')

		ALTER TABLE [dbo].[eBPlayTranSettle] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eBPlayTranSettle] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eBPlayTranSettle Record:',@sCount))

		UPDATE dbo.eBPlayTranSettle
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eBPlayTranSettle]  ENABLE TRIGGER ALL

		PRINT('Step10:End update eBPlayTranSettle')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step11:Start update eBPlayTranSettle_Checking')

		ALTER TABLE [dbo].[eBPlayTranSettle_Checking] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eBPlayTranSettle_Checking] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eBPlayTranSettle_Checking Record:',@sCount))

		UPDATE dbo.eBPlayTranSettle_Checking
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eBPlayTranSettle_Checking]  ENABLE TRIGGER ALL

		PRINT('Step11:End update eBPlayTranSettle_Checking')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step12:Start update eCapitalTran')

		ALTER TABLE [dbo].[eCapitalTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eCapitalTran] WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		PRINT(CONCAT('Update dbo.eCapitalTran Record:',@sCount))

		UPDATE dbo.eCapitalTran
		SET wRemark = '',wSysRemark = ''
		WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		ALTER TABLE [dbo].[eCapitalTran]  ENABLE TRIGGER ALL

		PRINT('Step12:End update eCapitalTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step13:Start update eChequeTran')

		ALTER TABLE [dbo].[eChequeTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eChequeTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eChequeTran Record:',@sCount))

		UPDATE dbo.eChequeTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eChequeTran]  ENABLE TRIGGER ALL

		PRINT('Step13:End update eChequeTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step14:Start update eChipTran')

		ALTER TABLE [dbo].[eChipTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eChipTran] WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		PRINT(CONCAT('Update dbo.eChipTran Record:',@sCount))

		UPDATE dbo.eChipTran
		SET wRemark = '',wSysRemark = ''
		WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		ALTER TABLE [dbo].[eChipTran]  ENABLE TRIGGER ALL

		PRINT('Step14:End update eChipTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step15:Start update eCounterBalDtl')

		ALTER TABLE [dbo].[eCounterBalDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eCounterBalDtl] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eCounterBalDtl Record:',@sCount))

		UPDATE dbo.eCounterBalDtl
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eCounterBalDtl]  ENABLE TRIGGER ALL

		PRINT('Step15:End update eCounterBalDtl')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step16:Start update eCreditTran')

		ALTER TABLE [dbo].[eCreditTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eCreditTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eCreditTran Record:',@sCount))

		UPDATE dbo.eCreditTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eCreditTran]  ENABLE TRIGGER ALL

		PRINT('Step16:End update eCreditTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step17:Start update eCreditTranPreset')

		ALTER TABLE [dbo].[eCreditTranPreset] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eCreditTranPreset] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eCreditTranPreset Record:',@sCount))

		UPDATE dbo.eCreditTranPreset
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eCreditTranPreset]  ENABLE TRIGGER ALL

		PRINT('Step17:End update eCreditTranPreset')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step18:Start update eCustomerChipTran')

		ALTER TABLE [dbo].[eCustomerChipTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eCustomerChipTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eCustomerChipTran Record:',@sCount))

		UPDATE dbo.eCustomerChipTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eCustomerChipTran]  ENABLE TRIGGER ALL

		PRINT('Step18:End update eCustomerChipTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step19:Start update eCustWinLossDtl_Draft')

		ALTER TABLE [dbo].[eCustWinLossDtl_Draft] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eCustWinLossDtl_Draft] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eCustWinLossDtl_Draft Record:',@sCount))

		UPDATE dbo.eCustWinLossDtl_Draft
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eCustWinLossDtl_Draft]  ENABLE TRIGGER ALL

		PRINT('Step19:End update eCustWinLossDtl_Draft')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step20:Start update eCustWinLossTran')

		ALTER TABLE [dbo].[eCustWinLossTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eCustWinLossTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eCustWinLossTran Record:',@sCount))

		UPDATE dbo.eCustWinLossTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eCustWinLossTran]  ENABLE TRIGGER ALL

		PRINT('Step20:End update eCustWinLossTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step21:Start update eCustWinLossTranLog')

		ALTER TABLE [dbo].[eCustWinLossTranLog] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eCustWinLossTranLog] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eCustWinLossTranLog Record:',@sCount))

		UPDATE dbo.eCustWinLossTranLog
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eCustWinLossTranLog]  ENABLE TRIGGER ALL

		PRINT('Step21:End update eCustWinLossTranLog')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step22:Start update eExpTran')

		ALTER TABLE [dbo].[eExpTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eExpTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eExpTran Record:',@sCount))

		UPDATE dbo.eExpTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eExpTran]  ENABLE TRIGGER ALL

		PRINT('Step22:End update eExpTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step23:Start update eFBPlayTranDtl')

		ALTER TABLE [dbo].[eFBPlayTranDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eFBPlayTranDtl] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eFBPlayTranDtl Record:',@sCount))

		UPDATE dbo.eFBPlayTranDtl
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eFBPlayTranDtl]  ENABLE TRIGGER ALL

		PRINT('Step23:End update eFBPlayTranDtl')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step24:Start update eFBPlayTranDtlInOut')

		ALTER TABLE [dbo].[eFBPlayTranDtlInOut] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eFBPlayTranDtlInOut] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eFBPlayTranDtlInOut Record:',@sCount))

		UPDATE dbo.eFBPlayTranDtlInOut
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eFBPlayTranDtlInOut]  ENABLE TRIGGER ALL

		PRINT('Step24:End update eFBPlayTranDtlInOut')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step25:Start update eFBPlayTranSettle')

		ALTER TABLE [dbo].[eFBPlayTranSettle] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eFBPlayTranSettle] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eFBPlayTranSettle Record:',@sCount))

		UPDATE dbo.eFBPlayTranSettle
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eFBPlayTranSettle]  ENABLE TRIGGER ALL

		PRINT('Step25:End update eFBPlayTranSettle')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step26:Start update eForeignTranDtl')

		ALTER TABLE [dbo].[eForeignTranDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eForeignTranDtl] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eForeignTranDtl Record:',@sCount))

		UPDATE dbo.eForeignTranDtl
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eForeignTranDtl]  ENABLE TRIGGER ALL

		PRINT('Step26:End update eForeignTranDtl')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step27:Start update eForeignTranDtlInOut')

		ALTER TABLE [dbo].[eForeignTranDtlInOut] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eForeignTranDtlInOut] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eForeignTranDtlInOut Record:',@sCount))

		UPDATE dbo.eForeignTranDtlInOut
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eForeignTranDtlInOut]  ENABLE TRIGGER ALL

		PRINT('Step27:End update eForeignTranDtlInOut')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step28:Start update eForeignTranSettle')

		ALTER TABLE [dbo].[eForeignTranSettle] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eForeignTranSettle] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eForeignTranSettle Record:',@sCount))

		UPDATE dbo.eForeignTranSettle
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eForeignTranSettle]  ENABLE TRIGGER ALL

		PRINT('Step28:End update eForeignTranSettle')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step29:Start update eIOUPenalty')

		ALTER TABLE [dbo].[eIOUPenalty] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eIOUPenalty] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eIOUPenalty Record:',@sCount))

		UPDATE dbo.eIOUPenalty
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eIOUPenalty]  ENABLE TRIGGER ALL

		PRINT('Step29:End update eIOUPenalty')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step30:Start update eIOUPenaltySet')

		ALTER TABLE [dbo].[eIOUPenaltySet] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eIOUPenaltySet] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eIOUPenaltySet Record:',@sCount))

		UPDATE dbo.eIOUPenaltySet
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eIOUPenaltySet]  ENABLE TRIGGER ALL

		PRINT('Step30:End update eIOUPenaltySet')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step31:Start update eIOUTran')

		ALTER TABLE [dbo].[eIOUTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eIOUTran] WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		PRINT(CONCAT('Update dbo.eIOUTran Record:',@sCount))

		UPDATE dbo.eIOUTran
		SET wRemark = '',wSysRemark = ''
		WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		ALTER TABLE [dbo].[eIOUTran]  ENABLE TRIGGER ALL

		PRINT('Step31:End update eIOUTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step32:Start update eIOUWarn')

		ALTER TABLE [dbo].[eIOUWarn] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eIOUWarn] WHERE wMessage IS NOT NULL AND wMessage <> ''

		PRINT(CONCAT('Update dbo.eIOUWarn Record:',@sCount))

		UPDATE dbo.eIOUWarn
		SET wMessage = ''
		WHERE wMessage IS NOT NULL AND wMessage <> ''

		ALTER TABLE [dbo].[eIOUWarn]  ENABLE TRIGGER ALL

		PRINT('Step32:End update eIOUWarn')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step33:Start update eOperateTranDtl')

		ALTER TABLE [dbo].[eOperateTranDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eOperateTranDtl] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eOperateTranDtl Record:',@sCount))

		UPDATE dbo.eOperateTranDtl
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eOperateTranDtl]  ENABLE TRIGGER ALL

		PRINT('Step33:End update eOperateTranDtl')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step34:Start update ePropsChipTran')

		ALTER TABLE [dbo].[ePropsChipTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[ePropsChipTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.ePropsChipTran Record:',@sCount))

		UPDATE dbo.ePropsChipTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[ePropsChipTran]  ENABLE TRIGGER ALL

		PRINT('Step34:End update ePropsChipTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step35:Start update eRemittanceTran')

		ALTER TABLE [dbo].[eRemittanceTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eRemittanceTran] WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		PRINT(CONCAT('Update dbo.eRemittanceTran Record:',@sCount))

		UPDATE dbo.eRemittanceTran
		SET wRemark = '',wSysRemark = ''
		WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		ALTER TABLE [dbo].[eRemittanceTran]  ENABLE TRIGGER ALL

		PRINT('Step35:End update eRemittanceTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step36:Start update eRollingCentreDtl')

		ALTER TABLE [dbo].[eRollingCentreDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eRollingCentreDtl] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eRollingCentreDtl Record:',@sCount))

		UPDATE dbo.eRollingCentreDtl
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eRollingCentreDtl]  ENABLE TRIGGER ALL

		PRINT('Step36:End update eRollingCentreDtl')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step37:Start update eRollTranDtl')

		ALTER TABLE [dbo].[eRollTranDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eRollTranDtl] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eRollTranDtl Record:',@sCount))

		UPDATE dbo.eRollTranDtl
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eRollTranDtl]  ENABLE TRIGGER ALL

		PRINT('Step37:End update eRollTranDtl')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step38:Start update eRoveTranDtl')

		ALTER TABLE [dbo].[eRoveTranDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eRoveTranDtl] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eRoveTranDtl Record:',@sCount))

		UPDATE dbo.eRoveTranDtl
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eRoveTranDtl]  ENABLE TRIGGER ALL

		PRINT('Step38:End update eRoveTranDtl')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step39:Start update eSettleTran')

		ALTER TABLE [dbo].[eSettleTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSettleTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eSettleTran Record:',@sCount))

		UPDATE dbo.eSettleTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eSettleTran]  ENABLE TRIGGER ALL

		PRINT('Step39:End update eSettleTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step40:Start update eSettleTran_TryRun')

		ALTER TABLE [dbo].[eSettleTran_TryRun] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSettleTran_TryRun] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eSettleTran_TryRun Record:',@sCount))

		UPDATE dbo.eSettleTran_TryRun
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eSettleTran_TryRun]  ENABLE TRIGGER ALL

		PRINT('Step40:End update eSettleTran_TryRun')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step41:Start update eSettleTranDtlSum')

		ALTER TABLE [dbo].[eSettleTranDtlSum] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSettleTranDtlSum] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eSettleTranDtlSum Record:',@sCount))

		UPDATE dbo.eSettleTranDtlSum
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eSettleTranDtlSum]  ENABLE TRIGGER ALL

		PRINT('Step41:End update eSettleTranDtlSum')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step42:Start update eSettleTranDtlSum_TryRun')

		ALTER TABLE [dbo].[eSettleTranDtlSum_TryRun] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSettleTranDtlSum_TryRun] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eSettleTranDtlSum_TryRun Record:',@sCount))

		UPDATE dbo.eSettleTranDtlSum_TryRun
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eSettleTranDtlSum_TryRun]  ENABLE TRIGGER ALL

		PRINT('Step42:End update eSettleTranDtlSum_TryRun')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step43:Start update eSettleTranInstant')

		ALTER TABLE [dbo].[eSettleTranInstant] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSettleTranInstant] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eSettleTranInstant Record:',@sCount))

		UPDATE dbo.eSettleTranInstant
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eSettleTranInstant]  ENABLE TRIGGER ALL

		PRINT('Step43:End update eSettleTranInstant')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step44:Start update eSpecialIOUTran')

		ALTER TABLE [dbo].[eSpecialIOUTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSpecialIOUTran] WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		PRINT(CONCAT('Update dbo.eSpecialIOUTran Record:',@sCount))

		UPDATE dbo.eSpecialIOUTran
		SET wRemark = '',wSysRemark = ''
		WHERE (wRemark IS NOT NULL AND wRemark <> '') OR (wSysRemark IS NOT NULL AND wSysRemark <> '')

		ALTER TABLE [dbo].[eSpecialIOUTran]  ENABLE TRIGGER ALL

		PRINT('Step44:End update eSpecialIOUTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step45:Start update eSuggestTran')

		ALTER TABLE [dbo].[eSuggestTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eSuggestTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eSuggestTran Record:',@sCount))

		UPDATE dbo.eSuggestTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eSuggestTran]  ENABLE TRIGGER ALL

		PRINT('Step45:End update eSuggestTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step46:Start update eTableTran')

		ALTER TABLE [dbo].[eTableTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eTableTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eTableTran Record:',@sCount))

		UPDATE dbo.eTableTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eTableTran]  ENABLE TRIGGER ALL

		PRINT('Step46:End update eTableTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step47:Start update eTableTranDtl')

		ALTER TABLE [dbo].[eTableTranDtl] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eTableTranDtl] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eTableTranDtl Record:',@sCount))

		UPDATE dbo.eTableTranDtl
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eTableTranDtl]  ENABLE TRIGGER ALL

		PRINT('Step47:End update eTableTranDtl')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step48:Start update eTelebetFundTran')

		ALTER TABLE [dbo].[eTelebetFundTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eTelebetFundTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eTelebetFundTran Record:',@sCount))

		UPDATE dbo.eTelebetFundTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eTelebetFundTran]  ENABLE TRIGGER ALL

		PRINT('Step48:End update eTelebetFundTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step49:Start update eTelebetPropsChipTran')

		ALTER TABLE [dbo].[eTelebetPropsChipTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eTelebetPropsChipTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eTelebetPropsChipTran Record:',@sCount))

		UPDATE dbo.eTelebetPropsChipTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eTelebetPropsChipTran]  ENABLE TRIGGER ALL

		PRINT('Step49:End update eTelebetPropsChipTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step50:Start update eTipsTran')

		ALTER TABLE [dbo].[eTipsTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eTipsTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eTipsTran Record:',@sCount))

		UPDATE dbo.eTipsTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eTipsTran]  ENABLE TRIGGER ALL

		PRINT('Step50:End update eTipsTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step51:Start update eTransferCentre')

		ALTER TABLE [dbo].[eTransferCentre] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eTransferCentre] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eTransferCentre Record:',@sCount))

		UPDATE dbo.eTransferCentre
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eTransferCentre]  ENABLE TRIGGER ALL

		PRINT('Step51:End update eTransferCentre')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step52:Start update eUsrChipTran')

		ALTER TABLE [dbo].[eUsrChipTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eUsrChipTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update dbo.eUsrChipTran Record:',@sCount))

		UPDATE dbo.eUsrChipTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [dbo].[eUsrChipTran]  ENABLE TRIGGER ALL

		PRINT('Step52:End update eUsrChipTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step53:Start update eTelebetAgentWalletTran')

		ALTER TABLE [telb].[eTelebetAgentWalletTran] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [telb].[eTelebetAgentWalletTran] WHERE wRemark IS NOT NULL AND wRemark <> ''

		PRINT(CONCAT('Update telb.eTelebetAgentWalletTran Record:',@sCount))

		UPDATE telb.eTelebetAgentWalletTran
		SET wRemark = ''
		WHERE wRemark IS NOT NULL AND wRemark <> ''

		ALTER TABLE [telb].[eTelebetAgentWalletTran]  ENABLE TRIGGER ALL

		PRINT('Step53:End update eTelebetAgentWalletTran')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step54:Start Truncate eCustWinLossTranLog')

		ALTER TABLE [dbo].[eCustWinLossTranLog] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eCustWinLossTranLog]

		PRINT(CONCAT('Truncate dbo.eCustWinLossTranLog Record:',@sCount))

		TRUNCATE TABLE [dbo].[eCustWinLossTranLog]

		ALTER TABLE [dbo].[eCustWinLossTranLog]  ENABLE TRIGGER ALL

		PRINT('Step54:End Truncate eCustWinLossTranLog')

		----------------------------------------------------------------------------------------------------------------------------

		PRINT('Step55:Start Truncate eServiceLog')

		ALTER TABLE [dbo].[eServiceLog] DISABLE TRIGGER ALL

		SELECT @sCount = COUNT(1) FROM [dbo].[eServiceLog]

		PRINT(CONCAT('Truncate dbo.eServiceLog Record:',@sCount))

		TRUNCATE TABLE [dbo].[eServiceLog]

		ALTER TABLE [dbo].[eServiceLog]  ENABLE TRIGGER ALL

		PRINT('Step55:End Truncate eServiceLog')

		----------------------------------------------------------------------------------------------------------------------------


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

	IF OBJECT_ID('tempdb..#sLineGrp') IS NOT NULL
	DROP TABLE #sLineGrp

	IF OBJECT_ID('tempdb..#s2ndShareGrp') IS NOT NULL
		DROP TABLE #s2ndShareGrp

	IF OBJECT_ID('tempdb..#sShareGrp') IS NOT NULL
		DROP TABLE #sShareGrp

	IF OBJECT_ID('tempdb..#sForeignLineGrp') IS NOT NULL
		DROP TABLE #sForeignLineGrp

	IF OBJECT_ID('tempdb..#sTempAgentNew') IS NOT NULL
		DROP TABLE #sTempAgentNew
END
GO
