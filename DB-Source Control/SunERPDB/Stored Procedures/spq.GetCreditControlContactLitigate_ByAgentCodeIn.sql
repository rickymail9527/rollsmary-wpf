SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlContactLitigate_ByAgentCodeIn]
/*
	Description:
	************
	This SP gets the joined records from dbo.CreditControlContact and dbo.CreditControlContactDtl  and filter by RecType = 'ASSET'

	Remarks: 
	********

	Example Execution:
	******************
		exec [spq].[GetCreditControlContactLitigate_ByAgentCodeIn] '2500030538', 1, 20
	*/
    @pAgentCodeIn			VARCHAR(14), -- necessary
	@pPageNum				INT,
    @pPageSize				INT
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		ContactRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		RecDate				Date, -- 日期
		IOUOutstandingTTL	NUMERIC(18, 4)	-- 總簽金額
		IOUOverdue			NUMERIC(18, 4), -- 過期金額
		DayPassed			INT ,-- 天數 
		Penalty				NUMERIC(18, 4), -- 利息
		RecRemark			NVARCAHR(2000), -- 情況
		UpdBy				BIGINT,
		UpdByCName			NVARCAHR(30), -- 經手人
		RecStartDate		Date -- 資產處置日期,
		RecordCount			INT
	)
	*/
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
			@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
			@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	;WITH cteCreditControlContactLitigate AS (
	SELECT ROW_NUMBER() OVER ( PARTITION BY cccd.RecDate ,
											cccd.RecStartDate
							   ORDER BY cccd.UpdDT DESC ) AS RowNum ,
		   cccd.RowID,
		   cccd.ContactRID, 
		   ccc.AgentCodeIn,
		   cccd.RecDate,
		   (ccc.IOUOutstanding + ccc.IOUOutstandingF + ccc.IOUOutstandingY) AS IOUOutstandingTTL,
		   ccc.IOUOverdue,
		   ccc.DayPassed, 	
		   ccc.Penalty,
		   cccd.RecRemark,
		   cccd.UpdBy,
		   cccd.RecStartDate
	FROM   dbo.CreditControlContact ccc
		   INNER JOIN dbo.CreditControlContactDtl cccd ON ccc.RowID = cccd.ContactRID
	WHERE  ccc.AgentCodeIn = @sAgentCodeIn
		   AND cccd.RecType = 'LITIGATE'
	),
	 cteResult AS (
		SELECT
		cccl.RowID,
		cccl.ContactRID, 
		cccl.AgentCodeIn,
		cccl.RecDate,
		cccl.IOUOutstandingTTL,
		cccl.IOUOverdue,
		cccl.DayPassed, 	
		cccl.Penalty,
		cccl.RecRemark,
		cccl.UpdBy,
		ISNULL(mu.wCName, N'') AS UpdByCName,
		cccl.RecStartDate
		FROM cteCreditControlContactLitigate cccl
		LEFT JOIN
    		RollsMary.dbo.mUsr mu ON cccl.UpdBy = mu.RowID
		WHERE cccl.RowNum = 1
		
	), tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteResult
	)

	SELECT
	ctr.RowID,
	ctr.ContactRID, 
	ctr.AgentCodeIn,
	ctr.RecDate,
	ctr.IOUOutstandingTTL,
	ctr.IOUOverdue,
	ctr.DayPassed, 
	ctr.Penalty,
	ctr.RecRemark,
	ctr.UpdBy,
	ctr.UpdByCName,
	ctr.RecStartDate,
	cnt.RecordCount
	FROM cteResult ctr, tCount cnt
	ORDER BY ctr.RecDate desc
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
	FETCH NEXT @sPageSize ROWS ONLY;
END
GO
