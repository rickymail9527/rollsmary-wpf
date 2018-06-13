SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetBPlayCommissionDtl] (
	/*
		exec spqGetBPlayCommissionDtl '201506', '1000010180', 'Y'
		exec spqGetBPlayCommissionDtl '201506', '1000031235', 'N'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRun varchar(1)
	)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @cnt int

	DECLARE @rtn TABLE (
		RowID bigint,
		wCompNo int,
		wCompCName nvarchar(30),
		wLocation varchar(30),
		wLocationGrp varchar(30),
		wLocationGrpCName nvarchar(50),
		wSettleDateTime datetime2(7),
		wRefNo varchar(20),
		wRolling numeric(18, 4),
		wRatio numeric(18, 4),
		wShareRatio numeric(18, 4),
		wCommRate numeric(18, 4),
		wSettleCurrCode nvarchar(30),
		wSettleCurrCName nvarchar(50),
		wSettleCommission numeric(18, 4)
	)

	IF (@pTryRun = 'Y')
	BEGIN
		SELECT @cnt = COUNT(1)
		FROM dbo.eSettleTranDtl_TryRun estd
		WHERE estd.wYearMth = @pYearMth
		AND estd.wAgentCodeIn = @pAgentCodeIn
		AND estd.wShowType = 'B'
	END
	ELSE
	BEGIN
		SELECT @cnt = COUNT(1)
		FROM dbo.eSettleTranDtl estd
		WHERE estd.wYearMth = @pYearMth
		AND estd.wAgentCodeIn = @pAgentCodeIn
		AND estd.wShowType = 'B'
	END

	IF (@cnt > 0)
	BEGIN
		INSERT INTO @rtn(
			RowID,
			wCompNo,
			wCompCName,
			wLocation,
			wLocationGrp,
			wLocationGrpCName,
			wSettleDateTime,
			wRefNo,
			wRolling,
			wRatio,
			wShareRatio,
			wCommRate,
			wSettleCurrCode,
			wSettleCurrCName,
			wSettleCommission
		)
		SELECT ROW_NUMBER() OVER (
				ORDER BY ebts.wRefNo
				) AS RowID,
			ebt.wCompNo,
			mc.wCName AS wCompCName,
			mc.wLocation,
			mc.wLocationGrp,
			mlu.wTitle AS wLocationGrpCName,
			ebts.wSettleDateTime,
			ebts.wRefNo,
			ebt.wRolling,
			ebta.wRatio,
			ebta.wShareRatio,
			ebts.wCommRate,
			ebts.wSettleCurrCode,
			mc2.wCName AS wSettleCurrCName, 
			ebts.wSettleCommission
		FROM eBPlayTranSettle ebts
		INNER JOIN dbo.eBPlayTran ebt
			ON ebts.wBPlayTranRID = ebt.RowID
		INNER JOIN dbo.eBPlayTranAgent ebta
			ON ebta.wBPlayTranRID = ebts.wBPlayTranRID
				AND ebts.wBPlayAgentCodeIn = ebta.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = ebt.wCompNo
		LEFT JOIN dbo.mCurrency mc2
			ON mc2.wCurrCode = ebts.wSettleCurrCode
		 LEFT JOIN dbo.mLookUp mlu
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		WHERE ebts.wType = 'MTHCOMM'
			AND ebt.wIsSecretPlay <> 'Y'
			AND ebts.wRollTranYearMth = @pYearMth
			AND ebts.wBPlayAgentCodeIn = @pAgentCodeIn
			and ISNULL(ebts.wSettleInstantTranNo ,'') = ''
	END
		
	SELECT * FROM @rtn
END
GO
