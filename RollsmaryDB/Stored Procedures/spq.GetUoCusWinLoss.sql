SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
	
	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn from dbo.eRollTran WITH (nolock)
	), cteAllCustWinLossTran AS (
		SELECT RowID, wRealStartTime, wRealEndTime, wWinLoss, wCurrCode, wRollTranNo, wCompNo, wCustomerRid 
		FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRealStartTime, wRealEndTime, wWinLoss, wCurrCode, wRollTranNo, wCompNo, wCustomerRid  
		FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
	)
	SELECT  cwt.RowID,ISNULL(mc.wCustCName, N'') AS wCustName,c.wCName AS wCompCName,cwt.wRealStartTime,
			cwt.wRealEndTime,cwt.wWinLoss,a.wAgentCodeIn,cwt.wCurrCode,c.wLocationGrp AS wCompLocationGrp
	FROM    cteAllCustWinLossTran AS cwt LEFT OUTER JOIN
			cteAllRollTran AS rt ON cwt.wRollTranNo = rt.wTranNo LEFT OUTER JOIN
			dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mCompany AS c WITH (NOLOCK) ON c.wCompNo = cwt.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON cwt.wCustomerRid = mc.RowID
	WHERE a.wAgentCodeIn = @pAgentCodeIn AND 
	      (cwt.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '') AND
	      (c.wLocationGrp = @pLocationGrp OR ISNULL(@pLocationGrp,'') = '')  AND
	      ISNULL(cwt.wRealStartTime, @_now) >= @pDate AND
	      ISNULL(cwt.wRealStartTime, @_now) < @_dateNext
END
GO
