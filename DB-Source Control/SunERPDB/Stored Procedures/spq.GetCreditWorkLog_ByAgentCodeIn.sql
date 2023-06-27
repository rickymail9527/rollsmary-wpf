SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditWorkLog_ByAgentCodeIn]
(
	/*		
		版面: 聯絡紀錄 - 信貸日誌
		exec spq.GetCreditWorkLog_ByAgentCodeIn '1000010180', 1, 999

	*/
	@pAgentCodeIn			VARCHAR(14),
	@pPageNum				INT,
	@pPageSize				INT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 	
		@sAgentCodeIn	    varchar(14) = @pAgentCodeIn,
		@sPageSize			INT			= CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
		@sPageNum			INT			= CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	
	/*
    DECLARE @sRtnLst TABLE
    (
		RowID					BIGINT,		
    	AgentCodeIn				VARCHAR(14),		
		RecDate					DATE,
		Remark					NVARCHAR(2000),		
		UpdBy					BIGINT,
		UpdByCName				nvarchar(30),
		UpdDT					DATETIME2(7),
		AttachmentList			NVARCHAR(1000),
		RecordCount				INT
        
	);
	SELECT * FROM @sRtnLst return
	--*/


	CREATE TABLE #sWorkLogList
	(
		RowID					BIGINT,		
    	AgentCodeIn				VARCHAR(14),		
		RecDate					DATE,
		Remark					NVARCHAR(2000),		
		UpdBy					BIGINT,
		UpdByCName				nvarchar(30),
		UpdDT					DATETIME2(7),
		AttachmentList			NVARCHAR(1000) DEFAULT '',
		RecordCount				INT
        
	);

	;WITH cteCreditWorkLog AS (
		SELECT 
			cwl.RowID,
            cwl.AgentCodeIn,
            cwl.RecDate,
            cwl.Remark,            
            cwl.UpdBy,            
			ISNULL(usr.wCName, N'') AS UpdByCName,
			cwl.UpdDT
		FROM dbo.CreditWorkLog cwl
		LEFT JOIN RollsMary.dbo.mUsr usr
			ON cwl.UpdBy = usr.RowID
		WHERE 
			cwl.AgentCodeIn = @sAgentCodeIn
			AND cwl.RecStatus = 'A'
	), tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCreditWorkLog
	)
	INSERT INTO #sWorkLogList
	(
	    RowID,
	    AgentCodeIn,
	    RecDate,
	    Remark,
	    UpdBy,
	    UpdByCName,
	    UpdDT,	 
	    RecordCount
	)
	SELECT 
		ccwl.RowID,
        ccwl.AgentCodeIn,
        ccwl.RecDate,
        ccwl.Remark,
        ccwl.UpdBy,
        ccwl.UpdByCName,
        ccwl.UpdDT,
		cnt.RecordCount
	FROM cteCreditWorkLog ccwl, tCount cnt
	ORDER BY ccwl.RecDate DESC, ccwl.RowID
    OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		   FETCH NEXT @sPageSize ROWS ONLY;


	;WITH cteDocList AS (
		SELECT 
			swll.RowID,
			ed.RowID AS DocRowID,
			ed.wDocName + '.' + ed.wDocExt AS DocName 
		FROM #sWorkLogList swll
		INNER JOIN RollsMary_Doc.dbo.eDocument ed
			ON ed.wRefRID = swll.RowID
			AND ed.wRefTable = 'CreditWorkLog'
			AND ed.wStatus = 'A'
			AND ed.wCategory = 'CREDITCONTROL'
			AND ed.wSizeType = 'O'
	),
	cteDocListDisplay AS (
		SELECT 
			cdl.RowID,
			STRING_AGG(cdl.DocName ,  CHAR(13)+CHAR(10)) WITHIN GROUP (ORDER BY cdl.DocRowID) AS DocNameList
		FROM cteDocList cdl
		GROUP BY cdl.RowID
	)
	UPDATE swll SET swll.AttachmentList = cdld.DocNameList
	FROM #sWorkLogList swll
	INNER JOIN cteDocListDisplay cdld
		ON cdld.RowID = swll.RowID

	SELECT 
		swll.RowID,
        swll.AgentCodeIn,
        swll.RecDate,
        swll.Remark,
        swll.UpdBy,
        swll.UpdByCName,
        swll.UpdDT,
        swll.AttachmentList,
        swll.RecordCount 
	FROM #sWorkLogList swll



	IF OBJECT_ID('tempdb..#sWorkLogList') IS NOT NULL 
		DROP TABLE #sWorkLogList
END



GO
