SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptEasyBetDailyInfoSCMv3]
(
	/*
	版面：報表->E城->日結報表(E城)
	EXEC [spq].[GetRptEasyBetDailyInfoSCMv3] '2018-11-10', 'Y','Y',''
	*/
	@pDate			AS		DATETIME2,
	@pIncludeMonth	AS		CHAR(1),
	@pIncludeAll	AS		CHAR(1),
	@pTelbTranVer   AS      VARCHAR(3)
)
AS

BEGIN
    DECLARE @sStartDate	AS		DATETIME2 ;  
	SET @sStartDate = DATEADD(DAY,(-DAY(@pDate) + 1),@pDate)
	--/* FOR edmx */
	/*
	Declare @rtnList table
    (
		AdmissionID				bigint,
		TelbCustomerID			varchar(30),
		CurrCode				varchar(3),
		TelbTranVer             varchar(3),
		CapitalSum				numeric(22, 4) default 0,
		RollingSum				numeric(22, 4) default 0,
		WinLossSum				numeric(22, 4) default 0,
		WithdrawalCapitalSum	numeric(22, 4) default 0,
		WithdrawalWinSum		numeric(22, 4) default 0,
		TableCheckOutAmtSum		numeric(22, 4) default 0,
		BPlayRatio				numeric(18, 4) default 0,
		IsExit					varchar(1)
	);
	Select * from @rtnList

	return
	--*/
	SET NOCOUNT ON

	Create table #rtnList
	(
		AdmissionID				bigint,
		TelbCustomerID			varchar(30),
		CurrCode				varchar(3),
		TelbTranVer             varchar(3),
		CapitalSum				numeric(22, 4) default 0,
		RollingSum				numeric(22, 4) default 0,
		WinLossSum				numeric(22, 4) default 0,
		WithdrawalCapitalSum	numeric(22, 4) default 0,
		WithdrawalWinSum		numeric(22, 4) default 0,
		TableCheckOutAmtSum		numeric(22, 4) default 0,
		BPlayRatio				numeric(18, 4) default 0,
		IsExit					varchar(1)
	);

	;With cteAllDailySnapshot AS
	(
		SELECT  ettib.AdmissionID, ettib.FundIn AS Capital, ettib.Rolling, ettib.WinLoss, ettib.WithdrawalCapital,
			ettib.WithdrawalWin, ettib.TableCheckOutAmt, ettib.CageCodeIn, ettib.PitDate
		FROM SUNERP.dbo.TelebetTranDailySnapshot AS ettib WITH (NOLOCK)
	),
	cteAllTelebetTranDtl AS (
		SELECT ettd.RowID, ettd.AdmissionID, ettd.ActionType, ettd.PitDate
		FROM SUNERP.dbo.TelebetTranDtl AS ettd WITH (nolock)
	),
	cteAllTelebetTran AS (
		SELECT ett.RowID, ett.AdmissionID, ett.CageCodeIn, ett.CustomerRid, ett.CurrCode, ett.TelbTranVer, ett.Ratio, ett.SysStatus
		FROM SUNERP.dbo.TelebetTran AS ett WITH (nolock)
	),
	cteSessionSum AS
	(
	SELECT  AdmissionID,
			SUM(Capital) AS CapitalSum,
			SUM(Rolling) AS RollingSum,
			SUM(WinLoss) AS WinLossSum,
			SUM(WithdrawalCapital) AS WithdrawalCapitalSum,
			SUM(WithdrawalWin) AS WithdrawalWinSum,
			SUM(TableCheckOutAmt) AS TableCheckOutAmtSum 
	FROM (
		SELECT  ettieb.AdmissionID,
				ettieb.Capital,
				ettieb.Rolling,
				ettieb.WinLoss,
				ettieb.WithdrawalCapital,
				ettieb.WithdrawalWin,
				ettieb.TableCheckOutAmt
		FROM cteAllDailySnapshot ettieb
		WHERE (ettieb.PitDate = @pDate AND @pIncludeMonth = 'N' AND @pIncludeAll = 'N')
		      OR ((@pIncludeMonth = 'Y' OR @pIncludeAll = 'Y')  AND ettieb.PitDate >= @sStartDate AND ettieb.PitDate <= @pDate)
	  UNION ALL 
		SELECT  ettieb.AdmissionID,
		        ettieb.Capital,
				ettieb.Rolling,
				ettieb.WinLoss,
				ettieb.WithdrawalCapital,
				ettieb.WithdrawalWin,
				ettieb.TableCheckOutAmt
		FROM cteAllDailySnapshot ettieb
		WHERE (@pIncludeAll = 'Y' AND ettieb.PitDate < @sStartDate) AND ettieb.AdmissionID IN (SELECT AdmissionID FROM cteAllTelebetTran WHERE SysStatus = 'O')
	   ) AS data GROUP BY AdmissionID
	)
	INSERT INTO #rtnList
	SELECT tt.AdmissionID,
		c.wTelbCustomerID,
		tt.CurrCode,
		CASE tt.TelbTranVer WHEN 1 THEN 'V1' ELSE 'V2' END,
		ss.CapitalSum,
		ss.RollingSum,
		ss.WinLossSum,
		ss.WithdrawalCapitalSum,
		ss.WithdrawalWinSum,
		ss.TableCheckOutAmtSum,
		tt.Ratio AS BPlayRatio,
		CASE tt.SysStatus WHEN 'O' THEN 'Y' ELSE 'N' END AS IsExit
	FROM cteAllTelebetTran tt
	INNER JOIN cteSessionSum ss ON ss.AdmissionID = tt.AdmissionID
	INNER JOIN RollsMary.dbo.mCustomer c ON c.RowID = tt.CustomerRid AND c.wIsTelbet = 'Y'	
	WHERE  (ISNULL(@pTelbTranVer,'') = '' OR tt.TelbTranVer	= @pTelbTranVer) AND tt.SysStatus IN ('O','C')


	--------------------------------------------------------------------------------------------------------  
	Select  *  From #rtnList
	Order by TelbCustomerID, AdmissionID


	IF OBJECT_ID('tempdb..#rtnList') IS NOT NULL
		DROP TABLE #rtnList
END
GO
