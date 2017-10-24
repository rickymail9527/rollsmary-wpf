CREATE PROCEDURE [spq].[GetCardCode]
(
	@pCompNo AS INT 
	,@pAgentCodeIn AS VARCHAR(14) 
	,@pType AS VARCHAR(10)
	,@pRefNo AS VARCHAR(20) 
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- exec [spq].[GetCardCode] 30, '1000048634', 'TELEBET', '42082'

	--SELECT 
	--CAST('' AS NVARCHAR(10)) AS wCardCode,
	--CAST('' as char(1)) as wIsNewCode
	--RETURN 

	----------------------------------------------------
	------- Ａ數：Ａ－＞Ｚ，Ｂ數： Ｘａ－＞Ｘｚ， 營運： Ｙａ－＞Ｙｚ
	----------------------------------------------------

	CREATE TABLE #sCardCodeList (wCompNo INT,wCardCode NVARCHAR(10),RowID BIGINT,wCardCode_Len INT,wGameType CHAR(1));
	INSERT INTO #sCardCodeList
	SELECT wCompNo
		,wCardCode
		,RowID
		,LEN(REPLACE(wCardCode, 'R', '')) AS wCardCode_Len
		,CASE WHEN ISNULL(wRefNoOperate,'') != '' THEN 'Y'
		WHEN ISNULL(wRefNoForeign,'') != '' THEN 'F'
		WHEN ISNULL(wRefNoBPlay,'') != '' THEN 'X'
		WHEN ISNULL(wTelbSessionID,'') != '' THEN 'T' 
		ELSE ''
		END AS wGameType
	FROM eRollTran rt
	WHERE wCompNo = @pCompNo
		AND wAgentCodeIn = @pAgentCodeIn
		AND wStatus = 'O'

	DECLARE @sRollTranID BIGINT = 0

	IF (@pType = 'BPLAY')
	BEGIN
		SELECT @sRollTranID = rtd.wTranNo
		FROM dbo.eBPlayTran bt
		INNER JOIN dbo.eBPlayTranDtl btd
			ON bt.RowID = btd.wBPlayTranRID
				AND btd.wSeqNo = bt.wLastSeqNo
		INNER JOIN eRollTranDtlBPlay rtd
			ON rtd.wBPlayTranDtlRID = btd.RowID
		WHERE wRefNo = @pRefNo

	END
	ELSE IF (@pType = 'OPERATE')
	BEGIN
		SELECT @sRollTranID = rtd.wTranNo
		FROM dbo.eOperateTran ot
		INNER JOIN dbo.eOperateTranDtl otd
			ON ot.RowID = otd.wOperateTranRID
				AND otd.wSeqNo = ot.wLastSeqNo
		INNER JOIN dbo.eRollTranDtlOperate rtd
			ON rtd.wOperateTranDtlRID = otd.RowID
		WHERE wRefNo = @pRefNo

	END
	ELSE IF	(@pType = 'TELEBET')
	BEGIN 
		SELECT @sRollTranID = mctl.wRollTranID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.RowID = CAST(@pRefNo AS bigint)
	END
	ELSE IF	(@pType = 'CUSTEXT')
	BEGIN 
		SELECT @sRollTranID = ecer.wRollTranRid
		FROM dbo.eCustExternalRoll ecer
		WHERE ecer.RowID = CAST(@pRefNo AS bigint)
	END

	IF ((SELECT COUNT(*) FROM #sCardCodeList WHERE RowID = @sRollTranID) > 0)
	BEGIN
		-- return Same CardCode
		SELECT wCardCode, 'N' as wIsNewCode FROM #sCardCodeList WHERE RowID = @sRollTranID
	END
	ELSE
	BEGIN
		-- Max 90
		-- SKIP 82,88,89 90
		-- return Next CardCode
		
		select top 1 mc.wCardCode, 'Y' as wIsNewCode from mRollCardCombo mc
		left join #sCardCodeList sc
			on mc.wCardCode = sc.wCardCode
		WHERE sc.wCardCode IS NULL
			AND (
				(
					@pType = 'CUSTEXT'
					AND mc.wCardCode LIKE '%R'
					)
				OR (
					@pType != 'CUSTEXT'
					AND mc.wCardCode NOT LIKE '%R%'
					)
				)
			AND (
				(
					@pType = 'BPLAY'
					AND mc.wCardCode LIKE '%X'
					AND mc.wCardCode != 'AX'
					)
				OR (
					@pType != 'BPLAY'
					AND mc.wCardCode NOT LIKE '%X%'
					)
				)
			AND mc.wCardCode NOT LIKE '%Y%'
			AND mc.wCardCode NOT LIKE '%Z%'
		order by mc.RowID

	END

	if object_id('tempdb..#sCardCodeList') is not null
	drop table #sCardCodeList

END