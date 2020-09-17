SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPersonProfileByRid]
	@pPersonProfileRID	BIGINT=0
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sPersonProfileRID BIGINT = @pPersonProfileRID;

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
	    pp.RowID = @sPersonProfileRID
        AND pp.RecStatus = 'A'

END


GO
