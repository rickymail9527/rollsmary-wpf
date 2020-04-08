SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentExpensesForMDV5]
    (
      /*
		SUN CRM 1.8 GetAgentExpenses

		exec [apiGet].[SUNCRM_GetAgentExpenses] '1000010180'
	*/@pAgentCodeIn AS VARCHAR(14)
    )
AS
BEGIN
	SET NOCOUNT ON;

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
			  wThisMonthSuggestRefuneAmtHKD DECIMAL(18, 4),
			  wLast30DayExpAmt	DECIMAL(18, 4)	 ,
			  wLast30DayExpAmt_eat DECIMAL(18, 4) ,
              wLast30DayExpAmt_stay DECIMAL(18, 4) ,
              wLast30DayExpAmt_tran DECIMAL(18, 4) ,
              wLast30DayExpAmt_shop DECIMAL(18, 4) ,
              wLast30DayExpAmt_entertain DECIMAL(18, 4) 
            );

	--SELECT * FROM @Result RETURN

        DECLARE @sYearMth VARCHAR(6)	 = FORMAT(dbo.fnUTC8Now(), 'yyyyMM') ,
				 @last30Day date	 = DATEADD(MONTH,-1,dbo.fnUTC8Now()),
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
                     ), cteResult AS (    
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
                    FROM    cteAllExp),	 
					 
					 cteLast30DayExpTran
                  AS ( SELECT   eet.wExpCategory ,
                                SUM(ISNULL(eet.wAmountActual_CRM, 0) * ccl.wFxRate) AS wAmountHKD
                       FROM     dbo.eExpTran AS eet
                                LEFT JOIN cteCurrCodeLst ccl ON ccl.wCurrCode = eet.wCurCode
                       WHERE    eet.wAgentCodeIn = @pAgentCodeIn
                                AND eet.wExpGroup IN ( 'CRM', 'RCRM' )
                                AND eet.wExpCategory IN ( N'住', N'樂', N'行', N'購', N'食', -- temporary use, will be deleted
                                                          'DINE', 'STAY', 'TRAVEL', 'SHOPPING', 'ENTERTAINMENT' )
								AND eet.wDate >= @last30Day
                       GROUP BY eet.wExpCategory
                     ),cteLast30DayAllExp AS(
							 SELECT    		'ALL' AS wExpCategory ,
										ISNULL(SUM(et.wAmountHKD), 0) AS wAmountHKD
							   FROM     cteLast30DayExpTran et			
										 UNION
							   SELECT  	cteLast30DayExpTran.wExpCategory ,
										cteLast30DayExpTran.wAmountHKD
							   FROM     cteLast30DayExpTran			  
					 
					 ),
					  cteLast30DayResult AS (    
							 SELECT  @pAgentCodeIn AS wAgentCodeIn ,
                            SUM(CASE WHEN cteLast30DayAllExp.wExpCategory = 'ALL' THEN cteLast30DayAllExp.wAmountHKD
                                     ELSE 0
                                END)  AS wAmountHKD ,
                            SUM(CASE WHEN cteLast30DayAllExp.wExpCategory IN ( N'食', 'DINE' ) THEN cteLast30DayAllExp.wAmountHKD
                                     ELSE 0
                                END)  AS wAmountHKD_eat ,
                            SUM(CASE WHEN cteLast30DayAllExp.wExpCategory IN ( N'住', 'STAY' ) THEN cteLast30DayAllExp.wAmountHKD
                                     ELSE 0
                                END) AS wAmountHKD_stay ,
                            SUM(CASE WHEN cteLast30DayAllExp.wExpCategory IN ( N'行', 'TRAVEL' ) THEN cteLast30DayAllExp.wAmountHKD
                                     ELSE 0
                                END)  AS wAmountHKD_tran ,
                            SUM(CASE WHEN cteLast30DayAllExp.wExpCategory IN ( N'購', 'SHOPPING' ) THEN cteLast30DayAllExp.wAmountHKD
                                     ELSE 0
                                END)  AS wAmountHKD_shop ,
                            SUM(CASE WHEN cteLast30DayAllExp.wExpCategory IN ( N'樂', 'ENTERTAINMENT' ) THEN cteLast30DayAllExp.wAmountHKD
                                     ELSE 0
                                END)  AS wAmountHKD_entertain ,
                            @pCompAmount AS wSuggestRefuneAmtHKD,
							@pThisMthCompAmount AS wThisMonthSuggestRefuneAmtHKD		-- OP#17549  API : apisuncrm/V1/GetAgentExpenses review suggest_comp_amount_HKD field 及 加新欄位 20180409
                    FROM    cteLast30DayAllExp)

               		 INSERT  INTO @Result
					 SELECT  ctr.wAgentCodeIn,
							 ctr.wAvgExpAmtHKD,
							 ctr.wAmountHKD_eat,
							 ctr.wAmountHKD_stay,
							 ctr.wAmountHKD_tran,
							 ctr.wAmountHKD_shop,
							 ctr.wAmountHKD_entertain,							
							 ctr.wSuggestRefuneAmtHKD,
							 ctr.wThisMonthSuggestRefuneAmtHKD,
							 ct30r.wAmountHKD AS wLast30DayExpAmt,
							 ct30r.wAmountHKD_eat AS wLast30DayExpAmt_eat,
							 ct30r.wAmountHKD_stay AS wLast30DayExpAmt_stay,
							 ct30r.wAmountHKD_tran AS wLast30DayExpAmt_tran,
							 ct30r.wAmountHKD_shop AS wLast30DayExpAmt_shop,
							 ct30r.wAmountHKD_entertain	 AS wLast30DayExpAmt_entertain
					 FROM cteResult  ctr
					 LEFT JOIN cteLast30DayResult ct30r ON ct30r.wAgentCodeIn = ctr.wAgentCodeIn
					 
					 					 					 
        SELECT  *
        FROM    @Result r;

    END;





GO
