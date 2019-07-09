CREATE PROCEDURE [spq].[GetSettleCommisionEnquiry]	
(
	/*
		版面:	月結佣金查詢
		Remark:  			@LoadData   function

		EXEC  [spq].[GetSettleCommisionEnquiry] '201403',10,'','1000010180','','All'
	*/
	@pYearMth VARCHAR(6)='',
	@pCompNo INT = 10,
	@pCageCodeIn varchar(14) ='1000000001',
	@pAgentCodeIn VARCHAR(14)='',
	@pLineGrp NVARCHAR(10)='',
	@pLocationGrp VARCHAR(15) = 'All'

)
AS
BEGIN
	SET NOCOUNT ON;

		DECLARE @sAgentUnShowList table
		(	
			wAgentCodeIn varchar(14) 
		);

		DECLARE @sSettleTranList table
		(	
			wYearMth 	varchar(6),
			wCompCName 	NVARCHAR(30),
			wCageCName 	NVARCHAR(30),
			wCurrCode 	VARCHAR(3),

			wC_Roll 	NUMERIC(18,4),	--現金轉碼(萬)
			wC_Comm 	NUMERIC(18,4),	--佣金(现金_万)

			wS_Roll 	NUMERIC(18,4),	--股本轉碼(萬)
			wS_Comm 	NUMERIC(18,4),	--佣金(股本_万)

			wI_Roll 	NUMERIC(18,4),	--IOU轉碼(萬)
			wI_Comm 	NUMERIC(18,4),	--佣金(IOU_万)

			wCI_Roll 	NUMERIC(18,4),	--公司IOU轉碼(萬)
			wCI_Comm 	NUMERIC(18,4)	--佣金(公司IOU_万)
		);
		DECLARE @sResultList table
		(	
			wYearMth 	varchar(6),	
			wCompCName	NVARCHAR(30),
			wCageCName	NVARCHAR(30),

			wCurrCode 	VARCHAR(3),
			wAmount 	NUMERIC(18,4),--消費	

			wC_Roll 	NUMERIC(18,4),	--現金轉碼(萬)
			wC_Comm 	NUMERIC(18,4),	--佣金(现金_万)

			wS_Roll 	NUMERIC(18,4),	--股本轉碼(萬)
			wS_Comm 	NUMERIC(18,4),	--佣金(股本_万)

			wI_Roll 	NUMERIC(18,4),	--IOU轉碼(萬)
			wI_Comm 	NUMERIC(18,4),	--佣金(IOU_万)

			wCI_Roll 	NUMERIC(18,4),	--公司IOU轉碼(萬)
			wCI_Comm 	NUMERIC(18,4)	--佣金(公司IOU_万)
		);

		DECLARE @dYearMth VARCHAR(6) = @pYearMth,
		@dSettleExcludeLineGrp NVARCHAR(40)

		DECLARE @pUserLineGrp VARCHAR(10) = '';
		if (@pLineGrp = '') begin 
			Insert into @sAgentUnShowList
				select wAgentCodeIn from mAgent Where 
					(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944')
						or wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944')
					)
					And wType='AGENT'
		END

			IF @pUserLineGrp = ''
		BEGIN
			EXEC [spq].[GetSettleExcludeLineGrp] '',@dYearMth,@dSettleExcludeLineGrp OUTPUT
		END
													
			INSERT INTO @sSettleTranList (wYearMth,wCompCName, wCageCName, wCurrCode ,wC_Roll, wC_Comm, wS_Roll,wS_Comm,wI_Roll,wI_Comm,wCI_Roll,wCI_Comm)
					SELECT		esttr.wYearMth ,
						mc.wCName AS wCompCName, cg.wCName AS wCageCName,
						esttr.wCurrCode,
						SUM(ISNULL(esttr.wC_Roll , 0)) / 10000 AS wC_Roll,	
						SUM(ISNULL(esttr.wC_Comm , 0)) / 10000 AS wC_Comm,	
						SUM(ISNULL(esttr.wS_Roll , 0)) / 10000 AS wS_Roll,
						SUM(ISNULL(esttr.wS_Comm , 0)) / 10000 AS wS_Comm,		
						SUM(ISNULL(esttr.wI_Roll , 0)) / 10000 AS wI_Roll,
						SUM(ISNULL(esttr.wI_Comm , 0)) / 10000 AS wI_Comm,	
						SUM(ISNULL(esttr.wCI_Roll , 0)) / 10000 AS wCI_Roll,
						SUM(ISNULL(esttr.wCI_Comm , 0)) / 10000 AS wCI_Comm	
					FROM dbo.eSettleTran esttr WITH (NOLOCK)
					LEFT JOIN dbo.mCompany mc
						ON mc.wCompNo = esttr.wCompNo
					LEFT JOIN dbo.mCage cg
						ON cg.wCageCodeIn = esttr.wCageCodeIn
					LEFT JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = esttr.wAgentCodeIn									
					WHERE 
					esttr.wStatus <> 'X' 
						AND ((@pUserLineGrp = '' AND  esttr.wSettleLineGrp NOT IN (SELECT item FROM dbo.fnSplit(@dSettleExcludeLineGrp,',') WHERE item > '')) OR (@pUserLineGrp <> '' AND (esttr.wSettleLineGrp = @pUserLineGrp OR ma.wViewGrp = @pUserLineGrp)))
					AND esttr.wYearMth = @pYearMth AND
							mc.wStatus = 'A'
						AND( esttr.wSettleLineGrp = @pLineGrp OR @pLineGrp = '')
						AND (
							esttr.wLocationGrp = @pLocationGrp
							OR @pLocationGrp = 'All'
							)
						AND ma.wAgentCodeIn NOT IN (
							SELECT wAgentCodeIn
							FROM @sAgentUnShowList
							)
						AND (
							@pAgentCodeIn = ''
							OR ma.wAgentCodeIn = @pAgentCodeIn
							)
						AND esttr.wStatus IN ('C', 'O')
						AND (
							esttr.wC_Roll <> 0
							OR esttr.wS_Roll <> 0
							OR esttr.wI_Roll <> 0
							OR esttr.wCI_Roll <> 0
							OR ISNULL(esttr.wMI_Roll, 0) <> 0
							OR esttr.wBFDrink <> 0
							OR esttr.wCurTotComm <> 0
							OR esttr.wCurTotDrink <> 0
							OR esttr.wBFExpDeduct <> 0
							OR esttr.wPenaltyDeduct <> 0
							OR esttr.wCurTotExp <> 0
							OR esttr.wCurTotExp_Card <> 0
							OR esttr.wCommissionCutoff <> 0
							)
						AND (@pCompNo = 0 OR esttr.wCompNo = @pCompNo)
						AND (@pCageCodeIn ='' OR esttr.wCageCodeIn = @pCageCodeIn)
					GROUP BY mc.wCName, cg.wCName, esttr.wYearMth ,esttr.wCurrCode
					ORDER BY mc.wCName
																		
			;WITH cteView2 AS(
				SELECT   e.RowID,sp.wYear + sp.wMonth AS wYearMth,e.wCurCode,e.wAmount, e.wCurDateTime,ac.wCardNo AS wMemberCardNo,a.wAgentCode,a.wCName AS wAgentCName,e.wShopName,e.wTranNo, 
						e.wExpType,e.wRemark,p.wCName AS wUpdCName,e.wDate,c.wCName AS wCompCName, cg.wCName AS wCageCName,
						e.wCustName, e.wVoucherNo,e.wRoomNo, e.wExpTypeCode,ISNULL(em1.wCName, N'') 
						+ (CASE WHEN ISNULL(em1.wCName, '') <> '' AND ISNULL(em2.wCName, '') <> '' THEN ' - ' ELSE '' END) + (CASE WHEN em2.wCName IS NOT NULL 
						THEN em2.wCName ELSE '' END) + (CASE WHEN ISNULL(em2.wCName, '') <> '' AND ISNULL(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
						+ (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) AS wExpDesc,e.wUnit, CONVERT(NUMERIC(18,4),e.wPrice) AS wPrice,e.wRoomExpAmt,e.wRoomBookDt,
						e.wRoomCheckInDt,e.wRoomDeptDt,e.wRoomCfmCode, e.wVoucherDt,e.wCompNo, e.wCageCodeIn,e.wAgentCodeIn, e.wDate AS wFmDate, e.wDate AS wToDate,em1.wPrtGrp,e.wExpGroup,
						e.wExpSite,a.wLineGrp,a.wViewGrp,c.wLocationGrp AS wCompLocationGrp,e.wAmountActual_CRM,e.wInvoiceDateTime_CRM,e.wExtUpdBy,e.wExpDesc AS wOrgExpDesc, a.wAgentCode_Display
				FROM     dbo.eExpTran AS e WITH (NOLOCK) LEFT OUTER JOIN
						dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
						dbo.mCage AS cg on cg.wCageCodeIn = e.wCageCodeIn LEFT OUTER JOIN
						dbo.mUsr AS p WITH (NOLOCK) ON p.RowID = e.wUpdBy LEFT OUTER JOIN
						dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN
						dbo.mSettlePeriod AS sp ON sp.wPeriodCodeIn = e.wPeriodCodeIn LEFT OUTER JOIN
						dbo.mAgentCard AS ac WITH (NOLOCK) ON ac.wAgentCodeIn = e.wAgentCodeIn AND ac.wCardCodeIn = e.wCardCodeIn LEFT OUTER JOIN
						dbo.mExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = e.wCompNo AND em1.wCageCodeIn = e.wCageCodeIn AND em1.wExpCode = e.wExpTargetCode AND em1.wType = 'TARGET' LEFT OUTER JOIN
						dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo AND em2.wCageCodeIn = e.wCageCodeIn AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
						dbo.mExpense AS em3 WITH (NOLOCK) ON em3.wCompNo = e.wCompNo AND em3.wCageCodeIn = e.wCageCodeIn AND em3.wExpCode = e.wExpSubCode1 AND em3.wType = 'EXPITEM' 
				WHERE    sp.wYear + sp.wMonth = @pYearMth
						AND (@pAgentCodeIn = '' OR e.wAgentCodeIn = @pAgentCodeIn)
						AND (@pCompNo  = 0 OR e.wCompNo = @pCompNo)
						AND (@pCageCodeIn = '' OR e.wCageCodeIn = @pCageCodeIn)
			),tResult AS (	
				SELECT  [wYearMth],q.wCurCode,SUM(ISNULL([wAmount] , 0)) / 10000 AS wAmount,[wCompCName], [wCageCName]
				FROM cteView2 AS q
				GROUP BY q.wYearMth,q.wCompCName, q.wCageCName, q.wCurCode
			)
														

			INSERT INTO @sResultList 
			SELECT (CASE ISNULL(t.[wYearMth],'') WHEN '' THEN r.wYearMth ELSE t.wYearMth end) AS wYearMth,			
				(CASE ISNULL( t.wCompCName,'') WHEN '' THEN r.wCompCName ELSE t.wCompCName end) AS wCompCName,
				(CASE ISNULL( t.wCageCName,'') WHEN '' THEN r.wCageCName ELSE t.wCageCName end) AS wCageCName,
				(CASE ISNULL(t.wCurCode,'')WHEN '' THEN R.wCurrCode ELSE T.wCurCode END) AS wCurCode, 
				ISNULL( t.[wAmount] , 0) , ISNULL(r.wC_Roll , 0) , ISNULL(r.wC_Comm , 0),
				ISNULL(r.wS_Roll , 0) , ISNULL(r.wS_Comm , 0),
				ISNULL(r.wI_Roll , 0) , ISNULL(r.wI_Comm , 0),
				ISNULL(r.wCI_Roll , 0) , ISNULL(r.wCI_Comm , 0)
				FROM tResult AS t 
				FULL OUTER JOIN @sSettleTranList AS r ON t.wYearMth = r.wYearMth AND t.wCompCName = r.wCompCName 
					AND t.wCageCName = r.wCageCName	AND t.wCurCode = r.wCurrCode;

			SELECT * FROM @sResultList;

END