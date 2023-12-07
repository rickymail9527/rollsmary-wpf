SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSRollingCash] (
	/*
		exec [spq].[GetSMSRollingCash] 1000318674
		exec [spq].[GetSMSRollingCash] 1003142678
		exec [spq].[GetSMSRollingCash] 1003631537

		SE LAB USE
		exec [spq].[GetSMSRollingCash] 55000000016868 
	*/
	@pRollID AS BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON

	
	-- edmx
	/*	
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
				cast(null as varchar(15)) as wUsrId,
				cast(null as nvarchar(30)) as wUsrCName,
				cast(null as nvarchar(20)) as wAgentLine,
				cast(null as nvarchar(30)) as wCName,
				cast(null as nvarchar(40)) as wEName,
				cast(null as nvarchar(20)) as wAgentCode_Display,
				cast(0 as numeric(22,4)) as wRollingCashAmt,
				cast(0 as numeric(22,4)) as wRollingCashRtnAmt,
				cast(null as varchar(5)) as wCurrCode,
				cast(null as nvarchar(20)) as wBPlayRefNo,
				cast(null as nvarchar(300)) as wBPlayAgentPortionStr,
				cast(null as nvarchar(300)) as wBPlayCompAgentPortionStr,
				cast(null as nvarchar(61)) as wTelbCustCName,
				cast(null as nvarchar(50)) as wBPlayCustName
	
		return
	*/

	DECLARE @sRollTranNo AS BIGINT,
		@sAgentCodeIn VARCHAR(14),
		@sBPlayRefNo VARCHAR(20) = '',
		@sBPlayRowID AS BIGINT,
		@sBPlayDtlRowID AS BIGINT,
		@sAgentPortionStr AS NVARCHAR(300) = '',
		@sCompAgentPortionStr AS NVARCHAR(300) = '',
		@sBPlayIsSecretPlay AS CHAR(1),
		@sTelbSessionID AS BIGINT,
		@sBPlayCustCName AS NVARCHAR(50) = '' -- OP#530 

	CREATE TABLE #sBPlayShareTelList (
		rowID BIGINT,
		wBPlayTranRID BIGINT,
		wAgentCName NVARCHAR(50),
		wType VARCHAR(5), -- A-Agent, U-Upper Agent, S is Share (佔成)
		wAgentCodeIn VARCHAR(14),
		wShareCName NVARCHAR(50),
		wTelSMS NVARCHAR(1000),
		wIsSMSShowAllRatio VARCHAR(1),
		wIsSMSShowAgent VARCHAR(1),
		wIsManagement VARCHAR(1),
		wAgentPortionStr NVARCHAR(100),
		wBPlayAgent NVARCHAR(100),
		wCustomerCName NVARCHAR(30)
		)

	-- All RollTran
	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wRolling, wRemark, wUpdBy, wAgentCodeIn, wUpdDt, wFxRateChip, wCurrCode
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wCompNo, wCageCodeIn, wRollDateTime, wRolling, wRemark, wUpdBy, wAgentCodeIn, wUpdDt, wFxRateChip, wCurrCode
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)
	WHERE rtd.RowID = @pRollID

	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wRefNoBPlay, wAgentCodeIn, wTelbSessionID
		from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wRefNoBPlay, wAgentCodeIn, wTelbSessionID
		from dbo.eRollTran WITH (nolock)
	)
	SELECT DISTINCT rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt 
	INNER JOIN #sAllRollTranDtl AS sartd ON sartd.wTranNo = rt.wTranNo;

	SELECT @sRollTranNo = wTranNo
	FROM #sAllRollTranDtl
	WHERE RowID = @pRollID

	-- GET BPlayRefNo And Get 佔成數
	SELECT @sBPlayRefNo = ert.wRefNoBPlay,
		@sAgentCodeIn = ert.wAgentCodeIn,
		@sTelbSessionID = ert.wTelbSessionID
	FROM #sAllRollTran ert
	WHERE ert.RowID = @sRollTranNo

	--PRINT @sBPlayRefNo
	IF (@sBPlayRefNo != '')
	BEGIN
		SELECT @sBPlayRowID = RowID,
			@sBPlayIsSecretPlay = ebt.wIsSecretPlay,
			@sBPlayCustCName = ebt.wCustCName --OP#530
		FROM dbo.eBPlayTran ebt
		WHERE ebt.wRefNo = @sBPlayRefNo

		SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID, - 1)
		FROM dbo.eBPlayTranDtl ebtd
		WHERE ebtd.wBPlayTranRID = @sBPlayRowID
			AND (
				ebtd.wStatusPlace != '1'
				AND ebtd.wStatusPlace != '9'
				)
		ORDER BY ebtd.wSeqNo DESC

		IF (@sBPlayDtlRowID != - 1)
		BEGIN
			INSERT INTO #sBPlayShareTelList
			EXEC spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;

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
	END

	;WITH cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM arch.vwRollTranDtlRatio AS vrtdr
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
		m.wUsrId,
		m.wCName AS wUsrCName,
		ma.wShareGrp AS wAgentLine,
		ma.wCName,
		ma.wEName,
		ma.wAgentCode AS wAgentCode_Display,
		er.wRollInput * ISNULL(e.wFxRateChip,1) AS wRollingCashAmt,
		(case when er.wRatio=1 and er.wRollRatio <0 and er.wRollRatio=e.wRolling then er.wRollRatio * -1 else 0 end) * ISNULL(e.wFxRateChip,1) AS wRollingCashRtnAmt,
		e.wCurrCode AS wCurrCode,
		CASE WHEN (ISNULL(mct.wTelbCustomerID,'') = '' OR ISNULL(@sTelbSessionID,0) = 0) THEN '' ELSE mct.wTelbCustomerID +' ' + mct.wCustCName END AS wTelbCustCName,
		@sBPlayRefNo AS wBPlayRefNo,
		@sAgentPortionStr AS wBPlayAgentPortionStr,
		@sCompAgentPortionStr AS wBPlayCompAgentPortionStr,
		@sBPlayCustCName AS wBPlayCustName -- OP#530
	FROM #sAllRollTranDtl AS e
	INNER JOIN cteAllRollTranDtlRatio AS er
		ON er.wReferRID = e.RowID
			AND er.wRollTypeCode = 'C'
	LEFT JOIN mUsr AS m
		ON e.wUpdBy = m.rowid
	LEFT JOIN mAgent AS ma
		ON e.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mCage AS mc
		ON e.wCageCodeIn = mc.wCageCodeIn
	--LEFT JOIN 
	--	(SELECT wRollTranID,wCustomerID FROM dbo.mCustomerTelebetLog  GROUP BY wRollTranID,wCustomerID)  mCustLog ON mCustLog.wRollTranID = e.wTranNo
	--LEFT JOIN 
	--	dbo.mCustomer mct ON mct.wTelbCustomerID = mCustLog.wCustomerID AND mct.wStatus = 'A'
	LEFT JOIN (SELECT wSessionID,wCustomerRID FROM dbo.mCustomerTelebetLog mctbl WHERE mctbl.wSessionID = @sTelbSessionID GROUP BY wSessionID,wCustomerRID) mCustLog ON mCustLog.wSessionID = @sTelbSessionID
	LEFT JOIN mCustomer mct ON mct.RowID = mCustLog.wCustomerRID AND mct.wStatus = 'A'
	WHERE e.RowID = @pRollID

	
	IF OBJECT_ID('tempdb..#sBPlayShareTelList') IS NOT NULL
		DROP TABLE #sBPlayShareTelList
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END




GO
