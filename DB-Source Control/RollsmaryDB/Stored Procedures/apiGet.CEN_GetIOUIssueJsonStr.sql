SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CEN_GetIOUIssueJsonStr] 
(
	@pRowID			BIGINT,
    @pIOUType		VARCHAR(5) = 'IOU' -- IOU / SIOU
)
AS
    DECLARE 
    	@sJunketCode	VARCHAR(36) = (SELECT wValue From mSysTable Where wItemCode = 'CENTROID_JUNKET_CODE'),
    	@sXml 			XML;
        
    BEGIN
    	IF @pIOUType = 'IOU' BEGIN
			SET @sXml = ( SELECT    iou.wRefNo AS marker_refno ,
									iou.wCurDateTime AS issue_datetime ,
									DATEADD(DAY, iou.wCreditDay,
											CAST(iou.wCheckOutDateTime AS DATE)) AS overdue_date ,
									iou.wAmount AS amount ,
									iou.wCurrCode AS currency ,
									'NORM' AS category ,
									@sJunketCode AS junket_code ,
									c.wCName AS location ,
									a.wAgentCode AS person_code ,
									a.wCName AS person_name ,
									(CASE WHEN a.wIDType = 'HKID' THEN 'ID' ELSE a.wIDType END) AS person_id_type ,
									a.wIDNo AS person_id_no ,
									ISNULL(a.wBirthDate, '1901-01-01') AS person_birthdate ,
									--a.RowID AS person_rid ,
									cust.wCustCName AS borrower_name ,
									(CASE WHEN cust.wIDType = 'HKID' THEN 'ID' ELSE cust.wIDType END) AS borrower_id_type ,
									cust.wIDNo AS borrower_id_no ,
									cust.wBirthDate AS borrower_birthdate ,
									ag.wCName AS guarantor_name ,
									(CASE WHEN ag.wIDType = 'HKID' THEN 'ID' ELSE ag.wIDType END) AS guarantor_id_type ,
									ag.wIDNo AS guarantor_id_no ,
									ag.wBirthDate AS guarantor_birthdate,
									refer_no = iou.RowID
						  FROM      dbo.eIOUTran AS iou
									INNER JOIN dbo.mAgent AS a WITH ( NOLOCK ) ON iou.wAgentCodeIn = a.wAgentCodeIn
									LEFT OUTER JOIN dbo.mAgent AS ag WITH ( NOLOCK ) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn
									LEFT OUTER JOIN dbo.mCompany AS c WITH ( NOLOCK ) ON c.wCompNo = iou.wCompNo
									LEFT OUTER JOIN dbo.mCustomer AS cust ON iou.wCustomerRid = cust.RowID
						  WHERE     iou.RowID = @pRowID
						FOR
						  XML PATH('issue_iou')
						);
		END
        ELSE IF @pIOUType = 'SIOU' BEGIN
			SET @sXml = ( SELECT    iou.wRefNo AS marker_refno ,
									iou.wCurDateTime AS issue_datetime ,
									DATEADD(DAY, iou.wCreditDay,
											CAST(iou.wCheckOutDateTime AS DATE)) AS overdue_date ,
									iou.wAmount AS amount ,
									iou.wCurrCode AS currency ,
									'NORM' AS category ,
									@sJunketCode AS junket_code ,
									c.wCName AS location ,
									a.wAgentCode AS person_code ,
									a.wCName AS person_name ,
									(CASE WHEN a.wIDType = 'HKID' THEN 'ID' ELSE a.wIDType END) AS person_id_type ,
									a.wIDNo AS person_id_no ,
									ISNULL(a.wBirthDate, '1901-01-01') AS person_birthdate ,
									--a.RowID AS person_rid ,
									cust.wCustCName AS borrower_name ,
									(CASE WHEN cust.wIDType = 'HKID' THEN 'ID' ELSE cust.wIDType END) AS borrower_id_type ,
									cust.wIDNo AS borrower_id_no ,
									cust.wBirthDate AS borrower_birthdate ,
									ag.wCName AS guarantor_name ,
									(CASE WHEN ag.wIDType = 'HKID' THEN 'ID' ELSE ag.wIDType END) AS guarantor_id_type ,
									ag.wIDNo AS guarantor_id_no ,
									ag.wBirthDate AS guarantor_birthdate,
									refer_no = iou.RowID
						  FROM      dbo.eSpecialIOUTran AS iou
									INNER JOIN dbo.mAgent AS a WITH ( NOLOCK ) ON iou.wAgentCodeIn = a.wAgentCodeIn
									LEFT OUTER JOIN dbo.mAgent AS ag WITH ( NOLOCK ) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn
									LEFT OUTER JOIN dbo.mCompany AS c WITH ( NOLOCK ) ON c.wCompNo = iou.wCompNo
									LEFT OUTER JOIN dbo.mCustomer AS cust ON iou.wCustomerRid = cust.RowID
						  WHERE     iou.RowID = @pRowID
						FOR
						  XML PATH('issue_iou')
						);
        END
        SELECT  dbo.fn_XmlToJson(@sXml) AS wJsonStr;
    END;
GO
GRANT EXECUTE ON  [apiGet].[CEN_GetIOUIssueJsonStr] TO [ITUserSU]
GO
