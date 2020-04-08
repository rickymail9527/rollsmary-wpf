SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUPenalty]
	@pMType					VARCHAR(5),
	@pCompLocation			VARCHAR(50),
	@pCompLocationGrp		VARCHAR(15),
    @pCurrCode				VARCHAR(3),
	@pCompNo				INT,
	@pCageCodeIn			VARCHAR(14),
	@pActionType			VARCHAR(5),
	@pLineGrp				NVARCHAR(10),
	@pRefNo					VARCHAR(15),
	@pAgentCodeIn			VARCHAR(14),
	@pYearMth				VARCHAR(6),
	@pIsShowCurrentMth		BIT,
	@pShowType				VARCHAR(2),   --A,S,O(所有，已歸還，尚欠費)

	@pPageSize				INT = 20,
	@pPageNum				INT = 1,
	@pMsg					VARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET @pMsg = 'OK';
	WITH cteAllIOUPenalty AS 
     (
	   SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wIOURid, wRefNo, 
	   wCreateDate, wAmount,wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,wBFRemainHKD, wCurrCode,wFxRate,
	   wRtnAmt,wRtnAmtHKD, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, 
	   wDisable_Permanent, wDisable_Current, wInAmt,wInAmtHKD, wOutAmt, wOutAmtHKD,wSettleTranNo, wTotSettleAmt, wTotSettleAmtHKD,
	   wItemType, wRemark, wUpdBy, wUpdDt, wStatus, wActionType, wLastSettleDate, wPenaltyRID, wSystem, wMType, wSettleType
	   FROM dbo.eIOUPenalty AS eip WITH (nolock)
	   UNION ALL
	   SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wIOURid, wRefNo, 
	   wCreateDate, wAmount,wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,wBFRemainHKD, wCurrCode,wFxRate,
	   wRtnAmt,wRtnAmtHKD, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, 
	   wDisable_Permanent, wDisable_Current, wInAmt,wInAmtHKD, wOutAmt, wOutAmtHKD,wSettleTranNo, wTotSettleAmt, wTotSettleAmtHKD,
	   wItemType, wRemark, wUpdBy, wUpdDt, wStatus, wActionType, wLastSettleDate, wPenaltyRID, wSystem, wMType, wSettleType 
	   FROM arch.vwIOUPenalty AS vip WITH (nolock)
	),
	tViewData AS (
		Select  
			ROW_NUMBER() OVER (ORDER BY b.wCurDateTime DESC) AS wRowNum,
			b.RowID, c.wLocation as wCompLocation,c.wLocationGrp as wCompLocationGrp,b.wCompNo, b.wCageCodeIn, b.wDate, b.wShift, b.wCurDateTime, b.wPeriodCodeIn, b.wTranNo, 
			b.wAgentCodeIn, b.wIOURid, b.wRefNo, b.wCreateDate, b.wAmount,b.wAmountHKD, b.wCreditDays, b.wPenaltyStartDate, b.wBFRemain,b.wBFRemainHKD,
			c.wCurrCode as wCompCurrCode,b.wCurrCode,b.wFxRate,
			b.wRtnAmt,b.wRtnAmtHKD, b.wRtnDate, b.wPenaltyDays, b.wPenaltyRate, b.wCurPenalty,b.wCurPenaltyHKD, b.wRemainAmt,b.wRemainAmtHKD, 
			b.wDisable_Permanent, b.wDisable_Current, b.wInAmt,b.wInAmtHKD, b.wOutAmt, b.wOutAmtHKD,b.wSettleTranNo, b.wTotSettleAmt, b.wTotSettleAmtHKD,
			b.wItemType, b.wRemark, b.wUpdBy, b.wUpdDt, b.wStatus, b.wActionType, b.wLastSettleDate, b.wPenaltyRID,
			b.wSystem, (b.wCurPenalty - b.wTotSettleAmt) as wOutstandAmt,(b.wCurPenaltyHKD - b.wTotSettleAmtHKD) as wOutstandAmtHKD,
			c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
			p.wCName as wUpdCName, p.wName as wUpdEName,		
			a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wLineGrp, a.wViewGrp, a.wAgentCode_Display,
			substring(b.wPeriodCodeIn, 4, 6) as wYearMth, 0 as wUpdExpItem,
			(CASE WHEN b.wDisable_Current =1 THEN '*' ELSE null END) as wDisable_CurrentSign,
			(CASE WHEN b.wDisable_Permanent =1 THEN '*' ELSE null END) as wDisable_PermanentSign,
			substring(bf.wPeriodCodeIn, 4, 6) as wPen_YearMth, bf.wRefNo as wPen_RefNo,		
			bf.wPenaltyDays as wPen_PenaltyDay, bf.wPenaltyRate as  wPen_PenaltyRate, 
			bf.wCurPenalty as wPen_CurPenalty, (bf.wCurPenalty-bf.wTotSettleAmt) as wPen_OutstandAmt,
			bf.wCurPenaltyHKD as wPen_CurPenaltHKDy, (bf.wCurPenaltyHKD-bf.wTotSettleAmtHKD) as wPen_OutstandAmtHKD,
			(CASE WHEN isnull(b.wMType,'') = '' THEN 'IOU' ELSE b.wMType END) as wMType,
			b.wSettleType
		From cteAllIOUPenalty b
		Left Join cteAllIOUPenalty bf on bf.RowID=b.wPenaltyRID
		Left Join mCompany c on c.wCompNo = b.wCompNo
		Left Join mUsr p on p.RowId = b.wUpdBy	
		Left Join mAgent a on a.wAgentCodeIn = b.wAgentCodeIn And upper(a.wType)='AGENT'
	)
    ,tResult AS (
		SELECT
		  tViewData.*
	  FROM tViewData
	  WHERE (ISNULL(@pCompLocation,'') = '' OR wCompLocation = @pCompLocation) 
			AND (ISNULL(@pCompLocationGrp,'') = '' OR wCompLocationGrp = @pCompLocationGrp)
			AND (ISNULL(@pCurrCode,'') = '' OR wCurrCode = @pCurrCode)
			AND (@pCompNo = 0 OR wCompNo = @pCompNo)
			AND (@pCageCodeIn = '0' OR ISNULL(@pCageCodeIn,'') = '' OR wCageCodeIn = @pCageCodeIn)
			AND wActionType = @pActionType
			AND (@pLineGrp = '' OR wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp)
			AND (ISNULL(@pRefNo,'')  = '' OR wRefNo = @pRefNo )
			AND (ISNULL(@pAgentCodeIn,'')  = '' OR wAgentCodeIn = @pAgentCodeIn )
			AND ((@pIsShowCurrentMth = 1 AND wYearMth = @pYearMth) OR (@pIsShowCurrentMth = 0 AND wYearMth <= @pYearMth))
			AND (@pShowType = 'A' OR (@pShowType = 'S' AND wOutstandAmt = 0) OR (@pShowType = 'O' AND wOutstandAmt <> 0 AND wDisable_Current <> 1 AND wDisable_Permanent <> 1))
			AND wMType = @pMType
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wRowNum
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH
GO
