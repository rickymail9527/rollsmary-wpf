SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetAgentIOURateDiffCommission]
(
/*
OP#21934 
1.17 [一熊API] 特批佣金差額
 exec [apiGet].[GetAgentIOURateDiffCommission] '9500028921','201808'
 		exec [spq].[GetAgentPointAndCommByYearMth] '9500028921', '201808'
*/
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	--FOR DBML
	/*
	declare @sRtnList as TABLE
	(
		wAgentCodeIn		varchar(14),
		wCurrCode			varchar(3),
		wCurrCode_TT		varchar(50),
		wDiffComm			numeric(18,4)
	);
	SELECT *  FROM @sRtnList;
	return;
	*/
	DECLARE
    	@sAgentCodeIn varchar(14);

	DECLARE @sCurrLst AS TABLE
	(
		wCurrCode VARCHAR(3)
	);



	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	
    SET @sAgentCodeIn = @pAgentCodeIn

	INSERT INTO @sCurrLst VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')

		-- User Assigned YYYYMM
	--If @pYearMth !=''
	If @pYearMth !='' and @pYearMth!=CONVERT(varchar(6),Getdate(), 112)
	begin
		Set @sCutOffDate= dateadd(day, -1, dateadd(month, 1, convert(datetime, @pYearMth+'01', 112)))
	end
	else
	begin
		-- Get Current Date of Shift
		Set @sCutOffDate = CONVERT(date, Getdate())
	end

	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);

	--Get Comm
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchSettleTran_TryRun VARCHAR(1),
			@sUseArchAgentCommDrinkDtl VARCHAR(1),
			@sUseArchRollTran VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                @pDateTime = @sDateTime,	 -- varchar(20)
						@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

	SET @sTable = 'eAgentCommDrinkDtl';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                @pDateTime = @sDateTime,	 -- varchar(20)
						@pUseArch = @sUseArchAgentCommDrinkDtl OUTPUT;	--varchar(1)

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;WITH cteSettleItemSet
     AS (
        SELECT
                esis.wCompNo,
                esis.wCageCodeIn,
                esis.wCurrCode,
                esis.wRollTypeCode,
                --2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
                esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,
                esis.wCommRate10
        FROM dbo.eSettleItemSet esis
        WHERE esis.wType = 'D'
                AND esis.wExpireYearMth = ''
                AND esis.wLineGrp = ''
                AND esis.wRollTypeCode <> 'C'
      ),
	  cteAllIOURateDiff AS(
        SELECT
                esis.wCompNo,
                esis.wCageCodeIn,
                esis.wCurrCode,
                esis.wRollTypeCode,
                esis.wPlayType,
                esis.wAgentCodeIn,
                --2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
            dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
                dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff
        FROM cteSettleItemSet csis
        INNER JOIN dbo.eSettleItemSet esis
                ON esis.wCompNo = csis.wCompNo
                        AND esis.wCageCodeIn = csis.wCageCodeIn
                        AND esis.wRollTypeCode = csis.wRollTypeCode
                        AND esis.wCurrCode = csis.wCurrCode
        WHERE  esis.wAgentCodeIn = @sAgentCodeIn AND
                esis.wExpireYearMth = ''
                AND esis.wRollTypeCode <> 'C'
                AND esis.wType = 'I'
                AND esis.wStatus = 'C'
	 ),
	 cteAllRollTran AS
	(
		Select RowID, wCurrCode, wTranNo from arch.vwRollTran WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wCurrCode, wTranNo from dbo.eRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wYear, wMonth from arch.vwRollTranDtl WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wYear, wMonth from dbo.eRollTranDtl
	),
	cteAvailableCurrency
	AS (
		SELECT DISTINCT ert.wCurrCode
		FROM cteAllRollTran ert
		INNER JOIN cteAllRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		WHERE ertd.wYear + ertd.wMonth = @pYearMth
		),
	cteAllAgentCommDrinkDtl AS (
	   SELECT 
		  eacdd.wCurr,
		  eacdd.wCommOrg,
		  eacdd.wYearMth,
		  eacdd.wAgentCodeIn,
		  eacdd.wCompNo,
		  eacdd.wCageCodeIn,
		  eacdd.wRollTypeCode,
		  eacdd.wPlayType
	   FROM dbo.eAgentCommDrinkDtl AS eacdd
	   WHERE eacdd.wYearMth = @pYearMth
			AND eacdd.wAgentCodeIn = @pAgentCodeIn
	   UNION ALL
	   SELECT  
		  vacdd.wCurr,
		  vacdd.wCommOrg,
		  vacdd.wYearMth,
		  vacdd.wAgentCodeIn,
		  vacdd.wCompNo,
		  vacdd.wCageCodeIn,
		  vacdd.wRollTypeCode,
		  vacdd.wPlayType
	   FROM arch.vwAgentCommDrinkDtl AS vacdd
	   WHERE @sUseArchAgentCommDrinkDtl = 'Y'
	   		AND vacdd.wYearMth = @pYearMth
			AND vacdd.wAgentCodeIn = @pAgentCodeIn
	),
	cteAllAgentDiffCommDrinkDtl AS(
		SELECT eacdd.wCurr,
				eacdd.wCommOrg,
				(eacdd.wCommOrg *  IIF((ISNULL(ird.wIOURateDiff,0) = 0 OR ISNULL(ird.wBasicRate + ird.wIOURateDiff,0) = 0),0,ird.wIOURateDiff/ (ird.wBasicRate + ird.wIOURateDiff))) AS wDiffCommOrg
			FROM cteAllAgentCommDrinkDtl eacdd LEFT JOIN
			     cteAllIOURateDiff ird ON ird.wCompNo = eacdd.wCompNo AND ird.wCageCodeIn = eacdd.wCageCodeIn AND ird.wAgentCodeIn = eacdd.wAgentCodeIn AND ird.wRollTypeCode = eacdd.wRollTypeCode AND ird.wPlayType = eacdd.wPlayType AND ird.wCurrCode = eacdd.wCurr
	),
	cteAgentCommDrinkDtl
	AS (
		SELECT eacdd.wCurr,
			SUM(ISNULL(eacdd.wCommOrg, 0)) AS wTotCommOrg,
				SUM(ISNULL(eacdd.wDiffCommOrg, 0)) AS wDiffCommOrg
		FROM cteAllAgentDiffCommDrinkDtl eacdd
		--WHERE eacdd.wYearMth = @pYearMth
		--	AND eacdd.wAgentCodeIn = @pAgentCodeIn
		GROUP BY eacdd.wCurr
		)
	SELECT @pAgentCodeIn AS wAgentCodeIn,
			cac.wCurrCode,
			'TT_CURRENCY' AS wCurrCode_TT,
			ISNULL(cacdd.wTotCommOrg, 0) AS wComm,
			ISNULL(cacdd.wDiffCommOrg, 0) AS wDiffComm
		FROM cteAvailableCurrency cac
		LEFT JOIN cteAgentCommDrinkDtl cacdd
			ON cac.wCurrCode = cacdd.wCurr;


END
GO
