SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanContactPastResponse_ByRefNo]
/*
	Description:
	************
	This SP used to get the past responses of CashLoanContactDtl 
	過往回應 SP

	拎當日之前的回應記錄

	Remarks: 
	********
	
	Example Execution:
	******************
		exec [spq].[GetCashLoanContactPastResponse_ByRefNo] 'A146156', 'Y'
	*/
    @pRefNo VARCHAR(15),
	@pIsShowAll	  CHAR(1) = 'N'
AS
BEGIN
    SET NOCOUNT ON;

	--DECLARE @sResult TABLE
	--(
	--	RowNum			BIGINT,
	--	ResponseDate	DATE, -- 日期
	--	Response		NVARCHAR(2000) -- 回應內容
	--)
	--SELECT * FROM @sResult; RETURN

	DECLARE
	@sRefNo  VARCHAR(15) = @pRefNo,
	@sIsShowAll		CHAR(1) = @pIsShowAll

	CREATE TABLE #sAllResponse (
		RowNum			INT,
		ResponseDate	DATE, -- 日期
		Response		NVARCHAR(2000) -- 方案內容

	)



	INSERT INTO #sAllResponse
	(
		RowNum,
	    ResponseDate,
	    Response
	)
	SELECT 
	ROW_NUMBER() OVER (PARTITION BY clcd.RecStartDate ORDER BY clcd.UpdDT DESC) AS RowNum,
	clcd.RecStartDate AS ResponseDate,
	clcd.RecRemark AS Response

	FROM dbo.CashLoanContact ccc
	INNER JOIN dbo.CashLoanContactDtl AS clcd
		ON ccc.RowID = clcd.ContactRID
	WHERE 
	ccc.RefNo = @sRefNo
	AND
    clcd.RecType = 'RESPONSE'


	IF @sIsShowAll = 'Y'
	BEGIN
		;WITH cteAllResponse AS (
				SELECT 
				ROW_NUMBER() OVER( ORDER BY ResponseDate) AS RowNum,
                sar.ResponseDate,
                sar.Response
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
                sar.Response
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
