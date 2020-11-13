SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetAgentInHouseSummaryByCage]
(

	/*

		Finance App
		9.2 Get Agent In House Summary By Cage  戶口動態-貴賓廳
		EXEC [apiGet].[Finance_GetAgentInHouseSummaryByCage] '1000010180', '', '','202011'
		EXEC [apiGet].[Finance_GetAgentInHouseSummaryByCage] '10000000015857', '', '','202009'
		EXEC [apiGet].[Finance_GetAgentInHouseSummaryByCage] '1000010233', '', '','202008'
		EXEC [apiGet].[Finance_GetAgentInHouseSummaryByCage] '10000000015857', '', '','202008'
		
	*/
		
	@pAgentCodeIn			VARCHAR(14),
	@pCurrCode				VARCHAR(3),
	@pLocationGrp			VARCHAR(15),
	@pYearMth				VARCHAR(6)=''

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @RtnList TABLE (
		wCompNo				INT, 
		wCompCName			NVARCHAR(30), 
		wCageCodeIn			VARCHAR(14),
		wCageCName			NVARCHAR(30),
		wAgentCodeIn		VARCHAR(14),
		wRollingAmtHKD		NUMERIC(22, 4) DEFAULT 0,
		wRollingAmtAHKD		NUMERIC(22, 4) DEFAULT 0,
		wRollingAmtBHKD		NUMERIC(22, 4) DEFAULT 0
	);
	-- End ---------------------------------------

	 /* -- dhml -- */
	--SELECT *
	--FROM @RtnList;
	--RETURN;
	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	declare @sAgentCodeIn varchar(14)

	---- Check Agent Exists
	--if Not Exists (Select wAgentCodeIn from mAgentBal with (nolock) where wAgentCodeIn  = @pAgentCodeIn)
	--begin
	--	Select 'err', * from @RtnList
	--	return 
	--end 

	-- Get Current Date of Shift	   
	IF (ISNULL(@pYearMth, '') = '')
	BEGIN	
		EXEC spqGetCurrShiftYearMth @pYearMth OUTPUT; 
	END

	SET @sYearMth = @pYearMth


	SELECT @sAgentCodeIn = @pAgentCodeIn


	-------------------------------------------------------------------------------------------------------------------------------
    --匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	

	---------------------------------------------------------------------------------------------------------------------

	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('HKD', '', NULL, '')

	---------------------------------------------------------------------------------------------------------------------
	SELECT wAgentCodeIn,wLvlAgentCodeIn
	INTO #sAgentLst
	FROM Rollsmary.dbo.mAgentLevel
	WHERE wLvlAgentCodeIn = @sAgentCodeIn AND (
				wEffectYearMth <= @sYearMth
			AND (
				wExpireYearMth = ''
					OR wExpireYearMth >= @sYearMth
				)
			)


	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);							

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sYearMth + '01';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTranDtl AS
	(
		Select RowID,wTranNo, wCompNo, wCageCodeIn, wCurrCode, wRolling, wPeriodCodeIn, wrtd.wAgentCodeIn, wYear, wMonth 
		FROM Rollsmary.arch.vwRollTranDtl wrtd WITH (nolock) 
		INNER JOIN #sAgentLst mal ON wrtd.wAgentCodeIn = mal.wAgentCodeIn
		WHERE @sUseArchRollTran = 'Y' 
		UNION ALL
		Select RowID,wTranNo, wCompNo, wCageCodeIn, wCurrCode, wRolling, wPeriodCodeIn, ertd.wAgentCodeIn, wYear, wMonth 
		FROM Rollsmary.dbo.eRollTranDtl ertd WITH (nolock)
		INNER JOIN #sAgentLst mal ON ertd.wAgentCodeIn = mal.wAgentCodeIn
	),cteAllRollTran AS 
	(
	    Select RowID, wrt.wAgentCodeIn, wTranNo, wShowType 
		FROM Rollsmary.arch.vwRollTran wrt WITH (nolock) 
		INNER JOIN #sAgentLst mal ON wrt.wAgentCodeIn = mal.wAgentCodeIn
		WHERE @sUseArchRollTran = 'Y' 
		UNION ALL
		Select RowID, ert.wAgentCodeIn, wTranNo, wShowType 
		FROM Rollsmary.dbo.eRollTran ert WITH (nolock)
		INNER JOIN #sAgentLst mal ON ert.wAgentCodeIn = mal.wAgentCodeIn
	)
	SELECT
	   rd.wCompNo,
	   rd.wCageCodeIn,
	   rd.wCurrCode,
	   rd.wRolling,
	   rd.wPeriodCodeIn,
	   rd.wAgentCodeIn,
	   rt.wShowType
    INTO #sRollTranDtl
    FROM cteAllRollTranDtl AS rd WITH (NOLOCK)    
    INNER JOIN Rollsmary.dbo.mCompany mc ON mc.wCompNo = rd.wCompNo
	LEFT JOIN cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
   WHERE (rd.wYear + rd.wMonth = @sYearMth OR @sYearMth = '0')
		AND (   rd.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
		)
		AND (   mc.wLocationGrp = @pLocationGrp
			OR @pLocationGrp = ''
		);


   ;WITH cteRolling AS 
   ( 
		SELECT
		   rd.wCompNo,
		   rd.wCageCodeIn,
		   rd.wCurrCode,
		   SUM(ISNULL(rd.wRolling, 0)) AS wAmount,
		   SUM(CASE WHEN ISNULL(rd.wShowType,'') IN ('','BX','E') THEN ISNULL(rd.wRolling, 0) ELSE 0 END) AS wAmountA,  -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		   SUM(CASE WHEN ISNULL(rd.wShowType,'') IN ('B','BG','BE') THEN ISNULL(rd.wRolling, 0) ELSE 0 END) AS wAmountB -- 2018-05-28 OP#19300
		FROM #sRollTranDtl rd
		INNER JOIN #sAgentLst mal ON rd.wAgentCodeIn = mal.wAgentCodeIn
		GROUP BY rd.wCompNo,rd.wCageCodeIn,rd.wCurrCode
	)
	SELECT * INTO  #sRolling FROM cteRolling

	--SELECT * FROM #sRolling

	SELECT  comp.wCompNo, 
			comp.wCName AS wCompCName, 
			cage.wCageCodeIn,
			cage.wCName AS wCageCName,
			@sAgentCodeIn AS wAgentCodeIn,
			(SUM(ISNULL(rolling.wAmount, 0)* (1/curr.wFxRate)) ) AS wRollingAmtHKD,
			(SUM(ISNULL(rolling.wAmountA, 0)* (1/curr.wFxRate))) AS wRollingAmtAHKD,
			(SUM(ISNULL(rolling.wAmountB, 0)* (1/curr.wFxRate)))  AS wRollingAmtBHKD
		FROM Rollsmary.dbo.mCage AS cage (NOLOCK)
		LEFT JOIN mCompany comp WITH (NOLOCK) ON comp.wCompNo = cage.wCompNo
		LEFT JOIN #sRolling AS rolling ON rolling.wCompNo = comp.wCompNo AND rolling.wCageCodeIn = cage.wCageCodeIn
		LEFT JOIN #tmpCurrRate curr with (nolock) on rolling.wCurrCode = curr.wToCurrCode
		where comp.wStatus='A' and comp.wNotForRolling = 0 AND cage.wStatus = 'A'  AND ISNULL(rolling.wAmount, 0) <> 0 
		GROUP BY comp.wCompNo, comp.wCName, cage.wCageCodeIn, cage.wCName, comp.wSortSeq 
		ORDER BY comp.wSortSeq


	IF object_id('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst
	IF object_id('tempdb..#sRolling') IS NOT NULL
		DROP TABLE #sRolling
     IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
	     DROP TABLE #sRollTranDtl;
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	   DROP TABLE #tmpCurrRate;
END

SET ANSI_NULLS ON





GO
