SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****** Script for SelectTopNRows command from SSMS  ******/
CREATE PROCEDURE  [apiGet].[UO_GetAgentBFSummary]
(	
	/*
	Uo Apps 2015, 
	1.8  Get Agent B/F Point Detail Summary  累計積分狀況明細 
	1.9  Get Agent B/F Expense Detail Summary 欠前消費明細 
	*/

	-- exec  [apiGet].[UO_GetAgentBFSummary] '1000010180', 'DRINK', '', 0, 'N', '201405',''
	-- exec  [apiGet].[UO_GetAgentBFSummary] '1000010180', 'DRINK', '', 1, 'N'
	-- exec  [apiGet].[UO_GetAgentBFSummary] '1000010180', 'BFEXP', '', 0, '', '201405'
	
	@pAgentCodeIn		VARCHAR(14),
	@pItemType			VARCHAR(10),	
	@pCurrCode			VARCHAR(3),
	@pDrinkGrp			INT = 0, -- [0: Common, 1: Wynn]
	@pExpireType		VARCHAR(1),		--C=Current Month, N=Not in Current Month Expiry
	@pYearMth			VARCHAR(6)='',
	@pExpType			VARCHAR(10)='' -- BFCardExp:卡消費,BFExp:消費  --把欠前消費拆開前累欠費和前累卡欠費顯示 API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示 20180223
)
AS
BEGIN
	SET NOCOUNT ON

	----FOR DBML
	--DECLARE @sRtnLst AS TABLE (
	--	wAgentCodeIn   VARCHAR(14), -- 戶口
	--	wCompNo_TT     VARCHAR(50), -- wCompNo translate type
	--	wCompNo        INT,
	--	wCompCName     NVARCHAR(30),
	--	wCageCodeIn_TT VARCHAR(50), -- wCageCodeIn translate type
	--	wCageCodeIn    VARCHAR(14),
	--	wCageCName     NVARCHAR(30),
	--	wCurrCode_TT   VARCHAR(50), -- wCurrCode translate type
	--	wCurrCode      VARCHAR(3),  -- 貨幣
	--	wYearMth       VARCHAR(6),
	--	wBal           NUMERIC(18, 4),
	--	wExpirePeriod  VARCHAR(6),
	--	wItemType      VARCHAR(10),
	--	wDrinkGrp      INT,
	--	wExpireType    VARCHAR(1),
	--	wExpType		VARCHAR(10) -- 返回wExpType 20180313
	--);
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;

	CREATE TABLE #sRtnLst (
		wAgentCodeIn   VARCHAR(14), -- 戶口
		wCompNo_TT     VARCHAR(50), -- wCompNo translate type
		wCompNo        INT,
		wCompCName     NVARCHAR(30),
		wCageCodeIn_TT VARCHAR(50), -- wCageCodeIn translate type
		wCageCodeIn    VARCHAR(14),
		wCageCName     NVARCHAR(30),
		wYearMth       VARCHAR(6),
		wCurrCode_TT   VARCHAR(50), -- wCurrCode translate type		
		wCurrCode      VARCHAR(3),  -- 貨幣		
		wBal           NUMERIC(18, 4),
		wExpirePeriod  VARCHAR(6),
		wItemType      VARCHAR(10),
		wDrinkGrp      INT,
		wExpireType    VARCHAR(1),
		wExpType		VARCHAR(10) -- 返回wExpType 20180313
	);
	Declare @sYearMth varchar(6);
	DECLARE @sExpType VARCHAR(2);

	-- Get Current Date of Shift
	if isnull(@pYearMth,'') =''	
		SET @sYearMth = CONVERT(varchar(6), getdate(),112)
	ELSE
		SET @sYearMth = @pYearMth

	SET @sExpType = CASE WHEN @pExpType = 'BFCardExp' THEN 'UO'  ELSE '' END

	----######Testing purpose
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201405';
	--END			

	-- 本月到期積分/未到期積分
	IF (@pItemType ='DRINK')
	begin
		;WITH cteSettle AS (
			SELECT 
				e.RowID,
				SUM(r.wAmount) AS wSettleAmt
			FROM 
				dbo.eBFTranSettle r WITH (NOLOCK)
			INNER JOIN 
				dbo.eBFTran e WITH (NOLOCK) ON e.RowID =r.wBFRID
			INNER JOIN 
				dbo.eBFTran s WITH (NOLOCK) ON s.RowID =r.wSettleRID
			INNER JOIN
				dbo.mSettlePeriod m WITH (NOLOCK) ON m.wPeriodCodeIn =s.wPeriodCodeIn
			WHERE
				m.wYear+m.wMonth <=@sYearMth
				AND e.wAgentCodeIn=@pAgentCodeIn 
				AND e.wItemGrp =@pItemType
			GROUP BY
				e.RowID
		)
	   INSERT INTO #sRtnLst (wAgentCodeIn, wCompNo, wCompCName , wCageCodeIn, wCageCName, wYearMth, wCurrCode , wBal , wExpirePeriod, wItemType, wDrinkGrp, wExpireType)
		  SELECT 
				e.wAgentCodeIn 
				,e.wCompNo
				,MAX(c.wCName)
				,e.wCageCodeIn
				,MAX(mc.wCName)
				,p.wYear+ p.wMonth AS wYearMth
				,e.wCurrCode       
				,SUM(e.wInAmt- ISNULL(s.wSettleAmt, 0)) 
				,wExpirePeriod
				,@pItemType
				,@pDrinkGrp			
				,@pExpireType
		  FROM eBFTran e WITH (NOLOCK)
		  INNER JOIN 
				mSettlePeriod p WITH (NOLOCK) ON p.wPeriodCodeIn =e.wPeriodCodeIn 
		  INNER JOIN 
				mCompany c WITH (NOLOCK) ON c.wCompNo=e.wCompNo
		  INNER JOIN
				dbo.mCage AS mc (NOLOCK) ON mc.wCageCodeIn = e.wCageCodeIn
		  LEFT JOIN 
				cteSettle s ON s.RowID=e.RowID
		  WHERE 
				wAgentCodeIn =@pAgentCodeIn
				AND p.wYear+p.wMonth <=@sYearMth
				AND wItemGrp=@pItemType 
				--and wOutAmt=0 and e.wStatus='O'
				AND ISNULL(wExpirePeriod,'') <>''
				AND e.wInAmt <>0 
				AND e.wOutAmt = 0
				AND (e.wCurrCode =@pCurrCode OR @pCurrCode='')
				AND (
					  (wExpirePeriod= @sYearMth AND @pExpireType ='C') OR 
					  (wExpirePeriod> @sYearMth AND @pExpireType ='N')
					)
				AND c.wDrinkGrp =@pDrinkGrp
		  GROUP BY 
				wAgentCodeIn, e.wCompNo, e.wCageCodeIn, p.wYear, p.wMonth , e.wCurrCode, e.wExpirePeriod 
		  HAVING 
				SUM(e.wInAmt- ISNULL(s.wSettleAmt, 0))<>0
		  
	END
	 -- 欠前消費
	ELSE IF (@pItemType ='BFEXP')
	BEGIN
		;WITH cteSettle AS (
			SELECT 
				e.RowID,
				SUM(r.wAmount) AS wSettleAmt
			FROM 
				dbo.eBFTranSettle r WITH (NOLOCK)
			INNER JOIN 
				dbo.eBFTran e WITH (NOLOCK) ON e.RowID =r.wBFRID
			INNER JOIN 
				dbo.eBFTran s WITH (NOLOCK) ON s.RowID =r.wSettleRID
			INNER JOIN
				dbo.mSettlePeriod m WITH (NOLOCK) ON m.wPeriodCodeIn =s.wPeriodCodeIn
			WHERE
				m.wYear+m.wMonth <=@sYearMth
				AND e.wAgentCodeIn=@pAgentCodeIn 
				AND e.wItemGrp =@pItemType
				AND ((@pExpType = 'BFCardExp' AND ISNULL(e.wExpGroup,'') = @sExpType) OR (@pExpType = 'BFExp' AND ISNULL(e.wExpGroup,'') <> 'UO') OR ISNULL(@pExpType,'') = '')
			GROUP BY
				e.RowID
		)
		INSERT INTO #sRtnLst (wAgentCodeIn, wCompNo, wCompCName, wCageCodeIn, wCageCName, wYearMth, wCurrCode , wBal, wItemType, wDrinkGrp, wExpireType,wExpType)
			SELECT e.wAgentCodeIn 
				  ,e.wCompNo
				  ,MAX(c.wCName)
				  ,e.wCageCodeIn
				  ,MAX(mc.wCName)
				  ,p.wYear+ p.wMonth
				  ,e.wCurrCode       
				  --,sum(wInAmt-wTotSetAmt)
				  ,SUM(e.wInAmt- ISNULL(s.wSettleAmt, 0)) 
				  ,@pItemType
				  ,@pDrinkGrp			
				  ,@pExpireType		
				  ,(CASE WHEN ISNULL(e.wExpGroup,'') = 'UO' THEN 'BFCardExp' ELSE  'BFExp' END)	 AS wExpType  -- 返回wExpType 20180313
			FROM 
				eBFTran e WITH (NOLOCK)
			INNER JOIN 
				mSettlePeriod p WITH (NOLOCK) ON p.wPeriodCodeIn =e.wPeriodCodeIn 
			INNER JOIN 
				mCompany c ON c.wCompNo=e.wCompNo
			INNER JOIN
				dbo.mCage AS mc (NOLOCK) ON mc.wCageCodeIn = e.wCageCodeIn
			LEFT JOIN 
				cteSettle s ON s.RowID=e.RowID
			WHERE 
				wAgentCodeIn =@pAgentCodeIn
				AND p.wYear+p.wMonth <=@sYearMth
				AND wItemGrp= @pItemType
				--and wOutAmt=0 and e.wStatus='O'	
				AND e.wInAmt <>0 
				AND e.wOutAmt = 0
				AND c.wDrinkGrp =@pDrinkGrp 
				AND (e.wCurrCode =@pCurrCode OR @pCurrCode='')
			    AND ((@pExpType = 'BFCardExp' AND ISNULL(e.wExpGroup,'') = @sExpType) OR (@pExpType = 'BFExp' AND ISNULL(e.wExpGroup,'') <> 'UO') OR ISNULL(@pExpType,'') = '')
			GROUP BY 
				wAgentCodeIn, e.wCompNo, e.wCageCodeIn, p.wYear, p.wMonth ,e.wCurrCode, e.wExpirePeriod ,e.wExpGroup 
			HAVING 
				SUM(e.wInAmt- ISNULL(s.wSettleAmt, 0))<>0

	END
	-- Return
	SELECT 
		wAgentCodeIn, 'TT_COMPANY' AS wCompNo_TT,wCompNo, wCompCName, 'TT_CAGE' AS wCageCodeIn_TT, wCageCodeIn, wCageCName
		, wYearMth,'TT_CURRENCY' AS wCurrCode_TT, wCurrCode, wBal		
		,wExpirePeriod, wItemType, wDrinkGrp, wExpireType,wExpType 	
	 FROM 
		#sRtnLst 

	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

END




GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentBFSummary] TO [ITUserSU]
GO
