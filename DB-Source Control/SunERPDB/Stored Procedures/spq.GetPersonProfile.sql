SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPersonProfile]
	@pPersonProfileRID	BIGINT=0,
	@pCName		        NVARCHAR(50) = '',
	@pPageSize		    INT = 999,
	@pPageNum		    INT = 1
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sPersonProfileRID BIGINT = @pPersonProfileRID,
        @sCName NVARCHAR(50) = @pCName,
		@sPageSize INT = @pPageSize,
		@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		RowID			    BIGINT, 
		CName		        NVARCHAR(50), 
		NickName		    NVARCHAR(50), 
		Sex		            CHAR(1), 
		BloodType		    VARCHAR(5), 
		Marriage	        NVARCHAR(100), 
		Mainhand		    VARCHAR(5), 
		PreferenceContact	NVARCHAR(200), 
		Height				INT, 
		Weight			    INT, 
		ShoeSize			INT, 
		ClotherSize			VARCHAR(30), 
		Measurements		NVARCHAR(200), 
		RecStatus		    CHAR(1), 
		UpdBy		        BIGINT, 
		UpdDT			    DATETIME2(7), 
		CrtBy			    BIGINT,
		CrtTimestamp        DATETIME2(7),
		RecordCount		    INT
	)
	--*/

    ;WITH tResult AS (
	SELECT pp.RowID,
	       pp.CName,
		   pp.NickName,
		   pp.Sex,
		   pp.BirthDate,
		   pp.Nationality,
		   pp.Education,
		   pp.BloodType,
		   pp.Marriage,
		   pp.Mainhand,
		   pp.PreferenceContact,
		   pp.Height,
		   pp.Weight,
		   pp.ShoeSize,
		   pp.ClotherSize,
		   pp.Measurements,
		   pp.RecStatus,
		   pp.UpdBy,
		   pp.UpdDT,
		   pp.CrtBy,
		   pp.CrtTimestamp
	FROM dbo.PersonProfile AS pp 
	WHERE 
		(@sPersonProfileRID = 0 OR pp.RowID = @sPersonProfileRID)
		AND (@sCName = '' OR pp.CName =@sCName)
        AND pp.RecStatus = 'A'
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
END


GO
