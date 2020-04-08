SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetCountUpdatedRollTran_PLACE] (
	@pLatestUpdateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
		wTranNo
	INTO 
		#sRollTran
	FROM 
		eRollTran rt (NOLOCK)
	WHERE 
		rt.wUpdDt > @pLatestUpdateTime
           
    SELECT
		rtd.wCompNo,
		COUNT(*) AS wCount
    FROM 
		#sRollTran rt
	INNER JOIN
		eRollTranDtl rtd (NOLOCK) ON rt.wTranNo = rtd.wTranNo
    GROUP BY
		rtd.wCompNo;

	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
		DROP TABLE #sRollTran
END;
GO
