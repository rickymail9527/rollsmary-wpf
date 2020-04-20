SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****** Script for SelectTopNRows command from SSMS  ******/
CREATE PROCEDURE [spq].[GetChipCompNo]
	@pCompNo	INT
AS
BEGIN
	SET NOCOUNT ON;
	SELECT [RowID]
      ,[wCompNo]
      ,[wCageCodeIn]
      ,[wChipCode]
      ,[wCName]
      ,[wEName]
      ,[wStatus]
      ,[wTerminateDate]
      ,[wUpdBy]
      ,[wUpdDt]
      ,[wCurrCodeRelate]
      ,[wSecretPlayGrpChip]
      ,[wChipType]
  FROM [dbo].[mChip] 
  WHERE (wCompNo = @pCompNo OR @pCompNo = 0) AND
		(wStatus = 'A')

END
GO
