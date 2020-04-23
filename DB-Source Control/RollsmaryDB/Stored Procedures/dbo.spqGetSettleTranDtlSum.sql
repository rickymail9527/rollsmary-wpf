SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetSettleTranDtlSum] (
	-- exec dbo.spqGetSettleTranDtlSum '201504', '','philip02','','','H_Org'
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
	*/


	IF (@pTryRun != 'Y')
	BEGIN
		SELECT 
			isnull(ROW_NUMBER() OVER (
			ORDER BY est.wAgentCodeIn
			),0) AS RowID,
			est.wLocationGrp,
			estds.wSettleTranNo,
			estds.wAgentCodeIn,
			estds.wTranType,
			estds.wSettleCompNo,
			--estds.wSettleCageCodeIn,
			CASE WHEN estds.wTranType IN ('H_Paid', 'H_Comm', 'H_Comm_Rewards', 'H_Paid_Rewards') THEN estds.wSettleCurrCode ELSE estds.wCurrCode END AS wCurrCode,
			estds.wRolling,
			estds.wComm,
			estds.wRemark,
			estds.wPoint
		FROM eSettleTran est
		INNER JOIN eSettleTranDtlSum estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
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
		SELECT 
			isnull(ROW_NUMBER() OVER (
			ORDER BY est.wAgentCodeIn
			),0) AS RowID,
			est.wLocationGrp,
			estds.wSettleTranNo,
			estds.wAgentCodeIn,
			estds.wTranType,
			estds.wSettleCompNo,
			--estds.wSettleCageCodeIn,
			CASE WHEN estds.wTranType IN ('H_Paid', 'H_Comm', 'H_Comm_Rewards', 'H_Paid_Rewards') THEN estds.wSettleCurrCode ELSE estds.wCurrCode END AS wCurrCode,
			estds.wRolling,
			estds.wComm,
			estds.wRemark,
			estds.wPoint
		FROM eSettleTran_TryRun est
		INNER JOIN eSettleTranDtlSum_TryRun estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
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

SET ANSI_NULLS ON



GO
