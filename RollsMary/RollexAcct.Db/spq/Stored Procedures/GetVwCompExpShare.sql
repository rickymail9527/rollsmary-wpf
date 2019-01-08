--GetVwCompExpShare
CREATE PROCEDURE [spq].[GetVwCompExpShare]
(
  @pShareRate AS decimal(9,3),
  @pCompNo AS int,
  @pLocationGrp  AS nvarchar(15)		
)
AS
BEGIN
	SET NOCOUNT ON
  SELECT *
   FROM vwCompExpShare AS w
    WHERE w.wShareRate >0 AND 
	     (w.wCompNo = @pCompNo OR @pCompNo = 0) AND
		 (w.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')							 
END