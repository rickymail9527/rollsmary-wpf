SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftTranRedemption]
/*禮品換領*/
	@pAgentCodeIn varchar(14),
	@pEventDtlRid bigint = 0,
	@pPageSize INT = 20,
	@pPageNum INT = 1
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllGiftTranRedemption AS (
	   SELECT RowID, wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftRid, wValue, wUpdBy, wUpdDt, wIsVoid 
	   FROM dbo.eGiftTranRedemption AS egtr WITH (NOLOCK)
	--    UNION ALL
	--    SELECT RowID, wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftRid, wValue, wUpdBy, wUpdDt, wIsVoid 
	--    FROM arch.vwGiftTranRedemption AS vgtr WITH (NOLOCK)
	),
	cteData
	AS (
		SELECT
			egtr.RowID,
			egtr.wCurDateTime,
			egtr.wAgentCodeIn,
			egtr.wEventDtlRid,
			egtr.wGiftRid,
			egtr.wValue,
			egtr.wUpdBy,
			egtr.wUpdDt,
			egtr.wIsVoid,
			mg.wName AS wGiftName,
			u.wCName AS wUpdByCName
		FROM 
			cteAllGiftTranRedemption egtr
		INNER JOIN 
			dbo.mGift mg ON egtr.wGiftRid = mg.RowID
		INNER JOIN
			mAgent a ON a.wAgentCodeIn = egtr.wAgentCodeIn
		LEFT OUTER JOIN 
			dbo.mUsr AS u WITH ( NOLOCK ) ON egtr.wUpdBy = u.RowID
		WHERE 
			egtr.wAgentCodeIn = @pAgentCodeIn
		AND  
			egtr.wEventDtlRid = @pEventDtlRid
		AND egtr.wIsVoid <> 'Y'
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.*, wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY wCurDateTime DESC-- OFFSET @pPageSize * (@pPageNum - 1) ROWS

	--FETCH NEXT @pPageSize ROWS ONLY
	
END
GO
