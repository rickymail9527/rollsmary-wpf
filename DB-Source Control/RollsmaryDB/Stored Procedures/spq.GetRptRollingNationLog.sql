SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptRollingNationLog]
(
	@pCompNoXML			XML,    
	@pCageXML			XML,
	@pFDate				DATE = NULL,
	@pTDate				DATE = NULL,
	@pUsrID				VARCHAR(15)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE	@sDocHandle INT;

	SET @pUsrID = ISNULL(@pUsrID,'');
	SET @pTDate = DATEADD(DAY, +1, @pTDate)

	/* DBML
	DECLARE @sRtn TABLE
	(
		wAgentCodeIn VARCHAR(14), 
		wAgentCode_Display NVARCHAR(30),
		wCName NVARCHAR(50), 
		wCompNo INT,
		wCompCName NVARCHAR(30),
		wCageCodeIn VARCHAR(14),
		wCageCName NVARCHAR(30),
		wRollDateTime DATETIME2(7) NOT NULL,
		wOperationDesc NVARCHAR(10),
		wLogDesc NVARCHAR(200),
		wUpdBy BIGINT,
		wUpdByCName NVARCHAR(30),
		wAuthBy BIGINT,
		wAuthByCName NVARCHAR(30)
	)
	SELECT * FROM @sRtn sr RETURN;
	--*/

	create table #sCompList
	(
		wCompNo INT PRIMARY KEY
	);

	create table #sCageList
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
	INSERT INTO
		#sCompList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCompNo INT
	    );

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCageXML;
	    
	INSERT INTO
		#sCageList
	SELECT distinct
		*	
	FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCageCodeIn VARCHAR(14)
	    );

 --   DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTranLog VARCHAR(1);

	
		SET @sTable = 'eTranLog';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTranLog OUTPUT;	--varchar(1)

	;WITH cteTranLog AS (
		SELECT 
			etl.wRecRid, etl.wAgentCodeIn, etl.wLogDesc, etl.wOperation, etl.wUpdBy, etl.wAuthBy 
		FROM dbo.eTranLog etl
		INNER JOIN #sCompList scl
			ON scl.wCompNo = etl.wCompNo
		WHERE 
			etl.wDataCode = 'eRollTran'
			AND etl.wCurDateTime BETWEEN @pFDate AND @pTDate
			AND (etl.wUpdBy = @pUsrID OR @pUsrID = '')

		UNION ALL
		SELECT 
			etl.wRecRid, etl.wAgentCodeIn, etl.wLogDesc, etl.wOperation, etl.wUpdBy, etl.wAuthBy 
		FROM arch.vwTranLog etl
		INNER JOIN #sCompList scl
			ON scl.wCompNo = etl.wCompNo
		WHERE
            @sUseArchTranLog = 'Y'
			AND etl.wDataCode = 'eRollTran'
			AND etl.wCurDateTime BETWEEN @pFDate AND @pTDate
			AND (etl.wUpdBy = @pUsrID OR @pUsrID = '')
	),
	cteRollTranDtl AS (
		SELECT ertd.wTranNo, ertd.wRollDateTime, ertd.wCompNo, ertd.wCageCodeIn, ertd.RowID 
		FROM dbo.eRollTranDtl ertd
		INNER JOIN cteTranLog ctl
			ON ctl.wRecRid = ertd.RowID
		UNION ALL
		SELECT ertd.wTranNo, ertd.wRollDateTime, ertd.wCompNo, ertd.wCageCodeIn, ertd.RowID 
		FROM arch.vwRollTranDtl ertd
		INNER JOIN cteTranLog ctl
			ON ctl.wRecRid = ertd.RowID
	)
	SELECT
		ma.wAgentCodeIn, 
		ma.wAgentCode_Display,
		ma.wCName, 
		mc.wCompNo,
		mc.wCName AS wCompCName,
		mc2.wCageCodeIn,
		mc2.wCName AS wCageCName,
		ertd.wRollDateTime,
		(CASE etl.wOperation WHEN 1 THEN N'刪除' WHEN 2 THEN N'新增' WHEN 3 THEN N'更新' WHEN 4 THEN N'跳過' END) AS wOperationDesc,		
		CASE WHEN CHARINDEX('<_txtProvince_County_City_>', etl.wLogDesc) > 0 THEN SUBSTRING(etl.wLogDesc, CHARINDEX('<_txtProvince_County_City_>', etl.wLogDesc)+28, LEN(etl.wLogDesc)) ELSE '' END  AS wLogDesc,
		etl.wUpdBy,
		mu.wCName AS wUpdByCName,
		etl.wAuthBy,
		(CASE WHEN etl.wAuthBy = 0 THEN N'系統操作' ELSE mu2.wCName END) AS wAuthByCName
	FROM cteTranLog etl WITH (NOLOCK)
	INNER JOIN cteRollTranDtl ertd
		ON ertd.RowID = etl.wRecRid
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = etl.wAgentCodeIn
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ertd.wCompNo
	INNER JOIN dbo.mCage mc2
		ON mc2.wCageCodeIn = ertd.wCageCodeIn
	INNER JOIN #sCompList scl
		ON scl.wCompNo = ertd.wCompNo
	INNER JOIN #sCageList scl2
		ON scl2.wCageCodeIn = ertd.wCageCodeIn
	INNER JOIN dbo.mUsr mu
		ON mu.RowID = etl.wUpdBy
	left JOIN dbo.mUsr mu2
		ON mu2.RowID = etl.wAuthBy
	ORDER BY ertd.wRollDateTime

	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList

	IF OBJECT_ID('tempdb..#sCageList') IS NOT NULL
		DROP TABLE #sCageList

	EXEC sp_xml_removedocument @sDocHandle
END


GO
