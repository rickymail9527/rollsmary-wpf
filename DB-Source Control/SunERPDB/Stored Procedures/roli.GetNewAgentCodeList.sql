SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetNewAgentCodeList]
	/*
	Description:
	************
	This SP generate 20 random AgentCodes that do not appear in the exlucsion list of reserved codes
	=============
	NOTE that we don't need to check if the new codes have duplicates of existing agentCode as the
	RollsMary.spq.GetNewAgentCodeList SP will handle that in advance. Only the checking for duplicates in excludeList is needed
	=============

	Remarks: 
	********
	Case for handling first list retrieval < 20 items 
	(未做第一次唔夠20 個 AgentCodes -> 再攞多一個 digit 既 AgentCodes) [adaded on 07/08/2019]

	Example Execution:
	******************
	@pAgentCodeIn inputs for testing: 2100035537 , 1000048583 , 1000010058 , 1000010106 , 1000026451 , 1000033874
	EXEC SUNERP.roli.GetNewAgentCodeList @pAgentCodeIn ='1000010106',
								@pErrCode = '',
								@pErrMsg = ''
	*/
	@pAgentCodeIn	VARCHAR(14) = '',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- Define RESULT Table Here
	/**
	DECLARE #rtnList TABLE(
	wAgentCode	NVARCHAR(20),
	wAgentNo NVARCHAR(20)

	); 
	*/
	DECLARE
	@sAgentCodeIn	VARCHAR(14) = @pAgentCodeIn,
	@sLvlAgentShareLevel INT = 0,
	@sShareGrplvlAgentCodeIn VARCHAR(14) = '',
	@sLevel3AgentCodeIn VARCHAR(14) = '',
	@sShareGrp NVARCHAR(10) = '',
	@sGrpStr NVARCHAR(20) = '',
	@sAgentCode_Old NVARCHAR(20) = '',
	@sAgentCode NVARCHAR(20) = '',
	@sStartValue INT = -1,
	@sLineGrp NVARCHAR(10) = '', 
	@sGroupNo NVARCHAR(15) = '',
	@sFirstResultCount INT = 0,
	@sCurrCount INT = 0,


	-- Other Variables 
	@sFirstDigits NVARCHAR (20) = '',
	@rmAlphabetValues NVARCHAR(50) = '%[^0-9]%',

	-- input for exec spq.GetNewAgentCodeList
	@sFromNum INT,
	@sToNum INT;

	CREATE TABLE #excludeList(
		wValue NVARCHAR	(30)
	)
	CREATE TABLE #AgentAcctFormTranList(
		AgentCode	NVARCHAR(20)
	)

	-- this table is just the direct result from exec GetNewAgentCodeList
	-- it is not compared with excludeList and reduced to 20 records
	CREATE TABLE #resultList(
		wAgentCode	NVARCHAR(20),
		wAgentNo	NVARCHAR(20)
	)

	-- second result list
	CREATE TABLE #secondResultList(
		wAgentCode	NVARCHAR(20),
		wAgentNo	NVARCHAR(20)
	)

	-- this will be the final return table
	CREATE TABLE #rtnList(
		AgentCode	NVARCHAR(20),
		AgentNo		NVARCHAR(20)
	)
	
	-- DATA RETRIEVAL with DATA VALIDATION


	SELECT @sLineGrp = a.wLineGrp FROM RollsMary.dbo.mAgent a WHERE a.wAgentCodeIn = @sAgentCodeIn

	IF @sLineGrp <> 'V'
	BEGIN
		-- Get agent share level
		SELECT TOP (1) 
		@sLvlAgentShareLevel = ISNULL(al.wShareLevel, 0)
		FROM RollsMary.dbo.mAgentLevel al
		WHERE 
		al.wAgentCodeIn = al.wLvlAgentCodeIn
		AND
		al.wAgentCodeIn = @sAgentCodeIn 
		AND 
		al.wExpireYearMth = ''
		IF ( @sLvlAgentShareLevel = 0)
		BEGIN
			SET @pErrMsg = N'找不到上層代理股東層';
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- Get share group wAgentCodeIn
		SELECT TOP (1)
		@sShareGrplvlAgentCodeIn = ISNULL(al.wLvlAgentCodeIn, '')
		FROM RollsMary.dbo.mAgentLevel al
		WHERE
		al.wIsShareGrp = 'Y'
		AND
		al.wAgentCodeIn = @sAgentCodeIn
		AND
		al.wShareLevel = @sLvlAgentShareLevel
		AND
		al.wExpireYearMth = ''
		IF ( @sShareGrplvlAgentCodeIn = '')
		BEGIN
			SET @pErrMsg = N'找不到上層代理戶口號碼';
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- GET share group string for SP using
		SELECT TOP (1)
		@sShareGrp = ISNULL(a.wShareGrp,'')
		FROM RollsMary.dbo.mAgent a
		WHERE
		a.wAgentCodeIn = @sShareGrplvlAgentCodeIn


		-- GET grp String
		SELECT TOP (1)
		@sGrpStr = ISNULL(a.wAgentCode_Src, '')
		FROM RollsMary.dbo.mAgent a
		WHERE
		a.wAgentCodeIn = @sShareGrplvlAgentCodeIn


		IF @sGrpStr = ''
		BEGIN
			SET @pErrMsg = N'找不到上層代理股東組';
			RAISERROR (@pErrMsg, 16, 1);
		END

	END
	ELSE
	BEGIN
		SELECT TOP (1)
		@sGrpStr =  ISNULL(a.wGroupNo + LEFT(a.wAgentNo, 1) , ''),
		@sGroupNo = a.wGroupNo
		FROM RollsMary.dbo.mAgent a
		WHERE
		a.wAgentCodeIn = @sAgentCodeIn

		IF @sGrpStr = ''
		BEGIN
			SET @pErrMsg = N'找不到V線上層代理';
			RAISERROR (@pErrMsg, 16, 1);
		END
	END

	
	-- SELECT @sGrpStr AS GrpStr

	-- Get the upper agent code
	SELECT TOP (1)
	@sAgentCode_Old = ISNULL(a.wAgentCode_Old, '')
	FROM RollsMary.dbo.mAgent a
	WHERE
	a.wAgentCodeIn = @sAgentCodeIn
	
	SELECT TOP (1)
	@sAgentCode = ISNULL(a.wAgentCode, '')
	FROM RollsMary.dbo.mAgent a
	WHERE 
	a.wAgentCodeIn = @sAgentCodeIn	

	IF @sAgentCode_Old = ''
	BEGIN
		SET @sAgentCode_Old = @sAgentCode;
	END
	-- EE, XX, ZZ line use level 3 agent start value


	



	IF ((
	@sAgentCode_Old LIKE 'EE%'
	OR
	@sAgentCode_Old LIKE 'XX%'
	OR
	@sAgentCode_Old LIKE 'ZZ%'
	)
	AND
	PATINDEX('%[0-9]%', @sAgentCode_Old) > 0
	)
	BEGIN
		SELECT TOP (1)
		@sLevel3AgentCodeIn = ISNULL(al.wLvlAgentCodeIn, '')
		FROM RollsMary.dbo.mAgentLevel al
		WHERE
		al.wAgentCodeIn = @sAgentCodeIn
		AND
		al.wAgentLevel = 3
		AND
		al.wExpireYearMth = ''

		IF @sLevel3AgentCodeIn <> ''
		BEGIN
			-- changed to one single fetch
			SELECT TOP (1)
			@sAgentCode_Old = ISNULL(a.wAgentCode_Old, ''),
			@sAgentCode = a.wAgentCode
			FROM RollsMary.dbo.mAgent a
			WHERE
			a.wAgentCodeIn = @sLevel3AgentCodeIn
			--SELECT TOP (1)
			--@sAgentCode = a.wAgentCode
			--FROM RollsMary.dbo.mAgent a
			--WHERE
			--a.wAgentCodeIn = @sLevel3AgentCodeIn
		END
		IF (@sAgentCode_Old = '')
		BEGIN
			SET @sAgentCode_Old = @sAgentCode;
		END
	END



	-- if agentCodeOld is still empty
	-- msg: 沒有記錄
	IF @sAgentCode_Old = ''
	BEGIN
		SET @pErrMsg = N'沒有記錄';
		RAISERROR (@pErrMsg, 16, 1);
	END
	-- Get mAgentCategory excluded list
	-- The following implementation will be different from legacy code 
	-- The major differences are:
	-- 1. No regex functions are used in SP, PATINDEX and STUFF are used instead
	-- 2. We assume shareGrp may contain not just alphabets but also digits (i.e. shareGrp = 'V005'), 
	--	  so we match the wValue directly with ShareGrp instead of defining a regular expression.


	INSERT INTO
		#excludeList
	SELECT 
		STUFF( ac.wValue, PATINDEX( @sShareGrp +'%', ac.wValue) ,LEN(@sShareGrp),'') AS wValue
	FROM	
		RollsMary.dbo.mAgentCategory ac
	WHERE 
	ac.wType = 'RESERVED_ACC_NO'
	AND 
	STUFF( ac.wValue, PATINDEX( @sShareGrp +'%', ac.wValue) ,LEN(@sShareGrp),'') IS NOT NULL
	AND 
	STUFF( ac.wValue, PATINDEX( @sShareGrp +'%', ac.wValue) ,LEN(@sShareGrp),'') LIKE '[^A-Z]%'

	--SELECT * FROM #excludeList
			
	-- call spq.GetNewAgentCode according to @sAgentCode_Old

	-- handle V line  OP#42939  [Rolipad] 於開戶IPAD加回V線開戶隨機20個戶口號碼選擇
	IF @sAgentCode_Old LIKE 'V%' 
	BEGIN
		SET @sFromNum = 1;
		SET @sToNum = 9999;
	END
	ELSE
	IF @sAgentCode_Old LIKE '%[0-9]%'
	BEGIN
		-- Control the start value 
		IF @sAgentCode_Old = 'XX3'
			SET @sStartValue = 9;
		ELSE
		BEGIN
			SET @sFirstDigits = @sAgentCode_Old;
			WHILE PatIndex(@rmAlphabetValues, @sFirstDigits) > 0
				SET @sFirstDigits = STUFF(@sFirstDigits, PATINDEX(@rmAlphabetValues, @sFirstDigits), 1, '')
			-- PRINT @sFirstDigits;
			SET @sStartValue = CAST(LEFT(@sFirstDigits,1) AS INT);
		END
		-- PRINT @sAgentCode_Old;
		-- control the return from and to number
		--IF @sAgentCode_Old = 'ZZ4'
		--BEGIN
		--	-- 5 digit Start
		--	SET @sFromNum = (@sStartValue * 10000) + 6000; -- updated on 11/03/2020
		--	SET @sToNum = (10000 * @sStartValue) + 8000; -- updated on 11/03/2020

		--END
		--ELSE 
		IF @sAgentCode_Old LIKE 'AAAAG%' OR @sAgentCode_Old LIKE 'OP%'-- updated on 11/03/2020
		BEGIN
			-- 4 digit start
			SET @sFromNum = @sStartValue * 1000;
			SET @sToNum = (1000 * @sStartValue) + 999;
		END
		ELSE IF (
		@sAgentCode_Old LIKE 'EE%' OR @sAgentCode_Old LIKE 'EO%'
		OR	@sAgentCode_Old LIKE 'ZZ%'	OR	@sAgentCode_Old LIKE 'JJ%'
		OR	@sAgentCode_Old LIKE 'XX%')
		BEGIN
			-- 5 digit start
			-- PRINT'case';
			-- OP# 43519 Rolipad 新增生成3字頭戶口
			SET @sFromNum = 30000;
			SET @sToNum = 38000;
		END
		ELSE
		BEGIN -- (@sAgentCode_Old LIKE 'ZZ4' and OTHERS)
			SET @sFromNum = (@sStartValue * 10000) + 6000;
			SET @sToNum = (10000 * @sStartValue) + 8000;
		END
	END -- end of if   @sAgentCode_Old LIKE '%[0-9]%'
	ELSE
	BEGIN
	-- IF NOT with digits
		IF  @sAgentCode_Old LIKE 'AAAAG%'
		BEGIN
			SET @sFromNum = 1;
			SET @sToNum = 999;
		END
		ELSE 
		IF @sAgentCode_Old LIKE 'OP%'
		BEGIN
			-- OP# 43519 Rolipad 新增生成3字頭戶口
			SET @sFromNum = 1000;
			SET @sToNum = 9999;
		END
		ELSE 
		BEGIN -- (@sAgentCode_Old LIKE 'EE%' or 'EO' or 'ZZ' or 'JJ' or 'XX' OR Others)
			-- OP# 43519 Rolipad 新增生成3字頭戶口
			SET @sFromNum = 30000;
			SET @sToNum = 38000;
		END

	END


	-- new insert into
	INSERT INTO #AgentAcctFormTranList(
		AgentCode
	)
	SELECT DISTINCT
	aaft.AgentXML.value('(/DataSet/Record/@wAgentCode)[1]','nvarchar(20)') AS AgentCode
	FROM dbo.AgentAccFormTran aaft
	-- WHERE aaft.RecStatus = 'P'


	INSERT INTO #resultList
	( wAgentCode , wAgentNo)
	EXEC RollsMary.spq.GetNewAgentCodeList @pAgentCode = @sGrpStr,
											@pFromNum = @sFromNum,
											@pToNum = @sToNum
	
	-- added new logic , left join #AgentAcctFormTranList to filter out submitted agentcodeold in dbo.AgentAcctFormTran

	INSERT INTO #rtnList
	(
		AgentCode,
		AgentNo
	)
	SELECT TOP (20)
		rl.wAgentCode,
		rl.wAgentNo
	FROM #resultList rl
	LEFT JOIN #excludeList el
	ON rl.wAgentNo = el.wValue
	LEFT JOIN #AgentAcctFormTranList aaft
	ON aaft.AgentCode  = rl.wAgentCode
	WHERE aaft.AgentCode IS Null
	AND el.wValue IS NULL
	ORDER BY NEWID()


	-----------------------------------------------------------------------------------------------------------------------
	-- 
	-- if #rtnList < 20 then call spq again with higher interval input

	SELECT 
	@sFirstResultCount = COUNT (*)
	FROM #rtnList
	IF (@sFirstResultCount) < 20
	BEGIN
		-- calculate @sCurrCount
		SET @sCurrCount = 20 - @sFirstResultCount
		-- no need to set @sStartValue
		IF @sAgentCode_Old LIKE 'V%' 
		BEGIN
			-- OP# 43519 Rolipad 新增生成3字頭戶口
			SET @sFromNum = 10000;
			SET @sToNum = 15000;
		END
		ELSE
		IF @sAgentCode_Old LIKE '%[0-9]%'
		BEGIN
			-- control the return from and to number
			IF @sAgentCode_Old = 'AAAAG%' OR @sAgentCode_Old = 'OP%' 
			BEGIN
				-- 5 digit Start
				SET @sFromNum = @sStartValue * 10000;
				SET @sToNum = (10000 * @sStartValue) + 9999;

			END
			ELSE
			IF (@sAgentCode_Old LIKE 'EE%' OR @sAgentCode_Old LIKE 'EO%' 
				OR @sAgentCode_Old LIKE 'ZZ%' OR @sAgentCode_Old LIKE 'JJ%' 
				OR @sAgentCode_Old LIKE 'XX%')
			BEGIN
				-- OP# 43519 Rolipad 新增生成3字頭戶口
				SET @sFromNum =  38000;
				SET @sToNum =  39999;
			END
			ELSE
			BEGIN -- (@sAgentCode_Old LIKE 'ZZ4%' OR OTHERS)
				SET @sFromNum = (@sStartValue * 10000) + 6000;
				SET @sToNum = (10000 * @sStartValue) + 9999;
			END


		END -- end of  IF @sAgentCode_Old LIKE '%[0-9]%'
		ELSE 
		BEGIN
			-- IF NOT with digits
			IF (@sAgentCode_Old LIKE 'AAAAG%')
			BEGIN
				-- OP# 43519 Rolipad 新增生成3字頭戶口
				SET @sFromNum =  10000;
				SET @sToNum =  99999;
			END
			ELSE IF (@sAgentCode_Old LIKE 'OP%')
			BEGIN
				-- OP# 43519 Rolipad 新增生成3字頭戶口
				SET @sFromNum =  1000;
				SET @sToNum =  9999;
			END
			ELSE	
			BEGIN -- (@sAgentCode_Old LIKE 'EE%'...  OR OTHERS)
				-- OP# 43519 Rolipad 新增生成3字頭戶口
				SET @sFromNum =  38000;
				SET @sToNum =  39999;
			END

		END -- end else

	END

	-- create #secondResultList
	-- still use NEWID()??
	
	INSERT INTO #secondResultList
	(
	    wAgentCode,
	    wAgentNo
	)
	EXEC RollsMary.spq.GetNewAgentCodeList @pAgentCode = @sGrpStr,
											@pFromNum = @sFromNum,
											@pToNum = @sToNum
	

	INSERT INTO #rtnList
	(
		AgentCode,
		AgentNo
	)
	SELECT TOP (@sCurrCount)
		rl.wAgentCode,
		rl.wAgentNo
	FROM #secondResultList rl
	LEFT JOIN #excludeList el
	ON rl.wAgentNo = el.wValue
	LEFT JOIN #AgentAcctFormTranList aaft
	ON aaft.AgentCode  = rl.wAgentCode
	WHERE aaft.AgentCode IS Null
	AND el.wValue IS NULL
	ORDER BY NEWID()

	

	-----------------------------------------------------------------------------------------------------------------------
	-- V 
	IF @sLineGrp = 'V'
	BEGIN
	UPDATE rl
	SET rl.AgentNo = SUBSTRING(rl.AgentCode, LEN(@sGroupNo)+1, 1) + rl.AgentNo
	FROM #rtnList rl
	END

	-- Last section
	IF (SELECT COUNT(*) FROM #rtnList ) = 0
	BEGIN
		SET @pErrMsg = N'沒有記錄';
		RAISERROR (@pErrMsg, 16, 1);
	END
	SELECT 
	AgentCode,
    AgentNo
	FROM #rtnList
	ORDER BY AgentNo

			

	IF OBJECT_ID('tempdb..#excludeList') IS NOT NULL 
	DROP TABLE #excludeList
	IF OBJECT_ID('tempdb..#AgentAcctFormTranList') IS NOT NULL 
	DROP TABLE #AgentAcctFormTranList
	IF OBJECT_ID('tempdb..#resultList') IS NOT NULL
	DROP TABLE #resultList
	IF OBJECT_ID('tempdb..#secondResultList') IS NOT NULL
	DROP TABLE #secondResultList
	IF OBJECT_ID('tempdb..#rtnList') IS NOT NULL
	DROP TABLE #rtnList
END
GO
