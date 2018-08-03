SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	上下數報表
*/
 CREATE PROCEDURE [dbo].[spqGetWinLoss]
 (
	-- exec spqGetWinLoss 'macau','mac01', 16, '', '09/01/2012', '09/10/2012', 0, 'V', 'N'
	-- exec spqGetWinLoss 16, '', '09/01/2012', '09/10/2012', 0, '', 'N'
	-- exec spqGetWinLoss 'macau','mac01', 16, '', '09/01/2012', '09/10/2012', 0, '', 'Y'
	-- exec spqGetWinLoss '','', 0, '', '06/01/2014', '07/01/2014', 0, '', 'N'
	--ZU
	-- exec spqGetWinLoss 'macau','mac01', 21, '', '04/01/2014', '04/29/2014', 0, 'ZU', 'N'
	

	@pLocation		VARCHAR(50),
	@pLocationGrp 	varchar(15),
	@pCompNo		INT,
	@pAgentCode		NVARCHAR(20),
	@pFDate			DATE,
	@pTDate			DATE,
	@pAmt			NUMERIC(18,4),
	@pLineGrp 		nvarchar(10),
	@pIncludeOthLineGrp nvarchar(10)
 )
 AS
 BEGIN
    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
    --------------------------------------------------------------------------------------
	declare @sYearMth varchar(6), @sCompNo int
	Set @sCompNo = (CASE WHEN @pCompNo = 0 then 10 ELSE @pCompNo END)
	Select @sYearMth=wYear+wMonth From mSettlePeriod Where wCompNo =@sCompNo And @pTDate between wStartDate and wEndDate;	
	--------------------------------------------------------------------------------------
    -- Get Line Group Info
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '' AND @pIncludeOthLineGrp = 'N')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
	END
	ELSE IF (@pLineGrp = '' AND @pIncludeOthLineGrp = 'Y')
	BEGIN
		SET @sInclude = 0;
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
	--SELECT * from @sLineGrpLst; return;
	--------------------------------------------------------------------------------------
	SET @pAmt = @pAmt * 10000 
	SELECT a.RowID, r.wCompNo  AS rCompNo, c.wCName AS rCompName,
		a.wDate AS rDate,isnull(mc.wCustCName,'') AS rCustName,wCapitalRemark AS rCapitalRemark,
			wLeaveRemark AS rLeaveRemark, a.wLikeRemark AS rLikeRemark, wStartTime AS rStartTime, 
			ISNULL(wEndTime,GETDATE()) AS rEndTime, wAgentCode AS rAgentCode, wAgentCode_Display AS rAgentCode_Display, r.wAgentCodeIn AS rAgentCodeIn,
			ag.wAgentCode_Old as rAgentCode_Old,
			ag.wCName  AS rName,
			a.wWinLoss/10000 AS rWinLoss, cast((a.wWinLoss*a.wFxRate)/10000 as numeric(24,10)) AS rWinLossHKD, a.wStatus AS rStatus, a.wCustRemark AS rCustRemark,a.wCurrCode
	FROM eCustWinLossTran a 
			inner JOIN eRollTran r ON a.wRollTranNo = r.wTranNo 
			inner JOIN mAgent ag ON r.wAgentCodeIn = ag.wAgentCodeIn   
			inner JOIN mCompany c ON a.wCompNo = c.wCompNo 
			left JOIN mTable t ON a.wTableCodeIn = t.wTableCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp, ag.wViewGrp)
			LEFT JOIN mCustomer mc on a.wCustomerRid=mc.RowID
			--left join mCage ca on ca.wCageCodeIn = r.wCageCodeIn 
	WHERE (@pCompNo = 0 or a.wCompNo=@pCompNo) 
	AND abs(a.wWinLoss) >= @pAmt 
	AND (@pAgentCode = '' or ag.wAgentCode = @pAgentCode or ag.wAgentCode_Old = @pAgentCode)
	AND a.wDate BETWEEN @pFDate AND @pTDate --or (a.wEndTime is not null and a.wEndTime between @pFDate AND @pTDate) )
    AND a.wDate BETWEEN @pFDate AND @pTDate --or (a.wEndTime is not null and a.wEndTime between @pFDate AND @pTDate) )
	And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
	And (@pLocation = '' or c.wLocation = @pLocation)
	And (@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)
	AND ISNULL(r.wShowType,'') in ('','BX','E')	
	order by ag.wAgentCode, a.wStartTime 
 END
GO
