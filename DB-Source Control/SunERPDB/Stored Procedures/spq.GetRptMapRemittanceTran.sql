SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMapRemittanceTran] (
	@pLineGrp						NVARCHAR(20)='',		
	@pIncludeInactiveAccount		VARCHAR(1) = 'N',
	@pInJson NVARCHAR(max)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE
		@sLineGrp						NVARCHAR(20) = ISNULL(@pLineGrp,''),		
		@sIncludeInactiveAccount		VARCHAR(1) = ISNULL(@pIncludeInactiveAccount,'N')

	CREATE TABLE #sGetRptMapRemittanceTran
	(
		RowID BIGINT,
		RefNo VARCHAR(20),
		Location VARCHAR(30),
		CompNo INT,
		CageCodeIn VARCHAR(14),
		RemittanceDate DATE,
		CrtTimestamp DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		TranType VARCHAR(2),
		FromCurrCode VARCHAR(3),
		Amt NUMERIC(18, 4),
		FxRate NUMERIC(12, 6),
		FxRateDiv NUMERIC(12, 6),
		ToCurrCode VARCHAR(3),
		HandlingRate NUMERIC(12, 6),
		HandlingAmt NUMERIC(18, 4),
		TransferredAmt NUMERIC(18, 4),
		RefundAmt NUMERIC(18, 4),
		RefundHandlingAmt NUMERIC(18, 4),
		RefundedAmt NUMERIC(18, 4),
		Remark NVARCHAR(1000),
		DtlRemark NVARCHAR(200),
		Store VARCHAR(14),
		IsPriority CHAR(1),
		BatchUUID VARCHAR(30),
		RefundBatchUUID VARCHAR(30),
		RecStatus INT,
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		AuthBy BIGINT,
		McAmt NUMERIC(18, 4),
		McType CHAR(1),
		Mc NVARCHAR(100),
		McAgentCodeIn VARCHAR(14),
		Bank NVARCHAR(50),
		Branch NVARCHAR(100),
		CardName NVARCHAR(100),
		CardHolder NVARCHAR(100),
		CardNo VARCHAR(50)
	);

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetRptMapRemittanceTran
		(
		   RowID,
           RefNo,
           Location,
           CompNo,
           CageCodeIn,
           RemittanceDate,
           CrtTimestamp,
           AgentCodeIn,
           TranType,
           FromCurrCode,
           Amt,
           FxRate,
           FxRateDiv,
           ToCurrCode,
           HandlingRate,
           HandlingAmt,
           TransferredAmt,
           RefundAmt,
           RefundHandlingAmt,
           RefundedAmt,
           Remark,
           DtlRemark,
           Store,
           IsPriority,
           BatchUUID,
           RefundBatchUUID,
           RecStatus,
           UpdBy,
           UpdDT,
           AuthBy,

           McAmt,
           McType,
           Mc,
           McAgentCodeIn,
           Bank,
           Branch,
           CardName,
           CardHolder,
           CardNo
		)
		SELECT RowID,
           RefNo,
           Location,
           CompNo,
           CageCodeIn,
           RemittanceDate,
           CrtTimestamp,
           AgentCodeIn,
           TranType,
           FromCurrCode,
           Amt,
           FxRate,
           FxRateDiv,
           ToCurrCode,
           HandlingRate,
           HandlingAmt,
           TransferredAmt,
           RefundAmt,
           RefundHandlingAmt,
           RefundedAmt,
           Remark,
           DtlRemark,
           Store,
           IsPriority,
           BatchUUID,
           RefundBatchUUID,
           RecStatus,
           UpdBy,
           UpdDT,
           AuthBy,

           McAmt,
           McType,
           Mc,
           McAgentCodeIn,
           Bank,
           Branch,
           CardName,
           CardHolder,
           CardNo
		FROM OPENJSON (@pInJson) 
		WITH (
			RowID BIGINT '$.RowID',
			RefNo VARCHAR(20) '$.RefNo',
			Location VARCHAR(30) '$.Location',
			CompNo INT '$.CompNo',
			CageCodeIn VARCHAR(14) '$.CageCodeIn',
			RemittanceDate DATE '$.RemittanceDate',
			CrtTimestamp DATETIME2(7) '$.CrtTimestamp',
			AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
			TranType VARCHAR(2) '$.TranType',
			FromCurrCode VARCHAR(3) '$.FromCurrCode',
			Amt NUMERIC(18, 4) '$.Amt',
			FxRate NUMERIC(12 , 6) '$.FxRate',
			FxRateDiv NUMERIC(12 , 6) '$.FxRateDiv',
			ToCurrCode VARCHAR(3) '$.ToCurrCode',
			HandlingRate NUMERIC(12 , 6) '$.HandlingRate',
			HandlingAmt NUMERIC(18 , 4) '$.HandlingAmt',
			TransferredAmt NUMERIC(18 , 4) '$.TransferredAmt',
			RefundAmt NUMERIC(18 , 4) '$.RefundAmt',
			RefundHandlingAmt NUMERIC(18 , 4) '$.RefundHandlingAmt',
			RefundedAmt NUMERIC(18 , 4) '$.RefundedAmt',
			Remark NVARCHAR(1000) '$.Remark',
			DtlRemark NVARCHAR(200) '$.DtlRemark',
			Store VARCHAR(14) '$.Store',
			IsPriority CHAR(1) '$.IsPriority',
			BatchUUID VARCHAR(30) '$.BatchUUID',
			RefundBatchUUID VARCHAR(30) '$.RefundBatchUUID',
			RecStatus INT '$.RecStatus',
			UpdBy BIGINT '$.UpdBy',
			UpdDT DATETIME2(7) '$.UpdDT',
			AuthBy BIGINT '$.AuthBy',
			McAmt NUMERIC(18 , 4) '$.McAmt',
			McType CHAR(1) '$.McType',
			Mc NVARCHAR(100) '$.Mc',
			McAgentCodeIn VARCHAR(14) '$.McAgentCodeIn',
			Bank NVARCHAR(50) '$.Bank',
			Branch NVARCHAR(100) '$.Branch',
			CardName NVARCHAR(100) '$.CardName',
			CardHolder NVARCHAR(100) '$.CardHolder',
			CardNo VARCHAR(50) '$.CardNo'	

		) 
	END
	
	SELECT rt.RowID,
           rt.RefNo,
           rt.Location,
           rt.CompNo,
           rt.CageCodeIn,
           rt.RemittanceDate,
           rt.CrtTimestamp,
           rt.AgentCodeIn,
           rt.TranType,
           rt.FromCurrCode,
           rt.Amt,
           rt.FxRate,
           rt.FxRateDiv,
           rt.ToCurrCode,
           rt.HandlingRate,
           rt.HandlingAmt,
           rt.TransferredAmt,
           rt.RefundAmt,
           rt.RefundHandlingAmt,
           rt.RefundedAmt,
           rt.Remark,
           rt.DtlRemark,
           rt.Store,
           rt.IsPriority,
           rt.BatchUUID,
           rt.RefundBatchUUID,
           rt.RecStatus,
           rt.UpdBy,
           rt.UpdDT,
           rt.AuthBy,
           rt.McAmt,
           rt.McType,
           rt.Mc,
           rt.McAgentCodeIn,
           rt.Bank,
           rt.Branch,
           rt.CardName,
           rt.CardHolder,
           rt.CardNo,
			   			   
			ISNULL(ma.wAgentCode_Display,'') AS AgentCode_Display,
			ISNULL(ma.wCName,'') AS CName,
			ISNULL(mamc.wAgentCode_Display,'') AS McAgentCode_Display,
			ISNULL(mamc.wCName,'') AS McCName,
			ISNULL(mu.wCName,'') AS UpdByCName,
			ISNULL(muA.wCName,'') AS AuthByCName,
			mc.wCName AS CageCName

	FROM #sGetRptMapRemittanceTran rt
	LEFT JOIN RollsMary.dbo.mAgent ma
	ON rt.AgentCodeIn = ma.wAgentCodeIn

	LEFT JOIN RollsMary.dbo.mAgent mamc
	ON rt.McAgentCodeIn = mamc.wAgentCodeIn

	LEFT JOIN RollsMary.dbo.mUsr mu
	ON rt.UpdBy = mu.RowID	
	LEFT JOIN RollsMary.dbo.mUsr muA
	ON rt.AuthBy = muA.RowID	

	LEFT JOIN RollsMary.dbo.mCage mc
	ON rt.CageCodeIn = mc.wCageCodeIn

	WHERE (@sLineGrp = '' OR ma.wLineGrp = @sLineGrp)
	AND ((@sIncludeInactiveAccount = 'N' AND ma.wStatus = 'A')
	OR (@sIncludeInactiveAccount = 'Y' AND ma.wStatus IN ('A','I')))

	IF OBJECT_ID('tempdb..#sGetRptMapRemittanceTran') IS NOT NULL
    DROP TABLE #sGetRptMapRemittanceTran;

END























GO
