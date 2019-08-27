SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptOperateExternal_V2]
/*
	Description:
	************
	This SP is a second version of spq.GetRptOperateExternal with new result sets (for MARY)

	Remarks: 
	********
	wFollowGrp  跟進組別(經理) (using mTeam wName AS wFollowGrp)
	
	Example Execution:
	******************
	exec [spq].[GetRptOperateExternal_V2] '', '2018-01-01', NULL
	*/
    @pLineGrp		NVARCHAR(10),
    @pDateFrom		DATETIME2 = '1990-01-01',
    @pDateTo		DATETIME2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
	
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		PitTranRID			BIGINT,
		wAgentCodeIn		VARCHAR(14), 
		wCurrCode			VARCHAR(3), -- added on 23/07/2019
		wCurrCName			NVARCHAR(20), -- added on 23/07/2019
		wCompCName			NVARCHAR(30),
		wAgentCode_Display	NVARCHAR(20),
		wAgentCName			NVARCHAR(50),
		wAcctType			VARCHAR(30),
		wAuthCName			NVARCHAR(50), 
		wCustName			NVARCHAR(500), -- PitTranCust
		wCheckInDT			DATETIME2(7),
		wCheckOutDT			DATETIME2(7),
		wCapitalRemark			NVARCHAR(1000),
		wCustWinLoss			NUMERIC(22,4),
		wRolling				NUMERIC(22,4),
		-- wRollingKey				NUMERIC(22,4),
		wUpLvlAgentCode_Display	NVARCHAR(20), -- 上線戶口
		wFollowStaff			NVARCHAR(100), 
		wFollowGrp 			NVARCHAR(50)

	);
	*/
	SELECT @pDateFrom = ISNULL(@pDateFrom, '1990-01-01'), @pDateTo = ISNULL(@pDateTo, GETDATE());

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDateFrom)

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pDateFrom;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
									@pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	CREATE TABLE #sAllRollTran (
		RowID		BIGINT,
		wAgentCodeIn	VARCHAR(14),
		wTranNo			VARCHAR(14),
		wCurrCode		VARCHAR(3),
		wCustWinLoss	NUMERIC(22,4),
		wShowType		VARCHAR(3),
		wRolling		NUMERIC(22,4),
		-- wRollingKey		NUMERIC(22,4),
		wCompNo			INT,
		wOutDateTime	DATETIME2(7)
	)

	CREATE TABLE #sPitTran (
		PitTranRID			BIGINT,
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		RollTranNo			VARCHAR(14),
		AgentType			VARCHAR(15),
		CurrCode			VARCHAR(3),
		OperateType			VARCHAR(5)
	)

	CREATE TABLE #sPitCapital (
		PitTranRID		BIGINT,
		CapitalRemark	NVARCHAR(1000)
	)
	
	CREATE TABLE #sPitCustTmpList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName			NVARCHAR(50),
		CustNickName		NVARCHAR(50),
		CustName_Display	NVARCHAR(110)
	)
	
	CREATE TABLE #sPitCustList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		CustName_Display	NVARCHAR(500)
	)

	CREATE TABLE #sOperateExternalList(
		RowID					BIGINT, 
		PitTranRID				BIGINT,
		wAgentCodeIn			VARCHAR(14),
		wCurrCode			VARCHAR(3), -- added on 23/07/2019
		wCurrCName			NVARCHAR(20), -- added on 23/07/2019
		wCompCName				NVARCHAR(30),
		wAgentCode_Display		NVARCHAR(20),
		wAgentCName				NVARCHAR(50),
		wAcctType				VARCHAR(30),
		wAuthCName				NVARCHAR(50), 
		wCustName				NVARCHAR(500), -- PitTranCust , like CustomerName in [GetPitTranShiftCutList]
		wCheckInDT				DATETIME2(7),
		wCheckOutDT				DATETIME2(7),
		wCapitalRemark			NVARCHAR(1000),
		wCustWinLoss			NUMERIC(22,4),
		wRolling				NUMERIC(22,4),
		-- wRollingKey				NUMERIC(22,4),
		wUpLvlAgentCode_Display	NVARCHAR(20), -- 上線戶口
		wFollowStaff			NVARCHAR(100), 
		wFollowGrp 				NVARCHAR(50)
		)

	CREATE TABLE #sFollowUsrInfo (
		OperateExternalRID BIGINT,
		wName	NVARCHAR(40)
	)

	-- step 1: 
	INSERT	INTO #sAllRollTran
	(
		RowID,
		wAgentCodeIn,
		wTranNo,
		wCurrCode,
		wCustWinLoss,
		wShowType,
		wRolling,
		-- wRollingKey,
		wCompNo,
		wOutDateTime
	)
	SELECT 
	RowID,
	wAgentCodeIn,
	wTranNo,
	wCurrCode,
	wCustWinLoss,
	wShowType,
	wRolling,
	-- wRollingKey,
	wCompNo,
	wOutDateTime 
	FROM arch.vwRollTran vwrt WITH (nolock) WHERE @sUseArchRollTran = 'Y'
	AND
	@pDateFrom <= vwrt.wOutDateTime AND ISNULL(vwrt.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
	AND 
	ISNULL(vwrt.wShowType,'') IN ('','BX', 'E')
	UNION ALL
	Select 
	RowID,
	wAgentCodeIn,
	wTranNo,
	wCurrCode,
	wCustWinLoss,
	wShowType,
	wRolling,
	-- wRollingKey,
	wCompNo,
	wOutDateTime 
	FROM dbo.eRollTran ert WITH (nolock)
	WHERE
	@pDateFrom <= ert.wOutDateTime AND ISNULL(ert.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
	AND 
	ISNULL(ert.wShowType,'') IN ('','BX', 'E') 

	-- step 2: insert #sPitTran
	INSERT INTO #sPitTran
	(
		PitTranRID,
		CompNo,
		CageCodeIn,
		CheckInDT,
		CheckOutDT,
		AgentCodeIn,
		RollTranNo,
		AgentType, 
		CurrCode,
		OperateType
	)
	SELECT
		pt.RowID AS PitTranRID,
		pt.CompNo,
		pt.CageCodeIn,
		pt.CheckInDT,
		pt.CheckOutDT,
		pt.AgentCodeIn,
		pt.RollTranNo,
		pt.AgentType,
		pt.CurrCode,
		pt.OperateType
		FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
		INNER JOIN #sAllRollTran sart ON sart.wTranNo = pt.RollTranNo 
		WHERE
		pt.OperateType = 'EXOP'
		AND
		pt.RecStatus <> 'D'	

	-- 3. custName lists: #sPitCustTmpList,  #sPitCustList
	INSERT INTO #sPitCustTmpList
	(
		PitTranRID,
		CustType,
		ReferRID,
		CustName,
		CustNickName,
		CustName_Display
	)
	SELECT 
		ptc.PitTranRID,
		ptc.CustType,
		ptc.ReferRID,
		ptc.CustName,
		ptc.NickName AS CustNickName,
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN	' (' + ptc.NickName + ')'	ELSE ''	END AS CustName_Display
	FROM SUNERP.dbo.PitTranCust ptc
	INNER JOIN #sPitTran sptl
	ON sptl.PitTranRID = ptc.PitTranRID


	-- 拎戶主, 幕老, 伙記名
	UPDATE spctl
	SET spctl.CustName = ma.wCName,
		spctl.CustNickName = ma.wNickName,
		CustName_Display = ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType IN ( 'OWNER', 'BOSS', 'AUTH' );

	-- 電投
	UPDATE spctl
	SET spctl.CustName = mc.wTelbCustomerID,
		spctl.CustNickName = mc.wCustCName,
		CustName_Display = mc.wTelbCustomerID + CASE WHEN mc.wCustCName <> '' THEN ' (' + mc.wCustCName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON mc.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType = 'TELBCUST'


	-- 拎實名客人
	UPDATE spctl
	SET spctl.CustName = c.CustName,
		spctl.CustNickName = c.NickName,
		CustName_Display = c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')'	ELSE ''	END
	FROM #sPitCustTmpList spctl
	INNER JOIN SUNERP.dbo.Customer c
		ON spctl.ReferRID = c.RowID
	WHERE 
		spctl.CustType = 'CUST';

	;WITH ctePitCustList AS(
		SELECT 
		DISTINCT
			spctl.PitTranRID,
			spctl.CustType,
			STRING_AGG( spctl.CustName_Display ,N'、') AS CustName_Display
		FROM #sPitCustTmpList spctl
		GROUP BY spctl.PitTranRID, spctl.CustType
	 )
	 INSERT INTO #sPitCustList
	(
		PitTranRID,
		CustType,
		CustName_Display
	)
	SELECT 
	cpcl.PitTranRID,
	cpcl.CustType,
	cpcl.CustName_Display
	FROM ctePitCustList cpcl
	-- INNER JOIN #sPitCustTmpList ON 
	INNER JOIN #sPitTran sptl ON cpcl.PitTranRID = sptl.PitTranRID
	AND ((sptl.AgentType = 'AGENT' AND cpcl.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
			OR sptl.AgentType = 'GAMBLERS' AND cpcl.CustType IN ('OWNER', 'BOSS', 'TELBCUST')) 


	-- 4. cteOtherLineGrp, #sOperateExternalList

	;WITH  cteOtherLineGrp AS (
    	SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wLineGrp != '' AND wExpireYearMth = ''
    )
	INSERT INTO #sOperateExternalList
	(
	    RowID,
	    PitTranRID,
	    wAgentCodeIn,
	    wCurrCode,
	    wCurrCName,
	    wCompCName,
	    wAgentCode_Display,
	    wAgentCName,
	    wAcctType,
	    wAuthCName,
	    wCustName,
	    wCheckInDT,
	    wCheckOutDT,
	    wCapitalRemark,
	    wCustWinLoss,
	    wRolling,
	    -- wRollingKey,
	    wUpLvlAgentCode_Display,
	    wFollowStaff,
	    wFollowGrp
	)
	SELECT
    	RowID = ROW_NUMBER() OVER(ORDER BY a.wAgentCode_Display),
		cpt.PitTranRID,
       	cpt.AgentCodeIn,
        rt.wCurrCode AS wCurrCode,
		wCurrCName = cur.wCName,
		wCompCName = c.wCName,
		a.wAgentCode_Display, 
		wAgentCName = a.wCName,
		wAcctType = a.wAcctType,
		wAuthCName = ISNULL(spcl.CustName_Display, N''),
		wCustName = ISNULL(spclc.CustName_Display, N''),
		wCheckInDT = cpt.CheckInDT,
		wCheckOutDT = cpt.CheckOutDT,
		N'' AS wCapitalRemark,
		wCustWinLoss = ISNULL(rt.wCustWinLoss / 10000.0, 0),
		wRolling = ISNULL(rt.wRolling / 10000.0, 0),
        -- wRollingKey = (rt.wRollingKey / 10000.0),
		b.wAgentCode_Display,
		ISNULL(mu.wCName, N'') AS wFollowStaff,
		N'' AS wFollowGrp
	FROM
		#sAllRollTran rt WITH (NOLOCK)
    --INNER JOIN
    --	cteEXOPTranNo fil ON fil.wRollTranNo = rt.wTranNo
	INNER JOIN	#sPitTran cpt ON cpt.RollTranNo = rt.wTranNo
	INNER JOIN
    	mAgent a WITH (NOLOCK) ON cpt.AgentCodeIn = a.wAgentCodeIn
	INNER JOIN
    	mAgent b WITH (NOLOCK) ON a.wUpLvlAgentCodeIn = b.wAgentCodeIn -- for wUpLvlAgentCode_Display
	LEFT JOIN #sPitCustList spcl
		ON spcl.PitTranRID = cpt.PitTranRID
		AND spcl.CustType IN ('OWNER', 'BOSS', 'AUTH')
	LEFT JOIN #sPitCustList spclc
		ON cpt.PitTranRID = spclc.PitTranRID
		AND ((cpt.AgentType = 'AGENT' AND spclc.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
			OR cpt.AgentType = 'GAMBLERS' AND spclc.CustType IN ('OWNER', 'BOSS', 'TELBCUST')) 
	INNER JOIN
		mAgentExt ax ON a.wAgentCodeIn = ax.wAgentCodeIn
    INNER JOIN
    	mCompany c ON rt.wCompNo = c.wCompNo
    LEFT JOIN
    	mCurrency cur ON rt.wCurrCode = cur.wCurrCode
	LEFT JOIN
		dbo.mUsr mu ON mu.wUsrId = ax.wFollowByUsrID
    LEFT JOIN
    	cteOtherLineGrp lg ON a.wLineGrp = lg.wLineGrp
	WHERE
	-- @pDateFrom <= ert.wOutDateTime AND ISNULL(ert.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo AND -- moved to cte
    	lg.wLineGrp IS NULL
    -- 2014-08-08 16:17:00 Vivi來電郵, 名稱有貴賓會的戶口不顯示
    AND
    	a.wAgentCode_Display NOT LIKE '%貴賓會%'
	--AND 
	--	ISNULL(rt.wShowType,'') IN ('','BX', 'E')  	 -- moved to cte
	AND (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
    ORDER BY
    	a.wAgentCode_Display


	-- captial remark
	------------------------

		;WITH cteCapitalRemark AS (		
			SELECT
				ptc.PitTranRID,
				ptc.Amt,
				CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '')  AS AmtDisplay
			FROM SUNERP.dbo.PitTranCapital ptc
			INNER JOIN #sOperateExternalList soel
				ON soel.PitTranRID = ptc.PitTranRID
			LEFT JOIN SUNERP.dbo.LookUpItem lui
				ON lui.RecCode = ptc.AmtType
				AND lui.RecType = 'PIT_CAPITAL_TYPE'
			WHERE 
				ptc.RecStatus = 'A'
				AND ptc.RecType = 'CAPITAL'
		)			
		INSERT INTO #sPitCapital
		(
			PitTranRID,
			CapitalRemark
		)
		SELECT 
			clr.PitTranRID,
			STRING_AGG(clr.Amt, ' + ' ) AS CapitalRemark
		FROM cteCapitalRemark clr
		GROUP BY clr.PitTranRID


		UPDATE soel
		SET soel.wCapitalRemark = sptc.CapitalRemark
		FROM  #sOperateExternalList soel
		INNER JOIN #sPitCapital sptc ON sptc.PitTranRID = soel.PitTranRID
	 ----------------------------


	 -- update wFollowGrp names to #sOperateExternalList
	INSERT INTO #sFollowUsrInfo
	(
		OperateExternalRID,
		wName
	)
	SELECT 
		otl.RowID AS OperateExternalRID,
		mt.wName -- NVARCHAR(40)
	FROM #sOperateExternalList otl
	INNER JOIN
	mAgentExt ax ON otl.wAgentCodeIn = ax.wAgentCodeIn
	INNER JOIN
			dbo.mUsr mu ON mu.wUsrId = ax.wFollowByUsrID
	INNER JOIN
			dbo.mDepartment md ON md.wCode = mu.wDept AND md.wUserLineGrp = mu.wLineGrp
	INNER JOIN
			dbo.mAgentFollow af ON af.wAgentCodeIn = otl.wAgentCodeIn AND af.wDeptRid = md.RowID
	INNER JOIN
			dbo.mTeam mt ON af.wTeamRid = mt.RowID
	WHERE
	md.wActive = 'A'
	AND mt.wStatus = 'A'


	UPDATE otl
	SET otl.wFollowGrp = sfui.wName
	FROM #sOperateExternalList otl
	INNER JOIN #sFollowUsrInfo sfui ON otl.RowID = sfui.OperateExternalRID


	 -- final result set
	 SELECT
	 RowID,
     PitTranRID,
     wAgentCodeIn,
     wCurrCode,
     wCurrCName,
     wCompCName,
     wAgentCode_Display,
     wAgentCName,
     wAcctType,
     wAuthCName,
     wCustName,
     wCheckInDT,
     wCheckOutDT,
     wCapitalRemark,
     wCustWinLoss,
     wRolling,
     -- wRollingKey,
     wUpLvlAgentCode_Display,
     wFollowStaff,
     wFollowGrp 
	 FROM #sOperateExternalList

	 --SELECT RowID,
  --          PitTranRID,
  --          wAgentCodeIn,
  --          wCurrCode,
  --          wCurrCName,
  --          wCompCName,
  --          wAgentCode_Display,
  --          wAgentCName,
  --          wAcctType,
  --          wAuthCName,
  --          wCustName,
  --          wCheckInDT,
  --          wCheckOutDT,
  --          wCapitalRemark,
  --          wCustWinLoss,
  --          wRolling,
  --          wUpLvlAgentCode_Display,
  --          wFollowStaff,
  --          wFollowGrp
		--	FROM @sResult

		--	RETURN;

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL 
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL 
		DROP TABLE #sPitTran
	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital
	IF OBJECT_ID('tempdb..#sPitCustTmpList') IS NOT NULL 
		DROP TABLE #sPitCustTmpList
	IF OBJECT_ID('tempdb..#sPitCustList') IS NOT NULL 
		DROP TABLE #sPitCustList
	IF OBJECT_ID('tempdb..#sOperateExternalList') IS NOT NULL 
		DROP TABLE #sOperateExternalList
	IF OBJECT_ID('tempdb..#sFollowUsrInfo') IS NOT NULL 
		DROP TABLE #sFollowUsrInfo
END

GO
