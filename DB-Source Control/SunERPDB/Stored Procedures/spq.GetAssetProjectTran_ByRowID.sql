SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAssetProjectTran_ByRowID]
(
	--exec [spq].[GetAssetProjectTran_ByRowID] 10000000010000
	@pRowID			BIGINT,
	@pInJson		NVARCHAR(MAX)
)
AS
BEGIN 
	SET NOCOUNT ON;
	--DECLARE @pRowID BIGINT = 10000000010000,
	--@pInJson		NVARCHAR(MAX) = N'[{"RowID":10000000010002,"CrtTimestamp":"2020-06-05T15:29:25.7570191","ProjectName":"澳門酒店11","AssetEstValue":2930000.0000,"CompNetValue":10000.0000,"CompDebtValue":323440000.0000,"MaxLoanAmt":10000.0000,"AnnualRate":0.1000,"EstRevenue":30000000.0000,"LoanAgentCodeIn":"2100031812","ProjectFollowBy":"Leo","AssetFollowBy":1000001645,"CreditFollowBy":10000000019783,"RecStatus":"A","RecRemark":"testing!!!","Address":"8822","Latitude":0.000000,"Longitude":0.000000,"UpdBy":1000000124,"UpdDT":"2020-06-10T12:23:46.6858918","RefNo":"MA001","IOURefNo":"A33164,a06331"}]'
	DECLARE 
	@sRowID			BIGINT = @pRowID,
	@sAgentCodeIn	VARCHAR(14) = '',
	@sTotalAmount	NUMERIC(22,4) = 02
	
	
	Create TABLE #sRtn (
		RowID   bigint
		,CrtTimestamp   datetime2(7)
		,ProjectName   nvarchar(500)
		,AssetEstValue   numeric(18, 4)--項目估值
		,CompNetValue   numeric(18, 4)--公司淨值
		,CompDebtValue   numeric(18, 4)--公司負債
		,MaxLoanAmt   numeric(18, 4)--最高借貸額
		,TotalAmount	 numeric(18, 4) --資產借貸
		,AnnualRate   numeric(18, 4)--年利率
		,EstRevenue   numeric(18, 4)--預計收益
		,LoanAgentCodeIn   varchar(14)
		,AgentCodeDisplay	NVARCHAR(30)
		,ProjectFollowBy   nvarchar(50)
		,AssetFollowBy   BIGINT
        ,AssetFollowByCName   NVARCHAR(30)
		,CreditFollowBy   bigint
        ,CreditFollowByCName   NVARCHAR(30)
		,RecStatus   char(1)
		,RecRemark   nvarchar(2000)
		,Address   nvarchar(2000)
		,Latitude   numeric(12, 6)
		,Longitude   numeric(12, 6)
		,UpdBy  bigint
		,UpdDT  datetime2(7)
		,RefNo  nvarchar(30) --項目編號
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	);

	CREATE TABLE #sAssetProjectTran (
		RowID   BIGINT,
		CrtTimestamp   datetime2(7),
		ProjectName   nvarchar(500),
		AssetEstValue   numeric(18, 4),--項目估值
		CompNetValue   numeric(18, 4),--公司淨值
		CompDebtValue   numeric(18, 4),--公司負債
		MaxLoanAmt   numeric(18, 4),--最高借貸額
		AnnualRate   numeric(18, 4),--年利率
		EstRevenue   numeric(18, 4),--預計收益
		LoanAgentCodeIn   varchar(14),
		ProjectFollowBy   nvarchar(50),
		AssetFollowBy   BIGINT,
		CreditFollowBy   BIGINT,
		RecStatus   char(1),
		RecRemark   nvarchar(2000),
		Address   nvarchar(2000),
		Latitude   numeric(12, 6),
		Longitude   numeric(12, 6),
		UpdBy  BIGINT,
		UpdDT  datetime2(7),
		RefNo  nvarchar(30), --項目編號
		IOURefNo	NVARCHAR(2000),
		AssetIOUAmt numeric(18, 4) -- 假M 單 資產借貸 -- added on 03/07/2020
	)

	
	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sAssetProjectTran
		(
		    RowID,
		    CrtTimestamp,
		    ProjectName,
		    AssetEstValue,
		    CompNetValue,
		    CompDebtValue,
		    MaxLoanAmt,
		    AnnualRate,
		    EstRevenue,
		    LoanAgentCodeIn,
		    ProjectFollowBy,
		    AssetFollowBy,
		    CreditFollowBy,
		    RecStatus,
		    RecRemark,
		    Address,
		    Latitude,
		    Longitude,
		    UpdBy,
		    UpdDT,
		    RefNo,
			IOURefNo,
			AssetIOUAmt
		)
		SELECT 
			RowID,
			CrtTimestamp,
			ProjectName,
			AssetEstValue,
			CompNetValue,
			CompDebtValue,
			MaxLoanAmt,
			AnnualRate,
			EstRevenue,
			LoanAgentCodeIn,
			ProjectFollowBy,
			AssetFollowBy,
			CreditFollowBy,
			RecStatus,
			RecRemark,
			Address,
			Latitude,
			Longitude,
			UpdBy,
			UpdDT,
			RefNo,
			IOURefNo,
			AssetIOUAmt
		FROM OPENJSON (@pInJson) 
		WITH  
		(
			RowID				BIGINT				'$.RowID',
			CrtTimestamp		datetime2(7)		'$.CrtTimestamp',
			ProjectName			nvarchar(500)		'$.ProjectName',
			AssetEstValue		numeric(18, 4)		'$.AssetEstValue',
			CompNetValue		numeric(18, 4)		'$.CompNetValue',
			CompDebtValue		numeric(18, 4)		'$.CompDebtValue',
			MaxLoanAmt			numeric(18, 4)		'$.MaxLoanAmt',
			AnnualRate			numeric(18, 4)		'$.AnnualRate',
			EstRevenue			numeric(18, 4)		'$.EstRevenue',
			LoanAgentCodeIn		VARCHAR(14)			'$.LoanAgentCodeIn',
			ProjectFollowBy		nvarchar(50)		'$.ProjectFollowBy',
			AssetFollowBy		BIGINT				'$.AssetFollowBy',
			CreditFollowBy		BIGINT				'$.CreditFollowBy',
			RecStatus			CHAR(1)				'$.RecStatus',
			RecRemark			nvarchar(2000)		'$.RecRemark',
			Address				nvarchar(2000)		'$.Address',
			Latitude			numeric(12, 6)		'$.Latitude',
			Longitude			numeric(12, 6)		'$.Longitude',
			UpdBy				BIGINT				'$.UpdBy',
			UpdDT				datetime2(7)		'$.UpdDT',
			RefNo				NVARCHAR(30)			'$.RefNo',
			IOURefNo			NVARCHAR(2000)		'$.IOURefNo',
			AssetIOUAmt			numeric(18, 4)		'$.AssetIOUAmt'
		) 
	END

	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())


	
	INSERT INTO #sRtn
	(
	    RowID,
	    CrtTimestamp,
	    ProjectName,
	    AssetEstValue,
	    CompNetValue,
	    CompDebtValue,
	    MaxLoanAmt,
		TotalAmount,
	    AnnualRate,
	    EstRevenue,
	    LoanAgentCodeIn,
	    AgentCodeDisplay,
	    ProjectFollowBy,
	    AssetFollowBy,
	    AssetFollowByCName,
	    CreditFollowBy,
	    CreditFollowByCName,
	    RecStatus,
	    RecRemark,
	    Address,
	    Latitude,
	    Longitude,
	    UpdBy,
	    UpdDT,
		RefNo
	)
	SELECT apt.RowID,
           apt.CrtTimestamp,
           apt.ProjectName,
           apt.AssetEstValue,
           apt.CompNetValue,
           apt.CompDebtValue,
           apt.MaxLoanAmt,
		   0,
           apt.AnnualRate,
           apt.EstRevenue,
           apt.LoanAgentCodeIn,
		   ISNULL(ma.wAgentCode_Display, '') AS AgentCode_Display,
           apt.ProjectFollowBy,
           apt.AssetFollowBy,
		   ISNULL(mu.wCName, '') AS AssetFollowByCName,	   
           apt.CreditFollowBy,
		   ISNULL(mu2.wCName, '') AS CreditFollowByCName,
           apt.RecStatus,
           apt.RecRemark,
           apt.Address,
           apt.Latitude,
           apt.Longitude,
           apt.UpdBy,
           apt.UpdDT ,
		   apt.RefNo
		   FROM #sAssetProjectTran AS apt
		   LEFT JOIN RollsMary.dbo.mAgent AS ma
		   ON apt.LoanAgentCodeIn = ma.wAgentCodeIn
		   LEFT JOIN RollsMary.dbo.mUsr AS mu
		   ON mu.RowID = apt.AssetFollowBy 
		   LEFT JOIN RollsMary.dbo.mUsr AS mu2
		   ON mu2.RowID = apt.CreditFollowBy 
	


	SELECT @sAgentCodeIn = sr.LoanAgentCodeIn 
	FROM #sRtn AS sr
	;WITH cteIOURefNoList AS(
	SELECT smr.RowID, value AS IOURefNo FROM #sAssetProjectTran AS smr
	CROSS APPLY STRING_SPLIT(smr.IOURefNo, ',') AS ss),
	cteAgentIOU AS(
	SELECT 
	eit.wRefNo AS RefNo,
	eit.wAgentCodeIn AS AgentCodeIn,
	ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS AmountHKD
	FROM cteIOURefNoList AS ari
	INNER JOIN RollsMary.dbo.eIOUTran AS eit
		ON eit.wRefNo = ari.IOURefNo
	LEFT JOIN #sCurrRate_IOU scr 
		ON eit.wCurrCode = scr.CurrCode
	WHERE 
	ari.RowID = @sRowID
	AND
    eit.wIOUType = 'CH'
	AND RIGHT(eit.wTranType, 1) = 'O'
	UNION ALL		
	SELECT 
	eit.wRefNo AS RefNo,
	eit.wAgentCodeIn AS AgentCodeIn,		  
	ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS AmountHKD
	FROM RollsMary.dbo.eIOUTran AS eit	
	LEFT JOIN #sCurrRate_IOU scr 
		ON eit.wCurrCode = scr.CurrCode
	WHERE eit.wAgentCodeIn = @sAgentCodeIn
		  AND eit.wIOUType = 'CH'
		  AND RIGHT(eit.wTranType, 1) = 'O'
	)

	SELECT @sTotalAmount = SUM(cai.AmountHKD) FROM cteAgentIOU cai
	
	SELECT @sTotalAmount = ISNULL(@sTotalAmount, 0) + sapt.AssetIOUAmt FROM  #sAssetProjectTran sapt


		SELECT sr.RowID,
               sr.CrtTimestamp,
               sr.ProjectName,
               sr.AssetEstValue,
               sr.CompNetValue,
               sr.CompDebtValue,
               sr.MaxLoanAmt,
			   ISNULL(@sTotalAmount, 0) AS TotalAmount,
               sr.AnnualRate,
               sr.EstRevenue,
               sr.LoanAgentCodeIn,
               sr.AgentCodeDisplay,
               sr.ProjectFollowBy,
               sr.AssetFollowBy,
               sr.AssetFollowByCName,
               sr.CreditFollowBy,
               sr.CreditFollowByCName,
               sr.RecStatus,
               sr.RecRemark,
               sr.Address,
               sr.Latitude,
               sr.Longitude,
               sr.UpdBy,
               sr.UpdDT,
			   sr.RefNo
			   FROM #sRtn AS sr

		
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;	
			
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
        DROP TABLE #sCurrRate_IOU;
					
	IF OBJECT_ID('tempdb..#sAssetProjectTran') IS NOT NULL
        DROP TABLE #sAssetProjectTran;	
END 

GO
