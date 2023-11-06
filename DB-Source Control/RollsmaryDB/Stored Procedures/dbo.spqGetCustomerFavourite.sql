SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCustomerFavourite]
(
	--exec spqGetCustomerFavourite '2012-09-01','2012-09-30','0'
	@pFromDate AS  DATETIME = '1900-01-01',
	@pToDate AS  DATETIME = '2100-12-31',
	@pGroupByMode as int  --0 是公司...1 是 部門

	
)
AS
BEGIN
	 SET NOCOUNT ON
	 print @pFromDate
     PRINT 'a'
	if (@pGroupByMode = 0)
	 begin
				 select  e.wCompNo,m.wCName,count(e.wCompNo) as countNum  
				   from  eSuggestTran e inner join mCompany as m
					 on  e.wCompNo = m.wCompNo
				  where  (wCurDateTime between @pFromDate AND @pToDate)
			   group by  e.wCompNo,m.wCName
               order by e.wCompNo, count(e.wCompNo) desc 

	 end 
	
	
	if (@pGroupByMode = 1)
	 begin
				  select  e.wLocation,m.wTitle,count(wlocation) as countNum  
				    from  eSuggestTran  e
	          inner join  mLookup as m
		              on  e.wLocation = m.wCode  
				    where  (wCurDateTime between @pFromDate AND @pToDate)
                    and   (e.wUserLineGrp = m.wUserLineGrp )
						  group by e.wLocation,m.wTitle,e.wUserLineGrp

	 end
	
END



GO
