------------------------------------------------------------------------------------------------------------------------
-- Prepared By:    Sum
-- Procedure Name: [spq].[GetVouList]
------------------------------------------------------------------------------------------------------------------------
/*
	exec spq.GetVouList -1, '201501', '', 'mac01'
*/
CREATE PROCEDURE [spq].[GetVouList]
(
    @pVouId AS INT ,			-- -1 for all 
    @pYearMth AS NVARCHAR(10) ,	-- '' for all
    @pVouNo AS NVARCHAR(10),
	@pLocationGrp AS NVARCHAR(15),
	@pSort AS VARCHAR(200)=''
)
AS 
    SET NOCOUNT ON ;
    SET XACT_ABORT ON; 

	IF ISNULL(@pSort,'')=''
	BEGIN
       SET @pSort = '|wVouId_DESC|' 
    END ; 		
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
        --ORDER BY wVouDate DESC ,
        --        v.wVouId DESC
		ORDER BY 
		CASE WHEN CHARINDEX('|wVouId_DESC|',@pSort) = 1
		THEN v.wVouId
		END DESC,
		CASE WHEN CHARINDEX('|wVouId|',@pSort) = 1
		THEN v.wVouId
		END,
		CASE WHEN CHARINDEX('|wVouDate_DESC|',@pSort) = 1
		THEN wVouDate
		END DESC,
		CASE WHEN CHARINDEX('|wVouDate|',@pSort) = 1
		THEN wVouDate
		END,
		CASE WHEN CHARINDEX('|wCurrCode_DESC|',@pSort) = 1
		THEN wCurrCode
		END DESC,
		CASE WHEN CHARINDEX('|wCurrCode|',@pSort) = 1
		THEN wCurrCode
		END,
		CASE WHEN CHARINDEX('|wVouAmtD_DESC|',@pSort) = 1
		THEN wVouAmtD
		END DESC,
		CASE WHEN CHARINDEX('|wVouAmtD|',@pSort) = 1
		THEN wVouAmtD
		END,
		CASE WHEN CHARINDEX('|wVouAmtC_DESC|',@pSort) = 1
		THEN wVouAmtC
		END DESC,
		CASE WHEN CHARINDEX('|wVouAmtC|',@pSort) = 1
		THEN wVouAmtC
		END,--More than one
		CASE WHEN CHARINDEX('|wVouId_DESC|',@pSort) > 1
		THEN v.wVouId
		END DESC,
		CASE WHEN CHARINDEX('|wVouId|',@pSort) > 1
		THEN v.wVouId
		END,
		CASE WHEN CHARINDEX('|wVouDate_DESC|',@pSort) > 1
		THEN wVouDate
		END DESC,
		CASE WHEN CHARINDEX('|wVouDate|',@pSort) > 1
		THEN wVouDate
		END,
		CASE WHEN CHARINDEX('|wCurrCode_DESC|',@pSort) > 1
		THEN wCurrCode
		END DESC,
		CASE WHEN CHARINDEX('|wCurrCode|',@pSort) > 1
		THEN wCurrCode
		END,
		CASE WHEN CHARINDEX('|wVouAmtD_DESC|',@pSort) > 1
		THEN wVouAmtD
		END DESC,
		CASE WHEN CHARINDEX('|wVouAmtD|',@pSort) > 1
		THEN wVouAmtD
		END,
		CASE WHEN CHARINDEX('|wVouAmtC_DESC|',@pSort) > 1
		THEN wVouAmtC
		END DESC,
		CASE WHEN CHARINDEX('|wVouAmtC|',@pSort) > 1
		THEN wVouAmtC
		END

        RETURN 0        
    END TRY
    BEGIN CATCH    
        RETURN -1
    END CATCH