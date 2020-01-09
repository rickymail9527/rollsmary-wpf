SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTranForRoveRefNo]
	/* Example: 
	Declare @pMSG VARCHAR(100)
	EXEC [spq].[GetIOUTranForRoveRefNo] @pCurDateFrom='2015-03-01', @pCurDateTo = '2015-10-01', @pCompNo = 10, @pCompLocation = 'macau', @pCompLocationGrp='mac01',@pAgentCodeIn = NULL,@pBorrower=NULL,@pSort=NULL, @pMsg = @pMSG Output
	*/
	@pCurDateFrom DATETIME2,
	@pCurDateTo DATETIME2,
	@pCompNo INT = 0,
	@pRefNo VARCHAR(15) = '',
	@pCompLocation VARCHAR(50) = '',
	@pCompLocationGrp VARCHAR(15) = '',
	@pCageCodeIn VARCHAR(14) = '',
	@pAgentCodeIn	VARCHAR(14) = '',			-- OP#15762 巨額交易報告書編號管理加過濾器篩選(Branch: GZ-LittleTasks) 20180122
	@pBorrower	NVARCHAR(30) = '',		-- OP#15762 巨額交易報告書編號管理加過濾器篩選(Branch: GZ-LittleTasks) 20180122
	@pPageNum INT = 1,
	@pPageSize INT = 20,
	@pSort	AS VARCHAR(200) ='|wCurDateTime_DESC|',		-- OP#15762 巨額交易報告書編號管理加過濾器篩選(Branch: GZ-LittleTasks) 20180122
	@pMsg VARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET @pMsg = 'OK';
	SET @pCompNo = ISNULL(@pCompNo, 0);
	SET @pRefNo = ISNULL(@pRefNo, '');
	SET @pCompLocation = ISNULL(@pCompLocation, '');
	SET @pCompLocationGrp = ISNULL(@pCompLocationGrp, '');
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	SET @pBorrower = ISNULL(@pBorrower,'');
	SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wCurDateTime|' ELSE @pSort END;

	/*demo
	DECLARE @sResult AS TABLE(
		RowID	BIGINT NOT NULL,
		wCageCName	nvarchar(30),
		wRefNo	varchar(15),
		wAgentCName	nvarchar(50),
		wAgentCode_Display	nvarchar(30),
		wAgentCodeIn	varchar(14) NOT NULL,
		wBorrower	nvarchar(30) NOT NULL,
		wCurrCode	varchar(3) NOT NULL,
		wAmount	numeric(18,4),
		wPendingAmount	numeric(18,4),
		wPenaltyRtnAmount	numeric(18,4),
		wTranType	varchar(5) NOT NULL,
		wBindingType	varchar(8) NOT NULL,
		wCreditDay	INT NOT NULL,
		wCheckOutDateTime	datetime2,
		wCurDateTime	DATETIME2 NOT NULL,
		wOrgDate	datetime2,
		wUserName	nvarchar(30),
		wDate	DATE NOT NULL,
		wRoveRefNo	varchar(30) NOT NULL,
		wCnt INT
	)
	SELECT * FROM @sResult;
	RETURN ;
	*/

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pCurDateFrom, '1990-01-01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = ISNULL(@pCurDateFrom, '1990-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;
							
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wCurrCode, wAmount, wTranType, wTotSetAmt, wPenaltyRtnAmount, wBPlayRefNo, wCreditDay,
		  wCheckOutDateTime, wCurDateTime, wOrgDate, wTelbSessionID, wAgentCodeIn, wCompNo, wCustomerRid, wCageCodeIn,
		  wRoveRefNo, wDate, wRoveUpdBy
		  FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wRefNo, wCurrCode, wAmount, wTranType, wTotSetAmt, wPenaltyRtnAmount, wBPlayRefNo, wCreditDay,
		  wCheckOutDateTime, wCurDateTime, wOrgDate, wTelbSessionID, wAgentCodeIn, wCompNo, wCustomerRid, wCageCodeIn,
		  wRoveRefNo, wDate, wRoveUpdBy
		  FROM arch.vwIOUTran AS vit WITH (NOLOCK) WHERE @sUseArcheIOUTran = 'Y'
	),
	cteData
	AS (
		SELECT iou.RowID,
			mc2.wCName AS wCageCName,
			iou.wRefNo,
			a.wCName AS wAgentCName,
			a.wAgentCode_Display,
			a.wAgentCodeIn,
			ISNULL(mc.wCustCName, '') AS wBorrower,
			iou.wCurrCode,
			iou.wAmount,
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') THEN (iou.wAmount - iou.wTotSetAmt
				) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS 
			wPendingAmount,
			iou.wPenaltyRtnAmount,
			iou.wTranType,			
			CASE WHEN ISNULL(iou.wBPlayRefNo, '') != '' THEN 'BPLAY' WHEN ISNULL(iou.wTelbSessionID, '') != '' 
					THEN 'TELEBET' ELSE '' END AS 
			wBindingType,
			iou.wCreditDay,
			iou.wCheckOutDateTime,
			iou.wCurDateTime,
			iou.wOrgDate,
			u.wCName AS wUserName,
			iou.wDate,
			iou.wRoveRefNo
		FROM cteAllIOUTran AS iou
		LEFT OUTER JOIN cteAllIOUTran AS iouCS
			ON iou.wTranType IN ('SR', 'IR', 'CIR','PR')
				AND iouCS.wTranType IN ('SO', 'IO', 'CIO')
				AND iou.wRefNo = iouCS.wRefNo
		INNER JOIN dbo.mAgent AS a WITH (NOLOCK)
			ON iou.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
			ON iou.wRoveUpdBy = u.RowID
		LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK)
			ON m.wCompNo = iou.wCompNo
		LEFT OUTER JOIN dbo.mCustomer AS mc
			ON iou.wCustomerRid = mc.RowID
		LEFT OUTER JOIN dbo.mCage AS mc2 WITH (NOLOCK)
			ON mc2.wCageCodeIn = iou.wCageCodeIn
		WHERE (
				iou.wCurDateTime <= ISNULL(@pCurDateTo, '2099-01-01')
				)
			AND (
				iou.wCurDateTime > = ISNULL(@pCurDateFrom, '1990-01-01')
				)
			AND (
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
			AND (
				@pAgentCodeIn = '' OR iou.wAgentCodeIn = @pAgentCodeIn
				 )
			AND (
				@pBorrower = '' OR  mc.wCustCName LIKE N'%'+ @pBorrower + '%'
				)							

   
		),
	cteView
	AS (
		SELECT *
		FROM cteData 
		),
	cteCnt
	AS (
		SELECT COUNT(cd.RowID) AS wCnt
		FROM cteView AS cd
		)
	SELECT *
	FROM cteView AS cd,
		cteCnt AS cc
	ORDER BY 
		-- OP#15762 巨額交易報告書編號管理加過濾器篩選(Branch: GZ-LittleTasks) 20180122
	    --wCurDateTime DESC ,
		CASE WHEN CHARINDEX('|wCurDateTime_DESC|',@pSort) = 1
		THEN wCurDateTime
		END DESC,
		CASE WHEN CHARINDEX('|wCurDateTime|',@pSort)  = 1
		THEN wCurDateTime
		END,

		CASE WHEN CHARINDEX('|wRefNo_DESC|',@pSort) = 1
		THEN wRefNo
		END DESC,
		CASE WHEN CHARINDEX('|wRefNo|',@pSort)  = 1
		THEN wRefNo
		END,

		CASE WHEN CHARINDEX('|wAgentCode_Display_DESC|',@pSort) = 1
		THEN wAgentCodeIn
		END DESC,
		CASE WHEN CHARINDEX('|wAgentCode_Display|',@pSort)  = 1
		THEN wAgentCodeIn
		END,

		CASE WHEN CHARINDEX('|wBorrower_DESC|',@pSort) = 1
		THEN wBorrower
		END DESC,
		CASE WHEN CHARINDEX('|wBorrower|',@pSort)  = 1
		THEN wBorrower
		END

	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY OPTION (RECOMPILE);

END TRY

BEGIN CATCH
	SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS NVARCHAR(4000),
		@ErrSeverity AS INT,
		@dRtnCode AS INT;

	SELECT @ErrMsg = ERROR_MESSAGE(),
		@ErrSeverity = ERROR_SEVERITY();

	RAISERROR (
			@ErrMsg,
			@ErrSeverity,
			1
			);
END CATCH




GO
