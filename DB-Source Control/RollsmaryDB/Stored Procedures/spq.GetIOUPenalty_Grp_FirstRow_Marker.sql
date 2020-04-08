SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUPenalty_Grp_FirstRow_Marker]
	/*
		 OldCode: dbo.spqGetIOUPenalty_Grp + lo.Entities.OrderBy(q => q.wCompNo).ThenBy(q => q.wRefNo).FirstOrDefault()
		 MarkerDtlViewModel & 	SpecialMarkerDtlViewModel會用到.
		exec spq.GetIOUPenalty_Grp_FirstRow_Marker '1000010016', null, null, 'Y','IOU', 'macau'
		exec spq.GetIOUPenalty_Grp_FirstRow_Marker '7000013892', null, null, 'N','IOU', 'macau'
		exec spq.GetIOUPenalty_Grp_FirstRow_Marker '7000013892', 7000023122, null, 'Y','IOU', 'macau'
		exec spq.GetIOUPenalty_Grp_FirstRow_Marker '', null, 1000417774, 'N', 'IOU', 'macau'
		exec spq.GetIOUPenalty_Grp_FirstRow_Marker '1000010180', null, null, 'Y','', 'macau'
	*/
	@pAgentCodeIn AS varchar(14) = '',
	@pIOURid as bigint = null,
	@pPenaltyRID as bigint = null,
	@pOutStandOnly as varchar(1) = 'Y',
	@pMType as VARCHAR(5) = 'IOU',
	@pLocation as VARCHAR(50)=''
AS
BEGIN
	SET NOCOUNT ON;
	 --use for generate class mode at wcf
	--Declare @sIOUList Table
 --   (
	--	wAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wCompNo int,
	--	wCompCName nvarchar(30),
	--	wCageCodeIn varchar(14),
	--	wCageCName nvarchar(30),
	--	wIOURid BIGINT,
	--	wRefNo nvarchar(15),
	--	wCurrCode varchar(3),
	--	wOutstandAmt NUMERIC(18,4),
	--	wOutstandAmtHKD NUMERIC(18,4)           
 --   );
	--SELECT * FROM @sIOUList
	--return;


	-- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaultMainCompNo int, @sLocationGrp varchar(15)
	Declare @sDefaultMainCageCodeIn varchar(14)
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    )         
	
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wLocation = @pLocation)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo and wCageCodeIn =@sDefaultMainCageCodeIn And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo and s.wCageCodeIn =@sDefaultMainCageCodeIn
	--
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
        			Where (@pAgentCodeIn = '' Or (@pAgentCodeIn != ''  And wLvlAgentCodeIn = @pAgentCodeIn))	
							And v.wExpireYearMth='' And v.wAgentCodeIn=v.wLvlAgentCodeIn
	END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;	
    ----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	if (@pPenaltyRID is not null) BEGIN
		WITH cteAllIOUPenalty AS 
	     (
			 SELECT RowID, wIOURid, wAgentCodeIn FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wIOURid, wAgentCodeIn FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
	     )
		Select @pIOURid= wIOURid, @pAgentCodeIn = wAgentCodeIn
			From cteAllIOUPenalty Where RowID = @pPenaltyRID;
