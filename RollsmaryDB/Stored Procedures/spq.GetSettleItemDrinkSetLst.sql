SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetSettleItemDrinkSetLst] (
	@pCompNo INT,
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pLineGrp NVARCHAR(10), --2017-05-15 R#30577 加上wLineGrp處理
	@pPageNum		AS int = 1,
	@pPageSize		AS int = 20

	/*
		版面: 股東組食津設定表
	*/
	/*
		exec [spq].[GetSettleItemDrinkSetLst] 0, '', '', '',1, 20
	*/
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteAllSettleItemDrinkSet AS (
	   SELECT esids.RowID,
			esids.wCompNo,
			esids.wCurrCode,
			esids.wAgentCodeIn,
			esids.wShareGrp,
			esids.wDefaultPoint,
			esids.wStatus,
			esids.wIsDivestment,
			esids.wCrtDt,
			esids.wUpdBy,
			esids.wUpdDt,
			esids.wTerminationDate 
			FROM dbo.eSettleItemDrinkSet AS esids
	   UNION ALL
	   SELECT vsids.RowID,
			vsids.wCompNo,
			vsids.wCurrCode,
			vsids.wAgentCodeIn,
			vsids.wShareGrp,
			vsids.wDefaultPoint,
			vsids.wStatus,
			vsids.wIsDivestment,
			vsids.wCrtDt,
			vsids.wUpdBy,
			vsids.wUpdDt,
			vsids.wTerminationDate
			FROM arch.vwSettleItemDrinkSet AS vsids
	),
	cteSettleItemDrinkSetLst AS (
		SELECT esids.RowID ,
               esids.wCompNo ,
			   ISNULL(mc.wCName, N'集團') AS wCompCName ,
			   mc.wLocation,
               esids.wCurrCode ,
               esids.wAgentCodeIn ,
			   ma.wAgentCode_Display,
               esids.wShareGrp ,
               esids.wDefaultPoint ,
               esids.wStatus ,
               esids.wIsDivestment ,
               esids.wUpdBy ,
			   mu.wCName AS wUpdByCName ,
			   esids.wCrtDt,
			   esids.wTerminationDate,
               esids.wUpdDt
		FROM cteAllSettleItemDrinkSet esids
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = esids.wAgentCodeIn
		LEFT JOIN dbo.mCompany mc
			ON mc.wCompNo = esids.wCompNo
		LEFT JOIN dbo.mUsr mu
			ON mu.RowID = esids.wUpdBy
		WHERE esids.wAgentCodeIn <> ''
			AND (
				esids.wCompNo = @pCompNo
				OR @pCompNo = 0
				)
			AND (
				esids.wAgentCodeIn = @pAgentCodeIn
				OR @pAgentCodeIn = ''
				)
			AND (
				esids.wCurrCode = @pCurrCode
				OR @pCurrCode = ''
				)
			AND esids.wStatus = 'O'
			AND (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-15 R#30577 加上wLineGrp處理
	), cteCount AS (
		SELECT COUNT(1) AS wRecordCount FROM cteSettleItemDrinkSetLst
	)
	SELECT cacl.RowID ,
           cacl.wCompNo ,
           cacl.wCompCName ,
		   cacl.wLocation,
           cacl.wCurrCode ,
           cacl.wAgentCodeIn ,
           cacl.wAgentCode_Display ,
           cacl.wShareGrp ,
           cacl.wDefaultPoint ,
           cacl.wStatus ,
           cacl.wIsDivestment ,
           cacl.wUpdBy ,
           cacl.wUpdByCName ,
           cacl.wUpdDt ,
           cc.wRecordCount
	FROM cteSettleItemDrinkSetLst AS cacl, cteCount AS cc
	ORDER BY cacl.RowID OFFSET (@pPageNum - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY OPTION (RECOMPILE);
END
GO
