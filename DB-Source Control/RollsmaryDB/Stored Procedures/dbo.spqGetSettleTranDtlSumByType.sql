SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetSettleTranDtlSumByType] (
	-- exec dbo.spqGetSettleTranDtlSumByType '201504', '','philip02','',''
	@pYearMth varchar(6) = '',
	@pSettleTranNo varchar(14),
	@pAgentCodeIn varchar(14) = '',
	@pLocationGrp varchar(15) = '',
	@pLineGrp nvarchar(10) = '',
	@pTryRun VARCHAR(1) = ''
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
			estds.wCurrCode,
			estds.wRolling,
			estds.wComm,
			estds.wRemark,
			estds.wPoint,
			estds.wRelateSettleTranNo,
			est.wLocationGrp as wRelateLocationGrp,
			'' as wRelateLocation
		FROM eSettleTran est
		INNER JOIN eSettleTranDtlSum estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
	*/

	SELECT 
	   mc.wCurrCode, 
	   wTitle = ISNULL(ml.wTitle,mc.wLocation),
	   mc.wLocation, 
	   wLocationGrp = ISNULL(mc.wLocationGrp, '')
	into #sLocGrp
	FROM 
	    mCompany mc 
	LEFT JOIN 
	    mLookUp ml on mc.wLocation=ml.wCode 
	WHERE 
	    ml.wType='COUNTRY' 
	and 
	    ml.wActive='Y'
	and
	    mc.wStatus= 'A'
	GROUP BY 
	   mc.wCurrCode,ml.wTitle,mc.wLocation,mc.wLocationGrp


	IF (@pTryRun != 'Y')
	BEGIN
		SELECT 
			isnull(ROW_NUMBER() OVER (
			ORDER BY est.wAgentCodeIn
			),0) AS RowID,
			est.wLocationGrp,
			l.wTitle as wLocation,
			estds.wSettleTranNo,
			estds.wAgentCodeIn,
			estds.wTranType,
			estds.wSettleCompNo,
			estds.wSettleCageCodeIn,
			estds.wCurrCode,
			estds.wRolling,
			estds.wComm,
			estds.wRemark,
			estds.wPoint,
			estds.wRelateSettleTranNo,
			est2.wLocationGrp as wRelateLocationGrp,
			l2.wTitle as wRelateLocation
		FROM eSettleTran est
		INNER JOIN eSettleTranDtlSum estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
		inner join eSettleTran est2
			on est2.wSettleTranNo = estds.wRelateSettleTranNo
			AND est2.wAgentCodeIn = estds.wAgentCodeIn
		inner join #sLocGrp l
			on l.wLocationGrp = est.wLocationGrp
		inner join #sLocGrp l2
			on l2.wLocationGrp = est2.wLocationGrp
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
				estds.wTranType in ( 'H_ImpPoint', 'H_ExpPoint', 'H_ImpComm', 'H_ExpComm' )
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
			l.wTitle as wLocation,
			estds.wSettleTranNo,
			estds.wAgentCodeIn,
			estds.wTranType,
			estds.wSettleCompNo,
			estds.wSettleCageCodeIn,
			estds.wCurrCode,
			estds.wRolling,
			estds.wComm,
			estds.wRemark,
			estds.wPoint,
			estds.wRelateSettleTranNo,
			est2.wLocationGrp as wRelateLocationGrp,
			l2.wTitle as wRelateLocation
		FROM eSettleTran_TryRun est
		INNER JOIN eSettleTranDtlSum_TryRun estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
	     inner join eSettleTran_TryRun est2
			on est2.wSettleTranNo = estds.wRelateSettleTranNo
			AND est2.wAgentCodeIn = estds.wAgentCodeIn
		inner join #sLocGrp l
			on l.wLocationGrp = est.wLocationGrp
		inner join #sLocGrp l2
			on l2.wLocationGrp = est2.wLocationGrp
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
				estds.wTranType in ( 'H_ImpPoint', 'H_ExpPoint', 'H_ImpComm', 'H_ExpComm' )
				)
			AND 
				(
				@pSettleTranNo = ''
				OR estds.wSettleTranNo = @pSettleTranNo
				)
			AND est.wStatus !='X'
	END



	IF OBJECT_ID('tempdb..#sLocGrp') IS NOT NULL
		DROP TABLE #sLocGrp
END


SET ANSI_NULLS ON



GO
