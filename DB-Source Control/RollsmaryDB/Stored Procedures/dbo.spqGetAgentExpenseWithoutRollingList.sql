SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	有消費沒有轉碼的戶口報表
*/

CREATE PROCEDURE [dbo].[spqGetAgentExpenseWithoutRollingList]
(    
	/*
		exec spqGetAgentExpenseWithoutRollingList 'MACAU','mac01',0, '201302', ''
		exec spqGetAgentExpenseWithoutRollingList 'MACAU','mac01',0, '201303', ''
		exec spqGetAgentExpenseWithoutRollingList 'MACAU','mac01',0, '201304', ''
	*/
	@pLocation			AS varchar(50) = 'MACAU',
	@pLocationGrp		AS varchar(15) = 'mac01',
	@pCompNo			AS	int ,			-- 0 for all 
    @pYearMth			AS  varchar(6),
	@pLineGrp			AS	nvarchar(10)
)
AS
BEGIN

	SET NOCOUNT ON	
	Create table #sLineGrpLst
	(
		wLineGrp nvarchar(10)
	);
	Create table #sExcludeAgentLst
	(
		wAgentCodeIn varchar(14)
	);
	Declare @sInclude smallint
	--------------------------------------------------------------------------------------
	Insert into #sExcludeAgentLst
		SELECT wAgentCodeIn FROM mAgent 
		WHERE 
			(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992') or
			 wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
			)
		AND wType='AGENT'
	--------------------------------------------------------------------------------------
	--- Get LineGrp List
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO #sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth,'') Where wLineGrp != '';	
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @pLineGrp
	END
	--------------------------------------------------------------------------------------	
	;With TmpRolling as (
		SELECT rt.wAgentCodeIn, SUM(isnull(rd.wRolling,0)) as wRolling 
			FROM eRollTranDtl rd
				INNER JOIN eRollTran rt on rt.wTranNo = rd.wTranNo
				INNER JOIN mCompany mc on rd.wCompNo = mc.wCompNo
			WHERE rd.wYear+rd.wMonth = @pYearMth And (@pLocation =''  Or mc.wLocation = @pLocation)
					AND ISNULL(rt.wShowType,'') in ('','BX','E')
			GROUP BY rt.wAgentCodeIn Having sum(isnull(rd.wRolling,0)) <>0
	)
	,cteResult As(
		SELECT 
				m.wAgentCodeIn,
				m.wAgentCode, 
				m.wAgentCode_Display, 
				m.wCName, 
				ROUND(SUM(CASE WHEN mc.wDrinkGrp = 0 THEN e.wAmount ELSE 0 END),2) as wExpAmt,
				ROUND(SUM(CASE WHEN mc.wDrinkGrp = 1 THEN e.wAmount ELSE 0 END),2) as wNonExpAmt,
				m.wSort1,
				m.wSort2, 
				m.wSort3
		FROM eExpTran e		
			Left Join mSettlePeriod sp on sp.wPeriodCodeIn = e.wPeriodCodeIn
			LEFT JOIN TmpRolling rd ON rd.wAgentCodeIn = e.wAgentCodeIn
			LEFT JOIN mAgent m ON m.wAgentCodeIn = e.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			--Left Join #sLineGrpLst g on g.wLineGrp = m.wLineGrp
			Left Join #sExcludeAgentLst ea on ea.wAgentCodeIn = e.wAgentCodeIn
			LEFT JOIN mCompany mc on e.wCompNo = mc.wCompNo
		WHERE --dbo.fnGetPeriodCodeInYearMth(e.wPeriodCodeIn, 'N', 'N') = @pYearMth 
			sp.wYear+sp.wMonth = @pYearMth 
			AND (@pCompNo = 0 or e.wCompNo = @pCompNo)
			AND (e.wExpGroup != 'UO' Or (e.wExpGroup = 'UO' AND e.wExpType ='I'))
			AND (rd.wAgentCodeIn is null)
			And ((@sInclude=0 And g.wLineGrp is null) 
					Or (@sInclude=1 And g.wLineGrp is not null))
			AND ea.wAgentCodeIn is null
			And (@pLocation =''  Or mc.wLocation = @pLocation)
			And (@pLocationGrp =''  Or mc.wLocationGrp = @pLocationGrp)
		GROUP BY m.wAgentCodeIn,m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, rd.wRolling 
		HAVING ROUND(SUM(e.wAmount),2) <>0		
	)
	,cteBFTran AS(
		SELECT 
			--e.wCompNo,
			e.wAgentCodeIn,
			c.wDrinkGrp,
			wNonBFDrinkAmount = CASE WHEN c.wDrinkGrp = 1 THEN SUM(e.wInAmt - isnull(bfs.wSettleAmt,0)) ELSE  0 END,
			wBFDrinkAmount = CASE WHEN c.wDrinkGrp = 0 THEN SUM(e.wInAmt - isnull(bfs.wSettleAmt,0)) ELSE  0 END

		FROM mSettlePeriod s 
			INNER JOIN eBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
			INNER JOIN mCompany c on e.wCompNo=c.wCompNo
			INNER JOIN cteResult cr on cr.wAgentCodeIn = e.wAgentCodeIn
			LEFT JOIN
				(SELECT b.wBFRID, e.wAgentCodeIn as wAgentCodeIn, SUM(b.wAmount) as wSettleAmt 
					FROM eBFTranSettle b 
						INNER JOIN eBFTran e on e.RowID=b.wSettleRID
						INNER JOIN mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
						INNER JOIN cteResult cr on cr.wAgentCodeIn = e.wAgentCodeIn
					WHERE e.wItemGrp = 'DRINK' And e.wActionType!='' 
						AND s.wYear + s.wMonth <= @pYearMth
						-- Add this to filter all deduct which is create at current month monthend and instant settle,
						-- it is different from 食津累數表, it include the deduct of current month monthend and instant settle
						AND NOT (e.wActionType = 'ADJ' And s.wYear + s.wMonth =@pYearMth
									And (isnull(e.wSettleTranNo,'')<>''))
					Group by b.wBFRID, e.wAgentCodeIn) as bfs 
				on bfs.wBFRID=e.RowID And bfs.wAgentCodeIn=e.wAgentCodeIn
			Where wItemGrp = 'DRINK' And wActionType='' 
				And s.wYear + s.wMonth <= @pYearMth
				And (e.wExpirePeriod = '' Or e.wExpirePeriod >= @pYearMth)
				AND (@pCompNo = 0 or c.wCompNo = @pCompNo)
				And (@pLocation =''  Or c.wLocation = @pLocation)
				And (@pLocationGrp =''  Or c.wLocationGrp = @pLocationGrp)
			
			Group by --e.wCompNo			
					e.wAgentCodeIn,c.wDrinkGrp
		 
	),cteBFTranGrp AS(
		SELECT 
			wAgentCodeIn,
			SUM(wNonBFDrinkAmount)  as wNonBFDrinkAmount,
			SUM(wBFDrinkAmount)	 as wBFDrinkAmount
		FROM
			cteBFTran
		GROUP BY wAgentCodeIn

	)

	SELECT  cr.wAgentCode, cr.wAgentCode_Display, cr.wCName, 
			cr.wExpAmt, cr.wNonExpAmt,
			wBFDrinkAmount = ISNULL(cbt.wBFDrinkAmount,0),
			wNonBFDrinkAmount = ISNULL(cbt.wNonBFDrinkAmount,0)
	FROM
			cteResult cr
	LEFT JOIN 
			cteBFTranGrp cbt on cr.wAgentCodeIn = cbt.wAgentCodeIn
	ORDER BY 
		cr.wSort1,
		cr.wSort2, 
		cr.wSort3
	
/*
	/* EDMX use */
    DECLARE @sRtnLst TABLE
    (
    	wAgentCode			VARCHAR(18),
		wAgentCode_Display	NVARCHAR(40),
		wCName				NVARCHAR(30),
		wExpAmt				NUMERIC(18,4) DEFAULT 0, -- 消費
        wNonExpAmt			NUMERIC(18,4) DEFAULT 0, -- 消費(永利)
		wBFDrinkAmount		NUMERIC(18,4) DEFAULT 0, -- 食津累數
		wNonBFDrinkAmount	NUMERIC(18,4) DEFAULT 0 -- 食津累數(永利)
	);
	select * from @sRtnLst;
*/

	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL 
		DROP TABLE #sLineGrpLst
	IF OBJECT_ID('tempdb..#sExcludeAgentLst') IS NOT NULL
		DROP TABLE #sExcludeAgentLst

END



GO
