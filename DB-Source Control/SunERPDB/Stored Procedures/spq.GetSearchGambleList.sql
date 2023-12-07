SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSearchGambleList]
	/*
	
	Description:
	************
	OP# 44889 [CRM] 旅程及旅程管理
	旅程 search 博彩記錄 POP UP
	
	
	Remarks: 
	********
	


	Example Execution:
	******************
	EXEC [spq].[GetSearchGambleList] @pJson = '{"startDate":"","endDate":"","refNo":"","compNo":10}'

	*/
	@pJson			NVARCHAR(MAX)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT,
		RefNo			VARCHAR(30),
		RefTable		VARCHAR(50),
		RefRID			BIGINT,
		CompCName		NVARCHAR(30),
		CardCode		NVARCHAR(5),
		AgentName		NVARCHAR(50),
		CapitalAmt		NUMERIC(18,4),
		WinLoss			NUMERIC(18,4),
		RollingAmt		NUMERIC(18,4),
		CommAmt			NUMERIC(18,4),
		BonusShareAmt	NUMERIC(18,4),
		EndDate			DATE,  -- 完成時間
		RecStatusDisplay		NVARCHAR(30)
	)

	SELECT * from @sResult;
	RETURN;
	--*/
	
	CREATE TABLE #sResult (
		RowID			BIGINT,
		RefNo			VARCHAR(30),
		RefTable		VARCHAR(50),
		RefRID			BIGINT,
		CompCName		NVARCHAR(30),
		CardCode		NVARCHAR(5),
		AgentName		NVARCHAR(50),
		CapitalAmt		NUMERIC(18,4),
		WinLoss			NUMERIC(18,4),
		RollingAmt		NUMERIC(18,4),
		CommAmt			NUMERIC(18,4),
		BonusShareAmt	NUMERIC(18,4),
		EndDate			DATE,  -- 完成時間
		RecStatusDisplay		NVARCHAR(30)
	
	)
	

	
	INSERT INTO #sResult
	(
	    RowID,
	    RefNo,
		RefTable,
		RefRID,
		CompCName,
		CardCode,
	    AgentName,
	    CapitalAmt,
	    WinLoss,
	    RollingAmt,
	    CommAmt,
	    BonusShareAmt,
	    EndDate,
	    RecStatusDisplay
	)
	VALUES
	(   1,         -- RowID - bigint
	    'ATA00000001',        -- RefNo - varchar(30)
		'eRollTran',
		1 ,
		N'星際',
		'A', -- CardCode - nvarchar(5)
	    N'出碼人 1',       -- AgentName - nvarchar(50)
	    2,      -- CapitalAmt - numeric(18, 4)
	    3,      -- WinLoss - numeric(18, 4)
	    1,      -- RollingAmt - numeric(18, 4)
	    0,      -- CommAmt - numeric(18, 4)
	    0,      -- BonusShareAmt - numeric(18, 4)
	    GETDATE(), -- EndDate - date
	    N'離場'         -- RecStatusDisplay - NVARCHAR(30)
	    )

	SELECT 
	sr.RowID,
    sr.RefNo,
	sr.RefTable,
	sr.RefRID,
	sr.CompCName,
    sr.CardCode,
    sr.AgentName,
    sr.CapitalAmt,
    sr.WinLoss,
    sr.RollingAmt,
    sr.CommAmt,
    sr.BonusShareAmt,
    sr.EndDate,
    sr.RecStatusDisplay
	FROM #sResult AS sr	
	
	
	
	
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult


END
GO
