CREATE PROCEDURE [spq].[GetShowCategory]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	select 
RowID ,
wShowCat as wTitle
from mShowCategory
where wStatus ='A'
END