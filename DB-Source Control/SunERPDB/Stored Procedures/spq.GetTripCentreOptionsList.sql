SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTripCentreOptionsList]
	/*
	
	Description:
	************
	OP# 44889
	This SP is used to integrate the options lists needed for TripCentre


	Remarks: 
	********
	related option Lists:

	預訂類型 TRIPCENTRE_BOOKINGTYPE
	旅程狀態 TRIPCENTRE_RECSTATUS
	貨品種類 SELECT * FROM crm.dbo.mItemCategory mic

	Example Execution:
	******************
	
	EXEC [spq].[GetTripCentreOptionsList]

	*/
	

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	

	


	/*
	DECLARE @sResult TABLE (
		RowID				BIGINT,
		OptionType			VARCHAR(30),
		OptionCode			VARCHAR(30),
		Title				NVARCHAR(100),
		SeqNo				INT
	)

	SELECT * from @sResult;
	RETURN;
	--*/
	
	
	CREATE TABLE #sOptionsList (
		RowID				BIGINT, 
		OptionType			VARCHAR(30),
		OptionCode			VARCHAR(30),
		Title				NVARCHAR(100),
		SeqNo				INT
	)
	
	
	-- 1.  INSERT lists from SUNERP.dbo.mLookUp

	INSERT INTO #sOptionsList
	(
	    RowID,
	    OptionType,
	    OptionCode,
	    Title,
	    SeqNo
	)
	SELECT
	lui.RowID,

	lui.RecType AS OptionType,
    lui.RecCode AS OptionCode,
    lui.Title,
	lui.SeqNo
	FROM dbo.LookUpItem AS lui
	WHERE 
	lui.RecType IN ('TRIPCENTRE_BOOKINGTYPE','TRIPCENTRE_RECSTATUS')
	AND
    lui.RecStatus = 'A'

	
	INSERT INTO #sOptionsList
	(
	    RowID,
	    OptionType,
	    OptionCode,
	    Title,
	    SeqNo
	)
	SELECT
	mic.RowID,
	'CRM_ITEMCATEGORY' AS OptionType,
	CAST(mic.RowID AS VARCHAR(30)) AS OptionCode,
	mic.wCName AS Title,
	ROW_NUMBER() OVER (ORDER BY mic.RowID) AS SeqNo
	FROM CRM.dbo.mItemCategory AS mic
	WHERE mic.wStatus = 'A'



	SELECT
	sol.RowID,
    sol.OptionType,
    sol.OptionCode,
    sol.Title,
    sol.SeqNo
	FROM #sOptionsList AS sol
	ORDER BY 
	OptionType, SeqNo, RowID

	IF OBJECT_ID('tempdb..#sOptionsList') IS NOT NULL 
	DROP TABLE #sOptionsList
END
GO
