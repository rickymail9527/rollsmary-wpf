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

GO

CREATE PROCEDURE [spq].[GetGlDept]
(
 @pDeptCode AS varchar(25)
)
AS
BEGIN
	SET NOCOUNT ON
	SELECT *
	 FROM GlDept AS w
	  WHERE w.wDeptCode = @pDeptCode  AND 
	        @pDeptCode = ''
END

GO

CREATE PROCEDURE [spq].[GetVwVouDtl]
(
  @_accCode AS varchar(25),
  @pCompNo AS int,
  @pDeptCode  AS varchar(25),	
  @pYearMth AS nvarchar(6),
  @pLocationGrp AS nvarchar(15),
  @_vouId AS int
  	
)
AS
BEGIN
	SET NOCOUNT ON
  SELECT *
   FROM vwVouDtl AS w
    WHERE(@_accCode = '' OR w.wAcctCode = @_accCode) AND 
	     (w.wCompNo = @pCompNo OR @pCompNo = -1) AND
		 (w.wDeptCode = @pDeptCode OR @pDeptCode = 'Empty')AND
		 (w.wVouId = @_vouId OR @_vouId=-1)AND
		 (w.wVouYearMth	= @pYearMth OR @pYearMth = '')AND
		 ( w.wLocationGrp = @pLocationGrp OR @pLocationGrp = '') 					 
END
