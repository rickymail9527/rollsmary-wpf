SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPokerSettleItemSet_Special]
    /*
		新sp for Generate 特別客戶的佣金設定

		EXEC spa.SetSettleItemSet_Special 
			@pLocationGrp = 'mac01',			
			@pAgentCodeIn = '1000010180',			
			@pCurrCode = 'HKD',
			@pChipCode = '',
			@pPlayType = '',
			@pUpdBy	= 1000000124,
			@pUpdDt = '2018-02-26 16:40:39.803'
	*/

    @pLocationGrp VARCHAR(15),
    @pAgentCodeIn VARCHAR(14),
    @pCurrCode    VARCHAR(3),
    --@pChipCode    VARCHAR(10),
    --@pPlayType    VARCHAR(10),
    @pUpdBy       BIGINT,
    @pUpdDt       DATETIME
AS
BEGIN
    SET NOCOUNT ON;

	--SELECT CAST(0 AS BIGINT) AS RowID; RETURN;

    DECLARE @sYearMth    VARCHAR(6),
            @sCompNo     INT,
            @sCageCodeIn VARCHAR(14);

    SELECT TOP 1
           @sCompNo     = m.wCompNo,
           @sCageCodeIn = mc.wCageCodeIn
    FROM RollsMary.dbo.mCompany    AS m
    INNER JOIN RollsMary.dbo.mCage AS mc
        ON mc.wCompNo = m.wCompNo
    WHERE m.wLocationGrp = @pLocationGrp;

    SET @sYearMth = CONVERT(VARCHAR(4), DATEPART(YEAR, CONVERT(DATE, @pUpdDt))) + RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, CONVERT(DATE, @pUpdDt))), 2);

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
    SET @pCurrCode = CASE WHEN @pLocationGrp IN ( 'kor01', 'aust01' ) THEN 'HKD' ELSE @pCurrCode END;

    EXEC spa.SetPokerSettleItemSetGenerate @pCompNo = @sCompNo,
                                           @pCageCodeIn = @sCageCodeIn,
                                           @pAgentCodeIn = @pAgentCodeIn,
                                           @pYearMth = @sYearMth,
                                           @pCurrCode = @pCurrCode,
                                           @pFxRate = 1,
                                           --@pChipCode = @pChipCode,
                                           --@pPlayType = @pPlayType,
                                           @pShowType = '',
                                           @pUpdBy = @pUpdBy,
                                           @pUpdDt = @pUpdDt;

END;

GO
