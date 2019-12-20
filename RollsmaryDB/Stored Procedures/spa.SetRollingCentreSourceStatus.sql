SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetRollingCentreSourceStatus] 
(
	@pJson NVARCHAR(MAX)
)
AS
BEGIN	
DECLARE @sRowID VARCHAR(14);
WITH tmptab AS(
SELECT * FROM OPENJSON(@pJson) 
  WITH (sRowID varchar(14) '$.sRowID'
	) 
)	
SELECT @sRowID = tmptab.sRowID FROM tmptab 
UPDATE d SET wStatus = 'C' FROM eRollingCentreDtl d WHERE RowID = @sRowID
END


GO
