SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptBusinessRollingSum] (
	/*
		版面: 業績報表
		Remark:

		declare @sCompNoXML xml
		set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
		declare @sCageXML xml
		set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')
		exec [spq].[GetRptBusinessRollingSum] '', '', '',@sCompNoXML,@sCageXML , 0, '201510', 1, 1, 1, 1, 1, 1, '', '', ''
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pLocationGrp AS VARCHAR(15),
	@pCurrCode AS VARCHAR(3),
	@pCompNoXML AS XML,
	@pCageXML AS XML,
	--@pCompanies AS VARCHAR(200),
	--@pCages AS VARCHAR(2000),
	@pMthAddition INT = 0 ,
	@pYearMth AS VARCHAR(6),
	@pVIP int = 0,
	@pGolden int = 0,
	@pNormal int = 0,
	@pHolder int = 0,
	@pRollingOperate int = 0,
	@pRollingForeign int = 0, 
	@pMarketLevelType VARCHAR(20) = 'EMPTY',
	@pRtnCur VARCHAR(3),
	@pAccountType VARCHAR(100),
	@pWithHiddenPlay VARCHAR(1) = 'N' --OP#44927,保密玩
	)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE	@sDocHandle INT;
	/*
	DECLARE @rtn TABLE(
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(40),
		wAgentCode_Old NVARCHAR(40),
		wCName NVARCHAR(60),
		wAgentLevel INT,
		wUpLvlAgentCode NVARCHAR(40),
		wUpLvlAgentCode_Old NVARCHAR(40),
		wAccountType VARCHAR(10),
		wAccountTypeStr NVARCHAR(100),
		wCurrCode VARCHAR(3),
		wAgentType varchar(15),


		-- ShowType A, RecType I (A數本戶轉碼)
		wRollingAmt_ShowA_RecI_1 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecI_1 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecI_2 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecI_2 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecI_3 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecI_3 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecI_4 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecI_4 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecI_5 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecI_5 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecI_6 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecI_6 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecI_7 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecI_7 DECIMAL(22, 4),


		-- ShowType A, RecType D (A數本戶連下線轉碼)
		wRollingAmt_ShowA_RecD_1 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecD_1 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecD_2 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecD_2 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecD_3 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecD_3 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecD_4 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecD_4 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecD_5 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecD_5 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecD_6 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecD_6 DECIMAL(22, 4),
		wRollingAmt_ShowA_RecD_7 DECIMAL(22, 4),
		wRollingAmtHKD_ShowA_RecD_7 DECIMAL(22, 4),


		-- ShowType B, RecType I (B數本戶轉碼)
		wRollingAmt_ShowB_RecI_1 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecI_1 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecI_2 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecI_2 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecI_3 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecI_3 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecI_4 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecI_4 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecI_5 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecI_5 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecI_6 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecI_6 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecI_7 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecI_7 DECIMAL(22, 4),


		-- ShowType B, RecType D (B數本戶連下線轉碼)
		wRollingAmt_ShowB_RecD_1 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecD_1 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecD_2 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecD_2 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecD_3 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecD_3 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecD_4 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecD_4 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecD_5 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecD_5 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecD_6 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecD_6 DECIMAL(22, 4),
		wRollingAmt_ShowB_RecD_7 DECIMAL(22, 4),
		wRollingAmtHKD_ShowB_RecD_7 DECIMAL(22, 4),


		-- ShowType Y, RecType I (營運本戶轉碼)
		wRollingAmt_ShowY_RecI_1 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecI_1 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecI_2 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecI_2 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecI_3 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecI_3 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecI_4 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecI_4 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecI_5 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecI_5 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecI_6 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecI_6 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecI_7 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecI_7 DECIMAL(22, 4),


		-- ShowType Y, RecType D (營運本戶連下線轉碼)
		wRollingAmt_ShowY_RecD_1 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecD_1 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecD_2 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecD_2 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecD_3 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecD_3 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecD_4 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecD_4 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecD_5 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecD_5 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecD_6 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecD_6 DECIMAL(22, 4),
		wRollingAmt_ShowY_RecD_7 DECIMAL(22, 4),
		wRollingAmtHKD_ShowY_RecD_7 DECIMAL(22, 4),


		-- ShowType F, RecType I (海外點本戶轉碼)
		wRollingAmt_ShowF_RecI_1 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecI_1 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecI_2 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecI_2 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecI_3 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecI_3 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecI_4 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecI_4 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecI_5 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecI_5 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecI_6 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecI_6 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecI_7 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecI_7 DECIMAL(22, 4),


		-- ShowType F, RecType D (海外點本戶連下線轉碼)
		wRollingAmt_ShowF_RecD_1 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecD_1 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecD_2 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecD_2 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecD_3 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecD_3 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecD_4 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecD_4 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecD_5 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecD_5 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecD_6 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecD_6 DECIMAL(22, 4),
		wRollingAmt_ShowF_RecD_7 DECIMAL(22, 4),
		wRollingAmtHKD_ShowF_RecD_7 DECIMAL(22, 4)		
	)
	SELECT * FROM @rtn RETURN
	--*/

	SET @pMarketLevelType = IIF(ISNULL(@pMarketLevelType, '') = '', 'EMPTY', @pMarketLevelType);
	
	CREATE TABLE #sRollingDetails (
		wAgentCodeIn VARCHAR(14),
		wShowType VARCHAR(3),
		wYearMth VARCHAR(6),
		wCurrCode VARCHAR(3),
		wRecType VARCHAR(1),
		wRollingAmt DECIMAL(22, 4),
		wRollingAmtHKD DECIMAL(22, 4)
	)

	CREATE TABLE #sRollingDetailsList (
		wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(40),
		wAgentCode_Old NVARCHAR(40),
		wCName NVARCHAR(60),
		wAgentLevel INT,
		wUpLvlAgentCode NVARCHAR(40),
		wUpLvlAgentCode_Old NVARCHAR(40),
		wAccountType VARCHAR(10),
		wAccountTypeStr NVARCHAR(100),
		wShowType VARCHAR(3),
		wYearMth VARCHAR(6),
		wCurrCode VARCHAR(3),
		wRecType VARCHAR(1),
		wRollingAmt DECIMAL(22, 4),
		wRollingAmtHKD DECIMAL(22, 4),
		wAgentType varchar(15)
	)

	CREATE TABLE #sShareHolderList (
		wAgentCodeIn VARCHAR(14)
    )

	CREATE TABLE #sAgentTypeRatioLst
	(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)

	CREATE TABLE #sTmpGrpLevelList (
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14)
	)

	CREATE TABLE #sYearMthList
	(
		wYearMth VARCHAR(6),
		wSeq int
	)

	----------------------------------------------------------------------------
	DECLARE @sCurYearMth VARCHAR(6),
			@sCount INT = 0

	DECLARE @sCompList TABLE
	(
		wCompNo Int
	);
	
	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	);

 --   Insert into @sCompList Select item from dbo.fnSplit(@pCompanies, ',');
	--Delete from @sCompList Where wCompNo is null;
	---------------------------------------------------------------------------------
	--Insert into @sCageList Select distinct item from dbo.fnSplit(@pCages, ',');
 --   Delete from @sCageList Where wCageCodeIn is NULL
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		@sCompList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCompNo INT
	    );

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCageXML;
	    
	INSERT INTO
		@sCageList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCageCodeIn VARCHAR(14)
	    );
	
	--Handle No Cage Input from API Problem
	IF NOT EXISTS (SELECT 1 from @sCageList) 
	BEGIN
		INSERT INTO @sCageList
		SELECT distinct ca.wCageCodeIn
		from dbo.mCage ca
		INNER JOIN @sCompList sc On sc.wCompNo = ca.wCompNo
	END

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate (
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18, 6),
		wFxRateDivide DECIMAL(18, 6),
		wFxRate_Mth DECIMAL(18, 6),
		wFxRateDivide_Mth DECIMAL(18, 6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
		)

	INSERT INTO #tmpCurrRate
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

	----------------------------------------------------------------------------
	-- Insert share holder agent list
	INSERT INTO #sShareHolderList
	        ( wAgentCodeIn )
	SELECT mab.wAgentCodeIn
	FROM dbo.mAgentBal mab
	GROUP BY mab.wAgentCodeIn
	HAVING SUM(mab.wCapitalAmt) > 0
		OR SUM(mab.wForeignCapitalAmt) > 0

	----------------------------------------------------------------------------

	SELECT fs.RowId,
           fs.item
	INTO #sAccountTypeLst
	FROM dbo.fnSplit(@pAccountType, ',') AS fs
	
	----------------------------------------------------------------------------
	--Add the period range in temp table
	WHILE (@sCount <= @pMthAddition)
	BEGIN 
		SET @sCurYearMth = ( CONVERT(NVARCHAR(6), DATEADD(MONTH, - @sCount, convert(DATETIME, @pYearMth + '01')), 112) )
					
		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@sCurYearMth)

		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchForeignTran VARCHAR(1);

		SET @sTable = 'eForeignTran';
		SET @sDateTime = @sCurYearMth;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchForeignTran OUTPUT;	--varchar(1)

		INSERT INTO #sYearMthList ( wYearMth, wSeq )
		VALUES ( @sCurYearMth, @sCount+1)
		
		--Insert the agent level list
		TRUNCATE TABLE #sTmpGrpLevelList

		INSERT #sTmpGrpLevelList
		SELECT mal.wAgentCodeIn,
			mal.wLvlAgentCodeIn
		FROM mAgentLevel mal
		WHERE 
			wEffectYearMth <= @sCurYearMth
			AND (
				wExpireYearMth = ''
				OR wExpireYearMth >= @sCurYearMth
				)
			AND (mal.wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		
		----------------------------------------------------------------------------
		--Insert A Rolling individual in return table
		INSERT INTO #sRollingDetails (
			wAgentCodeIn,
			wShowType,
			wYearMth,
			wCurrCode,
			wRecType,
			wRollingAmt,
			wRollingAmtHKD
			)
		SELECT mabrm.wAgentCodeIn,
			'A',
			mabrm.wYearMth,
			mabrm.wCurrCode,
			'I',
			CASE WHEN @pWithHiddenPlay = 'Y' 
				THEN SUM(mabrm.wRollingAPlay + (mabrm.wRollingInstantSettledAPlay *-1) + (mabrm.wRollingInstantSettledBPlay *-1))
				ELSE SUM(mabrm.wRollingAPlay + (mabrm.wRollingInstantSettledAPlay *-1) + (mabrm.wRollingInstantSettledBPlay *-1)) 
					- SUM(mabrm.wRollingAPlay_HiddenPlay + (mabrm.wRollingInstantSettledAPlay_HiddenPlay *-1) + (mabrm.wRollingInstantSettledBPlay_HiddenPlay *-1)) END,--OP#44927,保密玩
			CASE WHEN @pWithHiddenPlay = 'Y' 
				THEN SUM(mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1))
				ELSE SUM(mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1))
					- SUM(mabrm.wRollingAPlayHKD_HiddenPlay + (mabrm.wRollingInstantSettledAPlayHKD_HiddenPlay *-1) + (mabrm.wRollingInstantSettledBPlayHKD_HiddenPlay *-1)) END--OP#44927,保密玩
		FROM dbo.mAgentBalRollingMonth mabrm
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = mabrm.wCompNo
		INNER JOIN @sCompList scl
			ON scl.wCompNo = mabrm.wCompNo
		INNER JOIN @sCageList scl2
			ON scl2.wCageCodeIn = mabrm.wCageCodeIn
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
		LEFT JOIN dbo.mAgentExt mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN mAgentIdentity mi 
			ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
		WHERE mabrm.wYearMth = @sCurYearMth
			AND (mabrm.wRollingAPlay + (mabrm.wRollingInstantSettledAPlay *-1) + (mabrm.wRollingInstantSettledBPlay *-1)) <> 0
			AND (mabrm.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
			AND (mabrm.wCurrCode = @pCurrCode OR @pCurrCode = '')
			AND (
				(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
				OR
				(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
				OR
				(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
				OR
				(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
				OR
				(@pAgentCodeIn <> '')
				OR (ma.wAccountType IN (SELECT satl.item FROM #sAccountTypeLst AS satl))
				)
			AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR 
				@pMarketLevelType = 'EMPTY')
		GROUP BY mabrm.wAgentCodeIn,
			mabrm.wYearMth,
			mabrm.wCurrCode

		----------------------------------------------------------------------------
		--Insert A Rolling individual with down line in return table

		;WITH cteARolling AS (
			SELECT mabrm.wAgentCodeIn,
				mabrm.wYearMth,
				mabrm.wCurrCode,
				CASE WHEN @pWithHiddenPlay = 'Y' 
					THEN SUM(mabrm.wRollingAPlay + (mabrm.wRollingInstantSettledAPlay *-1) + (mabrm.wRollingInstantSettledBPlay *-1))
					ELSE SUM(mabrm.wRollingAPlay + (mabrm.wRollingInstantSettledAPlay *-1) + (mabrm.wRollingInstantSettledBPlay *-1))
						- SUM(mabrm.wRollingAPlay_HiddenPlay + (mabrm.wRollingInstantSettledAPlay_HiddenPlay *-1) + (mabrm.wRollingInstantSettledBPlay_HiddenPlay *-1)) END AS wRolling,--OP#44927,保密玩
				CASE WHEN @pWithHiddenPlay = 'Y' 
					THEN SUM(mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1))
					ELSE SUM(mabrm.wRollingAPlayHKD + (mabrm.wRollingInstantSettledAPlayHKD *-1) + (mabrm.wRollingInstantSettledBPlayHKD *-1))
						- SUM(mabrm.wRollingAPlayHKD_HiddenPlay + (mabrm.wRollingInstantSettledAPlayHKD_HiddenPlay *-1) + (mabrm.wRollingInstantSettledBPlayHKD_HiddenPlay *-1)) END AS wRollingHKD--OP#44927,保密玩
			FROM dbo.mAgentBalRollingMonth mabrm
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = mabrm.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = mabrm.wCompNo
			INNER JOIN @sCageList scl2
				ON scl2.wCageCodeIn = mabrm.wCageCodeIn
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN mAgentIdentity mi 
				ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
			WHERE mabrm.wYearMth = @sCurYearMth
				AND (mabrm.wRollingAPlay + (mabrm.wRollingInstantSettledAPlay *-1) + (mabrm.wRollingInstantSettledBPlay *-1)) <> 0
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (mabrm.wCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					OR
					(@pAgentCodeIn <> '')
					OR (ma.wAccountType IN (SELECT satl.item FROM #sAccountTypeLst AS satl))
					)
				AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR 
					@pMarketLevelType = 'EMPTY')
			GROUP BY mabrm.wAgentCodeIn,
				mabrm.wYearMth,
				mabrm.wCurrCode
		)
		INSERT INTO #sRollingDetails (
			wAgentCodeIn,
			wShowType,
			wYearMth,
			wCurrCode,
			wRecType,
			wRollingAmt,
			wRollingAmtHKD
			)
		SELECT stll.wLvlAgentCodeIn,
			'A',
			car.wYearMth,
			car.wCurrCode,
			'D',
			SUM(car.wRolling),
			SUM(car.wRollingHKD)
		FROM cteARolling car
		INNER JOIN #sTmpGrpLevelList stll
			ON stll.wAgentCodeIn = car.wAgentCodeIn
		GROUP BY stll.wLvlAgentCodeIn,
			car.wYearMth,
			car.wCurrCode

		----------------------------------------------------------------------------
		--Insert B Rolling individual in return table
		INSERT INTO #sRollingDetails (
			wAgentCodeIn,
			wShowType,
			wYearMth,
			wCurrCode,
			wRecType,
			wRollingAmt,
			wRollingAmtHKD
			)
		SELECT mabrm.wAgentCodeIn,
			'B',
			mabrm.wYearMth,
			mabrm.wCurrCode,
			'I',
			SUM(mabrm.wRollingBPlay),
			SUM(mabrm.wRollingBPlayHKD)
		FROM dbo.mAgentBalRollingMonth mabrm
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = mabrm.wCompNo
		INNER JOIN @sCompList scl
			ON scl.wCompNo = mabrm.wCompNo
		INNER JOIN @sCageList scl2
			ON scl2.wCageCodeIn = mabrm.wCageCodeIn
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
		LEFT JOIN dbo.mAgentExt mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN mAgentIdentity mi 
			ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
		WHERE mabrm.wYearMth = @sCurYearMth
			AND (mabrm.wRollingBPlay) <> 0
			AND (mabrm.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
			AND (mabrm.wCurrCode = @pCurrCode OR @pCurrCode = '')
			AND (
				(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
				OR
				(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
				OR
				(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
				OR
				(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
				OR
				(@pAgentCodeIn <> '')
				OR (ma.wAccountType IN (SELECT satl.item FROM #sAccountTypeLst AS satl))
				)
			AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END)  = @pMarketLevelType OR 
				@pMarketLevelType = 'EMPTY') 
		GROUP BY mabrm.wAgentCodeIn,
			mabrm.wYearMth,
			mabrm.wCurrCode
			
		----------------------------------------------------------------------------
		--Insert B Rolling individual with down line in return table

		;WITH cteBRolling AS (
			SELECT mabrm.wAgentCodeIn,
				mabrm.wYearMth,
				mabrm.wCurrCode,
				SUM(mabrm.wRollingBPlay) AS wRolling,
				SUM(mabrm.wRollingBPlayHKD) AS wRollingHKD
			FROM dbo.mAgentBalRollingMonth mabrm
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = mabrm.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = mabrm.wCompNo
			INNER JOIN @sCageList scl2
				ON scl2.wCageCodeIn = mabrm.wCageCodeIn
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = mabrm.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN mAgentIdentity mi 
				ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
			WHERE mabrm.wYearMth = @sCurYearMth
				AND (mabrm.wRollingBPlay) <> 0
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (mabrm.wCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					OR
					(@pAgentCodeIn <> '')
					OR (ma.wAccountType IN (SELECT satl.item FROM #sAccountTypeLst AS satl))
					)
				AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR 
					@pMarketLevelType = 'EMPTY')  
			GROUP BY mabrm.wAgentCodeIn,
				mabrm.wYearMth,
				mabrm.wCurrCode
		)
		INSERT INTO #sRollingDetails (
			wAgentCodeIn,
			wShowType,
			wYearMth,
			wCurrCode,
			wRecType,
			wRollingAmt,
			wRollingAmtHKD
			)
		SELECT stll.wLvlAgentCodeIn,
			'B',
			car.wYearMth,
			car.wCurrCode,
			'D',
			SUM(car.wRolling),
			SUM(car.wRollingHKD)
		FROM cteBRolling car
		INNER JOIN #sTmpGrpLevelList stll
				ON stll.wAgentCodeIn = car.wAgentCodeIn
			GROUP BY stll.wLvlAgentCodeIn,
				car.wYearMth,
				car.wCurrCode

		----------------------------------------------------------------------------
		IF (@pRollingOperate <> 0)
		BEGIN
			--Insert Y(Operate) Rolling individual in return table
			INSERT INTO #sRollingDetails (
				wAgentCodeIn,
				wShowType,
				wYearMth,
				wCurrCode,
				wRecType,
				wRollingAmt,
				wRollingAmtHKD
				)
			SELECT eotd.wAgentCodeIn,
				'Y',
				(msp.wYear + msp.wMonth) AS wYearMth,
				eotd.wCustCurrCode,
				'I',
				SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100)),
				SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv)))
			--FROM dbo.eOperateTranDtl eotd
			FROM opt.eOPTranDtlSection eotd   --20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
			INNER JOIN dbo.mSettlePeriod msp
				ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
				AND msp.wCageCodeIn = eotd.wCageCodeIn
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = eotd.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = eotd.wCompNo
			INNER JOIN @sCageList scl2
				ON scl2.wCageCodeIn = eotd.wCageCodeIn
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = eotd.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN mAgentIdentity mi 
				ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
			LEFT JOIN #tmpCurrRate curr
				ON eotd.wCustCurrCode = curr.wCurrCode
			WHERE eotd.wStatusOperate NOT IN ('4', '9')
				AND eotd.wAgentCodeIn <> ''
				AND eotd.wRolling <> 0
				AND (msp.wYear + msp.wMonth) = @sCurYearMth
				AND (eotd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (eotd.wCustCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					OR
					(@pAgentCodeIn <> '')
					OR (ma.wAccountType IN (SELECT satl.item FROM #sAccountTypeLst AS satl))
					)
				AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR 
					@pMarketLevelType = 'EMPTY')   
			GROUP BY eotd.wAgentCodeIn,
				(msp.wYear + msp.wMonth),
				eotd.wCustCurrCode

			----------------------------------------------------------------------------
			--Insert Y(Operate) Rolling individual with down line in return table
			;WITH cteYRolling AS (
				SELECT eotd.wAgentCodeIn,
					(msp.wYear + msp.wMonth) AS wYearMth,
					eotd.wCustCurrCode AS wCurrCode,
					SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100)) AS wRolling,
					SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate_Mth, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) AS wRollingHKD
				--FROM dbo.eOperateTranDtl eotd
				FROM opt.eOPTranDtlSection eotd		--20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 	
				INNER JOIN dbo.mSettlePeriod msp
					ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
					AND msp.wCageCodeIn = eotd.wCageCodeIn
				INNER JOIN dbo.mCompany mc
					ON mc.wCompNo = eotd.wCompNo
				INNER JOIN @sCompList scl
					ON scl.wCompNo = eotd.wCompNo
				INNER JOIN @sCageList scl2
					ON scl2.wCageCodeIn = eotd.wCageCodeIn
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = eotd.wAgentCodeIn
				LEFT JOIN dbo.mAgentExt mae
					ON mae.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN mAgentIdentity mi 
					ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
				LEFT JOIN #tmpCurrRate curr
					ON eotd.wCustCurrCode = curr.wCurrCode
				WHERE eotd.wStatusOperate NOT IN ('4', '9')
					AND eotd.wAgentCodeIn <> ''
					AND eotd.wRolling <> 0
					AND (msp.wYear + msp.wMonth) = @sCurYearMth
					AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
					AND (eotd.wCustCurrCode = @pCurrCode OR @pCurrCode = '')
					AND (
						(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
						OR
						(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
						OR
						(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
						OR
						(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
						OR
						(@pAgentCodeIn <> '')
						OR (ma.wAccountType IN (SELECT satl.item FROM #sAccountTypeLst AS satl))
						)
					AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR 
						@pMarketLevelType = 'EMPTY')  
				GROUP BY eotd.wAgentCodeIn,
					(msp.wYear + msp.wMonth),
					eotd.wCustCurrCode
			)
			INSERT INTO #sRollingDetails (
				wAgentCodeIn,
				wShowType,
				wYearMth,
				wCurrCode,
				wRecType,
				wRollingAmt,
				wRollingAmtHKD
				)
			SELECT stll.wLvlAgentCodeIn,
				'Y',
				car.wYearMth,
				car.wCurrCode,
				'D',
				SUM(car.wRolling),
				SUM(car.wRollingHKD)
			FROM cteYRolling car
			INNER JOIN #sTmpGrpLevelList stll
				ON stll.wAgentCodeIn = car.wAgentCodeIn
			GROUP BY stll.wLvlAgentCodeIn,
				car.wYearMth,
				car.wCurrCode
		END

		----------------------------------------------------------------------------
		IF (@pRollingForeign <> 0)
		BEGIN
			--Insert F(Foreign) Rolling individual in return table
			WITH cteAllForeignTranDtl AS (
				SELECT wAgentCodeIn, wCapitalCurrCode, wRolling, wGameSite, wPeriodCodeIn, wCageCodeIn, wCompNo, wStatusForeign, wCustCurrCode, wCapitalFxRate, wCapitalFxRateDiv FROM dbo.eForeignTranDtl AS eftd
				UNION ALL
				SELECT wAgentCodeIn, wCapitalCurrCode, wRolling, wGameSite, wPeriodCodeIn, wCageCodeIn, wCompNo, wStatusForeign, wCustCurrCode, wCapitalFxRate, wCapitalFxRateDiv FROM arch.vwForeignTranDtl AS vftd WHERE @sUseArchForeignTran = 'Y'
			)
			INSERT INTO #sRollingDetails (
				wAgentCodeIn,
				wShowType,
				wYearMth,
				wCurrCode,
				wRecType,
				wRollingAmt,
				wRollingAmtHKD
				)
			SELECT eotd.wAgentCodeIn,
				'F',
				(msp.wYear + msp.wMonth) AS wYearMth,
				IIF(curr.wFxRate_Mth IS NOT NULL, eotd.wCustCurrCode, mfgs.wCurrCode),
				'I',
				SUM(eotd.wRolling),
				SUM(eotd.wRolling * (eotd.wCapitalFxRate / eotd.wCapitalFxRateDiv) * ISNULL(curr.wFxRate_Mth,mfgs.wCustFxRate / mfgs.wCustFxRateDiv)) --R#43824,OP#16255 Report : 業績報表海外數計算logic修改
			FROM cteAllForeignTranDtl eotd
			INNER JOIN dbo.mForeignGameSite mfgs
				ON eotd.wGameSite = mfgs.wGameSiteCode
			INNER JOIN dbo.mSettlePeriod msp
				ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
				AND msp.wCageCodeIn = eotd.wCageCodeIn
			INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = eotd.wCompNo
			INNER JOIN @sCompList scl
				ON scl.wCompNo = eotd.wCompNo
			INNER JOIN @sCageList scl2
				ON scl2.wCageCodeIn = eotd.wCageCodeIn
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = eotd.wAgentCodeIn
			LEFT JOIN dbo.mAgentExt mae
				ON mae.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN mAgentIdentity mi 
				ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
			LEFT JOIN #tmpCurrRate curr
				ON curr.wCurrCode = eotd.wCustCurrCode
			WHERE eotd.wStatusForeign NOT IN ('4', '9')
				AND eotd.wAgentCodeIn <> ''
				AND eotd.wRolling <> 0
				AND (msp.wYear + msp.wMonth) = @sCurYearMth
				AND (eotd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
				AND (eotd.wCustCurrCode = @pCurrCode OR @pCurrCode = '')
				AND (
					(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
					OR
					(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
					OR
					(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
					OR
					(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
					OR
					(@pAgentCodeIn <> '')
					OR (ma.wAccountType IN (SELECT satl.item FROM #sAccountTypeLst AS satl))
					)
				AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR 
					@pMarketLevelType = 'EMPTY')  
			GROUP BY eotd.wAgentCodeIn,
				(msp.wYear + msp.wMonth),
				IIF(curr.wFxRate_Mth IS NOT NULL, eotd.wCustCurrCode, mfgs.wCurrCode)

			----------------------------------------------------------------------------
			--Insert F(Foreign) Rolling individual with down line in return table
			;WITH cteAllForeignTranDtl AS (
				SELECT wAgentCodeIn, wCapitalCurrCode, wRolling, wGameSite, wPeriodCodeIn, wCageCodeIn, wCompNo, wStatusForeign, wCustCurrCode, wCapitalFxRate, wCapitalFxRateDiv FROM dbo.eForeignTranDtl AS eftd
				UNION ALL
				SELECT wAgentCodeIn, wCapitalCurrCode, wRolling, wGameSite, wPeriodCodeIn, wCageCodeIn, wCompNo, wStatusForeign, wCustCurrCode, wCapitalFxRate, wCapitalFxRateDiv FROM arch.vwForeignTranDtl AS vftd WHERE @sUseArchForeignTran = 'Y'
			),
			cteYRolling AS (
				SELECT eotd.wAgentCodeIn,
					(msp.wYear + msp.wMonth) AS wYearMth,
					IIF(curr.wFxRate_Mth IS NOT NULL, eotd.wCustCurrCode, mfgs.wCurrCode) AS wCurrCode,--海外點用wCustCurrCode
					SUM(eotd.wRolling) AS wRolling,
					SUM(eotd.wRolling * (eotd.wCapitalFxRate / eotd.wCapitalFxRateDiv) * ISNULL(curr.wFxRate_Mth,mfgs.wCustFxRate / mfgs.wCustFxRateDiv)) AS wRollingHKD --R#43824,OP#16255 Report : 業績報表海外數計算logic修改
				FROM cteAllForeignTranDtl eotd
				INNER JOIN dbo.mForeignGameSite mfgs
					ON eotd.wGameSite = mfgs.wGameSiteCode
				INNER JOIN dbo.mSettlePeriod msp
					ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
					AND msp.wCageCodeIn = eotd.wCageCodeIn
				INNER JOIN dbo.mCompany mc
					ON mc.wCompNo = eotd.wCompNo
				INNER JOIN @sCompList scl
					ON scl.wCompNo = eotd.wCompNo
				INNER JOIN @sCageList scl2
					ON scl2.wCageCodeIn = eotd.wCageCodeIn
				INNER JOIN dbo.mAgent ma
					ON ma.wAgentCodeIn = eotd.wAgentCodeIn
				LEFT JOIN dbo.mAgentExt mae
					ON mae.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN mAgentIdentity mi 
					ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
				LEFT JOIN #tmpCurrRate curr
					ON curr.wCurrCode = eotd.wCustCurrCode --海外點用wCustCurrCode
				WHERE eotd.wStatusForeign NOT IN ('4', '9')
					AND eotd.wAgentCodeIn <> ''
					AND eotd.wRolling <> 0
					AND (msp.wYear + msp.wMonth) = @sCurYearMth
					AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
					AND (eotd.wCustCurrCode = @pCurrCode OR @pCurrCode = '')
					AND (
						(ma.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') AND @pVIP = 1)
						OR
						(ma.wAccountType IN ('GOLDEN', '2') AND @pGolden = 1)
						OR
						(ma.wAccountType IN ('NORMAL','NEW', '1') AND @pNormal = 1)
						OR
						(ma.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sShareHolderList) AND @pHolder = 1)
						OR
						(@pAgentCodeIn <> '')
						OR (ma.wAccountType IN (SELECT satl.item FROM #sAccountTypeLst AS satl))
						)
					AND ((CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END) = @pMarketLevelType OR 
						@pMarketLevelType = 'EMPTY')  
				GROUP BY eotd.wAgentCodeIn,
					(msp.wYear + msp.wMonth),
					IIF(curr.wFxRate_Mth IS NOT NULL, eotd.wCustCurrCode, mfgs.wCurrCode)
			)
			INSERT INTO #sRollingDetails (
				wAgentCodeIn,
				wShowType,
				wYearMth,
				wCurrCode,
				wRecType,
				wRollingAmt,
				wRollingAmtHKD
				)
			SELECT stll.wLvlAgentCodeIn,
				'F',
				car.wYearMth,
				car.wCurrCode,
				'D',
				SUM(car.wRolling),
				SUM(car.wRollingHKD)
			FROM cteYRolling car
			INNER JOIN #sTmpGrpLevelList stll
				ON stll.wAgentCodeIn = car.wAgentCodeIn
			GROUP BY stll.wLvlAgentCodeIn,
				car.wYearMth,
				car.wCurrCode

		END

		--NEXT
		SET @sCount += 1;
	END
	----------------------------------------------------------------------------
	-- Get Agent/Gambler Ratio
	INSERT INTO #sAgentTypeRatioLst (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wAgentType)
	EXEC [spq].[GetAgentTypeRatioV2] @pAgentCodeIn,'','',0


	----------------------------------------------------------------------------
	--Return result set
	IF (@pRtnCur = 'Y')
	BEGIN
		;WITH cteHKDRolling AS (
			SELECT stal.wAgentCodeIn ,
                   stal.wShowType ,
                   stal.wYearMth ,
                   stal.wRecType ,
                   SUM(stal.wRollingAmt) AS wRollingAmt ,
                   SUM(stal.wRollingAmtHKD) AS wRollingAmtHKD
			FROM #sRollingDetails stal
			GROUP BY stal.wAgentCodeIn,
				stal.wShowType,
				stal.wYearMth,
				stal.wRecType
		)
		INSERT INTO #sRollingDetailsList 
		SELECT ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Old,
			ma.wCName,
			ma.wAgentLevel,
			ma2.wAgentCode AS wUpLvlAgentCode,
			ma2.wAgentCode_Old AS wUpLvlAgentCode_Old,
			ma.wAccountType,
			mlu.wTitle AS wAccountTypeStr,
			stal.wShowType,
			stal.wYearMth,
			'HKD' AS wCurrCode,
			stal.wRecType,
			stal.wRollingAmt,
			stal.wRollingAmtHKD,
			tr.wAgentType
		FROM cteHKDRolling stal
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = stal.wAgentCodeIn
		INNER JOIN dbo.mAgent ma2
			ON ma.wUpLvlAgentCodeIn = ma2.wAgentCodeIn
		LEFT JOIN dbo.mLookUp mlu
			ON ma.wAccountType = mlu.wCode
				AND mlu.wType = 'AGENT_ACCT_TYPE'
				AND mlu.wActive = 'Y'
		LEFT JOIN #sAgentTypeRatioLst tr
			ON ma.wAgentCodeIn = tr.wAgentCodeIn
		ORDER BY ma.wAgentCode,
			ma.wAgentLevel,
			stal.wYearMth,
			stal.wShowType,
			stal.wRecType
	END
    ELSE
	BEGIN
		INSERT INTO #sRollingDetailsList 
		SELECT ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Old,
			ma.wCName,
			ma.wAgentLevel,
			ma2.wAgentCode AS wUpLvlAgentCode,
			ma2.wAgentCode_Old AS wUpLvlAgentCode_Old,
			ma.wAccountType,
			mlu.wTitle AS wAccountTypeStr,
			stal.wShowType,
			stal.wYearMth,
			stal.wCurrCode,
			stal.wRecType,
			stal.wRollingAmt,
			stal.wRollingAmtHKD,
			tr.wAgentType
		FROM #sRollingDetails stal
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = stal.wAgentCodeIn
		INNER JOIN dbo.mAgent ma2
			ON ma.wUpLvlAgentCodeIn = ma2.wAgentCodeIn
		LEFT JOIN dbo.mLookUp mlu
			ON ma.wAccountType = mlu.wCode
				AND mlu.wType = 'AGENT_ACCT_TYPE'
				AND mlu.wActive = 'Y'
		LEFT JOIN #sAgentTypeRatioLst tr
			ON ma.wAgentCodeIn = tr.wAgentCodeIn
		ORDER BY ma.wAgentCode,
			ma.wAgentLevel,
			stal.wYearMth,
			stal.wShowType,
			stal.wRecType
	END


	SELECT 
		wAgentCodeIn,
        wAgentCode,
        wAgentCode_Old,
        wCName,
        wAgentLevel,
        wUpLvlAgentCode,
        wUpLvlAgentCode_Old,
        wAccountType,
        wAccountTypeStr,
		wAgentType,
		wCurrCode,

		-- ShowType A, RecType I (A數本戶轉碼)
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 1 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecI_1,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 1 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecI_1,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 2 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecI_2,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 2 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecI_2,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 3 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecI_3,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 3 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecI_3,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 4 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecI_4,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 4 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecI_4,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 5 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecI_5,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 5 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecI_5,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 6 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecI_6,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 6 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecI_6,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 7 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecI_7,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'I' AND wSeq = 7 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecI_7,

		-- ShowType A, RecType D (A數本戶連下線轉碼)
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 1 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecD_1,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 1 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecD_1,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 2 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecD_2,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 2 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecD_2,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 3 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecD_3,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 3 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecD_3,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 4 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecD_4,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 4 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecD_4,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 5 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecD_5,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 5 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecD_5,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 6 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecD_6,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 6 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecD_6,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 7 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowA_RecD_7,
		SUM(CASE WHEN wShowType = 'A' AND wRecType = 'D' AND wSeq = 7 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowA_RecD_7,

		-- ShowType B, RecType I (B數本戶轉碼)
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 1 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecI_1,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 1 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecI_1,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 2 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecI_2,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 2 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecI_2,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 3 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecI_3,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 3 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecI_3,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 4 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecI_4,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 4 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecI_4,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 5 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecI_5,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 5 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecI_5,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 6 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecI_6,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 6 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecI_6,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 7 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecI_7,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'I' AND wSeq = 7 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecI_7,

		-- ShowType B, RecType D (B數本戶連下線轉碼)
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 1 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecD_1,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 1 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecD_1,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 2 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecD_2,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 2 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecD_2,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 3 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecD_3,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 3 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecD_3,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 4 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecD_4,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 4 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecD_4,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 5 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecD_5,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 5 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecD_5,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 6 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecD_6,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 6 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecD_6,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 7 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowB_RecD_7,
		SUM(CASE WHEN wShowType = 'B' AND wRecType = 'D' AND wSeq = 7 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowB_RecD_7,

		-- ShowType Y, RecType I (營運本戶轉碼)
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 1 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecI_1,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 1 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecI_1,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 2 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecI_2,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 2 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecI_2,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 3 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecI_3,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 3 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecI_3,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 4 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecI_4,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 4 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecI_4,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 5 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecI_5,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 5 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecI_5,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 6 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecI_6,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 6 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecI_6,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 7 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecI_7,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'I' AND wSeq = 7 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecI_7,

		-- ShowType Y, RecType D (營運本戶連下線轉碼)
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 1 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecD_1,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 1 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecD_1,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 2 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecD_2,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 2 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecD_2,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 3 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecD_3,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 3 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecD_3,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 4 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecD_4,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 4 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecD_4,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 5 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecD_5,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 5 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecD_5,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 6 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecD_6,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 6 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecD_6,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 7 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowY_RecD_7,
		SUM(CASE WHEN wShowType = 'Y' AND wRecType = 'D' AND wSeq = 7 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowY_RecD_7,


		-- ShowType F, RecType I (海外點本戶轉碼)
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 1 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecI_1,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 1 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecI_1,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 2 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecI_2,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 2 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecI_2,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 3 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecI_3,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 3 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecI_3,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 4 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecI_4,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 4 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecI_4,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 5 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecI_5,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 5 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecI_5,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 6 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecI_6,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 6 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecI_6,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 7 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecI_7,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'I' AND wSeq = 7 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecI_7,

		-- ShowType F, RecType D (海外點本戶連下線轉碼)
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 1 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecD_1,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 1 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecD_1,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 2 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecD_2,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 2 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecD_2,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 3 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecD_3,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 3 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecD_3,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 4 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecD_4,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 4 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecD_4,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 5 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecD_5,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 5 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecD_5,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 6 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecD_6,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 6 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecD_6,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 7 THEN ISNULL(wRollingAmt, 0) ELSE 0 END) AS wRollingAmt_ShowF_RecD_7,
		SUM(CASE WHEN wShowType = 'F' AND wRecType = 'D' AND wSeq = 7 THEN ISNULL(wRollingAmtHKD, 0) ELSE 0 END) AS wRollingAmtHKD_ShowF_RecD_7


	FROM #sRollingDetailsList
	INNER JOIN #sYearMthList syml
		ON syml.wYearMth = #sRollingDetailsList.wYearMth
	GROUP BY 
		wAgentCodeIn,
        wAgentCode,
        wAgentCode_Old,
        wCName,
        wAgentLevel,
        wUpLvlAgentCode,
        wUpLvlAgentCode_Old,
        wAccountType,
        wAccountTypeStr,
		wAgentType,
		wCurrCode

	----------------------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sRollingDetails') IS NOT NULL
		DROP TABLE #sRollingDetails

	IF OBJECT_ID('tempdb..#sShareHolderList') IS NOT NULL
		DROP TABLE #sShareHolderList

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

	IF OBJECT_ID('tempdb..#sAgentTypeRatioLst') IS NOT NULL
		DROP TABLE #sAgentTypeRatioLst

	IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
		DROP TABLE #sTmpGrpLevelList

	IF OBJECT_ID('tempdb..#sTmpUpLevelList') IS NOT NULL
		DROP TABLE #sTmpUpLevelList

	IF OBJECT_ID('tempdb..#sRollingDetailsList') IS NOT NULL
		DROP TABLE #sRollingDetailsList

	EXEC sp_xml_removedocument @sDocHandle
END



GO
