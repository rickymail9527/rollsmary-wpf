SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetTripCentreList]
	/*
	
	Description:
	************
	OP# 44889 [CRM] 旅程及旅程管理
	SUNPPL 旅程 list SP

	Remarks: 
	********
	


	Example Execution:
	******************
	exec [apiGet].[SUNCRM_GetTripCentreList] '1000031235'
	
	*/
	@pAgentCodeIn		VARCHAR(14)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE
	@sAgentCodeIn		VARCHAR(14) = @pAgentCodeIn
	


	/*
	DECLARE @sResult TABLE (
		RowID		BIGINT,
		RecTitle	NVARCHAR(100),
		RefNo		VARCHAR(30),
		StartDate	DATE,
		EndDate		DATE,
		CustName	NVARCHAR(50),
		Remark		NVARCHAR(2000),
		RecStatus	VARCHAR(20)
	)

	SELECT * from @sResult;
	RETURN;
	--*/
	

	CREATE TABLE #sResult (
		RowID		BIGINT,
		RecTitle	NVARCHAR(100),
		RefNo		VARCHAR(30),
		StartDate	DATE,
		EndDate		DATE,
		CustName	NVARCHAR(50),
		Remark		NVARCHAR(2000),
		RecStatus	VARCHAR(20)
	)
	

	INSERT INTO #sResult
	(
	    RowID,
	    RecTitle,
	    RefNo,
	    StartDate,
	    EndDate,
	    CustName,
	    Remark,
	    RecStatus
	)
	VALUES
	(   1,         -- RowID - bigint
	    N'RecTitle 試野',       -- RecTitle - nvarchar(100)
	    'TRIP00000001',        -- RefNo - varchar(30)
	    CAST(dbo.fnUTC8Now() AS DATE), -- StartDate - date
	    CAST(DATEADD(DAY, 4, dbo.fnUTC8Now()) AS DATE), -- EndDate - date
	    N'客人名',       -- CustName - nvarchar(50)
	    N'remark test',       -- Remark - nvarchar(2000)
	    'PENDING'         -- RecStatus - varchar(20)
	    )
	

	SELECT 
	sr.RowID,
    sr.RecTitle,
    sr.RefNo,
    sr.StartDate,
    sr.EndDate,
    sr.CustName,
    sr.Remark,
    sr.RecStatus
	FROM #sResult AS sr
	
	
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult


END
GO
