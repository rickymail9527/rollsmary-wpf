SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMapRemittanceTran_Cage] (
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

	CREATE TABLE #sGetRptMapRemittanceTran_Cage
	(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		BatchUUID VARCHAR(30),
		CrtTimestamp DATETIME2(7),
		UUID VARCHAR(30),
		ExchangeUpdBy BIGINT,
		ExchangeUpdDT DATETIME2(7),
		ExchangeAuthBy BIGINT,
		ExchangeRecStatus VARCHAR(1),
		RemittanceRecStatus INT,
		AgentCodeIn VARCHAR(14),
		Store VARCHAR(14),
		RefNo VARCHAR(20),
		ToCurrCode VARCHAR(3),
		TranType VARCHAR(2),
		TranTypeRecStatus VARCHAR(3),
		Amt DECIMAL(18, 4),
		UpdBy BIGINT,
		AuthBy BIGINT,
	);

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetRptMapRemittanceTran_Cage
		(
			RowID,
			CompNo,
			CageCodeIn,
			BatchUUID,
			CrtTimestamp,
			UUID,
			ExchangeUpdBy,
			ExchangeUpdDT,
			ExchangeAuthBy,
			ExchangeRecStatus,
			RemittanceRecStatus,
			AgentCodeIn,
			Store,
			RefNo,
			ToCurrCode,
			TranType,
			TranTypeRecStatus,
			Amt,
			UpdBy,
			AuthBy
		)
		SELECT 			
			RowID,
			CompNo,
			CageCodeIn,
			BatchUUID,
			CrtTimestamp,
			UUID,
			ExchangeUpdBy,
			ExchangeUpdDT,
			ExchangeAuthBy,
			ExchangeRecStatus,
			RemittanceRecStatus,
			AgentCodeIn,
			Store,
			RefNo,
			ToCurrCode,
			TranType,
			TranTypeRecStatus,
			Amt,
			UpdBy,
			AuthBy
		FROM OPENJSON (@pInJson) 
		WITH (
			RowID BIGINT '$.RowID',
			CompNo INT '$.CompNo',
			CageCodeIn VARCHAR(14) '$.CageCodeIn',
			BatchUUID VARCHAR(30) '$.BatchUUID',
			CrtTimestamp DATETIME2(7) '$.CrtTimestamp',
			UUID VARCHAR(30) '$.UUID',
			ExchangeUpdBy BIGINT '$.ExchangeUpdBy',
			ExchangeUpdDT DATETIME2(7) '$.ExchangeUpdDT',
			ExchangeAuthBy BIGINT '$.ExchangeAuthBy',
			ExchangeRecStatus VARCHAR(1) '$.ExchangeRecStatus',
			RemittanceRecStatus INT '$.RemittanceRecStatus',
			AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
			Store VARCHAR(14) '$.Store',
			RefNo VARCHAR(20) '$.RefNo',
			ToCurrCode VARCHAR(3) '$.ToCurrCode',
			TranType VARCHAR(2) '$.TranType',
			TranTypeRecStatus VARCHAR(3) '$.TranTypeRecStatus',
			Amt DECIMAL(18, 4) '$.Amt',
			UpdBy BIGINT '$.UpdBy',
			AuthBy BIGINT '$.AuthBy'

		) 
	END
	
	SELECT	rt.RowID,
            rt.CompNo,
            rt.CageCodeIn,
            rt.BatchUUID,
            rt.CrtTimestamp,
            rt.UUID,
            rt.ExchangeUpdBy,
            rt.ExchangeUpdDT,
            rt.ExchangeAuthBy,
            rt.ExchangeRecStatus,
            rt.RemittanceRecStatus,
            rt.AgentCodeIn,
            rt.Store,
            rt.RefNo,
			rt.ToCurrCode,
            rt.TranType,
            rt.TranTypeRecStatus,
            rt.Amt,
            rt.UpdBy,
			rt.AuthBy,
			   			   
			ISNULL(ma.wAgentCode_Display,'') AS AgentCode_Display,
			ISNULL(ma.wCName,'') AS CName,
			ISNULL(mu.wCName,'') AS UpdByCName,
			ISNULL(muA.wCName,'') AS AuthByCName,


			ISNULL(muex.wCName,'') AS ExchangeUpdByCName,
			ISNULL(muexA.wCName,'') AS ExchangeAuthByCName,
			mc.wCName AS CageCName

	FROM #sGetRptMapRemittanceTran_Cage rt
	LEFT JOIN RollsMary.dbo.mAgent ma
	ON rt.AgentCodeIn = ma.wAgentCodeIn

	LEFT JOIN RollsMary.dbo.mUsr mu
	ON rt.UpdBy = mu.RowID	
	LEFT JOIN RollsMary.dbo.mUsr muA
	ON rt.AuthBy = muA.RowID	

	LEFT JOIN RollsMary.dbo.mUsr muex
	ON rt.ExchangeUpdBy = muex.RowID	

	LEFT JOIN RollsMary.dbo.mUsr muexA
	ON rt.ExchangeAuthBy = muexA.RowID	
	
	INNER JOIN RollsMary.dbo.mCage mc
	ON rt.CageCodeIn = mc.wCageCodeIn
    
	WHERE (@sLineGrp = '' OR ma.wLineGrp = @sLineGrp)
	AND ((@sIncludeInactiveAccount = 'N' AND ma.wStatus = 'A')
	OR (@sIncludeInactiveAccount = 'Y' AND ma.wStatus IN ('A','I')))

	IF OBJECT_ID('tempdb..#sGetRptMapRemittanceTran_Cage') IS NOT NULL
    DROP TABLE #sGetRptMapRemittanceTran_Cage;

END


























GO
