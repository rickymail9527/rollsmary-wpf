--GetVwExpTranByFilter

CREATE PROCEDURE [spq].[GetVwExpTranByFilter]
(
	@pLineGrp		AS varchar(50),
	@pCompNo		AS int,
	@bCageCodeIn	AS varchar(15),
	@pAgentCodeIn	AS varchar(14),
	@pExpCode		AS varchar(30),
	@pPrtGrp		AS varchar(5),
	@pFromDate		AS date,
	@pToDate		AS date,
	@pVoucherNo		AS nvarchar(400),
	@pRoomNo		AS nvarchar(200),
	@pExpGroup		AS varchar(10),
	@pExpSite		AS varchar(10),
	@pLocationGrp	AS varchar(15),
	@pCurrCode		AS char(3)
	
)
AS
BEGIN

	SET NOCOUNT ON;
	SET @bCageCodeIn = ISNULL(@bCageCodeIn,'');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pExpCode = ISNULL(@pExpCode,'');
	SET @pPrtGrp = ISNULL(@pPrtGrp,'');
	SET @pVoucherNo = ISNULL(@pVoucherNo,'');
	SET @pRoomNo = ISNULL(@pRoomNo,'');
	SET @pExpGroup = ISNULL(@pExpGroup,'');
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pLocationGrp = ISNULL(@pLocationGrp,'');
	SET @pCurrCode = ISNULL(@pCurrCode,'');
				/*C# code 
				(pCompNo == -1 || pCompNo == 0 || q.wCompNo == (int)pCompNo)
                   && (bCageCodeIn == "" || q.bCageCodeIn == bCageCodeIn)
                   && (pAgentCodeIn == "" || q.wAgentCodeIn == pAgentCodeIn)
                   && (pExpCode == "" || q.wExpTypeCode == pExpCode)
                   && (pFromDate == null || q.wFmDate >= (DateTime)_fromDate)
                   && (pToDate == null || q.wToDate <= (DateTime)_toDate)
                   && (pPrtGrp == "" || q.wPrtGrp == pPrtGrp)
                   && (pVoucherNo == "" || q.wVoucherNo == pVoucherNo)
                   && (pRoomNo == "" || q.wRoomNo.StartsWith(pRoomNo))
                   && (pExpGroup == null || (pExpGroup == "" && q.wExpGroup != "UO") || (pExpGroup != "" && q.wExpGroup == pExpGroup))
                   && (pExpSite == "ALL" || q.wExpSite == pExpSite)
                   && (pLineGrp == "" || q.wLineGrp == pLineGrp || q.wViewGrp == pLineGrp)
                   && (pLocationGrp == "" || q.wCompLocationGrp == pLocationGrp)
                   && (pCurrCode == "" || q.wCurCode == pCurrCode)*/
	SELECT * 
		FROM [dbo].vwExpTran AS e
			WHERE (@pCompNo = -1 OR @pCompNo = 0 OR e.wCompNo = @pCompNo) AND
				 (@bCageCodeIn = '' OR e.bCageCodeIn = @bCageCodeIn) AND 
				 (@pAgentCodeIn = '' or E.wAgentCodeIn = @pAgentCodeIn) AND
				 (@pExpCode = '' OR E.wExpTypeCode = @pExpCode) AND
				 (@pFromDate IS NULL OR e.wFmDate > = @pFromDate) AND 
				 (@pToDate IS NULL OR e.wToDate <= @pToDate) AND
				 (@pPrtGrp = '' OR e.wPrtGrp = @pPrtGrp) AND
				 (@pVoucherNo = '' OR e.wVoucherNo = @pVoucherNo) AND
				 (@pRoomNo = '' OR e.wRoomNo LIKE  @pRoomNo+'%') AND
				 (@pExpGroup IS NULL OR (@pExpGroup = '' AND e.wExpGroup <> 'UO') OR (@pExpCode <> '' AND e.wExpGroup = @pExpCode) ) AND
				 (@pExpSite = 'ALL' OR e.wExpSite = @pExpSite) AND
				 (@pLineGrp = '' OR e.wLineGrp = @pLineGrp OR e.wViewGrp = @pLineGrp) AND
				 (@pLocationGrp = '' OR e.wCompLocationGrp = @pLocationGrp) AND
				 (@pCurrCode = '' OR e.wCurCode = @pCurrCode);					
	
	
END


GO



CREATE PROCEDURE  [spq].[GetSettlePeriodByCompNoYearMth]
(
	@pCompNo	AS int,
	@pYearMth	AS varchar(6)
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT * FROM 
		[dbo].[mSettlePeriod] 
		WHERE wCompNo = @pCompNo AND wYear + wMonth = @pYearMth;

END

GO



-- spq.GetMAgentKiosk 'AA1'
CREATE PROCEDURE [spq].[GetMAgentKiosk]
(
	@pAgentCode	as nvarchar(20)
)
AS
BEGIN
--mAgent.Where(q => (q.wAgentCode == pAgentCode || q.wAgentCode_Old == pAgentCode ||
 --q.wAgentCode_Src == pAgentCode || q.wAgentCodeIn == pAgentCode) && q.wType == "AGENT")
	SELECT * FROM mAgent
		WHERE  (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR wAgentCode_Src = @pAgentCode OR wAgentCodeIn = @pAgentCode) AND
			(wType = 'AGENT');
END

GO