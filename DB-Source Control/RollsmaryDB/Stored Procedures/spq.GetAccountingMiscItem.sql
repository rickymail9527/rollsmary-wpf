SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAccountingMiscItem]
    (
      /*
		版面: 會計什項
		exec spq.GetAccountingMiscItem '', 'MISC', '', 'A'
		exec spq.GetAccountingMiscItem 'mac01', , 'MISC''', 'A'
		exec spq.GetAccountingMiscItem 'mac01', 'MISC', '201801','A'
		exec spq.GetAccountingMiscItem 'aust01', 'MISC', '201701','A'
		exec spq.GetAccountingMiscItem 'kor01', 'MISC', '201701','A'

	*/@pLocationGrp VARCHAR(30) ,
      @pGroup VARCHAR(30) = 'MISC' ,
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
        ;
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
            SELECT  ami.RowID ,
                    ISNULL(ml.wTitle, '') AS wLocationName ,
                    ami.wLocationGrp ,
                    ami.wSeqNo ,
                    ami.wItemCd ,
                    ami.wItemCName ,
                    ami.wType ,
                    'N' AS RecordState
            FROM    dbo.mAccountingMiscItem ami
                    INNER JOIN cteCompany mc ON mc.wLocationGrp = ami.wLocationGrp
                    LEFT JOIN mLookUp ml ON mc.wLocation = ml.wCode
                                            AND ml.wType = 'COUNTRY'
                                            AND ml.wActive = 'Y'
            WHERE   ami.wStatus = 'A'
                    AND ( ami.wEffectYearMth <= @pYearMth
                          OR @pYearMth = ''
                        )
                    AND ( ami.wExpiryYearMth = ''
                          OR ( ISNULL(ami.wExpiryYearMth, '') <> ''
                               AND ami.wExpiryYearMth >= @pYearMth
                             )
                        )
                    AND ( ami.wLocationGrp = @pLocationGrp
                          OR ami.wLocationGrp = ''
                          OR @pLocationGrp = ''
                        )
                    AND ( ami.wStatus = @pStatus
                          OR @pStatus = ''
                        )
                    AND ( ami.wGroup = @pGroup
                          OR @pGroup = ''
                        )
            ORDER BY ami.wLocationGrp ,
                    ami.wSeqNo;

    END;

GO
