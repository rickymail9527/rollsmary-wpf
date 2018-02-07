ALTER PROCEDURE [spq].[GetShowTicketBookingInfoByBookingId]
    (
		@pBookingRid BIGINT,
		@pwLangCd varchar(10) = 'en-gb'	,
		@pPageSize INT = 999,
	    @pPageNum INT = 1
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here	
	WITH tResult AS (
		SELECT DISTINCT
					 1 AS wSeqNo	 
			,stb.[RowID]
			,stb.[wBookingRid]
			,stb.[wShowRid]
			,stb.[wOrderNo]
			,eb. [wDebitDt]
			,stb.[wTravelAgencyRid]
			,stb.[wSupplier]
			,stb.[wShowDt]
			,stb.[wCurrCode]
			,stb.[wTotalAmt]
			,stb.[wExpenseAmt]
			,stb.[wTotalCost]
			,stb.[wPaymentMethod]
			,stb.[wRecieptNo]
			,stb.[wUseBlackCard]
			,stb.[wRemark]
			,stb.[wStatus]
			,stb.[wBookingShowStatus]
			,stb.[wCrtBy]
			,stb.[wCrtDt]
			,stb.[wUpdBy]
			,stb.[wUpdDt]
			,ms.wName as showName
			,ms.wPerformanceDt as showPerformaceDate
			,eb.[wReqDepartment] AS requestedDepartment
			,'' AS requestedServiceCounter
			,CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName
			,CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName
			,SC.wName AS wDebitServiceCounterName
		,CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName
		,CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
        FROM    dbo.eBookingShow stb
		INNER JOIN dbo.mShow ms	on ms.RowID = stb.wShowRid
		INNER JOIN dbo.eBooking eb on eb.RowID = stb.wBookingRid
		INNER JOIN  [RollsMary].[dbo].[mUsr] usr on   usr.RowID=stb.wUpdBy
		INNER JOIN [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=stb.wCrtBy		
		INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
		INNER JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
		INNER JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
		 WHERE   
		( 
		   @pBookingRid = stb.wBookingRid
        )
		),tCount AS (
		    SELECT wRecordCount = COUNT(*) FROM tResult
	          )
	       SELECT tResult.*, wRecordCount
		   FROM tResult,tCount
		    ORDER BY wUpdDt Desc
		   OFFSET @pPageSize * (@pPageNum - 1) ROWS
		   FETCH NEXT @pPageSize ROWS ONLY;
    END