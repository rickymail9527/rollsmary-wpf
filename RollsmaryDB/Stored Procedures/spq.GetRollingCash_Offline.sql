SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRollingCash_Offline] (
	/*
		exec [dbo].[spqGetSMSRollingCash] 1000318674
		exec [dbo].[spqGetSMSRollingCash] 1003142678
		exec [dbo].[spqGetSMSRollingCash] 1003631537
	*/
	@pRollID AS BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON

	/*
	-- edmx
	SELECT	cast(0 as bigint) as RowID,
			cast(null as int) as wCompNo,
			cast('' as varchar(10)) as wCageCodeIn,
			cast(null as nvarchar(30)) as wCageCName,
			cast(null as nvarchar(40)) as wCageEName,
			cast(null as datetime2) as wRollDateTime,
			cast(0 as numeric(22,4)) as wRolling,
			cast(null as nvarchar(100)) as wRemark,
			cast(null as bigint) as wUpdBy,
			cast(null as datetime2) as wUpdDt,
			cast(null as varchar(18)) as wAgentcodeIn,
			cast(0 as numeric(22,4)) as wDailyBal,
			cast(0 as numeric(22,4)) as wMthBal,
			cast(0 as numeric(22,4)) as wCageDailyBal,
			cast(0 as numeric(22,4)) as wCageMthBal,
			cast(0 as numeric(22,4)) as wRollTranBal,
			cast(null as varchar(15)) as wUsrId,
			cast(null as nvarchar(30)) as wUsrCName,
			cast(null as nvarchar(20)) as wAgentLine,
			cast(null as nvarchar(30)) as wCName,
			cast(null as nvarchar(40)) as wEName,
			cast(null as nvarchar(20)) as wAgentCode_Display,
			cast(0 as numeric(22,4)) as wRollingCashAmt,
			cast(0 as numeric(22,4)) as wRollingCashRtnAmt,
			cast(null as varchar(5)) as wCurrCode,
			cast(null as nvarchar(61)) as wTelbCustCName,
			cast(null as nvarchar(20)) as wBPlayRefNo,
			cast(null as nvarchar(300)) as wBPlayAgentPortionStr,
			cast(null as nvarchar(300)) as wBPlayCompAgentPortionStr,
			cast(0 as numeric(18,4)) as wCapLimitAmt,
			cast(0 as numeric(18,4)) as wCapital

	return
	*/

	DECLARE @sRollTranNo AS BIGINT,
		@sAgentCodeIn varchar(14),
		@sBPlayRefNo varchar(20) = '',
		@sBPlayRowID AS BIGINT,
		@sBPlayDtlRowID AS BIGINT,
		@sAgentPortionStr AS NVARCHAR(300) = '',
		@sCompAgentPortionStr AS NVARCHAR(300) = '',
		@sBPlayIsSecretPlay AS CHAR(1)

	CREATE TABLE #sBPlayShareTelList (
		rowID BIGINT,
		wBPlayTranRID BIGINT,
		wAgentCName NVARCHAR(50),
		wType VARCHAR(5), -- A-Agent, U-Upper Agent, S is Share (佔成)
		wAgentCodeIn varchar(14),
		wShareCName NVARCHAR(50),
		wTelSMS NVARCHAR(1000),
		wIsSMSShowAllRatio VARCHAR(1),
		wIsSMSShowAgent VARCHAR(1),
		wIsManagement VARCHAR(1),
		wAgentPortionStr NVARCHAR(100),
		wBPlayAgent NVARCHAR(100),
		wCustomerCName NVARCHAR(30)
		)

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wRolling, wRemark, wUpdBy, wUpdDt, wAgentCodeIn, wDailyBal,
		wMthBal, wCageDailyBal, wCageMthBal, wRollTranBal, wFxRateChip, wCurrCode, wSetType
		from RollsMary.arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wRolling, wRemark, wUpdBy, wUpdDt, wAgentCodeIn, wDailyBal,
		wMthBal, wCageDailyBal, wCageMthBal, wRollTranBal, wFxRateChip, wCurrCode, wSetType
		from RollsMary.dbo.eRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wRolling, wRemark, wUpdBy, wUpdDt, wAgentCodeIn, wDailyBal,
		wMthBal, wCageDailyBal, wCageMthBal, wRollTranBal, wFxRateChip, wCurrCode, wSetType
		from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wRolling, wRemark, wUpdBy, wUpdDt, wAgentCodeIn, wDailyBal,
		wMthBal, wCageDailyBal, wCageMthBal, wRollTranBal, wFxRateChip, wCurrCode, wSetType
		from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd
	Where rtd.RowID = @pRollID

	SELECT @sRollTranNo = wTranNo
	FROM #sAllRollTranDtl
	WHERE RowID = @pRollID

	-- GET BPlayRefNo And Get 佔成數
	;With cteAllRollTran AS
	(
		Select RowID, wRefNoBPlay, wAgentCodeIn from RollsMary.arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wRefNoBPlay, wAgentCodeIn from RollsMary.dbo.eRollTran WITH (nolock)
		UNION ALL
		Select RowID, wRefNoBPlay, wAgentCodeIn from RollsMary_Offline.arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wRefNoBPlay, wAgentCodeIn from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	)
	SELECT @sBPlayRefNo = ert.wRefNoBPlay,
		@sAgentCodeIn = ert.wAgentCodeIn
	FROM cteAllRollTran ert
	WHERE ert.RowID = @sRollTranNo

	--PRINT @sBPlayRefNo
	IF (@sBPlayRefNo != '')
	BEGIN
		SELECT @sBPlayRowID = RowID,
			@sBPlayIsSecretPlay = ebt.wIsSecretPlay
		FROM RollsMary.dbo.eBPlayTran ebt
		WHERE ebt.wRefNo = @sBPlayRefNo

		SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID, - 1)
		FROM RollsMary.dbo.eBPlayTranDtl ebtd
		WHERE ebtd.wBPlayTranRID = @sBPlayRowID
			AND (
				ebtd.wStatusPlace != '1'
				AND ebtd.wStatusPlace != '9'
				)
		ORDER BY ebtd.wSeqNo DESC

		IF (@sBPlayDtlRowID != - 1)
		BEGIN
			INSERT INTO #sBPlayShareTelList
			EXEC RollsMary.dbo.spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;

			IF (@sBPlayIsSecretPlay != 'Y')
			BEGIN
				SELECT @sAgentPortionStr = wAgentPortionStr
				FROM #sBPlayShareTelList
				WHERE wAgentCodeIn = @sAgentCodeIn
			END

			SELECT @sCompAgentPortionStr = wAgentPortionStr
			FROM #sBPlayShareTelList
			WHERE rowID = - 1
		END
	END;

	WITH cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr
	)
	SELECT e.[RowID],
		e.[wCompNo],
		e.[wCageCodeIn],
		mc.wCName AS wCageCName,
		mc.wEName AS wCageEName,
		e.[wRollDateTime],
		e.[wRolling],
		e.[wRemark],
		e.[wUpdBy],
		e.[wUpdDt],
		e.[wAgentcodeIn],
		e.wDailyBal,
		e.wMthBal,
		e.wCageDailyBal,
		e.wCageMthBal,
		e.wRollTranBal,
		m.wUsrId,
		m.wCName AS wUsrCName,
		ma.wShareGrp AS wAgentLine,
		ma.wCName,
		ma.wEName,
		ma.wAgentCode AS wAgentCode_Display,		
		--er.wRollInput * ISNULL(e.wFxRateChip,1) AS wRollingCashAmt,
		(CASE WHEN e.wSetType !='KEY' THEN 0 ELSE er.wRollInput * ISNULL(e.wFxRateChip,1) END) AS wRollingCashAmt,
		(case when er.wRatio=1 and er.wRollRatio <0 and er.wRollRatio=e.wRolling then er.wRollRatio * -1 else 0 end) AS wRollingCashRtnAmt,
		e.wCurrCode AS wCurrCode,
		CASE WHEN ISNULL(mct.wTelbCustomerID,'') = '' THEN '' ELSE mct.wTelbCustomerID +' ' + mct.wCustCName END AS wTelbCustCName,
		@sBPlayRefNo AS wBPlayRefNo,
		@sAgentPortionStr AS wBPlayAgentPortionStr,
		@sCompAgentPortionStr AS wBPlayCompAgentPortionStr,
		ISNULL((SELECT TOP 1 wCapLimitAmt FROM dbo.eBPlayTran ebt WHERE ebt.wRefNo = @sBPlayRefNo),0) AS wCapLimitAmt,
		ISNULL((SELECT TOP 1 ebt.wCapital FROM dbo.eBPlayTran ebt WHERE ebt.wRefNo = @sBPlayRefNo),0) AS wCapital
	FROM #sAllRollTranDtl AS e
	INNER JOIN cteAllRollTranDtlRatio AS er
		ON er.wReferRID = e.RowID
			AND er.wRollTypeCode = 'C'
	LEFT JOIN RollsMary.dbo.mUsr AS m
		ON e.wUpdBy = m.rowid
	LEFT JOIN RollsMary.dbo.mAgent AS ma
		ON e.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCage AS mc
		ON e.wCageCodeIn = mc.wCageCodeIn
	LEFT JOIN 
		(SELECT wRollTranID,wCustomerID FROM RollsMary.dbo.mCustomerTelebetLog  GROUP BY wRollTranID,wCustomerID)  mCustLog ON mCustLog.wRollTranID = e.wTranNo
	LEFT JOIN 
		RollsMary.dbo.mCustomer mct ON mct.wTelbCustomerID = mCustLog.wCustomerID AND mct.wStatus = 'A'
	WHERE e.RowID = @pRollID
END



GO
