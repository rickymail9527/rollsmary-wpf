SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE   PROCEDURE [spq].[GetCustBlackList]
(
   /*
	  exec [spq].[GetCustBlackList] N'小明',33000000010323
	*/
	@pCustCName NVARCHAR(30),
	@pCustomerRid BIGINT
)
AS
BEGIN
	SET NOCOUNT ON
	 DECLARE @sCustCName NVARCHAR(30),
	         @sIDNo VARCHAR(30),
			 @sLogCondition varchar(15);
     
	 IF @pCustomerRid IS  NULL 
		  SET @sLogCondition = '' 
	 ELSE
	   BEGIN
	      SELECT @sCustCName = wCustCName, @sIDNo = wIDNo FROM  RollsMary.dbo.mCustomer mc WHERE mc.RowID = @pCustomerRid
          IF EXISTS( SELECT 1 FROM  mCustBlackList mc WHERE (mc.wCustCName = @pCustCName OR mc.wCustEName = @pCustCName) AND mc.wStatus ='A'   AND mc.wIDNo = @sIDNo )
				SET @sLogCondition = 'IDNO_NAME' 
		  ELSE
                SET @sLogCondition = 'NAME' 
	   END 
	    
	 SELECT  mc.RowID AS CustBlackListRID , @sLogCondition AS HitCondition   FROM  mCustBlackList mc
			          	  WHERE (mc.wCustCName = @pCustCName OR mc.wCustEName = @pCustCName) AND mc.wStatus = 'A'
END
GO
