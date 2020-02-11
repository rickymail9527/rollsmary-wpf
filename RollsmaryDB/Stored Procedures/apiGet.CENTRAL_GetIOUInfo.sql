SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

create PROCEDURE [apiGet].[CENTRAL_GetIOUInfo] (
	/*
		exec [apiGet].[CENTRAL_GetIOUInfo] '1000048831'
	*/
	@pDate DATE,
	@pType VARCHAR(30),
	@pAgentCodeIn VARCHAR(14)

	)
AS
BEGIN
	SET NOCOUNT ON

	
	--DECLARE @rtn TABLE(
	--	wType VARCHAR(20),
	--	wCurrCode VARCHAR(3),
	--	wAmount_Share NUMERIC(18, 4),
	--	wAmount_NonShare NUMERIC(18, 4)
	--)
	--SELECT * FROM @rtn r
	--RETURN;
	
	--------------------------------------------------------------
	DECLARE @sYearMth VARCHAR(6)
		

	--------------------------------------------------------------
	CREATE TABLE #sTable (
		[wAgentCodeIn] VARCHAR(14),
		[wYearMth] VARCHAR(6),
		[wExpirePeriod] VARCHAR(6),
		[wHKD_Point] NUMERIC(18, 4),
		[wCNY_Point] NUMERIC(18, 4),
		[wPHP_Point] NUMERIC(18, 4),
		[wAUD_AustPoint] NUMERIC(18, 4),
		[wHKD_AustPoint] NUMERIC(18, 4),
		[wCNY_AustPoint] NUMERIC(18, 4),
		[wKRW_KorPoint] NUMERIC(18, 4),
		[wCNY_KorPoint] NUMERIC(18, 4),
		[wPointType] VARCHAR(20),
		[wDrinkGrp] INT
		)

	CREATE TABLE #sRtnTable (
		wType VARCHAR(20),
		wCurrCode VARCHAR(3),
		wAmount_Share NUMERIC(18, 4),
		wAmount_NonShare NUMERIC(18, 4)
		)

	

	--------------------------------------------------------------
	-- Return result
	SELECT srt.wType ,
           srt.wCurrCode ,
           srt.wAmount_Share ,
           srt.wAmount_NonShare
	FROM #sRtnTable srt

	--------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sTable') IS NOT NULL
		DROP TABLE #sTable
END
GO
