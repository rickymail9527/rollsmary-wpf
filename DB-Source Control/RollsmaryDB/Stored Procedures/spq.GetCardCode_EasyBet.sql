SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCardCode_EasyBet]
(
	@pCompNo AS INT,
	@pAgentCodeIn AS VARCHAR(14),
	@pType AS VARCHAR(10),
	@pRefNo AS VARCHAR(20),
	@pCount AS INT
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

	;With cteAllRollTran AS
	(
		Select RowID,wAgentCodeIn, wCompNo, wCardCode, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wTelbSessionID, wStatus from dbo.eRollTran WITH (nolock)
	)
	INSERT INTO #sCardCodeList
	SELECT rt.wCompNo
		,rt.wCardCode
		,rt.RowID
		,LEN(REPLACE(rt.wCardCode, 'R', '')) AS wCardCode_Len
		,CASE WHEN ISNULL(rt.wRefNoOperate,'') != '' THEN 'Y'
		WHEN ISNULL(rt.wRefNoForeign,'') != '' THEN 'F'
		WHEN ISNULL(rt.wRefNoBPlay,'') != '' THEN 'X'
		WHEN ISNULL(rt.wTelbSessionID,'') != '' THEN 'T' 
		ELSE ''
		END AS wGameType
	FROM cteAllRollTran rt
	WHERE rt.wCompNo = @pCompNo
		AND rt.wAgentCodeIn = @pAgentCodeIn
		AND rt.wStatus = 'O'

	DECLARE @sRollTranID BIGINT = 0

	IF (@pType IN ('BPLAY','BPLAY_CNY'))
	BEGIN
		WITH cteAllBplayTran
		   AS (
			 SELECT RowID, wLastSeqNo, wRefNo FROM dbo.eBPlayTran AS ebpt WITH (NOLOCK)
		   )
		   ,cteAllBplayTranDtl
		   AS (
			 SELECT RowID, wBPlayTranRID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd WITH (NOLOCK)
		   ),
		   cteAllRollTranDtlBPlay AS (
			 SELECT ertdbp.wTranNo, ertdbp.wBPlayTranDtlRID FROM dbo.eRollTranDtlBPlay AS ertdbp WITH (NOLOCK)
		   )
		SELECT @sRollTranID = rtd.wTranNo
		FROM cteAllBplayTran bt
		INNER JOIN cteAllBplayTranDtl btd
			ON bt.RowID = btd.wBPlayTranRID
				AND btd.wSeqNo = bt.wLastSeqNo
		INNER JOIN cteAllRollTranDtlBPlay rtd
			ON rtd.wBPlayTranDtlRID = btd.RowID
		WHERE bt.wRefNo = @pRefNo

	END
	ELSE IF (@pType = 'OPERATE')
	BEGIN
		WITH cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wLastSeqNo, eot.wRefNo FROM dbo.eOperateTran AS eot
		),
		cteAllOperateTranDtl AS (
			 SELECT eotd.RowID, eotd.wOperateTranRID, eotd.wSeqNo FROM dbo.eOperateTranDtl AS eotd
		),
		cteAllRollTranDtlOperate AS (
			 SELECT wTranNo, wOperateTranDtlRID FROM dbo.eRollTranDtlOperate AS ertdo
		)
		SELECT @sRollTranID = rtd.wTranNo
		FROM cteAllOperateTran ot
		INNER JOIN cteAllOperateTranDtl otd
			ON ot.RowID = otd.wOperateTranRID
				AND otd.wSeqNo = ot.wLastSeqNo
		INNER JOIN cteAllRollTranDtlOperate rtd
			ON rtd.wOperateTranDtlRID = otd.RowID
		WHERE ot.wRefNo = @pRefNo

	END
	ELSE IF	(@pType = 'TELEBET')
	BEGIN 
		SELECT @sRollTranID = mctl.wRollTranID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.RowID = CAST(@pRefNo AS bigint)
	END
	ELSE IF	(@pType = 'CUSTEXT')
	BEGIN 

	   WITH cteAllCustExternalRoll AS
	   (
		  SELECT ecer.RowID, ecer.wRollTranRid FROM dbo.eCustExternalRoll AS ecer
	   )
	   SELECT @sRollTranID = ecer.wRollTranRid 
	   FROM cteAllCustExternalRoll ecer 
	   WHERE ecer.RowID = CAST(@pRefNo AS BIGINT);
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
		
		select top (@pCount) mc.wCardCode, 'Y' as wIsNewCode from dbo.mRollCardCombo mc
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
				OR (
					@pType = 'BPLAY_CNY'
				)
				)
			AND (
				(
					@pType = 'BPLAY'
					AND mc.wCardCode LIKE '%X'
					AND mc.wCardCode != 'AX'
					)
				OR (
					@pType = 'BPLAY_CNY'
					AND mc.wCardCode LIKE '%RX'
					AND mc.wCardCode != 'ARX'
					)
				OR (
					@pType NOT IN ('BPLAY','BPLAY_CNY')
					AND mc.wCardCode NOT LIKE '%X%'
					)
				)
			AND mc.wCardCode NOT LIKE '%Y%'
			AND mc.wCardCode NOT LIKE '%Z%'
		order by mc.RowId

	END

	if object_id('tempdb..#sCardCodeList') is not null
	drop table #sCardCodeList

END


GO
