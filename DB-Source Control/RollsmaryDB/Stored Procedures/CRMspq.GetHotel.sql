SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [CRMspq].[GetHotel]
	(
		@pRowID BIGINT = 0,
		@pSearchKey NVARCHAR(20)='',
		@pName NVARCHAR(30)='',
		@pLineGrp nvarchar(10)=''		
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	

	DECLARE @Rtn TABLE (
	    RowID BIGINT,
		wCName nvarchar(100),
		wIsExternal CHAR(1),
		wCountryCode nvarchar(100),
		wCountryName nvarchar(100),
		wIsExternalHotel nvarchar(100),
		wParentHotelRID BIGINT, 
		wParentCName nvarchar(100),
		wEName nvarchar(100), 
		wJapanName nvarchar(100), 
		wKoreaName nvarchar(100), 
		wThaiName nvarchar(100), 
		wSearchKey nvarchar(100),
		wAddress nvarchar(100),
		wRemark nvarchar(100), 
		wSortSeqNo int, 
		wCurrCode  nvarchar(100),
		wStatus CHAR(1), 
		wUpdBy BIGINT, 
		wUpdDt datetime2, 
		wUpdName  nvarchar(100)		
	)

	SELECT * FROM @Rtn

END


GO
