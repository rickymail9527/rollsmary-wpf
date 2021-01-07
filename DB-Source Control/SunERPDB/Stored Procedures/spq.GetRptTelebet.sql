SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptTelebet]
(
	/*
	  版面: 報表->E城->E城報表
	  EXEC [spq].[GetRptTelebet] '','2017-08-01','2019-11-30',0,'O','Y'
	*/
	@pAgentCodeIn 	AS 		VARCHAR(14),
	@pFDate			AS		DATETIME2,
	@pTDate			AS		DATETIME2,
	@pTelbTranVer   AS      INT,          -- 0 所有 1 電投  2 好E投
	@pAlreadyExit	AS		VARCHAR(1)		-- O - 未離場, C - 已離場 
)
AS
BEGIN

/*--/* FOR edmx */
  
	Declare @rtnList table
    (
		AdmissionID				BIGINT,
		TelbTranVerName         NVARCHAR(3),
		InDateTime				DATETIME2,
		OutDateTime				DATETIME,
		CurrCode				VARCHAR(3),
		BPlayTranRefNo 			VARCHAR(15),
		BPlayRaito				NUMERIC(18, 4) DEFAULT 0,
		TelbCustomerID			VARCHAR(30),
		CustCName				NVARCHAR(30),
        OpenCageCName			NVARCHAR(30),
		SavingCageCodeIn		VARCHAR(14),
		SavingCageCName			NVARCHAR(30),
		Capital					NUMERIC(18, 4) DEFAULT 0,
        Rolling					NUMERIC(18, 4) DEFAULT 0,
        WinLoss					NUMERIC(18, 4) DEFAULT 0,
		PartialWithdraw			NUMERIC(18, 4) DEFAULT 0,
		Tips				    NUMERIC(18, 4) DEFAULT 0,
		OutWithdraw				NUMERIC(18, 4) DEFAULT 0,
		SysStatus				NVARCHAR(3),
		ExchangeStatus			NVARCHAR(5)
	);
	Select * from @rtnList

	return
