SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 CREATE PROCEDURE [dbo].[spqGetAgWLByGreatThanAmt]
 (
	@pCompNo	INT,
	@pCageCodeIn varchar(14),
	@pFAgentCode	NVARCHAR(20),
	@pTAgentCode	NVARCHAR(20),
	@pFDate			DATETIME,
	@pTDate			DATETIME,
	@pAmt			NUMERIC(18,4),
	@pSearchType	VARCHAR(10),
	@pShift			VARCHAR(1),
	@pLineGrp		NVARCHAR(10)
 )
 AS
 BEGIN

	SET @pAmt = @pAmt * 10000

	--- temp getting CageCodeIn
	DECLARE @sCageCodeIn VARCHAR(14)

	SELECT TOP 1 @sCageCodeIn = mc.wCageCodeIn 
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @pCompNo
	--------------------------------

 
 --	IF @pFAgentCode = ''
	--BEGIN
	--	SET @pFAgentCode = (SELECT MIN(wAgentCode) FROM mAgent)
	--END
	IF @pTAgentCode = ''
	BEGIN
		SET @pTAgentCode = (SELECT MAX(wAgentCode) FROM mAgent)
	END
	
	IF @pSearchType = 'SHIFT'
	BEGIN
			
		SELECT     RowID, rCompNo, rCompName, rCageName, rTableName, rDate, rCustName, rCapitalRemark, rLeaveRemark, rLikeRemark, rStartTime, rRealStartTime, rRealEndTime, 
                      rEndTime, rAgentCode, rAgentCodeIn, rName, rWinLoss, rStatus, rRemark, rGamePlayed
		FROM         vwCustWinLossTran WHERE rCompNo=@pCompNo AND  rAgentCode = @pFAgentCode  
		AND rStartTime BETWEEN DATEADD(DAY,-1,@pFDate) AND @pTDate AND
		((@pLineGrp = '' AND rAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn))) OR rLineGrp = @pLineGrp)  
			
	END
	ELSE IF @pSearchType = 'TOP10'
	BEGIN
			
		SELECT   TOP 10 RowID, rCompNo, rCompName, rCageName, rTableName, rDate, rCustName, rCapitalRemark, rLeaveRemark, rLikeRemark, rStartTime, rRealStartTime, rRealEndTime, 
                      rEndTime, rAgentCode, rAgentCodeIn, rName, rWinLoss, rStatus, rRemark, rGamePlayed
		FROM         vwCustWinLossTran WHERE rCompNo=@pCompNo AND  rAgentCode = @pFAgentCode  
		AND rStartTime < @pTDate AND ((@pLineGrp = '' AND rAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn))) OR rLineGrp = @pLineGrp) ORDER BY rDate DESC
	END
	ELSE
	BEGIN
		 SELECT a.RowID, r.wCompNo AS rCompNo, c.wCName AS rCompName, ca.wCName AS rCageName, t.wTableCName AS rTableName , 
			a.wDate AS rDate,isnull(mc.wCustCName,'') AS rCustName,wCapitalRemark AS rCapitalRemark,
			 wLeaveRemark AS rLeaveRemark, a.wLikeRemark AS rLikeRemark, wStartTime AS rStartTime,  wRealStartTime AS rRealStartTime, wRealEndTime AS rRealEndTime,
			 ISNULL(wEndTime,GETDATE()) AS rEndTime, wAgentCode AS rAgentCode, r.wAgentCodeIn AS rAgentCodeIn,
			 ag.wCName  AS rName,
			 a.wWinLoss/10000 AS rWinLoss, a.wStatus AS rStatus, a.wRemark AS rRemark,
			 DATEDIFF(HOUR,ISNULL(wRealStartTime,wStartTime), ISNULL(wEndTime,GETDATE()) ) AS rGamePlayed
		FROM eCustWinLossTran a 
			 inner JOIN eRollTran r ON a.wRollTranNo = r.wTranNo 
			 inner JOIN mAgent ag ON r.wAgentCodeIn = ag.wAgentCodeIn   
			 inner JOIN mCompany c ON a.wCompNo = c.wCompNo 
			 left JOIN mTable t ON a.wTableCodeIn = t.wTableCodeIn
			 left join mCage ca on ca.wCageCodeIn = r.wCageCodeIn 
			 LEFT JOIN mCustomer mc on a.wCustomerRid=mc.RowID
		WHERE a.wCompNo=@pCompNo AND abs(a.wWinLoss) >= @pAmt AND ag.wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode 
		AND a.wStartTime BETWEEN @pFDate AND @pTDate --or (a.wEndTime is not null and a.wEndTime between @pFDate AND @pTDate) )
		AND ISNULL(r.wShowType,'') in ('','BX','E') AND
        ((@pLineGrp = '' AND r.wAgentCodeIn NOT IN (SELECT r.wAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo, @sCageCodeIn))) OR ag.wLineGrp = @pLineGrp)  --2018-05-16 

		--SELECT     RowID, rCompNo, 'star' as [rCompName], rCageName, rTableName, rDate, rCustName, rCapitalRemark, rLeaveRemark, rLikeRemark, rStartTime, rRealStartTime, rRealEndTime, 
  --                    rEndTime, rAgentCode, rAgentCodeIn, 'Name ' as rName, rWinLoss, rStatus, rRemark, rGamePlayed
		--FROM         vwCustWinLossTran WHERE rCompNo=@pCompNo AND rWinLoss >= @pAmt AND rAgentCode BETWEEN @pFAgentCode AND @pTAgentCode 
		--AND rStartTime  BETWEEN @pFDate AND @pTDate AND ((@pLineGrp = '' AND rAgentCodeIn NOT IN (SELECT rAgentCodeIn FROM dbo.fnCounterExcludeLineGrp(@pCompNo))) OR rLineGrp = @pLineGrp)  
	END
 END
 
 




GO
