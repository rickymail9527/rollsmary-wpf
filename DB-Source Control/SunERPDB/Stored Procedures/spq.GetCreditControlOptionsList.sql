SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlOptionsList]
/*
	Description:
	************
	This SP is used to integrate most of the options lists needed for Rolipad V2 project.
	special handling of Result Set structure is done in Go codes. Note that this SP only returns a
	semi-structured result set

	related option fields in CreditControl :
	聯絡方式	CREDIT_CONTACT_TYPE
	接聽狀態	CREDIT_RESPONSE_STATUS
	約見狀態	CREDIT_APPOINT_STATUS
	方案逹標情況	CREDIT_SOLUTION_STATUS
	標籤	CREDIT_LABEL
	批額狀態	CREDIT_APPOINT_TYPE
	背景資料及合同種類	CREDIT_DOC_TYPE
	通報群組	CREDIT_NOTICE_GRP
	關係	 AGENT_RELATE
	借貸單類型 CREDIT_IOU_TYPE 
	電話狀態 SUNPBX_DIRECT
	接聽狀態 SUNPBX_DISPOSITION
	通報標題	CREDIT_NOTICE_TITLE
	通報審批狀態	CREDIT_NOTICE_APPROVAL_STATUS
	通報審批流程 CREDIT_NOTICE_FLOW
	資產類型 CREDIT_ASSET_TYPE
	資產附件類型 ASSET_DOC_TYPE

	Remarks: 
	********

	For locations list, there's no need for Frontend to sort by OptionType, seqNo
	
	Example Execution:
	******************
		EXEC [SUNERP].[spq].[GetCreditControlOptionsList]
	*/
    
AS
BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		RefRID				BIGINT, -- added on 19/07/2019
		OptionType			varchar(30), 
		OptionCode			VARCHAR(30), 
		Title				NVARCHAR(50), 
		EName				VARCHAR(100),
		RecType				VARCHAR(10), 
		SeqNo				INT,
		RecDesc				NVARCHAR(50)
	);

	*/

		SELECT 
		mlu.RowID,
		0 AS RefRID, -- added on 19/07/2019
		mlu.RecType AS OptionType,
		mlu.RecCode AS OptionCode,
		mlu.Title AS Title,
		'' AS EName,
		'Default' AS RecType,
		mlu.SeqNo AS SeqNo,
		mlu.RecDesc
	FROM 
		SUNERP.dbo.LookUpItem mlu
	WHERE 
		(
			mlu.RecType IN (
							'CREDIT_CONTACT_TYPE',
							'CREDIT_APPOINT_STATUS',
							'CREDIT_RESPONSE_STATUS',
							'CREDIT_SOLUTION_STATUS',
							'CREDIT_LABEL',
							'CREDIT_APPOINT_TYPE',
							'CREDIT_DOC_TYPE',
							'CREDIT_NOTICE_GRP',
							'CREDIT_IOU_TYPE',
							'SUNPBX_DIRECT',
							'SUNPBX_DISPOSITION',
							'CREDIT_NOTICE_TITLE',
							'CREDIT_NOTICE_APPROVAL_STATUS',
							'CREDIT_NOTICE_FLOW',
							'CREDIT_ASSET_TYPE',
							'ASSET_DOC_TYPE')
			OR (mlu.RecType = 'AGENT_RELATE' AND mlu.SeqNo IN (1, 999))
		)
		AND mlu.RecStatus = 'A'
	ORDER BY mlu.RecType, mlu.SeqNo



END


GO
