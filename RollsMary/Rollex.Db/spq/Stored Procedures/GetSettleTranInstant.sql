CREATE PROCEDURE [spq].[GetSettleTranInstant]
	/*
		exec spq.GetSettleTranInstant '201510', '', '', 0, '', null, null, '', '', ''
	*/
	@pYearMth varchar(6),
	@pUserLineGrp nvarchar(10),
	@pAgentCodeIn varchar(14),
	@pPaidCompNo		INT,
	@pPaidCageCodeIn	VARCHAR(14),
	@pAgentCName		NVARCHAR(30),		
	@pFromDt			DATETIME,
	@pToDt				DATETIME,
	@pType				VARCHAR(50),			
	@pSettleType		VARCHAR(50),
	@pEliteMember		VARCHAR(15)

AS
BEGIN
	SET NOCOUNT ON;
SET NOCOUNT ON;
	SET @pUserLineGrp = ISNULL(@pUserLineGrp,'');
	DECLARE @tempLineGrp TABLE(
		wLineGrp nvarchar(10)
	)
	IF	@pUserLineGrp = ''
	BEGIN
		INSERT INTO @tempLineGrp
		Select * from dbo.fnSettleExcludeLineGrp('', @pYearMth,'')
	END;	
	WITH cteView
		AS
		(
		SELECT
			st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
			st.wSettleType, st.wAgentCodeIn, st.wCurrCode,st.wFxRate, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
			st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
			st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
			st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
			st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wCommission, st.wCommissionCutoff, 
			st.wSettleCurrCode, st.wSettleFxRate, st.wSettleCommissionCutoff, st.wPaidAtMacau,
			(case when st.wType='VOID' then 'X' else st.wStatus end) as wStatus, 
			st.wPaidCompNo, 
			(case when st.wType='VOID' then st.wVoidDate  else st.wPaidDate end) as wPaidDate, 
			(case when st.wType='VOID' then st.wVoidShift else st.wPaidShift end) as wPaidShift, 
			(case when st.wType='VOID' then st.wVoidUpdBy else st.wPaidBy end) as wPaidBy, 
			(case when st.wType='VOID' then st.wVoidUpdDt else st.wPaidDt end) as wPaidDt, 
			st.wUpdBy, 
			st.wUpdDt, 
			st.wSettleLineGrp,
			(case when st.wType='VOID' then vu.wCName else u.wCName end) AS wPaidByCName,
			(case when st.wType='VOID' then v.wCName else c.wCName end)  AS wPaidCompCName,
			a.wAgentCode, a.wCName AS wAgentCName,
			st.wSettleLineGrp AS wLineGrp,
			a.wViewGrp,
			iou.wIOUAmt, a.wAgentCode_Display,
			st.wVoidCompNo ,
			v.wCName as wVoidCompCName,
			st.wVoidDate,
			st.wVoidDateTime ,
			st.wVoidShift,
			st.wVoidUpdBy,
			vu.wCName as wVoidByCName,
			st.wVoidUpdDt,
			st.wType,
			st.wRefSettleTranNo,
			st.wToAgentCodeIn,
			b.wAgentCode as wToAgentCode, b.wCName AS wToAgentCName	,
			(case when isnull(mthend.wCount,0)>=1 then 1 else 0 end) as wIsRunMonthEnd,
			-- Test
			-- '201301' as wLastCompShiftYearMth
			cast(lstP.wLastCompShiftYearMth AS varchar(6)) as wLastCompShiftYearMth,
			c1.wLocationGrp AS wCompLocationGrp,
			st.wCustomerRid AS wCustomerRid,
			cust.wCustCName AS wRecByCName,
			st.wRemark AS wRemark,
			a.wEName as wAgentEName,
			ml.wTitle AS wLocationName,
			ml.wCode as wLocationEName,
			u.wName as wPaidByEName,
			c.wEName as wPaidCompEName,
			st.wRemarkCancel,
			st.wCommissionCutoffHKD
			,isnull(st.wEliteMember,'') as wEliteMember
			,mm.wEliteMemberName
			,cast((case when DtlSum.wSettleTranNo is not null then 'V2' else 'V1' end) as varchar(5) ) as wInstantVersion
			,cast(isnull(DtlSum_HD.wCommDtlSum_Display, st.wSettleCurrCode +':'+ dbo.FormatNumber(st.wCommissionCutoff/10000, 4, 0))   as nvarchar(200)) as wCommDtlSum_Display
		FROM
			dbo.eSettleTranInstant st with (nolock)
		LEFT JOIN
			dbo.mAgent a with (nolock) ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			dbo.mAgent b with (nolock) ON st.wToAgentCodeIn = b.wAgentCodeIn
		LEFT JOIN
			dbo.mUsr u with (nolock) ON st.wPaidBy = u.RowID
		LEFT JOIN
			dbo.mUsr vu with (nolock) ON st.wVoidUpdBy = vu.RowID
		LEFT JOIN
			(
			SELECT
    			wAgentCodeIn,
				SUM(CASE WHEN wTranType IN ('IO','SO','CIO') THEN 1 ELSE -1 END * wAmount) AS wIOUAmt
			FROM
    			eIOUTran with (nolock)
			GROUP BY
    			wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			mCompany c with (nolock) ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN
			mCompany v with (nolock) ON st.wVoidCompNo = v.wCompNo
		LEFT JOIN
			mCompany c1 with (nolock) ON st.wCompNo = c1.wCompNo
		LEFT JOIN
			mCustomer cust with (nolock) ON st.wCustomerRid = cust.RowID
		LEFT JOIN 
			mLookup ml with (nolock) ON c1.wLocation = ml.wCode and ml.wType ='COUNTRY'

		LEFT JOIN
			(
			SELECT wYearMth,
				wAgentCodeIn, 
				count(*) as wCount 
			FROM eSettleTran with (nolock)
			GROUP BY 
			wYearMth, wAgentCodeIn 
			) AS mthend on mthend.wAgentCodeIn =st.wAgentCodeIn and mthend.wYearMth=st.wYearMth 
		Left Join 
			(Select c.wLocationGrp, Max(sp.wYear+sp.wMonth) as wLastCompShiftYearMth
					From eCompShift e with (nolock)			
					inner join mSettlePeriod sp with (nolock) on sp.wCompNo= e.wCompNo And e.wDate between sp.wStartDate and sp.wEndDate
					inner join mCompany c with (nolock) on c.wCompNo = c.wCompNo
					Where wComplete =0
					Group by c.wLocationGrp
			) AS lstP on lstP.wLocationGrp = c1.wLocationGrp 

		Left Join
			(Select 'ROYALTY' as wEliteMemberType,
					N'尊貴卡' as wEliteMemberName
					) as mm on mm.wEliteMemberType=st.wEliteMember 
		Left Join
			(SELECT 
				wSettleTranNo
			 FROM
    			dbo.eSettleTranInstantDtlSum with (nolock)
			 WHERE
				wTranType='RPT'
			 GROUP BY
    			wSettleTranNo			 
			) AS DtlSum ON DtlSum.wSettleTranNo = st.wSettleTranNo
			
		LEFT JOIN 
			( 
				SELECT h.wSettleTranNo, 
					STUFF((SELECT ', ' + ds.wCurrCode +': '+  dbo.FormatNumber(ds.wComm/10000,  4, 0) 
					FROM (
							Select
								wSettleTranNo , wCurrCode, sum(wComm) as wComm
							FROM 
								dbo.eSettleTranInstantDtlSum with (nolock)
							where							
								wTranType='HD'
							group by 
								wSettleTranNo , wCurrCode
						  ) as ds			
					WHERE 
						ds.wSettleTranNo = h.wSettleTranNo		
					FOR XML PATH('')), 1, 1, '') as wCommDtlSum_Display
				FROM
					dbo.eSettleTranInstant h with (nolock)
			) AS DtlSum_HD ON DtlSum_HD.wSettleTranNo = st.wSettleTranNo
		
		)		
				
		SELECT * FROM cteView
		WHERE ((@pUserLineGrp = '' AND  wLineGrp NOT IN(SELECT wLineGrp FROM @tempLineGrp))OR 
				@pUserLineGrp <>'' AND ( wLineGrp = @pUserLineGrp OR wViewGrp = @pUserLineGrp)) AND
				(wYearMth = @pYearMth) AND
				(ISNULL(@pAgentCodeIn,'') = '' OR wAgentCodeIn = @pAgentCodeIn) AND
				(ISNULL(@pPaidCompNo,0)=0 OR wPaidCompNo = @pPaidCompNo) AND
				(ISNULL(@pPaidCageCodeIn,'')='' OR cteView.wCageCodeIn = @pPaidCageCodeIn) AND
				(ISNULL(@pAgentCName,'')='' OR wAgentCName = @pAgentCName) AND
				(@pFromDt IS NULL OR wPaidDt >= @pFromDt) AND
				(@pToDt IS NULL OR wPaidDt <= @pToDt) AND
				(ISNULL(@pType,'') = '' OR wType = @pType) AND
				(ISNULL(@pSettleType,'') ='' OR wSettleType = @pSettleType) AND
				(ISNULL(@pEliteMember,'') = '' OR wEliteMember = @pEliteMember)
		ORDER BY wPaidDt DESC		  				
		
END
