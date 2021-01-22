SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[Finance_GetGiftIcon]
	@pGiftTicketRID BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	SELECT FileData
	FROM SUNERP_Doc.dbo.Document
	WHERE RefRID = @pGiftTicketRID
	AND RefTable = 'GiftTicket'
	AND DocType = 'Icon'
	AND RecStatus = 'A'
END
GO