--Select wIOURid From eIOUPenalty Where RowID = @pPenaltyRID
	end
	else begin
		Set @pIOURid = isnull(@pIOURid, 0);
	end 

	-----------------------------------------------------------------------------
	-- Remark: if location is macau, then need to include foreign Penalty (in HKD)
	;WITH cteAllIOUPenalty AS 
     (
	   SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, 
	   wAgentCodeIn, wIOURid, wRefNo, wCreateDate, wAmount,wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,wBFRemainHKD,
	   wCurrCode,wFxRate,wRtnAmt,wRtnAmtHKD, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, 
	   wDisable_Permanent, wDisable_Current, wInAmt,wInAmtHKD, wOutAmt, wOutAmtHKD,wSettleTranNo, wTotSettleAmt, wTotSettleAmtHKD,
	   wItemType, wRemark, wUpdBy, wUpdDt, wStatus, wActionType, wLastSettleDate, wPenaltyRID,wSystem, wMType, wSettleType
	   FROM dbo.eIOUPenalty AS eip
	   UNION ALL
	   SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, 
	   wAgentCodeIn, wIOURid, wRefNo, wCreateDate, wAmount,wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,wBFRemainHKD,
	   wCurrCode,wFxRate,wRtnAmt,wRtnAmtHKD, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, 
	   wDisable_Permanent, wDisable_Current, wInAmt,wInAmtHKD, wOutAmt, wOutAmtHKD,wSettleTranNo, wTotSettleAmt, wTotSettleAmtHKD,
	   wItemType, wRemark, wUpdBy, wUpdDt, wStatus, wActionType, wLastSettleDate, wPenaltyRID,wSystem, wMType, wSettleType 
	   FROM arch.vwIOUPenalty AS vip
     ), 
	cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wCageCodeIn, wRefNo FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn, wRefNo FROM arch.vwIOUTran AS vit
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wRefNo FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wRefNo FROM arch.vwSpecialIOUTran AS vsit
	),
     cteVw
	AS (
		SELECT  b.RowID, c.wLocation as wCompLocation,c.wLocationGrp as wCompLocationGrp,b.wCompNo, b.wCageCodeIn, b.wDate, b.wShift, b.wCurDateTime, b.wPeriodCodeIn, b.wTranNo, 
			b.wAgentCodeIn, b.wIOURid, b.wRefNo, b.wCreateDate, b.wAmount,b.wAmountHKD, b.wCreditDays, b.wPenaltyStartDate, b.wBFRemain,b.wBFRemainHKD,
			c.wCurrCode as wCompCurrCode,b.wCurrCode,b.wFxRate,
			b.wRtnAmt,b.wRtnAmtHKD, b.wRtnDate, b.wPenaltyDays, b.wPenaltyRate, b.wCurPenalty,b.wCurPenaltyHKD, b.wRemainAmt,b.wRemainAmtHKD, 
			b.wDisable_Permanent, b.wDisable_Current, b.wInAmt,b.wInAmtHKD, b.wOutAmt, b.wOutAmtHKD,b.wSettleTranNo, b.wTotSettleAmt, b.wTotSettleAmtHKD,
			b.wItemType, b.wRemark, b.wUpdBy, b.wUpdDt, b.wStatus, b.wActionType, b.wLastSettleDate, b.wPenaltyRID,
			b.wSystem, (b.wCurPenalty - b.wTotSettleAmt) as wOutstandAmt,(b.wCurPenaltyHKD - b.wTotSettleAmtHKD) as wOutstandAmtHKD,
			c.wCName as wCompCName, c.wEName as wCompEName, 
			cg.wCName as wCageCName, cg.wEName as wCageEName, 
			c.wSortSeq as wCompSeq,
			p.wCName as wUpdCName, p.wName as wUpdEName,		
			a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wLineGrp, a.wViewGrp, a.wAgentCode_Display,
			SUBSTRING(b.wPeriodCodeIn, 4, 6) as wYearMth, 0 as wUpdExpItem,
			(CASE WHEN b.wDisable_Current =1 THEN '*' ELSE null END) as wDisable_CurrentSign,
			(CASE WHEN b.wDisable_Permanent =1 THEN '*' ELSE null END) as wDisable_PermanentSign,
			SUBSTRING(bf.wPeriodCodeIn, 4, 6) as wPen_YearMth, bf.wRefNo as wPen_RefNo,		
			bf.wPenaltyDays as wPen_PenaltyDay, bf.wPenaltyRate as  wPen_PenaltyRate, 
			bf.wCurPenalty as wPen_CurPenalty, (bf.wCurPenalty-bf.wTotSettleAmt) as wPen_OutstandAmt,
			bf.wCurPenaltyHKD as wPen_CurPenaltHKDy, (bf.wCurPenaltyHKD-bf.wTotSettleAmtHKD) as wPen_OutstandAmtHKD,
			(CASE WHEN isnull(b.wMType,'') = '' THEN 'IOU' ELSE b.wMType END) as wMType,
			b.wSettleType
		From cteAllIOUPenalty b
		Left Join cteAllIOUPenalty bf on bf.RowID=b.wPenaltyRID
		Left Join mCompany c on c.wCompNo = b.wCompNo
		Left JOIN mCage cg on cg.wCageCodeIn = b.wCageCodeIn
		Left Join mUsr p on p.RowId = b.wUpdBy	
		Left Join mAgent a on a.wAgentCodeIn = b.wAgentCodeIn And UPPER(a.wType)='AGENT'
	),
	cteResult AS (SELECT ip.wAgentCodeIn, ip.wAgentCode, ISNULL(c.wCompNo,0) as wCompNo, c.wCName as wCompCName, 
			ISNULL(cg.wCageCodeIn,0) as wCageCodeIn, cg.wCName as wCageCName, ISNULL(ip.wIOURid,0) as wIOURid, 
			wRefNo = CASE ip.wMType 
						WHEN 'IOU' THEN ISNULL(i.wRefNo,'')
						WHEN 'F' THEN ISNULL(siou.wRefNo,'')
						WHEN 'Y' THEN ISNULL(siou.wRefNo,'')
					END, 
			ip.wCurrCode,
			wOutstandAmt = sum((isnull(ip.wOutstandAmt,0))),
			wOutstandAmtHKD = sum((CASE WHEN c.wLocation=@pLocation And ip.wMType = 'IOU' THEN isnull(ip.wOutstandAmt,0) ELSE isnull(ip.wOutstandAmtHKD,0) END))
		FROM cteVw ip
			inner join #sTmpLevelList v on v.wAgentCodeIn=ip.wAgentCodeIn
			Left Join cteAllIOUTran i on i.RowID = ip.wIOURid
			LEFT JOIN cteAllSpecialIOUTran siou ON siou.RowID = ip.wIOURid
			Left Join mCompany c on c.wCompNo = ISNULL(i.wCompNo, siou.wCompNo)
			Left JOin mCage cg on cg.wCageCode = ISNULL(i.wCageCodeIn, siou.wCageCodeIn)
		WHERE ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1
			And (@pOutStandOnly = 'N' Or (@pOutStandOnly = 'Y' And ip.wStatus = 'O'))
			--And ip.wAgentCodeIn = @pAgentCodeIn
			And (@pIOURid=0 or (@pIOURid != 0 And ip.wIOURid = @pIOURid))
			--And (@pLocation =''  or c.wLocation =@pLocation)
			And (@pLocation In ('', 'macau') or c.wLocation =@pLocation)
			And ip.wMType = @pMType
		GROUP BY ip.wAgentCodeIn, ip.wAgentCode, c.wCompNo, c.wCName, cg.wCageCodeIn, cg.wCName,
			c.wSortSeq, isnull(ip.wIOURid,0), isnull(i.wRefNo,''), isnull(siou.wRefNo,''), ip.wMType,ip.wCurrCode
		HAVING sum(isnull(ip.wOutstandamt,0)) <> 0 		
		)
		SELECT TOP 1 * FROM cteResult
				ORDER BY wCompNo, wCageCodeIn, wRefNo;

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END



GO
