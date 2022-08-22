SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetCustWinLossTranByCustomer] (
	@pRowID BIGINT = 0,
	@pCustomerRid BIGINT = 0,
	@pRollTranNo VARCHAR(14) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;
	;WITH cteAllCustWinLossTran AS (
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wRollTranNo,
			wDate,
			wCustName,
			wCapitalRemark, 
			wLeaveRemark, 
			wCustRemark, 
			wLikeRemark, 
			wStartTime, 
			wEndTime, 
			wWinLoss,
			wTableCodeIn,
			wRealStartTime,
			wRealEndTime, 
			wStatus,
			wRemark,
			wUpdBy,
			wUpdDt,
			wCapitalAmt,
			wCustomerRid,
			wRollingAmt,
			wBatchNo,
			wCurrCode,
			wFxRate,
			wOperateType,
			wPlayType, 
			wRouteUsrID, 
			wRouteSessionID, 
			wAgentType,
			wRelateCustWLTranRID 
		FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		WHERE ecwlt.wRollTranNo = @pRollTranNo
		
		UNION ALL
		
		SELECT RowID,
			wCompNo,
			wCageCodeIn,
			wRollTranNo,
			wDate,
			wCustName,
			wCapitalRemark, 
			wLeaveRemark, 
			wCustRemark, 
			wLikeRemark, 
			wStartTime, 
			wEndTime, 
			wWinLoss,
			wTableCodeIn,
			wRealStartTime,
			wRealEndTime, 
			wStatus,
			wRemark,
			wUpdBy,
			wUpdDt,
			wCapitalAmt,
			wCustomerRid,
			wRollingAmt,
			wBatchNo,
			wCurrCode,
			wFxRate,
			wOperateType,
			wPlayType, 
			wRouteUsrID, 
			wRouteSessionID, 
			wAgentType,
			wRelateCustWLTranRID  
		FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
		WHERE vcwlt.wRollTranNo = @pRollTranNo
	)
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
		wRelateCustWLTranRID
	FROM cteAllCustWinLossTran wl
	WHERE (wl.wCustomerRid = @pCustomerRid OR @pCustomerRid = 0) 
		AND (wl.RowID = @pRowID OR @pRowID = 0 OR wl.wRelateCustWLTranRID = @pRowID) 

END
GO
