
CREATE PROCEDURE [spq].[GetSMSForeignCustStatus]
(
	/*
		exec [spq].[GetSMSForeignCustStatus] 5
		exec [dbo].[spqGetSMSForeignCustStatus] 23;
			exec [dbo].[spqGetSMSForeignCustStatus] 24;	exec [dbo].[spqGetSMSForeignCustStatus] 44

	*/
	@pRowID AS			BIGINT		--- eOperateTranDtl RowID
)
AS
BEGIN
	SET NOCOUNT ON;
	--Create Table #OperateSmsAmount(
	declare @sForeignSmsAmount table (
	    wForeignTranRID bigint,
		wBFRollingTotal numeric(18,4) default 0,
		wBFWinLossTotal numeric(18,4) default 0,
		wBFWinLossTotalHKD numeric(18,4) default 0,
		wBFWinLossTotalHKD_Comp numeric(18,4) default 0,
		wTotRollingHKD_Comp numeric(18,4) default 0,
		wTotWinLossHKD_Comp numeric(18,4) default 0
	)
	
	declare @pForeignTranRID BIGINT
    DECLARE   @sAgentLine			AS NVARCHAR(100) = ''
	declare @pForeignStatus varchar(5)
	declare @pSeqNo int
	DECLARE @sTtlPoint numeric(18,4)
	DECLARE @sTtlExpense numeric(18,4)
	select @pForeignStatus = wStatusForeign,@pSeqNo = wSeqNo,@pForeignTranRID = wForeignTranRID from eForeignTranDtl where RowId = @pRowID

	SELECT @sTtlPoint =SUM(eftd.wPoint),@sTtlExpense =SUM(eftdio.wAmount) FROM dbo.eForeignTran eft INNER JOIN dbo.eForeignTranDtl eftd ON eft.RowID = eftd.wForeignTranRID
	LEFT JOIN dbo.eForeignTranDtlInOut eftdio ON eftd.RowID = eftdio.wForeignTranDtlRID AND eftdio.wInOutType = 'EXP' WHERE eft.RowID = @pForeignTranRID


	SELECT 
		TOP 1 @sAgentLine = ISNULL(a.wAgentCode_Old,'')
	FROM 	
		mAgentLevel al 
	INNER JOIN
		mAgentLevel alGrp ON al.wShareLevel = alGrp.wShareLevel AND alGrp.wAgentCodeIn = al.wAgentCodeIn AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN
		mAgent a ON alGrp.wLvlAgentCodeIn = a.wAgentCOdeIn AND a.wGroupNo != ''
	WHERE
		al.wAgentCodeIn = (SELECT wAgentCodeIn FROM dbo.eForeignTran WHERE RowID = @pForeignTranRID)
    AND 
    	al.wAgentCodeIn = al.wLvlAgentCodeIn 
    AND 
    	al.wExpireYearMth = ''
    AND
    	alGrp.wExpireYearMth = ''
	ORDER BY
		alGrp.wAgentLevel DESC


	--print @pOperateTranRID 
	--print @pSeqNo		
	---------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Create Company Rate Portion (include all agentCode)
	declare @cuAgentCodeIn varchar(14)
	declare @cuAgentName nvarchar(100)
	declare @cuRatio numeric(18,4), @cuParticipantName nvarchar(40), @cuParticipantType varchar(15), @cuAgentCode_Display nvarchar(30)
	declare @sAgentPortionStr nvarchar(300), @sPrevRatio numeric(18,4), @sCompCount int, @sRecCount int
	declare @sPrevAgentCodeIn varchar(14), @cuAgentKey varchar(14)
	---
	SET @sCompCount = 0
	SET @sRecCount = 0
	DECLARE cuCompPortion CURSOR local static read_only		
	FOR 
		Select tc.wAgentCodeIn, m.wCName, wAgentCode_Display = CASE WHEN ISNULL(m.wAgentCode_Old,'') = '' THEN m.wAgentCode ELSE m.wAgentCode_Old END , tc.wParticipantName, tc.wParticipantType, wRatio 
		From eForeignTranAgent tc 
			left join mAgent m on tc.wAgentCodeIn = m.wAgentCodeIn
		Where tc.wForeignTranRID = @pForeignTranRID and wRatio != 0
		group by tc.wAgentCodeIn, m.wCName, m.wAgentCode_Display,m.wAgentCode_Old,m.wAgentCode, tc.wParticipantName, tc.wParticipantType, wRatio 
		UNION ALL 
		Select '9999999999', '', '', '', '', 999999
		Order by wRatio, wCName	
			
	OPEN cuCompPortion
	FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		IF (@sRecCount = 0) BEGIN	-- Start Record
			SET @sAgentPortionStr = (CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END)
			SET @sPrevRatio = @cuRatio
			SET @sCompCount = 1;
		END
		ELSE BEGIN	-- Process
			IF (@sPrevRatio !=@cuRatio) BEGIN
				SET @sAgentPortionStr = @sAgentPortionStr + (CASE WHEN @sCompCount > 1 THEN N' 各佔 ' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%'
																WHEN @sCompCount = 1 THEN N' 佔 ' + CAST(convert(int, @sPrevRatio) as varchar(10)) +'%' END) +
										(CASE WHEN @cuAgentCodeIn = '9999999999' THEN '' ELSE ', ' + 
												(CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END) END)
				SET @sPrevRatio = @cuRatio;
				SET @sCompCount = 1;
			END
			ELSE BEGIN
				SET @sAgentPortionStr = @sAgentPortionStr + ', ' + (CASE WHEN @cuAgentCodeIn = '' THEN @cuParticipantName ELSE @cuAgentCode_Display END)
				SET @sCompCount += 1;
			END
		END
		SET @sRecCount += 1;
		FETCH NEXT FROM cuCompPortion INTO @cuAgentCodeIn, @cuAgentName, @cuAgentCode_Display, @cuParticipantName, @cuParticipantType, @cuRatio
	END
	CLOSE cuCompPortion
	DEALLOCATE cuCompPortion
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------
    insert into @sForeignSmsAmount
	     select eDtl.wForeignTranRID, 
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wRolling END)) as wBFRollingTotal, 
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wWinLoss END)) as wBFWinLossTotal, 
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wWinLoss * 
						dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) END)
					) as wBFWinLossTotalHKD,
				sum((CASE WHEN eDtl.wSeqNo < isnull(@pSeqNo,0) THEN eDtl.wWinLoss * 
						dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) END)
					) as wBFWinLossTotalHKD_Comp,
				sum(eDtl.wRolling * 
						dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)
					) as wTotRollingHKD_Comp,
				sum(eDtl.wWinLoss * 
						dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
						dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)
					) as wTotWinLossHKD_Comp
    	   from 
		        eForeignTranDtl eDtl 
		  WHERE
		        eDtl.wForeignTranRID = isnull(@pForeignTranRID,0) and eDtl.wSeqNo <= isnull(@pSeqNo,0) 
	   GROUP BY
	            eDtl.wForeignTranRID
	--select * from @sForeignSmsAmount
	---------------------------------------------
	
	--@pForeignStatus 1 已確認, 5 已離場計數
	;With cteCO AS
	(
			SELECT eDtl.wForeignTranRID as wForeignTranRID 
				,eDtl.RowID as wForeignTranDtlRID
				,Isnull(eIO.wCashOut, 0) AS wCashOut
				,Isnull(eIO.wCashOut * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) 
						/ dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) AS wCashOutHKD
				,wSeqNo
			FROM eForeignTranDtl eDtl
			LEFT JOIN (
				SELECT wForeignTranDtlRID
					,sum(CASE 
							WHEN wInOutType = 'CASH'
								THEN wAmount
							ELSE 0
							END) AS wCashOut
				FROM eForeignTranDtlInOut
				GROUP BY wForeignTranDtlRID
				) AS eIO ON eDtl.RowID = eIO.wForeignTranDtlRID
			WHERE eDtl.wForeignTranRID = @pForeignTranRID
	)
	,cteTotCO AS (
		SELECT wForeignTranRID
		,SUM(CASE WHEN wSeqNo <= @pSeqNo THEN wCashOut ELSE 0 END) AS wTotCashOut
		,SUM(CASE WHEN wSeqNo <= @pSeqNo THEN wCashOutHKD ELSE 0 END) AS wTotCashOutHKD 
		FROM cteCO
		GROUP By wForeignTranRID
	)

	SELECT '' as wOperateCompany,
			( (CASE WHEN  @pForeignStatus = '1' and @pSeqNo = 1 THEN  N'開場'  ELSE
		   (CASE WHEN  @pForeignStatus = '5' and @pSeqNo = 1 THEN  N'離場'  ELSE
		   (CASE WHEN  @pForeignStatus = '1' and @pSeqNo <> 1 THEN N'開場(續場)' ELSE N'離場(續場)' end ) end) end )) as wForeignStatus,
		   eDtl.wStatusForeign, eDtl.wSeqNo,
		   mg.wAgentCode_Display, mg.wCName as wAgentCName, e.wAgentCodeIn, 
		   --mg2.wAgentCode_Display as wIntroAgentCode_Display, mg2.wCName as wIntroAgentCName, e.wIntroducer as wIntroducerCodeIn,
		   isnull(e.wCustomerRID, 0) as wCustomerRID,
		   eDtl.wGameSite, gs.wGameSiteCName as wGameSiteName, gs.wGameSiteEName as wGameSiteEName, eDtl.wTableName, isnull(e.wRefNo,'') as wRefNo, 
		   (CASE WHEN isnull(e.wCustomerRID,0) = 0 THEN e.wCustExtName ELSE cust.wCustCName END) as wCustCName,
		   ----
		   eDtl.wCapitalCurrCode as wCapitalCurrCode, m.wCName as wCapitalCurrCodeCName,
		   isnull(eDtl.wCapitalFxRate,0) as wCapitalFxRate, isnull(eDtl.wCapitalFxRateDiv,0) as wCapitalFxRateDiv,
		   eDtl.wCustCurrCode as wCustCurrCode, m2.wCName as wCustCurrCodeCName, 
		   isnull(eDtl.wCustFxRate,0) as wCustFxRate, isnull(eDtl.wCustFxRateDiv,0) as wCustFxRateDiv,
		   ----		   
		   isnull(eDtl.wCapitalToCompFxRate, 0) as wCapitalToCompFxRate, isnull(eDtl.wCapitalToCompFxRateDiv, 0) as wCapitalToCompFxRateDiv,
		   isnull(eDtl.wCustToCompFxRate, 0) as wCustToCompFxRate, isnull(eDtl.wCustToCompFxRateDiv, 0) as wCustToCompFxRateDiv,
		   ----
		   (CASE WHEN eDtl.wCapitalType = 'I' THEN 'IOU' WHEN eDtl.wCapitalType = 'S' THEN N'股本' WHEN eDtl.wCapitalType = 'CI' THEN N'公司U' ELSE N'現金' END) as wCapitalType,
		   isnull(eDtl.wCapital,0) as wCapital, isnull(eDtl.wRolling,0) as wRolling, isnull(eDtl.wWinLoss,0) as wWinLoss, 
		   round(isnull(eDtl.wRolling,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wRollingHKD,
		   round(isnull(eDtl.wCapital,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wCapitalHKD,
		   round(isnull(eDtl.wWinLoss,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wWinLossHKD,	  
		   ----
		   (CASE WHEN (wCapitalFxRate <> wCapitalToCompFxRate) Or (wCustFxRate <> wCustToCompFxRate) Or
					  (wCapitalFxRateDiv <> wCapitalToCompFxRateDiv) Or (wCustFxRateDiv <> wCustToCompFxRateDiv) THEN 'Y' ELSE 'N' END) as wHaveExchangeDiff,
		   round(isnull(eDtl.wRolling,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wRollingHKD_Comp,
		   round(isnull(eDtl.wCapital,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wCapitalHKD_Comp,
		   round(isnull(eDtl.wWinLoss,0) * 
				dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wWinLossHKD_Comp,	 
		   ----
		   isnull(eDtl.wAmount,0) as wAmount, @sAgentPortionStr as wAgentPortion, 
		   --isnull(eDtl.wMutiplyPercentage,0) as wMutiplyPercentage,
		   isnull(eDtl.wCommRate,0) as wCommRate, eDtl.wPlayType, 
		   isnull(eDtl.wOpenBalance,0) as wOpenBalance, isnull(eDtl.wOpenBalanceRemark,'') as wOpenBalanceRemark, isnull(eDtl.wCapitalTempSMS,0) as wCapitalTempSMS,
		   isnull(wGunterLogin, '') as wGunterLogin, isnull(wGunterPassword, '') as wGunterPassword, 
		   isnull(wExternalAgentCodeName,'') as wExternalAgentCodeName, isnull(wFollowStaff, '') as wFollowStaff, isnull(wFollowStaffTel, '') as wFollowStaffTel,
		   --isnull(eDtl.wCapitalThisGame,0) as wCapitalThisGame,
		   isnull(eDtl.wCapital,0) as wCapitalThisGame,
		   isnull(wCapitalTempRemark, '') as wCapitalTempRemark,
		   --isnull(e.wRollingHKD,0) as wTotRollingHKD, isnull(e.wWinLossHKD,0) as wTotWinLossHKD, 
		   isnull(e.wRolling,0) as wTotRollingHKD, isnull(e.wWinLoss,0) as wTotWinLossHKD, 
		   isnull(t.wTotRollingHKD_Comp,0) as wTotRollingHKD_Comp, isnull(t.wTotWinLossHKD_Comp,0) as wTotWinLossHKD_Comp, 
		   ----
		   --isnull(e.wCompCommRate,0) as wCompCommRate,
		   mlup2.wTitle as wType, u.wCName as wUpdByCName, u.wUsrId as wUsrId,
		   convert(numeric(18,4), isnull(t.wBFRollingTotal,0)) as wBFRollingTotal, 
		   convert(numeric(18,4), isnull(t.wBFWinLossTotal,0)) as wBFWinLossTotal, 
		   ----
		   isnull(t.wBFWinLossTotalHKD,0) as wBFWinLossTotalHKD,
		   isnull(t.wBFWinLossTotalHKD_Comp,0) as wBFWinLossTotalHKD_Comp,
		   ----
		   isnull(os.wSettleRealWinLoss,0) as wRealWinLoss_CustSettle,
		   eDtl.wRemark,
		   eDtl.wInDateTime,
		   eDtl.wOutDateTime,
		   eDtl.wDate,
		   co.wCashOut as wCashOut,
		   co.wCashOutHKD as wCashOutHKD,
		   tco.wTotCashOut as wTotCashOut,
		   tco.wTotCashOutHKD as wTotCashOutHKD,
		    ISNULL(@sTtlPoint,0) AS wTtlPoint,
		   ISNULL(@sTtlExpense,0) AS wTtlExpense,
		   @sAgentLine AS wAgentLine,
		   mg.wAccountType,
		   eDtl.wGambleTableDownAmt,
		   eDtl.wGambleTableUpAmt,
		   eDtl.wCapitalTmpStr
		  -- isnull(eDtl.wCashOut,0) as wTotCashOut,
		  -- round(isnull(eDtl.wCashOut,0) * 
				--dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
				--dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv), 0) as wTotCashOutHKD
	FROM 
		eForeignTranDtl eDtl 
	INNER JOIN 
		eForeignTran e on eDtl.wForeignTranRID =  e.RowId    
	LEFT  JOIN
		mCurrency m on eDtl.wCapitalCurrCode = m.wCurrCode
	RIGHT  JOIN
		mCurrency m2 on eDtl.wCustCurrCode = m2.wCurrCode
	LEFT  JOIN
		mCustomer cust on e.wCustomerRID = cust.RowID
	LEFT JOIN
		mUsr u on eDtl.wUpdBy = u.RowID
	LEFT JOIN
		@sForeignSmsAmount t on t.wForeignTranRID = eDtl.wForeignTranRID
	LEFT JOIN
		vwForeignGameSiteList gs on gs.wGameSiteCode = eDtl.wGameSite
	LEFT JOIN
		mLookup mlup2 on mlup2.wType = 'PLAYTYPE' and mlup2.wCode = eDtl.wPlayType
	LEFT JOIN
		mAgent mg on eDtl.wAgentCodeIn = mg.wAgentCodeIn
	--LEFT JOIN
	--	mAgent mg2 on mg2.wAgentCodeIn = eDtl.wIntroducer
	Left Join 
		eForeignTranSettle os on os.wForeignTranRID = eDtl.wForeignTranRID And os.wType = 'CUST'
	LEFT JOIN
		cteCO co ON co.wForeignTranDtlRID = eDtl.RowID
	LEFT JOIN
		cteTotCO tco ON tco.wForeignTranRID = eDtl.wForeignTranRID
  	WHERE
		eDtl.RowID = @pRowID
	
END