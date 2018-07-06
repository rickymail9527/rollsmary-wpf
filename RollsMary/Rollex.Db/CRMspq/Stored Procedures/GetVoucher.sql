



CREATE PROCEDURE [CRMspq].[GetVoucher]
    (
      @pCounterRID BIGINT ,
      @pCorporateRID BIGINT ,
      @pVoucherRefNo BIGINT ,
      @pVoucherType NVARCHAR(50)
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
	

    -- Insert statements for procedure here
       SELECT  mcv.RowID ,
                mcv.wCounterRID ,
				mcc.wName AS wCounterCName,
                mcv.wCorporateRID ,
				mclu.wTitle AS wCorporateCName,
                mcv.wVoucherRefNo ,
                mcv.wVoucherType ,
                mcv.wVoucherValue ,
                mcv.wVoucherCurrCode ,
                mcv.wVoucherCurrCode + '$ ' + CAST(CAST(ROUND(mcv.wVoucherValue,2) AS DECIMAL(18,2))AS VARCHAR(20)) AS wVoucherValueStr ,
                mcv.wRemark ,
                mcv.wStatus ,
                mcv.wUpdBy ,
                mu.wCName AS wUpdByCName ,
                mcv.wUpdDt
        FROM    dbo.mCRMVoucher mcv
                LEFT JOIN dbo.mUsr AS mu ON mu.RowID = mcv.wUpdBy
				LEFT JOIN dbo.mCRMLookUp mclu ON mclu.RowID = mcv.wCorporateRID
				LEFT JOIN dbo.mCRMCounter AS mcc ON mcc.RowID = mcv.wCounterRID
        WHERE    mcc.wStatus = 'A'
                AND(( mclu.wActive = 'Y' AND mclu.wType = 'CORPORATE') OR mcv.wCorporateRID = 0)
				AND ( @pCounterRID = 0
                      OR @pCounterRID IS NULL
                      OR @pCounterRID = mcv.wCounterRID
                    )
                AND ( @pCorporateRID = 0
                      OR @pCorporateRID IS NULL
                      OR @pCorporateRID = mcv.wCorporateRID
                    )
                AND ( @pVoucherRefNo = 0
                      OR @pVoucherRefNo IS NULL
                      OR @pVoucherRefNo = mcv.wVoucherRefNo
                    )
                AND ( @pVoucherType = ''
                      OR @pVoucherType IS NULL
                      OR @pVoucherType = mcv.wVoucherType
                    );

    END;