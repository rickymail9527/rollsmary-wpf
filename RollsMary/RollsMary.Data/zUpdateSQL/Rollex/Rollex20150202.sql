/**/
CREATE PROCEDURE [dbo].[spqGetRptVwIOUTranByCageByFilter]
(
	 @pLineGrp AS nvarchar(10),
	 @pStatus AS nvarchar(2),
	 @pFDate  AS datetime,
	 @pTDate  AS datetime,
	 @pCompNo AS int,
	 @pRefNo  AS nvarchar(15),
	 @pAllLevelAgentCodeIn  AS nvarchar(18),
	 @pIOUType  AS nvarchar( 10)
)
AS
BEGIN
	SET NOCOUNT ON;
  SELECT *
   FROM vwIOUTran AS vw
    WHERE (@pLineGrp = ''OR vw.wLineGrp = @pLineGrp OR vw.wViewGrp='' ) AND
       (@pStatus = '' OR vw.wStatus=@pStatus )AND 
    (@pFDate = NULL OR vw.wCurDateTime >= @pFDate) AND 
    (@pTDate = Null OR vw.wCurDateTime <= @pTDate) AND 
    (@pCompNo = 0 OR vw.wCompNo = @pCompNo) AND 
    (@pRefNo = '' OR vw.wRefNo = @pRefNo) AND 
    (@pStatus != 0 OR vw.wPendingAmount > 0 )AND 
    (@pIOUType = '' OR  vw.wIOUType = @pIOUType) AND
     vw.wTranType LIKE '%'+'' AND
     (@pAllLevelAgentCodeIn = '' OR vw.wAllLevelAgentCodeIn LIKE '%'+ @pAllLevelAgentCodeIn +'%' )
                                  
         
END

GO

CREATE PROCEDURE [dbo].[spqGetRptGetCurrCode]
(
	@pLocation   nvarchar(15),
	@pCurrCode   nvarchar(5) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;	
	SELECT TOP 1 @pCurrCode = wCurrCode  
	    FROM [dbo].[vwCountry] 
		   WHERE wLocation = @pLocation 		     
END

GO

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

CREATE  PROCEDURE [spq].[GetGlDept]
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

CREATE PROCEDURE [dbo].[spqGetRptFnAgentCName]
(
	@pAgentCodeIn	nvarchar(20),
	@pAgentCName   nvarchar(50) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;	
	SELECT TOP 1 @pAgentCName = (wAgentCode_Display + ''+ wCName)  FROM [dbo].[mAgent] WHERE wAgentCodeIn = @pAgentCodeIn;

END

GO

CREATE PROCEDURE [dbo].[spqGetVwCustWinLossTranByComp]
(
  @pCompNo               AS bigint,
  @pLocation             AS nvarchar(15),
  @pLineGrp              AS nvarchar(10),
  @placeExcludeLineGrp   AS nvarchar(25),
  @pLocationGrp          AS nvarchar(15)
  
)
AS
BEGIN		
		IF @pCompNo = 0
		BEGIN
			SELECT * 
			      FROM vwCustWinLossTranDisplay AS q
			        WHERE ((@pLineGrp = '' OR q.wLineGrp = @pLineGrp OR q.wViewGrp = @pLineGrp ) OR 
					      (q.wRollTranNo IS NULL OR q.wRollTranNo = '')) AND
						  (@placeExcludeLineGrp NOT LIKE '%'+ q.wLineGrp +'%') AND
						  (@pLocation = '' OR q.wCompLocation = @pLocation) AND
						  (@pLocationGrp = '' OR q.wCompLocationGrp = @pLocationGrp)
		END
		ELSE
		BEGIN
			SELECT * 
			      FROM vwCustWinLossTranDisplay AS q
			        WHERE q.wCompNo = @pCompNo AND 
						 ((@pLineGrp = '' OR q.wLineGrp = @pLineGrp OR q.wViewGrp = @pLineGrp ) OR 
						 (q.wRollTranNo IS NULL OR q.wRollTranNo = '')) AND
						 (@placeExcludeLineGrp NOT LIKE '%'+ q.wLineGrp +'%') AND
						 (@pLocation = '' OR q.wCompLocation = @pLocation) AND
						 (@pLocationGrp = '' OR q.wCompLocationGrp = @pLocationGrp)
		END
END
 
GO

CREATE PROCEDURE [dbo].[spqGetPlaceExcludeLineGrp]
(
  @pCompNo AS bigint,
  @pLineGrp  AS nvarchar(10),
  @pYearMth  AS nvarchar(10),	
  @placeExcludeLineGrp AS nvarchar(25) OUTPUT
   
)
AS
BEGIN	
		IF @pYearMth = ''
		BEGIN
		 SELECT TOP 1 @placeExcludeLineGrp = wPlaceExcludeLineGrp 
            FROM  mCompanyLineGrp WHERE wLineGrp = @pLineGrp AND wExpireYearMth = '' AND wCompNo = @pCompNo
		END
		ELSE
		BEGIN
		  SELECT TOP 1 @placeExcludeLineGrp = wPlaceExcludeLineGrp 
             FROM  mCompanyLineGrp WHERE  wLineGrp = @pLineGrp AND 
							              (wEffectYearMth <= @pYearMth AND 
								          (wExpireYearMth = '' OR wExpireYearMth >= @pYearMth)) AND
                                           wCompNo = @pCompNo
		END
END
 