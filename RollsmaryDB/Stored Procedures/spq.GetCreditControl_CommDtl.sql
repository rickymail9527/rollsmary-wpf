SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_CommDtl]
    (
      --EXEC spq.GetCreditControl_CommDtl '1000010180'
      @pAgentCodeIn VARCHAR(14) 

    )
AS
    BEGIN
        SET NOCOUNT ON;

	/*
    DECLARE @sRtnLst TABLE
    (
		wAgentCodeIn VARCHAR(14),
    	wAgentCName		NVARCHAR(30),
		wNationality	NVARCHAR(30),
		wBirthDate		DATETIME2,
		wLang1			NVARCHAR(30),
		wTel			NVARCHAR(30),
		wUpAgentCode	NVARCHAR(30),
		wShareDate		DATETIME2,
		wChipStoreAmt	NUMERIC(18,4),
		wHoldChipAmt	NUMERIC(18,4),
		wChipIAmt		NUMERIC(18,4),
		wComm			NUMERIC(18,4)
	);
	SELECT * FROM @sRtnLst
	*/

	DECLARE 
		
		@sMainCompNo		INT, 
		@sYearMth			VARCHAR(6),
		@sLstSixYearMth		VARCHAR(6)

		Select @sMainCompNo = dbo.fnGetMainCompNo(-1, '')
		SET @sYearMth = dbo.fnGetNowPeriodYearMonth(@sMainCompNo)
		SELECT @sLstSixYearMth = CONVERT(varchar(6),DATEADD(month, -6,CONVERT(dateTime, Left(@sYearMth,4)+'/'+Right(@sYearMth,2)+'/01')), 112)

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheSettleTran VARCHAR(1),
				@sUseArcheSettleTran_TryRun VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@sYearMth, '01') ;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSettleTran OUTPUT;

		SET @sTable = 'eSettleTran_TryRun';
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wSettleTranNo, wAgentCodeIn, wCompNo FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wYearMth, wSettleTranNo, wAgentCodeIn, wCompNo FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
		), cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wTranType, wSettleTranNo FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wTranType, wSettleTranNo FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		),
		cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wTranType, wSettleTranNo FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wTranType, wSettleTranNo FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
		),
		cteAllSettleTran_TryRun AS (
		     SELECT wYearMth, wSettleTranNo, wAgentCodeIn, wCompNo FROM dbo.eSettleTran_TryRun AS esttr
		     UNION ALL
		     SELECT wYearMth, wSettleTranNo, wAgentCodeIn, wCompNo FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArcheSettleTran_TryRun = 'Y'
	     ),
		cteComm AS (
		SELECT 
			ml.wTitle AS wCompCName,wYearMth,wSettleCurrCode AS wCurrCode,SUM(wComm) AS wComm 
		FROM 
			cteAllSettleTranDtlSum_TryRun sds
		INNER JOIN 
			cteAllSettleTran_TryRun sdt ON sds.wSettleTranNo = sdt.wSettleTranNo  AND sdt.wAgentCodeIn = sds.wAgentCodeIn
		INNER JOIN 
			dbo.mCompany mc ON mc.wCompNo = sdt.wCompNo
		INNER JOIN 
			dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'Country'
		WHERE 
			wTranType = 'H_Paid'
		AND 
			sdt.wAgentCodeIn = @pAgentCodeIn
		AND 
			wYearMth =  @sYearMth
		GROUP BY 
			ml.wTitle,wSettleCurrCode,wYearMth
		HAVING(SUM(wComm) != 0)

		UNION ALL

		SELECT
			ml.wTitle AS wCompCName,wYearMth,wSettleCurrCode AS wCurrCode,SUM(wComm) AS wComm 
		FROM 
			cteAllSettleTranDtlSum sds
		INNER JOIN 
			cteAllSettleTran sdt ON sds.wSettleTranNo = sdt.wSettleTranNo  AND sdt.wAgentCodeIn = sds.wAgentCodeIn
		INNER JOIN 
			dbo.mCompany mc ON mc.wCompNo = sdt.wCompNo
		INNER JOIN 
			dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'Country'
		WHERE 
			wTranType = 'H_Paid'
		AND 
			sdt.wAgentCodeIn = @pAgentCodeIn
		AND 
				( wYearMth <= @sYearMth AND wYearMth>=  @sLstSixYearMth)

		GROUP BY 
			ml.wTitle,wSettleCurrCode,wYearMth
		HAVING(SUM(wComm) != 0)
		)
		SELECT * FROM cteComm ORDER BY wYearMth DESC ,wCurrCode
	END


GO
