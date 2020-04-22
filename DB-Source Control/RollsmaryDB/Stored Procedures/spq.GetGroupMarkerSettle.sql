SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetGroupMarkerSettle]
(
	/*
		EXEC [spq].[GetGroupMarkerSettle] '','','','',''
	*/
	@pAgentCodeIn varchar(14),
	@pCurrCode VARCHAR(3),
	@pYearMth VARCHAR(6),
	@pStatus CHAR(1),			-- O | C | T
	@pLocationGrp VARCHAR(30) = '',
	@pPageNum AS INT = 1,
    @pPageSize AS INT = 20
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheGroupMarkerSettle VARCHAR(1);

	SET @sTable = 'eGroupMarkerSettle';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheGroupMarkerSettle OUTPUT;

	;WITH cteAllGroupMarkerSettle AS (
	   SELECT RowID, wLocationGrp, wCurDateTime, wYearMth, wAgentCodeIn, wCurrCode, wStatus, wRolling, wWinLoss, wTips,
	   wSettleAmount, wCompSettleAmt, wGrpSettleAmt, wGuid, wRollBackGuid, wUpdBy, wUpdDt, wAuthBy 
	   FROM dbo.eGroupMarkerSettle AS egms WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wLocationGrp, wCurDateTime, wYearMth, wAgentCodeIn, wCurrCode, wStatus, wRolling, wWinLoss, wTips,
	   wSettleAmount, wCompSettleAmt, wGrpSettleAmt, wGuid, wRollBackGuid, wUpdBy, wUpdDt, wAuthBy  
	   FROM arch.vwGroupMarkerSettle AS vgms WITH (NOLOCK) WHERE @sUseArcheGroupMarkerSettle = 'Y'
	), 
	cteData AS(
		SELECT 
		egms.RowID
		--,egms.wCompNo
		,egms.wLocationGrp
		,egms.wCurDateTime
		,egms.wYearMth
		,egms.wAgentCodeIn
		,egms.wCurrCode
		,egms.wStatus
		,egms.wRolling
		,egms.wWinLoss
		--,egms.wRealWinLoss
		,egms.wTips
		--,egms.wRealTips
		,egms.wSettleAmount
		,egms.wCompSettleAmt
		,egms.wGrpSettleAmt
		--,egms.wExtGrpProfitRate
		,egms.wGuid
		,egms.wRollBackGuid
		,egms.wUpdBy
		,egms.wUpdDt
		,egms.wAuthBy
		,ma.wAgentCode
		,ma.wAgentCode_Display
		,ISNULL(usr1.wCName,'') As wUpdByCName
		,ISNULL(usr2.wCName, '') AS wAuthByCName
		FROM cteAllGroupMarkerSettle egms
		INNER JOIN dbo.mAgent ma ON 
		egms.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN mUsr usr1
		ON usr1.RowID = egms.wUpdBy
		LEFT JOIN mUsr usr2
		ON usr2.RowID = egms.wAuthBy
		WHERE (ISNULL(@pYearMth,'') = '' OR egms.wYearMth = @pYearMth)
		AND (ISNULL(@pAgentCodeIn,'') = '' OR egms.wAgentCodeIn = @pAgentCodeIn)
		AND (ISNULL(@pCurrCode,'') = '' OR egms.wCurrCode = @pCurrCode)
		AND (ISNULL(@pStatus,'') = '' OR egms.wStatus = @pStatus)
		AND (ISNULL(@pLocationGrp,'') = '' OR egms.wLocationGrp = @pLocationGrp)
	),
                cteCnt
                  AS ( SELECT   COUNT(cd.RowID) AS wRecordCount
                       FROM     cteData cd
                     )
            SELECT  *
            FROM    cteData cd ,
                    cteCnt cc
            ORDER BY 
					cd.wYearMth
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
END

GO
