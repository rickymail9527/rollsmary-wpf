SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[spaCreateApiLog_Old] 
	/*
		Select top 100 * from Rollex_Sync.dbo.eApiLog Order by wCurDateTime desc
		exec dbo.spaCreateApiLog 'AGENT', 10, 123
		exec dbo.spaCreateApiLog 'EXP', 10 123		
		exec dbo.spaCreateApiLog 'EXP', 10, 1001432859
	*/
	@pType NVARCHAR(20),
	@pLocationCompNo Int,
	@pReferRID BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	Declare @sDefaultMainCompNo int
	DECLARE @RowID BIGINT
	DECLARE @sLocationCompNo int
	DECLARE @wQueryStr NVARCHAR(300)

	----------------------------------------------------------------------------------
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(@pLocationCompNo, '')
	---
	IF (@pType = 'AGENT')
	BEGIN
		--SET @wQueryStr = N'http://10.200.63.11/account.php?r=CustomerData/CustomerInformation'
		SET @wQueryStr = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_UOAPP_URL'), '') 

		IF @wQueryStr != '' BEGIN
			SET @wQueryStr = @wQueryStr + 'CustomerData/CustomerInformation';
			-- Row 1 UOAppAgent  (for UO)
			exec spa.WriteApiLog @sDefaultMainCompNo, N'UOAppAgent', @wQueryStr, N'', 'O', 'Rollex', N'', 0, @pReferRID, 'O', NULL, '', 0, ''
		END
		
		/* Cancel CRM2011 Old API 20160323
		-- Row 2 updateMAgent (for CRM)
		exec spa.WriteApiLog @sDefaultMainCompNo, N'updateMAgent', N'', N'', 'O', 'Rollex', N'', 0, @pReferRID, 'O', NULL, '', 0, ''
		*/
	END
	/* Cancel CRM2011 Old API 20160323
	IF (@pType = 'EXP')
	BEGIN
		exec spa.WriteApiLog @sDefaultMainCompNo, N'updateExpense', N'', N'', 'O', 'Rollex', N'', 0, @pReferRID, 'O', NULL, '', 0, ''
	END
	*/
END



GO
