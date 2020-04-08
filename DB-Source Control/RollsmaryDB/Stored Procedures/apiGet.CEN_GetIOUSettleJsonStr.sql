SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CEN_GetIOUSettleJsonStr]
(
	@pRowID			BIGINT,
    @pIOUType		VARCHAR(5) = 'IOU' -- IOU / SIOU
)
AS
BEGIN
    DECLARE 
    	@sJunketCode	VARCHAR(20) = (SELECT wValue From mSysTable Where wItemCode = 'CENTROID_JUNKET_CODE'),
    	@sXml 			XML;

	IF @pIOUType = 'IOU' BEGIN
        SET @sXml = ( SELECT    @sJunketCode AS junket_code ,
                                iou.wRefNo AS marker_refno ,
                                settle_datetime = iou.wCurDateTime,
                                amount = iou.wAmount,
                                refer_no = iou.RowID,
                                outstanding = ISNULL((SELECT SUM(CASE WHEN wTranType LIKE '%O' THEN 1 ELSE -1 END * wAmount) FROM 
                                				eIOUTran WHERE wRefNo = iou.wRefNo AND wCurDateTime <= iou.wCurDateTime), 0)
                      FROM      dbo.eIOUTran AS iou
                      WHERE     iou.RowID = @pRowID
                    FOR
                      XML PATH('settle_iou')
                    );
	END
    ELSE IF @pIOUType = 'SIOU' BEGIN
        SET @sXml = ( SELECT    @sJunketCode AS junket_code ,
                                iou.wRefNo AS marker_refno ,
                                settle_datetime = iou.wCurDateTime,
                                amount = iou.wAmount,
                                refer_no = iou.RowID,
                                outstanding = ISNULL((SELECT SUM(CASE WHEN wTranType LIKE '%O' THEN 1 ELSE -1 END * wAmount) FROM 
                                				eSpecialIOUTran WHERE wRefNo = iou.wRefNo AND wCurDateTime <= iou.wCurDateTime), 0)
                      FROM      dbo.eSpecialIOUTran AS iou
                      WHERE     iou.RowID = @pRowID
                    FOR
                      XML PATH('settle_iou')
                    );
    END
	SELECT  dbo.fn_XmlToJson(@sXml) AS wJsonStr;
    END;
GO
GRANT EXECUTE ON  [apiGet].[CEN_GetIOUSettleJsonStr] TO [ITUserSU]
GO
