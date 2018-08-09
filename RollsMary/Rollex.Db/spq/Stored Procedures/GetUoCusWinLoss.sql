CREATE PROCEDURE [spq].[GetUoCusWinLoss]
(
	@pAgentCodeIn	varchar(14),
	@pDate			datetime,
	@pCurrCode		varchar(30),
	@pLocationGrp	varchar(30)
)
AS
BEGIN
	DECLARE @_dateNext AS DATETIME = DATEADD(DAY, 1, @pDate),
			@_now AS DATETIME  = DATEADD(HOUR, 8, GETDATE());
			
	SELECT  cwt.RowID,ISNULL(mc.wCustCName, N'') AS wCustName,c.wCName AS wCompCName,cwt.wRealStartTime,
			cwt.wRealEndTime,cwt.wWinLoss,a.wAgentCodeIn,cwt.wCurrCode,c.wLocationGrp AS wCompLocationGrp
	FROM    dbo.eCustWinLossTran AS cwt LEFT OUTER JOIN
			dbo.eRollTran AS rt ON cwt.wRollTranNo = rt.wTranNo LEFT OUTER JOIN
			dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mCompany AS c WITH (NOLOCK) ON c.wCompNo = cwt.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON cwt.wCustomerRid = mc.RowID
	WHERE a.wAgentCodeIn = @pAgentCodeIn AND 
	      (cwt.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '') AND
	      (c.wLocationGrp = @pLocationGrp OR ISNULL(@pLocationGrp,'') = '')  AND
	      ISNULL(cwt.wRealStartTime, @_now) >= @pDate AND
	      ISNULL(cwt.wRealStartTime, @_now) < @_dateNext
END
