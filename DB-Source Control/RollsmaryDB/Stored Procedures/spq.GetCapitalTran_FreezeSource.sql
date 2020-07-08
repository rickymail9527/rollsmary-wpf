SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCapitalTran_FreezeSource] @pRowID BIGINT, @pRefNo VARCHAR(14)
AS
BEGIN

	DECLARE @sRowID BIGINT = @pRowID,  @sRefNo VARCHAR(14) = @pRefNo

	SELECT mc.wCName AS wCompCName
	, ectfs.wCurDateTime
	, ma.wAgentCode_Display
	, ma.wCName
	, ma.wAgentCodeIn
	, ect.wRefNo
	, ectfs.wCurrCode_Org
	, mc2.wLocation
	, ectfs.wAmount_Org - ectfs.wTotSetAmt_Org AS wAmount_Org
	, ectfs.wCurrCode
	, ectfs.wAmount - ectfs.wTotSetAmt AS wAmount
	, ect.wRemark
	, ect.wSysRemark
	FROM dbo.eCapitalTran ect 
	INNER JOIN dbo.eCapitalTranFreezeSource ectfs
	ON ect.RowID = ectfs.wRefRid
	AND ect.wRefNo = ectfs.wRefNo
	INNER JOIN dbo.mCompany mc
	ON ectfs.wCompNo = mc.wCompNo
	INNER JOIN dbo.mAgent ma
	ON ect.wAgentCodeIn = ma.wAgentCodeIn
	INNER JOIN.mCompany mc2
	ON ectfs.wCompNo_Org = mc2.wCompNo
	WHERE ect.wIOURid = @sRowID
	AND ect.wIOURefNo = @sRefNo
	AND ectfs.wTranType = 'CS'
	AND ectfs.wStatus = 'O'
	ORDER BY ectfs.wCurDateTime desc

END

GO
