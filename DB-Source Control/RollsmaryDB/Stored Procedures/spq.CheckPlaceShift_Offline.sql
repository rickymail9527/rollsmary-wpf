SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[CheckPlaceShift_Offline](
    @pCompNo		INT,
	@pCageCodeIn    VARCHAR(14),
	@pIsCheck BIT = 0 OUTPUT -- 1/0,  1 = Place shift OK,  0 =  Error，不能截更
)
AS
BEGIN
     SET NOCOUNT ON; 
	 DECLARE @sEndDateTime DATETIME2(7);

	 --上一次截更時間
	 IF ((SELECT COUNT(*) FROM [RollsMary_Offline].[dbo].[ePlaceShift] WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn) > 0)
		 BEGIN
			 SELECT TOP 1 @sEndDateTime = wEndDateTime 
				FROM [RollsMary_Offline].[dbo].[ePlaceShift]
				WHERE wCompNo = @pCompNo 
				AND wCageCodeIn = @pCageCodeIn
				ORDER BY wEndDateTime DESC;
		 END
	 ELSE
		BEGIN
			 SELECT TOP 1 @sEndDateTime = wEndDateTime 
				FROM [RollsMary].[dbo].[ePlaceShift]
				WHERE wCompNo = @pCompNo 
				AND wCageCodeIn = @pCageCodeIn
				ORDER BY wEndDateTime DESC;
		END	 

	--要大於20小時才能截一次更
	 IF(@sEndDateTime IS NULL OR (DATEDIFF(HOUR,@sEndDateTime,GETDATE()) > 20))
	     SET  @pIsCheck = 1;

	 RETURN @pIsCheck;
END

GO
