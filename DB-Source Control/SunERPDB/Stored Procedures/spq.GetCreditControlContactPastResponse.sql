SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlContactPastResponse]
/*
	Description:
	************
	This SP used to get the past responses of CreditControlContact 
	過往回應 SP

	拎當日之前的回應記錄

	Remarks: 
	********
	
	Example Execution:
	******************
		exec [spq].[GetCreditControlContactPastResponse] '1000010317', 'Y'
		exec [spq].[GetCreditControlContactPastResponse] '1000010317', 'N'
	*/
    @pAgentCodeIn VARCHAR(14),
	@pIsShowAll	  CHAR(1) = 'N'
AS
BEGIN
    SET NOCOUNT ON;

	--DECLARE @sResult TABLE
	--(
	--	RowNum			BIGINT,
	--	ResponseDate	DATE, -- 日期
	--	Response		NVARCHAR(1000) -- 回應內容
	--)
	--SELECT * FROM @sResult; RETURN

	DECLARE 
	@slatestContactDate DATE,
	@sAgentCodeIn  VARCHAR(14) = @pAgentCodeIn,
	@sIsShowAll		CHAR(1) = @pIsShowAll

	CREATE TABLE #sAllResponse (
		RowNum			INT,
		ResponseDate	DATE, -- 日期
		Response		NVARCHAR(1000), -- 方案內容
		UpdDT			DATETIME2(7)
	)

	-- get latest ContactDate
	SELECT 
	@slatestContactDate = ccc.ContactDate
	FROM dbo.CreditControlContact ccc
	WHERE
	ccc.AgentCodeIn = @sAgentCodeIn
	AND 
	ccc.RecStatus = 'A'

	INSERT INTO #sAllResponse
	(
	    RowNum,
	    ResponseDate,
	    Response,
	    UpdDT
	)
	SELECT 
	ROW_NUMBER() OVER (PARTITION BY ContactDate ORDER BY UpdDT DESC) AS RowNum,
	ccc.ContactDate,
	ccc.Response,
	ccc.UpdDT

	FROM dbo.CreditControlContact ccc
	WHERE 
	--ccc.ContactDate < @slatestContactDate
	--AND 
	ccc.AgentCodeIn = @sAgentCodeIn


	IF @sIsShowAll = 'Y'
	BEGIN
		;WITH cteAllResponse AS (
				SELECT 
				ROW_NUMBER() OVER( ORDER BY ResponseDate) AS RowNum,
                sar.ResponseDate,
                sar.Response,
                sar.UpdDT 
				FROM #sAllResponse sar
				WHERE RowNum = 1
		)
		
		SELECT
		RowNum,
		ResponseDate,
		Response
		FROM cteAllResponse ccc
		ORDER BY ccc.RowNum DESC
		
	END 
	ELSE 
	IF @sIsShowAll = 'N' BEGIN

		;WITH cteAllResponse AS (
				SELECT 
				ROW_NUMBER() OVER( ORDER BY ResponseDate) AS RowNum,
                sar.ResponseDate,
                sar.Response,
                sar.UpdDT 
				FROM #sAllResponse sar
				WHERE RowNum = 1
		)
		
		SELECT TOP 6 
		RowNum,
		ResponseDate,
		Response
		FROM cteAllResponse ccc
		ORDER BY ccc.RowNum DESC


	END




	IF OBJECT_ID('tempdb..#sAllResponse') IS NOT NULL
		DROP TABLE #sAllResponse
	


END
GO