--*/
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchBPlayTran VARCHAR(1);

		SET @sTable = 'eBPlayTran';
		SET @sDateTime = @pFDate;
		EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchBPlayTran OUTPUT;	--varchar(1)

	Create table #rtnList
	(
		AdmissionID				BIGINT,
		TelbTranVerName         NVARCHAR(3),
		InDateTime				DATETIME2,
		OutDateTime				DATETIME,
		CurrCode				VARCHAR(3),
		BPlayTranRefNo 			VARCHAR(15),
		BPlayRaito				NUMERIC(18, 4) DEFAULT 0,
		TelbCustomerID			VARCHAR(30),
		CustCName				NVARCHAR(30),
        OpenCageCName			NVARCHAR(30),
		SavingCageCodeIn		VARCHAR(14),
		SavingCageCName			NVARCHAR(30),
		Capital					NUMERIC(18, 4) DEFAULT 0,
        Rolling					NUMERIC(18, 4) DEFAULT 0,
        WinLoss					NUMERIC(18, 4) DEFAULT 0,
		PartialWithdraw			NUMERIC(18, 4) DEFAULT 0,
		Tips				    NUMERIC(18, 4) DEFAULT 0,
		OutWithdraw				NUMERIC(18, 4) DEFAULT 0,
		SysStatus				NVARCHAR(3),
		ExchangeStatus			NVARCHAR(5)
	);
	----
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = DATEADD(MS, -1, DATEADD(D, 1, CONVERT(DATETIME2, @pTDate)))
	--------------------------------------------------------------------------------------------------------
	
	;With cteAllAdmissinID AS (
		SELECT ttd.AdmissionID
		FROM dbo.TelebetTranDtl AS ttd WITH (nolock) 
		WHERE ttd.CrtTimestamp BETWEEN @pFDate AND @pTDate 
		GROUP BY ttd.AdmissionID
	),cteAllTelebetTran AS (
		SELECT tt.RowID, tt.AdmissionID, tt.TelbTranVer, tt.CrtTimestamp, tt.CheckOutDT, tt.CurrCode, tt.SysStage, tt.CustomerRID, tt.CageCodeIn, 
		       tt.AgentCodeIn, tt.SysStatus, tt.Ratio
		FROM dbo.TelebetTran AS tt WITH (nolock)
		INNER JOIN cteAllAdmissinID caa WITH (nolock) ON caa.AdmissionID = tt.AdmissionID
	),cteAllTelebetTranDtl AS (
		SELECT ttd.RowID, ttd.AdmissionID, ttd.CrtTimestamp, ttd.CageCodeIn, ttd.Amount, ttd.ActionType, ttd.WithdrawalCapital, ttd.WithdrawalWin, ttd.SysStatus
		FROM dbo.TelebetTranDtl AS ttd
		INNER JOIN cteAllAdmissinID caa ON caa.AdmissionID = ttd.AdmissionID
	),TelebetTranPlayTypeInfo AS (
		SELECT ttpti.AdmissionID,ttpti.RefNo
		FROM dbo.TelebetTranPlayTypeInfo ttpti
		INNER JOIN cteAllAdmissinID caa ON caa.AdmissionID = ttpti.AdmissionID 
		WHERE ttpti.PlayType = 'BPLAY'
	),cteTelebetTranDailySnapshot AS (
		SELECT ttds.AdmissionID, ttds.CageCodeIn, SUM(ttds.FundIn) AS Capital, SUM(ttds.Rolling) AS Rolling, SUM(ttds.WinLoss) AS WinLoss,
				SUM(ttds.WithdrawalCapital + ttds.WithdrawalWin) AS PartialWithdraw,
				SUM(ttds.Tips) AS Tips,
				SUM(ttds.FundIn + ttds.WinLoss - ttds.WithdrawalCapital - ttds.WithdrawalWin - ttds.Tips) AS OutWithdraw
		FROM [dbo].[TelebetTranDailySnapshot] AS ttds WITH (nolock)
		INNER JOIN cteAllAdmissinID caa ON caa.AdmissionID = ttds.AdmissionID 
		GROUP BY ttds.AdmissionID, ttds.CageCodeIn
	)
	INSERT INTO #rtnList
	SELECT  tt.AdmissionID, 
	        CASE tt.TelbTranVer WHEN 1 THEN N'電投' ELSE N'好E投' END AS TelbTranVerName,
			tt.CrtTimestamp AS InDateTime,
			IIF(tt.SysStatus = 'C',tt.CheckOutDT,NULL) AS OutDateTime,
			tt.CurrCode,
			ISNULL(ttpti.RefNo,'-') AS BPlayRefNo,
			tt.Ratio AS BplayRaito,
			c.wTelbCustomerID AS TelbCustomerID,
			c.wCustCName AS CustCName,
			oc.wCName AS OpenCageCName,
			sc.wCageCodeIn AS SavingCageCodeIn,
			sc.wCName AS SavingCageCName,
			ISNULL(ttds.Capital,0) AS Capital,
			ISNULL(ttds.Rolling,0) AS Rolling,
			ISNULL(ttds.WinLoss,0) AS WinLoss,
			ISNULL(ttds.PartialWithdraw,0) AS PartialWithdraw,
			ISNULL(ttds.Tips,0) AS Tips,
			IIF(tt.SysStatus = 'C',ISNULL(ttds.OutWithdraw,0),0) AS OutWithdraw,
			IIF(tt.SysStatus = 'C',N'已離場',N'已入場') AS SysStatus,
			CASE WHEN tt.SysStage = '309' THEN N'交易成功' ELSE '' END AS ExchangeStatus
	FROM cteAllTelebetTran tt
	LEFT JOIN TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID
	LEFT JOIN cteTelebetTranDailySnapshot ttds ON ttds.AdmissionID = tt.AdmissionID 
	INNER JOIN RollsMary.dbo.mCustomer c ON c.RowID = tt.CustomerRID AND c.wIsTelbet = 'Y'
	INNER JOIN RollsMary.dbo.mCage oc ON oc.wCageCodeIn = tt.CageCodeIn
	LEFT JOIN RollsMary.dbo.mCage sc ON sc.wCageCodeIn = ttds.CageCodeIn
	WHERE tt.SysStatus = @pAlreadyExit
	AND (@pAgentCodeIn = '' OR tt.AgentCodeIn = @pAgentCodeIn)
	AND (ISNULL(@pTelbTranVer,0) = 0 OR tt.TelbTranVer = @pTelbTranVer)
	--------------------------------------------------------------------------------------------------------  
	SELECT  *  FROM #rtnList
	ORDER BY TelbCustomerID, AdmissionID, InDateTime


	IF OBJECT_ID('tempdb..#rtnList') IS NOT NULL
		DROP TABLE #rtnList

END
GO
