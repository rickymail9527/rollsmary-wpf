SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentExpenses]
    (
      /*
		SUN CRM 1.8 GetAgentExpenses

		exec [apiGet].[SUNCRM_GetAgentExpenses] '1000010180'
	*/@pAgentCodeIn AS VARCHAR(14)
    )
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;


        DECLARE @Result TABLE
            (
              wAgentCodeIn VARCHAR(14) ,
              wAvgExpAmtHKD DECIMAL(18, 4) ,
              wAmountHKD_eat DECIMAL(18, 4) ,
              wAmountHKD_stay DECIMAL(18, 4) ,
              wAmountHKD_tran DECIMAL(18, 4) ,
              wAmountHKD_shop DECIMAL(18, 4) ,
              wAmountHKD_entertain DECIMAL(18, 4) ,
              wSuggestRefuneAmtHKD DECIMAL(18, 4),
			  wThisMonthSuggestRefuneAmtHKD DECIMAL(18, 4)		-- OP#17549  API : apisuncrm/V1/GetAgentExpenses review suggest_comp_amount_HKD field 及 加新欄位 20180409
            );

		--SELECT * FROM @Result RETURN

        DECLARE @sYearMth VARCHAR(6)	 = FORMAT(dbo.fnUTC8Now(), 'yyyyMM') ,
			@pThisMthCompAmount NUMERIC(18, 4) = 0,	
            @pCompAmount NUMERIC(18, 4) = 0;

        EXEC [spq].[GetSuggestCompAmount] @pAgentCodeIn = @pAgentCodeIn, @pYearMth = @sYearMth, @pCompAmount = @pCompAmount OUTPUT,@pThisMthCompAmount = @pThisMthCompAmount OUTPUT;

        DECLARE @sAgentTypeAP VARCHAR(10) = '';

        SELECT  @sAgentTypeAP = ma.wAgentType
        FROM    mAgent ma
        WHERE   ma.wAgentCodeIn = @pAgentCodeIn;

        DECLARE @sMthCount INT = CASE WHEN @sAgentTypeAP = 'GAMBLERS' THEN 12
                                      ELSE 6
                                 END;
		DECLARE @sDateLimit DATETIME = DATEADD(mm, DATEDIFF(mm,0,DATEADD(MONTH,(@sMthCount-1) * -1, dbo.fnUTC8Now())), 0)

		--Update Active Mth
		BEGIN
			;WITH cteLimitMth AS (
				SELECT DATEADD(mm, DATEDIFF(mm,0,eet.wDate), 0) AS wDate
				FROM     dbo.eExpTran AS eet
				WHERE    eet.wAgentCodeIn = @pAgentCodeIn
									AND eet.wExpGroup IN ( 'CRM', 'RCRM' )
									AND eet.wExpCategory IN ( N'住', N'樂', N'行', N'購', N'食', -- temporary use, will be deleted
															  'DINE', 'STAY', 'TRAVEL', 'SHOPPING', 'ENTERTAINMENT' )
									AND eet.wDate >= @sDateLimit
				GROUP BY DATEADD(mm, DATEDIFF(mm,0,eet.wDate), 0)
            )

			SELECT @sMthCount = COUNT(*) FROM cteLimitMth clm 

			IF ISNULL(@sMthCount,0) = 0
			BEGIN
				SET @sMthCount = 1
			END
		END
        
		;WITH    cteCurrCodeLst
                  AS ( SELECT   *
                       FROM     dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
                     ),
                cteExpTran
                  AS ( SELECT   eet.wExpCategory ,
                                SUM(ISNULL(eet.wAmountActual_CRM, 0) * ccl.wFxRate) AS wAmountHKD
                       FROM     dbo.eExpTran AS eet
                                LEFT JOIN cteCurrCodeLst ccl ON ccl.wCurrCode = eet.wCurCode
                       WHERE    eet.wAgentCodeIn = @pAgentCodeIn
                                AND eet.wExpGroup IN ( 'CRM', 'RCRM' )
                                AND eet.wExpCategory IN ( N'住', N'樂', N'行', N'購', N'食', -- temporary use, will be deleted
                                                          'DINE', 'STAY', 'TRAVEL', 'SHOPPING', 'ENTERTAINMENT' )
								AND eet.wDate >= @sDateLimit
                       GROUP BY eet.wExpCategory
                     ),
                cteAllExp
                  AS ( SELECT   'ALL' AS wExpCategory ,
                                ISNULL(SUM(et.wAmountHKD), 0) AS wAmountHKD
                       FROM     cteExpTran et
                       UNION
                       SELECT   cteExpTran.wExpCategory ,
                                cteExpTran.wAmountHKD
                       FROM     cteExpTran
                     )
            INSERT  INTO @Result
                    SELECT  @pAgentCodeIn AS wAgentCodeIn ,
                            SUM(CASE WHEN cteAllExp.wExpCategory = 'ALL' THEN cteAllExp.wAmountHKD
                                     ELSE 0
                                END) / @sMthCount AS wAvgExpAmtHKD ,
                            SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'食', 'DINE' ) THEN cteAllExp.wAmountHKD
                                     ELSE 0
                                END) / @sMthCount AS wAmountHKD_eat ,
                            SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'住', 'STAY' ) THEN cteAllExp.wAmountHKD
                                     ELSE 0
                                END) / @sMthCount AS wAmountHKD_stay ,
                            SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'行', 'TRAVEL' ) THEN cteAllExp.wAmountHKD
                                     ELSE 0
                                END) / @sMthCount AS wAmountHKD_tran ,
                            SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'購', 'SHOPPING' ) THEN cteAllExp.wAmountHKD
                                     ELSE 0
                                END) / @sMthCount AS wAmountHKD_shop ,
                            SUM(CASE WHEN cteAllExp.wExpCategory IN ( N'樂', 'ENTERTAINMENT' ) THEN cteAllExp.wAmountHKD
                                     ELSE 0
                                END) / @sMthCount AS wAmountHKD_entertain ,
                            @pCompAmount AS wSuggestRefuneAmtHKD,
							@pThisMthCompAmount AS wThisMonthSuggestRefuneAmtHKD		-- OP#17549  API : apisuncrm/V1/GetAgentExpenses review suggest_comp_amount_HKD field 及 加新欄位 20180409
                    FROM    cteAllExp;	

        SELECT  *
        FROM    @Result r;

    END;




GO
