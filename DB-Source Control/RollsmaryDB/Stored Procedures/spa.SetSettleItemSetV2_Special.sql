SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSettleItemSetV2_Special]
	/*
		新sp for Generate 特別客戶的佣金設定
		版面： 佣金設定表V2-->新增 Save (參考[spa].[SetSettleItemSet_Special])
		2020-04-15 OP#29498 佣金設定表V2,  eSettleItemSetV2 不再分wChipCode，wPlayType
		2020-05-08 OP#29498 佣金設定表V2新增有YearMth,加個@pYearMth， 去掉@pUpdDt

		EXEC spa.SetSettleItemSetV2_Special 
			@pLocationGrp = 'mac01',			
			@pAgentCodeIn = '1000010180',			
			@pCurrCode = 'HKD',
			@pUpdBy	= 1000000124,
			@pYearMth = '202005'
	*/

	@pLocationGrp		VARCHAR(15),
	@pAgentCodeIn		VARCHAR(14),
	@pCurrCode			VARCHAR(3),
	--OP#29498 @pChipCode			VARCHAR(10),
	--OP#29498 @pPlayType			VARCHAR(10),
	@pUpdBy				BIGINT,
	@pYearMth		    VARCHAR(6) 

AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
		--@sYearMth VARCHAR(6), 
	    @sNow DATETIME2(7) = dbo.fnUTC8Now(),
		@sCompNo INT, 
		@sCageCodeIn VARCHAR(14), 
		@sErrMsg NVARCHAR(100);

	SELECT TOP 1 @sCompNo = m.wCompNo, @sCageCodeIn = mc.wCageCodeIn FROM dbo.mCompany m
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = m.wCompNo
	WHERE 
		m.wLocationGrp = @pLocationGrp

	--SET @sYearMth = CONVERT(VARCHAR(4), DATEPART(YEAR,CONVERT(DATE, @pUpdDt))) + RIGHT('00'+ CONVERT(VARCHAR(2), DATEPART(MONTH,CONVERT(DATE, @pUpdDt))), 2);

	-- Update Setting
	/*
		--mac01
		ChipCode -- HKD
		CurrCode -- HKD, CNY

		-- kor01
		ChipCode -- HKD
		CurrCode -- HKD

		-- aust01
		ChipCode -- HKD
		CurrCode -- HKD

		-- philip02
		跟RollCombo
	*/
	--OP#29498 SET @pChipCode = CASE WHEN @pLocationGrp IN ('mac01', 'kor01', 'aust01') THEN 'HKD' ELSE @pChipCode END;
	SET @pCurrCode = CASE WHEN @pLocationGrp IN ('kor01', 'aust01') THEN 'HKD' ELSE @pCurrCode END;
	--OP#29498 SET @pPlayType = ISNULL(@pPlayType,'')
	IF @sCompNo IS NULL
	BEGIN
		SET @sErrMsg = CONCAT(N'地區 LocationGrp:',@pLocationGrp, N' 不存在')
		RAISERROR(@sErrMsg, 16,1);

	END
	ELSE 
	BEGIN

		EXEC spa.SetSettleItemSetV2Generate 
				@pCompNo = @sCompNo,
				@pCageCodeIn = @sCageCodeIn,
				@pAgentCodeIn = @pAgentCodeIn,
				@pYearMth = @pYearMth,
				@pCurrCode = @pCurrCode,
				@pFxRate = 1,
				--OP#29498 @pChipCode = @pChipCode,
				--OP#29498 @pPlayType = @pPlayType,
				@pShowType = '',
				@pUpdBy	= @pUpdBy,
				@pUpdDt = @sNow
	END

END
GO
