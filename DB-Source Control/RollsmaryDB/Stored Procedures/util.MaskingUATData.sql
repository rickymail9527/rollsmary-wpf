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
