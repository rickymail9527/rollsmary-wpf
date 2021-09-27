SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAccountingIncomeItem]
    (
      /*
		版面: 會計什項
		exec spq.GetAccountingIncomeItem '', 'INCOME','201802','A'
		exec spq.GetAccountingIncomeItem '', '','', 'A'
		exec spq.GetAccountingIncomeItem 'mac01','', '', 'A'
		exec spq.GetAccountingIncomeItem 'mac01', 'INCOME','201802','A'
		exec spq.GetAccountingIncomeItem 'mac01', 'CENTRE_SUPPORT','201802','A'
		exec spq.GetAccountingIncomeItem '', '','201802','A'
		exec spq.GetAccountingIncomeItem 'aust01','', '201701','A'
		exec spq.GetAccountingIncomeItem 'kor01','', '201701','A'

	*/@pLocationGrp VARCHAR(30) ,
      @pGroup VARCHAR(30) ,
      @pYearMth VARCHAR(6) ,
      @pStatus CHAR(1) = 'A'       
	)
AS
    BEGIN
        SET NOCOUNT ON;		
        DECLARE @pCurDateTime DATETIME2(7);
        IF ISNULL(@pYearMth, '') = ''
            BEGIN
                SET @pCurDateTime = SYSDATETIME();
                SELECT TOP 1
                        @pYearMth = wYear + wMonth
                FROM    dbo.mSettlePeriod
                WHERE   wCompNo = 10
                        AND wStartDate <= @pCurDateTime
                        AND wEndDateTime >= @pCurDateTime;
            END;
        		
        WITH    cteCompany
                  AS ( SELECT   wLocation ,
                                wLocationGrp
                       FROM     dbo.mCompany mc
                       WHERE    mc.wStatus = 'A'
                       GROUP BY mc.wLocation ,
                                mc.wLocationGrp
					   UNION
                       SELECT   '' AS wLocation ,
                                '' AS wLocationGrp
                     )
            SELECT  aii.RowID ,
                    ISNULL(ml.wTitle, '') AS wLocationName ,
                    aii.wLocationGrp ,
                    aii.wSeqNo ,
                    aii.wItemCd ,
                    aii.wItemCName ,
                    aii.wType ,
                    aii.wGroup ,
                    'N' AS RecordState
            FROM    dbo.mAccountingIncomeItem aii
                    INNER JOIN cteCompany mc ON mc.wLocationGrp = aii.wLocationGrp
                    LEFT JOIN mLookUp ml ON mc.wLocation = ml.wCode
                                            AND ml.wType = 'COUNTRY'
                                            AND ml.wActive = 'Y'
            WHERE   aii.wStatus = 'A'
                    AND ( aii.wGroup = @pGroup
                          OR @pGroup = ''
                        )
                    AND ( aii.wEffectYearMth <= @pYearMth
                          OR @pYearMth = ''
                        )
                    AND ( aii.wExpiryYearMth = ''
                          OR ( ISNULL(aii.wExpiryYearMth, '') <> ''
                               AND aii.wExpiryYearMth >= @pYearMth
                             )
                        )
                    AND ( aii.wLocationGrp = @pLocationGrp
                          OR aii.wLocationGrp = ''
                          OR @pLocationGrp = ''
                        )
                    AND ( aii.wStatus = @pStatus
                          OR @pStatus = ''
                        )
            ORDER BY aii.wLocationGrp ,
                    aii.wSeqNo;

    END;

GO
