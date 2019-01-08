SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [spq].[GetAccountingCondition]
    (
      /*
		版面: 會計-->分紅比例設定表 
		exec spq.GetAccountingCondition 'BONUS_ORIGINAL_PERCENT', '201802','', 'A'
		
		
	*/@pQueryType VARCHAR(100) ,
      @pEffectYearMth VARCHAR(6) ,
      @pExpiryYearMth VARCHAR(6) ,
      @pStatus CHAR(1) = 'A' 
	)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sQueryType VARCHAR(100);
		                  
        IF @pQueryType = 'BONUS_ORIGINAL_PERCENT'
            SET @sQueryType = 'BONUS_ORIGINAL_PERCENT_AGENT';        
        ELSE
            SET @sQueryType = '';

        WITH    cteAccountingCondition
                  AS ( SELECT   RowID ,
                                wSeqNo ,
                                wQueryType ,
                                wQueryCase ,
                                wQueryValue ,
                                wQueryDataType ,
                                wResultParamName ,
                                wResultValue ,
                                wResultDataType ,
                                wEffectYearMth ,
                                wExpiryYearMth ,
                                wDesc ,
                                wStatus ,
                                wCrtBy ,
                                wCrtDt ,
                                wUpdBy ,
                                wUpdDt ,
                                'N' AS RecordState
                       FROM     dbo.mAccountingCondition
                       WHERE    ( wQueryType = @pQueryType
                                  OR wQueryType = @sQueryType
                                )
                                AND ( wEffectYearMth = @pEffectYearMth
                                      OR @pEffectYearMth = ''
                                    )
                                AND ( wExpiryYearMth = @pExpiryYearMth
                                      OR @pExpiryYearMth = ''
                                    )
                                AND ( wStatus = 'A'
                                      OR @pStatus = ' '
                                    )
                     )
            SELECT  m.* ,
					ISNULL(ag.wAgentCodeIn,'') AS wAgentCodeIn, 
                    ISNULL(ag.wAgentCode_Display, '') AS wAgentCode_Display
            FROM    cteAccountingCondition m
                    LEFT JOIN dbo.mAgent ag ON ag.wAgentCodeIn = m.wQueryValue
                                               AND m.wQueryType = 'BONUS_ORIGINAL_PERCENT_AGENT'
            ORDER BY wQueryType ,
                    wSeqNo;

    END;

GO
