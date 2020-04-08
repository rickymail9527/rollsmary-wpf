SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranDtlSum]
(
	-- exec dbo.spqGetSettleTranDtlSum '201509', '','mac01','','',''
	@pYearMth varchar(6) = '',
	@pSettleTranNo varchar(14),
	@pAgentCodeIn varchar(14) = '',
	@pLocationGrp varchar(15) = '',
	@pLineGrp nvarchar(10) = '',
	@pTryRun VARCHAR(1) = '',
	@pType VARCHAR(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1),
				@sUseArchSettleTran_TryRun VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)
	/*
	--For edmx

		SELECT 
			est.RowID,
			est.wLocationGrp,
			estds.wSettleTranNo,
			estds.wAgentCodeIn,
			estds.wTranType,
			estds.wSettleCompNo,
			estds.wSettleCageCodeIn,
			estds.wCurrCode,
			estds.wRolling,
			estds.wComm,
			estds.wRemark,
			estds.wPoint
		FROM eSettleTran est
		INNER JOIN eSettleTranDtlSum estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				RETURN
	--*/


	IF (@pTryRun != 'Y')
	BEGIN
		;WITH cteAllSettleTranDtlSum AS (
			SELECT estds.RowID, estds.wSettleTranNo, estds.wAgentCodeIn, estds.wTranType, estds.wSettleCompNo, estds.wSettleCageCodeIn, estds.wCurrCode, estds.wSettleCurrCode, estds.wRolling,
			estds.wComm, estds.wRemark, estds.wPoint, estds.wRelateSettleTranNo, estds.wGuid
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wSettleTranNo, vstds.wAgentCodeIn, vstds.wTranType, vstds.wSettleCompNo, vstds.wSettleCageCodeIn, vstds.wCurrCode, vstds.wSettleCurrCode, vstds.wRolling,
			vstds.wComm, vstds.wRemark, vstds.wPoint, vstds.wRelateSettleTranNo, vstds.wGuid
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		),
		cteAllSettleTran AS (
			SELECT est.wLocationGrp, est.wSettleTranNo, est.wAgentCodeIn, est.wGuid, est.wYearMth, est.wSettleLineGrp, est.wStatus FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT vst.wLocationGrp, vst.wSettleTranNo, vst.wAgentCodeIn, vst.wGuid, vst.wYearMth, vst.wSettleLineGrp, vst.wStatus FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
		)
		SELECT 
			isnull(ROW_NUMBER() OVER (
			ORDER BY est.wAgentCodeIn
			),0) AS RowID,
			est.wLocationGrp,
			estds.wSettleTranNo,
			estds.wAgentCodeIn,
			estds.wTranType,
			estds.wSettleCompNo,
			estds.wSettleCageCodeIn,
			CASE WHEN estds.wTranType IN ('H_Paid', 'H_Comm', 'H_Comm_Rewards', 'H_Paid_Rewards') THEN estds.wSettleCurrCode ELSE estds.wCurrCode END AS wCurrCode,
			estds.wRolling,
			estds.wComm,
			estds.wRemark,
			estds.wPoint
		FROM cteAllSettleTran est
		INNER JOIN cteAllSettleTranDtlSum estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wGuid = est.wGuid
		WHERE (
				@pYearMth = ''
				OR est.wYearMth = @pYearMth
				)
			AND (
				@pAgentCodeIn = ''
				OR est.wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pLocationGrp = ''
				OR est.wLocationGrp = @pLocationGrp
				)
			AND (
				 est.wSettleLineGrp = @pLineGrp
				)
			AND (
				@pType = ''
				OR estds.wTranType = @pType
				)
			AND 
				(@pSettleTranNo = ''
				OR est.wSettleTranNo = @pSettleTranNo
				)
			AND est.wStatus !='X'
	END
	ELSE
	BEGIN
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT estds.RowID, estds.wSettleTranNo, estds.wAgentCodeIn, estds.wTranType, estds.wSettleCompNo, estds.wSettleCageCodeIn, estds.wCurrCode, estds.wSettleCurrCode, estds.wRolling,
			estds.wComm, estds.wRemark, estds.wPoint, estds.wRelateSettleTranNo, estds.wGuid
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT vstds.RowID, vstds.wSettleTranNo, vstds.wAgentCodeIn, vstds.wTranType, vstds.wSettleCompNo, vstds.wSettleCageCodeIn, vstds.wCurrCode, vstds.wSettleCurrCode, vstds.wRolling,
			vstds.wComm, vstds.wRemark, vstds.wPoint, vstds.wRelateSettleTranNo, vstds.wGuid 
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		),
		cteAllSettleTran_TryRun AS (
			 SELECT wLocationGrp, wSettleTranNo, wAgentCodeIn, wGuid, wYearMth, wSettleLineGrp, wStatus FROM dbo.eSettleTran_TryRun AS esttr
			 UNION ALL
			 SELECT wLocationGrp, wSettleTranNo, wAgentCodeIn, wGuid, wYearMth, wSettleLineGrp, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
		)
		SELECT 
			isnull(ROW_NUMBER() OVER (
			ORDER BY est.wAgentCodeIn
			),0) AS RowID,
			est.wLocationGrp,
			estds.wSettleTranNo,
			estds.wAgentCodeIn,
			estds.wTranType,
			estds.wSettleCompNo,
			estds.wSettleCageCodeIn,
			CASE WHEN estds.wTranType IN ('H_Paid', 'H_Comm', 'H_Comm_Rewards', 'H_Paid_Rewards') THEN estds.wSettleCurrCode ELSE estds.wCurrCode END AS wCurrCode,
			estds.wRolling,
			ISNULL(estds.wComm, 0) AS wComm,
			estds.wRemark,
			estds.wPoint
		FROM cteAllSettleTran_TryRun est
		INNER JOIN cteAllSettleTranDtlSum_TryRun estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
				AND estds.wGuid = est.wGuid
		WHERE (
				@pYearMth = ''
				OR est.wYearMth = @pYearMth
				)
			AND (
				@pAgentCodeIn = ''
				OR est.wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pLocationGrp = ''
				OR est.wLocationGrp = @pLocationGrp
				)
			AND (
				est.wSettleLineGrp = @pLineGrp
				)
			AND (
				@pType = ''
				OR estds.wTranType = @pType
				)
			AND 
				(
				@pSettleTranNo = ''
				OR estds.wSettleTranNo = @pSettleTranNo
				)
			AND est.wStatus !='X'
	END
END
GO
