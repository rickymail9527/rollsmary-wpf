SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	exec [spq].[GetCustomerTelb] '', '', '', '001091030012', '', '', 1, 100
*/
CREATE PROCEDURE [spq].[GetCustomerTelbV2] (
	@pAgentCodeIn AS VARCHAR(14),
	@pStatus AS CHAR(1),
	@pCustCName AS NVARCHAR(30),
	@pTelbCustomerID AS VARCHAR(30),
	@pUserLineGrp AS VARCHAR(10),
	@pTelbSMS AS VARCHAR(30),
	@pTelbAcctVer int,
	@pSort AS VARCHAR(20),
	@pPageNum AS INT,
	@pPageSize AS INT
	)
AS
BEGIN
	--string pAgentCodeIn, string pAgentCode, string pTel, string pCName
	SET NOCOUNT ON;
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pStatus = ISNULL(@pStatus, '');
	SET @pCustCName = ISNULL(@pCustCName, '');
	SET @pUserLineGrp = ISNULL(@pUserLineGrp, '');
	SET @pTelbCustomerID = ISNULL(@pTelbCustomerID, '')
	SET @pTelbSMS = ISNULL(@pTelbSMS, '')
	SET @pTelbAcctVer = ISNULL(@pTelbAcctVer,2)
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	IF @pPageSize <= 0
		SET @pPageSize = 0

	;WITH cteAllTelebetTranDtl AS (
		SELECT RowID, wTelebetTranRid, wType FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wTelebetTranRid, wType FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wSessionID, wStatus, wSysStage, wCurDateTime FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCustomerRid, wSessionID, wStatus, wSysStage, wCurDateTime FROM arch.vwTelebetTran AS vtt WITH (nolock)
	),cteActiveTelbCust
	AS (
		SELECT TOP 1 
			ett.RowID AS wTelebetTranRid,
			ettd.RowID AS wTelebetTranDtlRid,
			ett.wAgentCodeIn,
			ett.wCustomerRid,
			ett.wSessionID,
			ett.wStatus,
			ett.wSysStage
		FROM cteAllTelebetTran ett
		INNER JOIN cteAllTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wStatus = 'O'
			AND ettd.wType = 'FUND_IN'
		ORDER BY ett.wCurDateTime DESC 
		),
	ctevwCustomer
	AS (
		SELECT mc.RowID,
			CASE WHEN (ma.wAgentCode_Old = '') THEN ma.wAgentCode ELSE ma.wAgentCode_Old END AS wAgentCode,
			ma.wAgentCode_Display,
			mc.wAgentCodeIn,
			ma.wCName AS wAgentCName,
			ma.wEName AS wAgentEName,
			mc.wCustCName,
			mc.wCustEName,
			mc.wTelbCustomerID,
			mc.wTelbCustomerNumID,
			mc.wTelbSMS,
			mc.wTelbCurrCode,
			mc.wTelbBPlayRatio,
			mu.wCName,
			mc.wStatus,
			ma.wLineGrp,
			ma.wViewGrp,
			ISNULL(wTelebetTranRid, 0) AS wTelebetTranRid,
			ISNULL(wTelebetTranDtlRid, 0) AS wTelebetTranDtlRid,
			ISNULL(catc.wStatus,'C') AS wTelbStatus,
			ISNULL(catc.wSessionID,0) AS wSessionID,
			ISNULL(catc.wSysStage,'1') AS wSysStage
		FROM dbo.mCustomer AS mc
		LEFT OUTER JOIN dbo.mAgent AS ma
			ON mc.wAgentCodeIn = ma.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS mu
			ON mc.wUpdBy = mu.RowID
		LEFT JOIN cteActiveTelbCust catc
			ON mc.wAgentCodeIn = catc.wAgentCodeIn
				AND mc.RowID = catc.wCustomerRid
		WHERE mc.wIsTelbet = 'Y'
			--AND mc.wTelbAcctVer = @pTelbAcctVer
		),
	cteData
	AS (
		SELECT cvc.RowID ,
               cvc.wAgentCode ,
               cvc.wAgentCode_Display ,
               cvc.wAgentCodeIn ,
               cvc.wAgentCName ,
               cvc.wAgentEName ,
               cvc.wCustCName ,
               cvc.wCustEName ,
               cvc.wTelbCustomerID ,
               cvc.wTelbCustomerNumID ,
               cvc.wTelbSMS ,
               cvc.wTelbCurrCode ,
               cvc.wTelbBPlayRatio ,
               cvc.wCName ,
               cvc.wStatus ,
               cvc.wLineGrp ,
               cvc.wViewGrp ,
               cvc.wTelebetTranRid ,
               cvc.wTelebetTranDtlRid ,
               cvc.wTelbStatus ,
               cvc.wSessionID ,
               cvc.wSysStage
		FROM ctevwCustomer cvc
		WHERE (
				@pAgentCodeIn = ''
				OR wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pStatus = ''
				OR wStatus = @pStatus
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
			AND (
				@pUserLineGrp = ''
				OR wLineGrp = @pUserLineGrp
				OR wViewGrp = @pUserLineGrp
				)
			AND (
				@pTelbSMS = ''
				OR wTelbSMS LIKE '%' + @pTelbSMS + '%'
				)
			AND wAgentCodeIn NOT IN ('3300023479', '3300020578') -- 需要HIDDEN 呢兩個AGENT 所有數據 2017-04-06
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.RowID ,
           cd.wAgentCode ,
           cd.wAgentCode_Display ,
           cd.wAgentCodeIn ,
           cd.wAgentCName ,
           cd.wAgentEName ,
           cd.wCustCName ,
           cd.wCustEName ,
           cd.wTelbCustomerID ,
           cd.wTelbCustomerNumID ,
           cd.wTelbSMS ,
           cd.wTelbCurrCode ,
           cd.wTelbBPlayRatio ,
           cd.wCName ,
           cd.wStatus ,
           cd.wLineGrp ,
           cd.wViewGrp ,
           cd.wTelebetTranRid ,
           cd.wTelebetTranDtlRid ,
           cd.wTelbStatus ,
           cd.wSessionID ,
           cd.wSysStage ,
           cc.wRecordCount
	FROM cteData cd,
		cteCnt cc
	ORDER BY wAgentCode,
		cd.wTelbCustomerID DESC  OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;
END 
GO
