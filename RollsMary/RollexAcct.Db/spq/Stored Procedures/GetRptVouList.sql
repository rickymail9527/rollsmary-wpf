------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Sum
-- Procedure Name: [spq].[GetRptVouList]
------------------------------------------------------------------------------------------------------------------------
/*
	exec spq.GetRptVouList -1, '201501', '', 'mac01'
*/
CREATE PROCEDURE [spq].[GetRptVouList]
(
    @pVouId AS INT ,			-- -1 for all 
    @pYearMth AS NVARCHAR(10) ,	-- '' for all
    @pVouNo AS NVARCHAR(10),
	@pLocationGrp AS NVARCHAR(15)
)
AS 
    SET NOCOUNT ON 
    SET XACT_ABORT ON  
		
    BEGIN TRY
        SELECT  RowID ,
                v.wVouId ,
                temp.wVouAmtC AS wVouAmtC ,				
                temp.wVouAmtD AS wVouAmtD ,
                temp.wCurrCode AS wCurrCode ,
                wVouPrefix ,
                wVouYearMth ,
                wVouNo ,
                wVouDate ,
                wRemark ,
			 wIsReviewed,
                wUpdBy ,
                wUpdDt, 
				wLocationGrp
        FROM    GlVou v
                LEFT JOIN ( SELECT  SUM(CASE WHEN (wBalType = N'C' AND IsNull(wIsAutoGen, '') <> 'Y')
                                             THEN wVouAmt
                                             ELSE 0
                                        END) AS wVouAmtC ,									
                                    SUM(CASE WHEN (wBalType = N'D' AND IsNull(wIsAutoGen, '') <> N'Y')
                                             THEN wVouAmt
                                             ELSE 0
                                        END) AS wVouAmtD ,									
                                    wVouId, wCurrCode
                            FROM    GlVouDtl
                            GROUP BY wVouId, wCurrCode
                          ) AS temp ON v.wVouId = temp.wVouId
        WHERE   v.wVouId = ( CASE WHEN @pVouId = -1 THEN v.wVouId
                                  ELSE @pVouId
                             END )
                AND ISNULL(v.wVouYearMth, N'') = ( CASE WHEN @pYearMth = N''
                                                        THEN ISNULL(v.wVouYearMth,
                                                              N'')
                                                        ELSE @pYearMth
                                                   END )
                AND ISNULL(v.wVouNo, 0) = ( CASE WHEN @pVouNo = N''
                                                 THEN ISNULL(v.wVouNo, 0)
                                                 ELSE @pVouNo
                                            END )
				AND isnull(v.wLocationGrp, 'mac01') = @pLocationGrp
        ORDER BY wVouDate DESC ,
                v.wVouId DESC
        RETURN 0        
    END TRY
    BEGIN CATCH    
        RETURN -1
    END CATCH