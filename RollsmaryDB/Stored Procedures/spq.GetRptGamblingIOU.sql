SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptGamblingIOU]
	/* Example: 
	EXEC [spq].[GetRptGamblingIOU]  @pCurDateFrom='2017-03-01', @pCurDateTo = '2017-12-31', @pCompNo = 10, @pCompLocation = 'macau', @pCompLocationGrp='mac01',@pAgentCodeIn = '',@pBorrower=N''
	*/

	@pCurDateFrom DATETIME2,
	@pCurDateTo DATETIME2,
	@pCompNo INT = 0,
	@pRefNo VARCHAR(15) = '',
	@pCompLocation VARCHAR(50) = '',
	@pCompLocationGrp VARCHAR(15) = '',
	@pCageCodeIn VARCHAR(14) = '',
	@pAgentCodeIn VARCHAR(14) = '',		-- OP#15762 巨額交易報告書編號管理加過濾器篩選(Branch: GZ-LittleTasks) 20180123
	@pBorrower	NVARCHAR(30) = N''	-- OP#15762 巨額交易報告書編號管理加過濾器篩選(Branch: GZ-LittleTasks) 20180123
AS
	SET NOCOUNT ON;

	/*demo
	DECLARE @sReturn AS TABLE(
		RowID BIGINT	NOT NULL,
		wCageCName NVARCHAR(30),
		wCurDateTime DATETIME2	NOT NULL,
		wRefNo VARCHAR(15),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wBorrower 	NVARCHAR(30)  NOT NULL,
		wTranType 	NVarChar(2)  NOT NULL,
		wAmountHKD NUMERIC(18,4),
		wRoveRefNo VARCHAR(30)	NOT NULL,
		wUserName NVARCHAR(30),
		wRoveUserName NVARCHAR(30),
		wReturnRID BIGINT	,
		wReturnRefNo VARCHAR(15),
		wReturnDate DATETIME2	,
		wReturnAmount NUMERIC(18,4)	,
		wReturnRoveRefNo VARCHAR(30),
		wReturnTranType NVARCHAR(2),
		wReturnUserName NVARCHAR(30),
		wReturnRoveUserName NVARCHAR(30)
	)

	SELECT * FROM @sReturn;
	RETURN;
	*/
	
	SET @pCompNo = ISNULL(@pCompNo, 0);
	SET @pRefNo = ISNULL(@pRefNo, '');
	SET @pCompLocation = ISNULL(@pCompLocation, '');
	SET @pCompLocationGrp = ISNULL(@pCompLocationGrp, '');
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pBorrower = ISNULL(@pBorrower,'');


	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pCurDateFrom, '1990-01-01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchIOUTran VARCHAR(1);


		SET @sTable = 'eIOUTran';
		SET @sDateTime = ISNULL(@pCurDateFrom, '1990-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchIOUTran OUTPUT;	--varchar(1)

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wCurrCode, wAmountHKD, wTranType, wTotSetAmt, wPenaltyRtnAmount, wBPlayRefNo, wCreditDay,
		  wCheckOutDateTime, wCurDateTime, wOrgDate, wTelbSessionID, wAgentCodeIn, wUpdBy, wCompNo, wCustomerRid, wCageCodeIn,
		  wRoveRefNo, wDate, wRoveUpdBy
		  FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wRefNo, wCurrCode, wAmountHKD, wTranType, wTotSetAmt, wPenaltyRtnAmount, wBPlayRefNo, wCreditDay,
		  wCheckOutDateTime, wCurDateTime, wOrgDate, wTelbSessionID, wAgentCodeIn, wUpdBy, wCompNo, wCustomerRid, wCageCodeIn,
		  wRoveRefNo, wDate, wRoveUpdBy
		  FROM arch.vwIOUTran AS vit WITH (NOLOCK) WHERE @sUseArchIOUTran = 'Y'
	),
	cteIOUData
	AS (
		SELECT iou.RowID,
			mc2.wCName AS wCageCName,
			iou.wCurDateTime,
			iou.wRefNo,
			a.wAgentCode_Display,
			a.wCName AS wAgentCName,
			ISNULL(mc.wCustCName, '') AS wBorrower,
			N'借入' AS wTranType,
			iou.wAmountHKD,
			iou.wRoveRefNo,
			u.wCName AS wUserName,
			ru.wCName AS wRoveUserName
		FROM cteAllIOUTran AS iou
		INNER JOIN dbo.mAgent AS a WITH (NOLOCK)
			ON iou.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
			ON iou.wUpdBy = u.RowID
		LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK)
			ON m.wCompNo = iou.wCompNo
		LEFT OUTER JOIN dbo.mCustomer AS mc
			ON iou.wCustomerRid = mc.RowID
		LEFT OUTER JOIN dbo.mCage AS mc2 WITH (NOLOCK)
			ON mc2.wCageCodeIn = iou.wCageCodeIn
		LEFT OUTER JOIN dbo.mUsr AS ru WITH (NOLOCK)
			ON iou.wRoveUpdBy = ru.RowID
		WHERE /*  --OP#15759  現時報表顯示的與管理不一致 (如M單出M日期不在篩選範圍內, 該還單記錄不會顯示在報表內)  管理sp:[spq].[GetIOUTranForRoveRefNo]
				  --如果版面SEARCH 的時候... 只出現了 還款記錄... 那也需要在報表裡見到...需要找回對應的借單來SHOW
			 將此兩行日期Filter放到下面,  因為在這里顯示不了還款的范圍
			(                                                  
				iou.wCurDateTime <= ISNULL(@pCurDateTo, '2099-01-01')
				)
			AND (
				iou.wCurDateTime > = ISNULL(@pCurDateFrom, '1990-01-01')
				)
			AND*/ (
				@pCompNo = 0
				OR iou.wCompNo = @pCompNo
				)
			AND (
				@pRefNo = ''
				OR iou.wRefNo = @pRefNo
				)
			AND (
				@pCompLocation = ''
				OR m.wLocation = @pCompLocation
				)
			AND (
				@pCompLocationGrp = ''
				OR m.wLocationGrp = @pCompLocationGrp
				)
			AND ( 
				@pCageCodeIn = '' 
				OR @pCageCodeIn = iou.wCageCodeIn
				)
			AND wTranType IN ('SO','IO','CIO','PO')
			AND (
				@pAgentCodeIn = '' OR iou.wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pBorrower = '' OR ISNULL(mc.wCustCName,'') LIKE '%' + @pBorrower + '%' 
				)
	),
	cteRIOUData AS
	(
		SELECT
			iou.RowID,
			iou.wRefNo,
			iou.wCurDateTime,
			iou.wAmountHKD,
			iou.wRoveRefNo,
			N'還款' AS wTranType,
			u.wCName AS wUserName,
			ru.wCName AS wRoveUserName
		FROM cteAllIOUTran AS iou
		LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
			ON iou.wUpdBy = u.RowID
		LEFT OUTER JOIN dbo.mUsr AS ru WITH (NOLOCK)
			ON iou.wRoveUpdBy = ru.RowID
		WHERE wTranType IN ('SR','IR','CIR','PR')
	)
	SELECT 
		iou.RowID,
		iou.wCageCName,
		iou.wCurDateTime,
		iou.wRefNo,
		iou.wAgentCode_Display,
		iou.wAgentCName,
		iou.wBorrower,
		iou.wTranType,
		iou.wAmountHKD,
		CASE WHEN RIGHT(iou.wRoveRefNo, 1) = '-' THEN '' ELSE iou.wRoveRefNo END AS wRoveRefNo,
		iou.wUserName,
		iou.wRoveUserName,
		riou.RowID AS wReturnRID,
		riou.wRefNo AS wReturnRefNo,
		riou.wCurDateTime AS wReturnDate,
		riou.wAmountHKD AS wReturnAmount,
		CASE WHEN RIGHT(riou.wRoveRefNo, 1) = '-' THEN '' ELSE riou.wRoveRefNo END AS wReturnRoveRefNo,
		riou.wTranType AS wReturnTranType,
		riou.wUserName AS wReturnUserName,
		riou.wRoveUserName AS wReturnRoveUserName
	FROM cteIOUData iou
	LEFT JOIN cteRIOUData riou ON iou.wRefNo = riou.wRefNo
	--OP#15759  現時報表顯示的與管理不一致 (如M單出M日期不在篩選範圍內, 該還單記錄不會顯示在報表內) 
	WHERE (	iou.wCurDateTime <= ISNULL(@pCurDateTo, '2099-01-01') AND iou.wCurDateTime > = ISNULL(@pCurDateFrom, '1990-01-01')) OR
			(riou.wCurDateTime <= ISNULL(@pCurDateTo, '2099-01-01') AND riou.wCurDateTime > = ISNULL(@pCurDateFrom, '1990-01-01')) 
	ORDER BY iou.wCurDateTime DESC



GO
