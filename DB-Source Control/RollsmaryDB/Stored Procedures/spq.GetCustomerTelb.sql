SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	exec [spq].[GetCustomerTelb] '', '', '', '', '', '','', 1, 20
*/
CREATE PROCEDURE [spq].[GetCustomerTelb] (
	@pAgentCodeIn AS VARCHAR(14),
	@pStatus AS CHAR(1),
	@pCustCName AS NVARCHAR(30),
	@pTelbCustomerID AS VARCHAR(30),
	@pUserLineGrp AS VARCHAR(10),
	@pTelbSMS AS VARCHAR(30),
	@pSort AS VARCHAR(20),
	@pPageNum AS INT,
	@pPageSize AS INT
	)
AS
BEGIN
	--string pAgentCodeIn, string pAgentCode, string pTel, string pCName
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pStatus = ISNULL(@pStatus, '');
	SET @pCustCName = ISNULL(@pCustCName, '');
	SET @pUserLineGrp = ISNULL(@pUserLineGrp, '');
	SET @pTelbCustomerID = ISNULL(@pTelbCustomerID, '')
	SET @pTelbSMS = ISNULL(@pTelbSMS, '')
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	IF @pPageSize <= 0
		SET @pPageSize = 0

	;WITH cteAllTelebetTranDtl AS (
		SELECT RowID, wTelebetTranRid, wType, wCurDateTime, wBPlayRefNo FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wTelebetTranRid, wType, wCurDateTime, wBPlayRefNo FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	),  cteAllTelebetTran 
	AS (
		SELECT RowID, wAgentCodeIn, wStatus, wCustomerRid, wSessionID, wSysStage FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wStatus, wCustomerRid, wSessionID, wSysStage FROM arch.vwTelebetTran AS vtt WITH (nolock)
	),
	cteLastTelebetDtl
	AS (
		SELECT ettd.wTelebetTranRid,
			MAX(ettd.wCurDateTime) AS wLastCurDateTime
		FROM cteAllTelebetTran ett
		INNER JOIN cteAllTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wStatus = 'O'
			AND ettd.wType = 'FUND_IN'
		GROUP BY wTelebetTranRid
		),
	cteActiveTelbCustV2
	AS (
		SELECT ett.RowID AS wTelebetTranRid,
			ettd.RowID AS wTelebetTranDtlRid,
			ett.wAgentCodeIn,
			ett.wCustomerRid,
			ett.wSessionID,
			ett.wSysStage,
			ettd.wBPlayRefNo
		FROM cteAllTelebetTran ett
		INNER JOIN cteAllTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		INNER JOIN cteLastTelebetDtl cltelbDtl
			ON cltelbDtl.wTelebetTranRid = ett.RowID
				AND ettd.wCurDateTime = wLastCurDateTime
		WHERE ett.wStatus = 'O'
			AND ettd.wType = 'FUND_IN'
	),
	cteData
	AS (
		SELECT mc.RowID,
			ma.wAgentCode_Display,
			ma.wAgentCodeIn,
			mc.wCustCName,
			mc.wTelbCustomerID,
			mc.wTelbSMS,
			mc.wTelbCurrCode,
			mc.wStatus,
			mu.wCName,
			CASE WHEN (mc.wTelbCreditType = 'CHIPB') THEN N'存卡' WHEN (mc.wTelbCreditType = 'CREDIT'
						) THEN N'批額' ELSE N'' END AS wTelbCashTypeStr,
			ISNULL(catc.wTelebetTranDtlRid, 0) AS wTelebetTranDtlRid,
			ISNULL(catc.wSessionID, 0) AS wSessionID,
			ISNULL(catc.wSysStage, '0') AS wSysStage
		FROM dbo.mCustomer mc
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mc.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS mu
			ON mc.wUpdBy = mu.RowID
		LEFT JOIN cteActiveTelbCustV2 catc
			ON mc.wAgentCodeIn = catc.wAgentCodeIn
				AND mc.RowID = catc.wCustomerRid
		WHERE mc.wIsTelbet = 'Y'
			AND (
				@pAgentCodeIn = ''
				OR mc.wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pStatus = ' '
				OR mc.wStatus = @pStatus
				)
			AND (
				@pCustCName = ''
				OR wCustCName LIKE '%' + @pCustCName + '%'
				)
			AND (
				@pTelbCustomerID = ''
				OR wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
				OR wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
				)
			AND (wIsTelbet = 'Y')
			AND (
				@pUserLineGrp = ''
				OR ma.wLineGrp = @pUserLineGrp
				OR ma.wViewGrp = @pUserLineGrp
				)
			AND (
				@pTelbSMS = ''
				OR wTelbSMS LIKE '%' + @pTelbSMS + '%'
				)
			--AND mc.wAgentCodeIn NOT IN ('3300023479', '3300020578')
	),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY cd.wTelbCustomerID DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;

END
GO
