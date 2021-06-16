
CREATE PROCEDURE [spq].[GetCustWinLossTranByCustomer] (
	@pRowID BIGINT = 0,
	@pCustomerRid bigint = 0,
	@pRollTranNo varchar(14) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT 
	    RowID, -- bigint
	    wCompNo, -- int
	    wCageCodeIn, -- varchar
	    wRollTranNo, -- varchar
	    wDate, -- date
	    wCustName, -- nvarchar
	    wCapitalRemark, -- nvarchar
	    wLeaveRemark, -- nvarchar
	    wCustRemark, -- nvarchar
	    wLikeRemark, -- nvarchar
	    wStartTime, -- datetime2
	    wEndTime, -- datetime2
	    wWinLoss, -- numeric
	    wTableCodeIn, -- varchar
	    wRealStartTime, -- datetime2
	    wRealEndTime, -- datetime2
	    wStatus, -- char
	    wRemark, -- nvarchar
	    wUpdBy, -- bigint
	    wUpdDt, -- datetime2
	    wCapitalAmt, -- numeric
	    wCustomerRid, -- bigint
	    wRollingAmt, -- numeric
	    wBatchNo, -- varchar
	    wCurrCode, -- varchar
	    wFxRate, -- numeric
	    wOperateType, -- varchar
	    wPlayType, -- varchar
	    wRouteUsrID, -- varchar
	    wRouteSessionID, -- varchar
	    wAgentType, -- varchar
		ecwlt.wRelateCustWLTranRID
	FROM dbo.eCustWinLossTran ecwlt
	WHERE (ecwlt.wCustomerRid = @pCustomerRid OR @pCustomerRid = 0) 
	AND (ecwlt.wRollTranNo = @pRollTranNo OR @pRollTranNo = '')
	AND (ecwlt.RowID = @pRowID OR @pRowID = 0 OR ecwlt.wRelateCustWLTranRID = @pRowID) 
END