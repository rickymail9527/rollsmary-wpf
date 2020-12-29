SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_CommDtl]
    (
      --EXEC spq.GetCreditControl_CommDtl '1000010317'
      @pAgentCodeIn VARCHAR(14) 
	  /*版面 : 信貸 - 個人資料 popup (佣金)*/
    )
AS
    BEGIN
        SET NOCOUNT ON;

	/*
    DECLARE @sRtnLst TABLE
    (
		CompCName		NVARCHAR(50),
		YearMth			VARCHAR(6),
		CurrCode		VARCHAR(3),
		Comm			NUMERIC(18,4),
		SettleStatus	CHAR(1),
		StatusTitle		NVARCHAR(5)
	);
	SELECT * FROM @sRtnLst
	*/

	DECLARE @sAgentCodeIn	VARCHAR(14) = @pAgentCodeIn
	DECLARE 
		
		@sMainCompNo		INT, 
		@sYearMth			VARCHAR(6),
		@sLstSixYearMth		VARCHAR(6)

		Select @sMainCompNo = RollsMary.dbo.fnGetMainCompNo(-1, '')
		SET @sYearMth = RollsMary.dbo.fnGetNowPeriodYearMonth(@sMainCompNo)
		SELECT @sLstSixYearMth = CONVERT(varchar(6),DATEADD(month, -6,CONVERT(dateTime, Left(@sYearMth,4)+'/'+Right(@sYearMth,2)+'/01')), 112)

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheSettleTran VARCHAR(1),
				@sUseArcheSettleTran_TryRun VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@sYearMth, '01') ;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSettleTran OUTPUT;

		SET @sTable = 'eSettleTran_TryRun';
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wSettleTranNo, wAgentCodeIn, wCompNo, wStatus, wSettleLineGrp FROM RollsMary.dbo.eSettleTran AS est WHERE est.wAgentCodeIn = @sAgentCodeIn
			UNION ALL
			SELECT wYearMth, wSettleTranNo, wAgentCodeIn, wCompNo, wStatus, wSettleLineGrp FROM RollsMary.arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y' AND vst.wAgentCodeIn = @sAgentCodeIn 
		), cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wTranType, wSettleTranNo FROM RollsMary.dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock) WHERE estds.wAgentCodeIn = @sAgentCodeIn
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wTranType, wSettleTranNo FROM RollsMary.arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y' AND vstds.wAgentCodeIn = @sAgentCodeIn
		),
		cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wTranType, wSettleTranNo FROM RollsMary.dbo.eSettleTranDtlSum AS estds WITH (nolock) WHERE estds.wAgentCodeIn = @sAgentCodeIn
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wTranType, wSettleTranNo FROM RollsMary.arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArcheSettleTran = 'Y' AND vstds.wAgentCodeIn = @sAgentCodeIn
		),
		cteAllSettleTran_TryRun AS (
		     SELECT wYearMth, wSettleTranNo, wAgentCodeIn, wCompNo, wStatus, wSettleLineGrp FROM RollsMary.dbo.eSettleTran_TryRun AS esttr WHERE esttr.wAgentCodeIn = @sAgentCodeIn
		     UNION ALL
		     SELECT wYearMth, wSettleTranNo, wAgentCodeIn, wCompNo, wStatus, wSettleLineGrp FROM RollsMary.arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArcheSettleTran_TryRun = 'Y' AND vsttr.wAgentCodeIn = @sAgentCodeIn
	     ),
		cteComm AS (

		-- 如果月結左, 要display係會抄去TryRun table, get copied records from _TryRun tables
		SELECT 
			ml.wTitle AS wCompCName,
			sdt.wYearMth,
			wSettleCurrCode AS wCurrCode,
			SUM(wComm) AS wComm, 
			sdt.wStatus, 
				CASE WHEN sdt.wStatus = 'O' 
					THEN N'未出'  
					WHEN sdt.wStatus = 'C' 
						THEN N'已出' ELSE N'' END 
			AS StatusTitle
		FROM 
			cteAllSettleTranDtlSum_TryRun sds
		INNER JOIN 
			cteAllSettleTran_TryRun sdt ON sds.wSettleTranNo = sdt.wSettleTranNo  AND sdt.wAgentCodeIn = sds.wAgentCodeIn
		INNER JOIN 
			RollsMary.dbo.mCompany mc ON mc.wCompNo = sdt.wCompNo
		INNER JOIN 
			RollsMary.dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'Country'
		LEFT JOIN
			cteAllSettleTran cst ON cst.wSettleTranNo = sdt.wSettleTranNo AND cst.wAgentCodeIn = sdt.wAgentCodeIn
		WHERE 
			wTranType = 'H_Paid'
		AND	
			sdt.wStatus <> 'X' --X --> 已取消
		AND 
			sdt.wYearMth =  @sYearMth
		AND 
			cst.wSettleTranNo IS NOT NULL
		GROUP BY 
			ml.wTitle,wSettleCurrCode,sdt.wYearMth
			, sdt.wStatus
		HAVING(SUM(wComm) != 0)

		UNION ALL
		-----------------------------------------
		-- 月結期間計算中的佣金, 狀態: <預視>
		-- added on 06/02/2020
		SELECT 
			ml.wTitle AS wCompCName,
			sdt.wYearMth,
			wSettleCurrCode AS wCurrCode,
			SUM(wComm) AS wComm, 
			sdt.wStatus, 
			N'預視' AS StatusTitle
		FROM 
			cteAllSettleTranDtlSum_TryRun sds
		INNER JOIN 
			cteAllSettleTran_TryRun sdt ON sds.wSettleTranNo = sdt.wSettleTranNo  AND sdt.wAgentCodeIn = sds.wAgentCodeIn
		INNER JOIN 
			RollsMary.dbo.mCompany mc ON mc.wCompNo = sdt.wCompNo
		INNER JOIN 
			RollsMary.dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'Country'
		LEFT JOIN
			cteAllSettleTran cst ON cst.wSettleTranNo = sdt.wSettleTranNo AND cst.wAgentCodeIn = sdt.wAgentCodeIn
		WHERE 
			wTranType = 'H_Paid'
		AND 
			sdt.wStatus <> 'X' --X --> 已取消
			
		AND 
			sdt.wYearMth =  @sYearMth
		AND 
			cst.wSettleTranNo IS NULL -- TryRun 有但eSettleTran 未有的 RECORDS
		AND
			sdt.wSettleLineGrp  = ''
		GROUP BY 
			ml.wTitle,wSettleCurrCode,sdt.wYearMth
			, sdt.wStatus
		HAVING(SUM(wComm) != 0)

		-----------------------------------------
		UNION ALL

		SELECT
			ml.wTitle AS wCompCName,wYearMth,wSettleCurrCode AS wCurrCode,SUM(wComm) AS wComm 
			, sdt.wStatus, CASE WHEN sdt.wStatus = 'O' THEN N'未出'  WHEN sdt.wStatus = 'C' THEN N'已出' ELSE N'' END AS StatusTitle
		FROM 
			cteAllSettleTranDtlSum sds
		INNER JOIN 
			cteAllSettleTran sdt ON sds.wSettleTranNo = sdt.wSettleTranNo  AND sdt.wAgentCodeIn = sds.wAgentCodeIn
		INNER JOIN 
			RollsMary.dbo.mCompany mc ON mc.wCompNo = sdt.wCompNo
		INNER JOIN 
			RollsMary.dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'Country'
		WHERE 
			wTranType = 'H_Paid'
			AND sdt.wStatus <> 'X' --X --> 已取消
		AND 
				( wYearMth <= @sYearMth AND wYearMth>=  @sLstSixYearMth)

		GROUP BY 
			ml.wTitle,wSettleCurrCode,wYearMth
			, sdt.wStatus
		HAVING(SUM(wComm) != 0)
		)
		SELECT ISNULL(cteComm.wCompCName, '') AS CompCName ,
               ISNULL(cteComm.wYearMth, '') AS YearMth,
               ISNULL(cteComm.wCurrCode, '') AS CurrCode,
               ISNULL(cteComm.wComm, 0) AS Comm,
			   ISNULL(cteComm.wStatus, ' ') AS SettleStatus,
			   ISNULL(cteComm.StatusTitle, '') AS StatusTitle
			   FROM cteComm ORDER BY wYearMth DESC ,wCurrCode
	END


GO
