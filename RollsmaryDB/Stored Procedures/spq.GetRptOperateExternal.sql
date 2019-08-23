SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	私營報表
*/
CREATE PROCEDURE [spq].[GetRptOperateExternal]
(
	-- 私營日, 週報表
	-- Didn't consider SHR mode as SHR is not suppose to read operate data
	@pLineGrp		NVARCHAR(10),
    @pDateFrom		DATETIME2 = '1990-01-01',
    @pDateTo		DATETIME2 = NULL
)
AS
BEGIN
	
SET NOCOUNT ON;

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

	--CREATE TABLE #sPitTranList(
	--	PitTranRID		BIGINT,
	--	CompNo			INT,
	--	CageCodeIn		VARCHAR(14),
	--	CheckOutDT		DATETIME2,
	--	AgentCodeIn		VARCHAR(14),
	--	RollTranNo		VARCHAR(14),
	--	CurrCode		VARCHAR(3),
	--	OperateType		VARCHAR(5)
	--)
	
	 CREATE TABLE #sPitCapital (
		PitTranRID		BIGINT,
		CapitalRemark	NVARCHAR(1000)
	 )

	 --INSERT INTO #sPitTranList
	 --(
	 --    PitTranRID,
	 --    CompNo,
	 --    CageCodeIn,
	 --    CheckOutDT,
	 --    AgentCodeIn,
	 --    RollTranNo,
	 --    CurrCode,
		-- OperateType
	 --)
	 --SELECT
		--pt.RowID AS PitTranRID,
		--pt.CompNo,
		--pt.CageCodeIn,
		--pt.CheckOutDT,
		--pt.AgentCodeIn,
		--pt.RollTranNo,
		--pt.CurrCode,
		--pt.OperateType
	 --FROM SUNERP.dbo.PitTran pt WITH (NOLOCK) 
	 --WHERE
	 --pt.OperateType = 'EXOP'
	 
	 CREATE TABLE #sOperateExternalList(
		RowID				BIGINT,
		PitTranRID			BIGINT,
       	wAgentCodeIn		VARCHAR(14),
        CurrCode			VARCHAR(3),
		wCurrCName			NVARCHAR(20),
		wAgentCode_Display	NVARCHAR(20),
		wAgentCName				 NVARCHAR(50),
        wCompCName				NVARCHAR(30),
		wCustWinLoss			NUMERIC(22,4),
		wRolling				NUMERIC(22,4),
        wRollingKey				NUMERIC(22,4),
        CapitalRemark			NVARCHAR(1000),
        wSumCustWinLoss			NUMERIC(22,4)
		
	 )

	


	;WITH  cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wCustWinLoss, wShowType, wRolling, wRollingKey, wCompNo, wOutDateTime 
		from arch.vwRollTran vwrt WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		AND
		@pDateFrom <= vwrt.wOutDateTime AND ISNULL(vwrt.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
		AND 
		ISNULL(vwrt.wShowType,'') IN ('','BX', 'E')
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCurrCode, wCustWinLoss, wShowType, wRolling, wRollingKey, wCompNo, wOutDateTime 
		from dbo.eRollTran ert WITH (nolock)
		WHERE
		@pDateFrom <= ert.wOutDateTime AND ISNULL(ert.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo
		AND 
		ISNULL(ert.wShowType,'') IN ('','BX', 'E') 
		-- INNER JOIN #sPitTranList sptl ON sptl.RollTranNo = ert.wTranNo
	), 
	--cteAllCustWinLossTran AS (
	--	SELECT RowID, wRollTranNo, wOperateType, wCapitalRemark FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wRollTranNo, wOperateType, wCapitalRemark FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	--),
	ctePitTran AS (
		
	 SELECT
		pt.RowID AS PitTranRID,
		pt.CompNo,
		pt.CageCodeIn,
		pt.CheckOutDT,
		pt.AgentCodeIn,
		pt.RollTranNo,
		pt.CurrCode,
		pt.OperateType
	 FROM SUNERP.dbo.PitTran pt WITH (NOLOCK)
	 INNER JOIN cteAllRollTran cart ON cart.wTranNo = pt.RollTranNo 
	 WHERE
	 pt.OperateType = 'EXOP'
	 AND
	 pt.RecStatus <> 'D'	
	),
	 --cteEXOPTranNo AS (
  --  	SELECT 
		--RollTranNo AS wRollTranNo,
		--PitTranRID AS RowID 
		--FROM ctePitTran cpt 
		--GROUP BY cpt.RollTranNo, cpt.PitTranRID
  --  ),
	 cteOtherLineGrp AS (
    	SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wLineGrp != '' AND wExpireYearMth = ''
    ),  cteTotalWinLoss AS (
    	SELECT 
        	rt.wAgentCodeIn, rt.wCurrCode, wSumCustWinLoss = SUM(ISNULL(rt.wCustWinLoss, 0) / 10000.0) 
        FROM 
        	cteAllRollTran rt WITH (NOLOCK)
        INNER JOIN 
        	ctePitTran cpt ON rt.wTranNo = cpt.RollTranNo 
		WHERE ISNULL(rt.wShowType,'') IN ('','BX', 'E')
        GROUP BY
        	rt.wAgentCodeIn, rt.wCurrCode
    )

	INSERT INTO #sOperateExternalList (
		RowID,
		PitTranRID,
       	wAgentCodeIn,
        CurrCode,
		wCurrCName,
		wAgentCode_Display,
		wAgentCName,
        wCompCName,
		wCustWinLoss,
		wRolling,
        wRollingKey,
        CapitalRemark,
        wSumCustWinLoss	
	)
   	SELECT
    	RowID = ROW_NUMBER() OVER(ORDER BY a.wAgentCode_Display),
		cpt.PitTranRID,
       	rt.wAgentCodeIn,
        cpt.CurrCode,
		wCurrCName = cur.wCName,
		a.wAgentCode_Display, 
		wAgentCName = a.wCName,
        wCompCName = c.wCName,
		wCustWinLoss = ISNULL(rt.wCustWinLoss / 10000.0, 0),
		wRolling = ISNULL(rt.wRolling / 10000.0, 0),
        wRollingKey = (rt.wRollingKey / 10000.0),
        N'' AS CapitalRemark,
        grpWinLoss.wSumCustWinLoss
		--INTO 
		--#sOperateExternalList 
	FROM
		cteAllRollTran rt WITH (NOLOCK)
    --INNER JOIN
    --	cteEXOPTranNo fil ON fil.wRollTranNo = rt.wTranNo
	INNER JOIN	ctePitTran cpt ON cpt.RollTranNo = rt.wTranNo
	INNER JOIN
    	mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn
    INNER JOIN
    	mCompany c ON rt.wCompNo = c.wCompNo
    LEFT JOIN
    	cteTotalWinLoss grpWinLoss ON grpWinLoss.wAgentCodeIn = rt.wAgentCodeIn AND grpWinLoss.wCurrCode = rt.wCurrCode
    --LEFT JOIN
    --	cteAllCustWinLossTran cwt WITH (NOLOCK) ON cwt.RowID = fil.RowID
    LEFT JOIN
    	mCurrency cur ON rt.wCurrCode = cur.wCurrCode
    LEFT JOIN
    	cteOtherLineGrp lg ON a.wLineGrp = lg.wLineGrp
	WHERE
	-- @pDateFrom <= ert.wOutDateTime AND ISNULL(ert.wOutDateTime, DATEADD(YEAR, 10, GETDATE())) <= @pDateTo AND -- moved to cte
    	lg.wLineGrp IS NULL
    -- 2014-08-08 16:17:00 Vivi來電郵, 名稱有貴賓會的戶口不顯示
    AND
    	wAgentCode_Display NOT LIKE '%貴賓會%'
	--AND 
	--	ISNULL(rt.wShowType,'') IN ('','BX', 'E')  	 -- moved to cte
	AND (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
    ORDER BY
    	a.wAgentCode_Display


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
		SET soel.CapitalRemark = sptc.CapitalRemark
		FROM  #sOperateExternalList soel
		INNER JOIN #sPitCapital sptc ON sptc.PitTranRID = soel.PitTranRID
	 ----------------------------

	 SELECT 
		RowID,
		wAgentCodeIn,
		CurrCode,
		wCurrCName,
		wAgentCode_Display,
		wAgentCName,
		wCompCName,
		wCustWinLoss,
		wRolling,
		wRollingKey,
		CapitalRemark,
		wSumCustWinLoss	
	FROM #sOperateExternalList
		




	--IF OBJECT_ID('tempdb..#sPitTranList') IS NOT NULL 
	--	DROP TABLE #sPitTranList
	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
		DROP TABLE #sPitCapital
	IF OBJECT_ID('tempdb..#sOperateExternalList') IS NOT NULL 
		DROP TABLE #sOperateExternalList

END



GO
