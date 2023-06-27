SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRptTelebetDailyInfo]
(
	/*
	版面：報表->E城->日結報表(E城)
	EXEC [spq].[GetRptTelebetDailyInfo] '2018-11-10', 'Y','Y',0

	2019-07-03 因為97是不會截更的，所以改為用34的截更日期
	2019-09-20 UE暫時不會有34，改用33的截更日期
	*/
	@pDate			AS		DATETIME2,
	@pIncludeMonth	AS		CHAR(1),  --Y/N
	@pIncludeAll	AS		CHAR(1),  --Y/N
	@pTelbTranVer   AS      INT -- 0 所有 1 電投  2 好E投
)
AS

BEGIN
	--/* FOR edmx */
	/*
	Declare @rtnList table
    (
		AdmissionID				bigint,
		TelbCustomerID			varchar(30),
		CurrCode				varchar(3),
		TelbTranVerName         nvarchar(3),
		CapitalSum				numeric(22, 4) default 0,
		RollingSum				numeric(22, 4) default 0,
		WinLossSum				numeric(22, 4) default 0,
		WithdrawalCapitalSum	numeric(22, 4) default 0,
		WithdrawalWinSum		numeric(22, 4) default 0,
		Tips					numeric(22, 4) default 0,
		TableCheckOutAmtSum		numeric(22, 4) default 0,
		BPlayRatio				numeric(18, 4) default 0,
		BPlayRefNo				varchar(30),
		IsExit					varchar(1)
	);
	Select * from @rtnList

	return
	--*/
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	Create table #rtnList
	(
		AdmissionID				bigint,
		TelbCustomerID			varchar(30),
		CurrCode				varchar(3),
		TelbTranVerName         nvarchar(3),
		CapitalSum				numeric(22, 4) default 0,
		RollingSum				numeric(22, 4) default 0,
		WinLossSum				numeric(22, 4) default 0,
		WithdrawalCapitalSum	numeric(22, 4) default 0,
		WithdrawalWinSum		numeric(22, 4) default 0,
		Tips					numeric(22, 4) default 0,
		TableCheckOutAmtSum		numeric(22, 4) default 0,
		BPlayRatio				numeric(18, 4) default 0,
		BPlayRefNo				varchar(30),
		IsExit					varchar(1)
	);

	CREATE TABLE #sSumAmt(
		AdmissionID				BIGINT,
		CapitalSum				NUMERIC(22, 4) DEFAULT 0,
		RollingSum				NUMERIC(22, 4) DEFAULT 0,
		WinLossSum				NUMERIC(22, 4) DEFAULT 0,
		WithdrawalCapitalSum	NUMERIC(22, 4) DEFAULT 0,
		WithdrawalWinSum		NUMERIC(22, 4) DEFAULT 0,
		Tips					NUMERIC(22, 4) DEFAULT 0,
		TableCheckOutAmtSum		NUMERIC(22, 4) DEFAULT 0,
	)

	--注意@pIncludeMonth = 'Y' AND @pIncludeAll = 'Y'的不Get數據
	IF @pIncludeMonth = 'N' AND @pIncludeAll = 'N'
	BEGIN
		INSERT INTO #sSumAmt
		(
		    AdmissionID,
		    CapitalSum,
		    RollingSum,
		    WinLossSum,
		    WithdrawalCapitalSum,
		    WithdrawalWinSum,
		    Tips,
		    TableCheckOutAmtSum
		)
		SELECT  ttds.AdmissionID,
				SUM(ttds.FundIn),
				SUM(ttds.Rolling),
				SUM(ttds.WinLoss),
				SUM(ttds.WithdrawalCapital),
				SUM(ttds.WithdrawalWin),
				SUM(ttds.Tips),
				SUM(ttds.TableCheckOutAmt) --枱面數直接拿就可以了，不用FundIn + WinLoss - WithdrawalCapital - WithdrawalWin - Tips 計了
		FROM SUNERP.dbo.TelebetTranDailySnapshot AS ttds WITH (NOLOCK)
		WHERE ttds.PitDate = @pDate
		GROUP BY ttds.AdmissionID
	END
	ELSE IF(@pIncludeMonth = 'Y' AND @pIncludeAll = 'N')
	BEGIN
		DECLARE @sPitYear VARCHAR(4),
				@sPitMonth VARCHAR(2)

		SELECT TOP 1 @sPitYear = ttds.PitYear, @sPitMonth = ttds.PitMonth
		FROM dbo.TelebetTranDailySnapshot ttds WITH(NOLOCK)
		WHERE ttds.PitDate = @pDate

		INSERT INTO #sSumAmt
		(
		    AdmissionID,
		    CapitalSum,
		    RollingSum,
		    WinLossSum,
		    WithdrawalCapitalSum,
		    WithdrawalWinSum,
		    Tips,
		    TableCheckOutAmtSum
		)
		SELECT  ttds.AdmissionID,
				SUM(ttds.FundIn),
				SUM(ttds.Rolling),
				SUM(ttds.WinLoss),
				SUM(ttds.WithdrawalCapital),
				SUM(ttds.WithdrawalWin),
				SUM(ttds.Tips),
				SUM(ttds.TableCheckOutAmt) --枱面數直接拿就可以了，不用FundIn + WinLoss - WithdrawalCapital - WithdrawalWin - Tips 計了
		FROM SUNERP.dbo.TelebetTranDailySnapshot AS ttds WITH (NOLOCK)
		WHERE ttds.PitYear = @sPitYear AND 
			  ttds.PitMonth = @sPitMonth AND 
			  ttds.PitDate <= @pDate
		GROUP BY ttds.AdmissionID
	END
	ELSE IF(@pIncludeMonth = 'N' AND @pIncludeAll = 'Y')
	BEGIN
		INSERT INTO #sSumAmt
		(
		    AdmissionID,
		    CapitalSum,
		    RollingSum,
		    WinLossSum,
		    WithdrawalCapitalSum,
		    WithdrawalWinSum,
		    Tips,
		    TableCheckOutAmtSum
		)
		SELECT  ttds.AdmissionID,
				SUM(ttds.FundIn),
				SUM(ttds.Rolling),
				SUM(ttds.WinLoss),
				SUM(ttds.WithdrawalCapital),
				SUM(ttds.WithdrawalWin),
				SUM(ttds.Tips),
				SUM(ttds.TableCheckOutAmt) --枱面數直接拿就可以了，不用FundIn + WinLoss - WithdrawalCapital - WithdrawalWin - Tips 計了
		FROM SUNERP.dbo.TelebetTranDailySnapshot AS ttds WITH (NOLOCK)
		WHERE ttds.PitDate <= @pDate
		GROUP BY ttds.AdmissionID
	END

	;With cteAllDailySnapshot AS
	(
		SELECT  ettib.AdmissionID, ettib.FundIn AS Capital, ettib.Rolling, ettib.WinLoss, ettib.WithdrawalCapital,
			ettib.WithdrawalWin, ettib.TableCheckOutAmt, ettib.CageCodeIn, ettib.PitDate, ettib.Tips
		FROM SUNERP.dbo.TelebetTranDailySnapshot AS ettib WITH (NOLOCK)
	),
	cteAllTelebetTranDtl AS (
		SELECT ettd.RowID, ettd.AdmissionID, ettd.ActionType, ettd.PitDate
		FROM SUNERP.dbo.TelebetTranDtl AS ettd WITH (nolock)
	),
	cteAllTelebetTran AS (
		SELECT ett.RowID, ett.AdmissionID, ett.CageCodeIn, ett.CustomerRid, ett.CurrCode, ett.TelbTranVer, ett.Ratio, ett.SysStatus, ett.CheckOutDT
		FROM SUNERP.dbo.TelebetTran AS ett WITH (nolock)
	)
	INSERT INTO #rtnList
	SELECT tt.AdmissionID,
		c.wTelbCustomerID,
		tt.CurrCode,
		CASE tt.TelbTranVer WHEN 1 THEN N'電投' ELSE N'好E投' END,
		sa.CapitalSum,
		sa.RollingSum,
		sa.WinLossSum,
		sa.WithdrawalCapitalSum,
		sa.WithdrawalWinSum,
		sa.Tips,
		sa.TableCheckOutAmtSum,
		tt.Ratio AS BPlayRatio,
		ttpti.RefNo AS BPlayRefNo,
		IIF(tt.CheckOutDT IS NULL OR ps.PitDate > @pDate,'N','Y') AS IsExit
	FROM cteAllTelebetTran tt
	INNER JOIN #sSumAmt sa ON sa.AdmissionID = tt.AdmissionID
	INNER JOIN RollsMary.dbo.mCustomer c ON c.RowID = tt.CustomerRid AND c.wIsTelbet = 'Y'	
	LEFT JOIN dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = sa.AdmissionID AND ttpti.PlayType = 'BPLAY' --一個入場編號正常只有一個B數單
	LEFT JOIN dbo.PitShift ps ON (ps.CageCodeIn = IIF(tt.CageCodeIn='9700000001','3300000001',tt.CageCodeIn) AND tt.CheckOutDT BETWEEN ps.StartDT and ps.EndDT) --因為97是不會截更的，所以改為用34的截更日期 --2019-09-20 UE暫時不會有34，改用33的截更日期
	WHERE  (ISNULL(@pTelbTranVer,0) = 0 OR tt.TelbTranVer = @pTelbTranVer) AND tt.SysStatus IN ('O','C')


	--------------------------------------------------------------------------------------------------------  
	Select  *  From #rtnList
	Order by TelbCustomerID, AdmissionID


	IF OBJECT_ID('tempdb..#rtnList') IS NOT NULL
		DROP TABLE #rtnList
	IF OBJECT_ID('tempdb..#sSumAmt') IS NOT NULL
		DROP TABLE #sSumAmt
END
GO
