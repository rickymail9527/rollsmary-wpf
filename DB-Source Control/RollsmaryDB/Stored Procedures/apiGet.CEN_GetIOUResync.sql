SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[CEN_GetIOUResync]
	@pRefNo			NVARCHAR(MAX)
    -- EXAMPLE
    -- EXEC apiGet.CEN_GetIOUResync @pRefNo = 'G15974,J140157,A144450,C142214'
AS
BEGIN
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    
	DECLARE @sRefNoList TABLE (
		RowId INT IDENTITY(1, 1) PRIMARY KEY,
		item NVARCHAR(4000)
	);

	INSERT  
    	@sRefNoList(item)
	SELECT	
    	item
	FROM
    	dbo.fnSplit(@pRefNo, ',');

	SELECT 
		refer_no = iou.RowID,
		location = c.wCName,
		person_code = a.wAgentCode,
		person_name = a.wCName,
		person_id_type = CASE WHEN ISNULL(a.wIDType, '') = '' OR a.wIDType = 'HKID' THEN 'ID' ELSE a.wIDType END,
		person_id_no = a.wIDNo,
		person_birthdate = ISNULL(a.wBirthDate, '1901-01-01'),
		marker_refno = iou.wRefNo,
		[datetime] = iou.wCurDateTime,
		[type] = CASE iou.wTranType WHEN 'O' THEN 'issue' WHEN 'R' THEN 'settle' END,
		currency = iou.wCurrCode,
		amount = iou.wAmount,
		outstanding = iou.wOutstanding,
		category = iou.wCategory,
		overdue_datetime = iou.wOverdueDate,
		borrower_name = CASE WHEN ISNULL(cus.wCustCName, '') != '' THEN cus.wCustCName ELSE cus.wCustEName END,
		borrower_id_type = CASE WHEN ISNULL(cus.wIDType, '') = '' OR UpLv.wIDType = 'HKID' THEN 'ID' ELSE cus.wIDType END,
		borrower_id_no = cus.wIDNo,
		borrower_birthdate = cus.wBirthDate,
		guarantor_name = CASE WHEN ISNULL(upLv.wCName, '') != '' THEN upLv.wCName ELSE upLv.wEName END,
		guarantor_id_type = CASE WHEN ISNULL(upLv.wIDType, '') = '' OR UpLv.wIDType = 'HKID' THEN 'ID' ELSE upLv.wIDType END,
		guarantor_id_no = upLv.wIDNo,
		guarantor_birthdate = upLv.wBirthDate
	FROM 
		util.CEN_IOUTranOutstanding iou
	INNER JOIN 
		dbo.mAgent a ON a.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN
		@sRefNoList tmp ON iou.wRefNo = tmp.item
	LEFT JOIN
		mCustomer cus ON iou.wCustomerRID = cus.RowID
	LEFT JOIN
		dbo.mAgent upLv ON a.wUpLvlAgentCodeIn = uplv.wAgentCodeIn  
	LEFT JOIN 
		dbo.mCompany c ON c.wCompNo = iou.wCompNo AND c.wStatus = 'A'
	WHERE
		iou.wAmount != 0
	AND
		(@pRefNo = '' OR tmp.item IS NOT NULL)
	ORDER BY
		iou.wRowNum

END
GO
GRANT EXECUTE ON  [apiGet].[CEN_GetIOUResync] TO [ITUserSU]
GO
