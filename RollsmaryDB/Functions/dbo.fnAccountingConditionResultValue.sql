SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  FUNCTION [dbo].[fnAccountingConditionResultValue]
    (
      /*
		Select  dbo.fnAccountingConditionResultValue('BONUS_ORIGINAL_PERCENT', 1, '201802','103300010180')	
			
	*/@pQueryType VARCHAR(100) ,
      @pQueryValue VARCHAR(60) ,
      @pYearMth VARCHAR(6) ,
      @pAgentCodeIn VARCHAR(14) = ''
    )
RETURNS NUMERIC(18, 6)
AS
    BEGIN
        DECLARE @sRuningIndex INT = 1;
        DECLARE @sRecCount INT= 0;
        DECLARE @result NUMERIC(18, 6)= 0;
        DECLARE @tmpQueryLst TABLE
            (
              wRowNum INT ,
              wQueryCase VARCHAR(10) ,
              wQueryValue VARCHAR(60) ,
              wResultValue NVARCHAR(60)
            );
        DECLARE @sQueryValue NUMERIC(18, 6)= 0;
        DECLARE @sQueryCase VARCHAR(10);
        DECLARE @sResultValue NUMERIC(18, 6)= 0;
        DECLARE @sIsCustom CHAR(1)= 'N';
        DECLARE @sIsStop CHAR(1)= 'N';

		-- Get Custom Setting By AgentCodeIn
        IF @pQueryType = 'BONUS_ORIGINAL_PERCENT'
            BEGIN
                WITH    cteLatestCondition
                          AS ( SELECT   MAX(wEffectYearMth) AS wLatestYearMth ,
                                        wQueryValue
                               FROM     dbo.mAccountingCondition
                               WHERE    wStatus = 'A'
                                        AND wQueryType = 'BONUS_ORIGINAL_PERCENT_AGENT'
                                        AND wEffectYearMth = @pYearMth
                                        AND ( wExpiryYearMth = ''
                                              OR wExpiryYearMth <= @pYearMth
                                            )
                                        AND wQueryValue = @pAgentCodeIn
                               GROUP BY wQueryValue
                             )
                    SELECT  @sIsCustom = ( CASE WHEN ac.wResultValue IS NULL THEN 'N'
                                                ELSE 'Y'
                                           END ) ,
                            @sResultValue = CAST(ac.wResultValue AS NUMERIC(18, 6))
                    FROM    dbo.mAccountingCondition ac
                            INNER JOIN cteLatestCondition ctelc ON ac.wQueryValue = ctelc.wQueryValue
                                                                   AND ac.wEffectYearMth = ctelc.wLatestYearMth
                    WHERE   ac.wStatus = 'A'
                            AND ac.wQueryType = 'BONUS_ORIGINAL_PERCENT_AGENT';							
                    
                IF ( @sIsCustom = 'Y' )
                    SET @result = @sResultValue;
            END;
	
		-- Get System Default
        IF ( @sIsCustom = 'N' )
            BEGIN
                WITH    cteLatestConditionByDefault
                          AS ( SELECT   MAX(wEffectYearMth) AS wLatestYearMth ,
                                        wQueryValue
                               FROM     dbo.mAccountingCondition
                               WHERE    wStatus = 'A'
                                        AND wQueryType = @pQueryType
                                        AND wEffectYearMth = @pYearMth
                                        AND ( wExpiryYearMth = ''
                                              OR wExpiryYearMth <= @pYearMth
                                            )
                               GROUP BY wQueryValue
                             )
                    INSERT  INTO @tmpQueryLst
                            SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY ac.wSeqNo ) ,
                                    ac.wQueryCase ,
                                    ac.wQueryValue ,
                                    ac.wResultValue
                            FROM    dbo.mAccountingCondition ac
                                    INNER JOIN cteLatestConditionByDefault ctelc ON ac.wQueryValue = ctelc.wQueryValue
                                                                                    AND ac.wEffectYearMth = ctelc.wLatestYearMth
                            WHERE   ac.wStatus = 'A'
                                    AND ac.wQueryType = @pQueryType
                            ORDER BY ac.wSeqNo;

                SELECT  @sRecCount = COUNT(*)
                FROM    @tmpQueryLst;

                WHILE @sRuningIndex <= @sRecCount
                    AND @sIsStop = 'N'
                    BEGIN
                        SELECT  @sQueryCase = wQueryCase ,
                                @sQueryValue = CAST(wQueryValue AS NUMERIC(18, 6)) ,
                                @sResultValue = CAST(wResultValue AS NUMERIC(18, 6))
                        FROM    @tmpQueryLst
                        WHERE   wRowNum = @sRuningIndex; 
				
                        IF ( @sQueryCase = '<='
                             AND @pQueryValue <= @sQueryValue
                           )
                            BEGIN
                                SET @result = @sResultValue;
                                SET @sIsStop = 'Y';
                            END; 
                        ELSE
                            IF ( @sQueryCase = '>='
                                 AND @pQueryValue >= @sQueryValue
                               )
                                BEGIN
                                    SET @result = @sResultValue;
                                    SET @sIsStop = 'Y';
                                END; 				
                        SET @sRuningIndex = @sRuningIndex + 1;
                    END;       
            END;

        RETURN @result;
    END;


GO
