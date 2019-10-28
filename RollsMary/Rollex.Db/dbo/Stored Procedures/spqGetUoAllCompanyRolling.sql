CREATE PROCEDURE [dbo].[spqGetUoAllCompanyRolling]
(
	@pMonth varchar(6)
)
AS
BEGIN
	 SET NOCOUNT ON
  
     select e.wCompNo,(case when m.wCName is null then N'總計' else m.wCName end) as CompName,e.rolling 
       from 
		   (select '0' as wCompNo,sum(wRolling) as rolling
			  from eRollTran   
			 where dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') =  @pMonth
			 AND ISNULL(wShowType,'') in ('','BX')
			 union
			select wCompNo,sum(wRolling) as rolling 
			  from eRollTran    
			 where dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') =  @pMonth
			 AND ISNULL(wShowType,'') in ('','BX')
		  group by wCompNo) e
		 left join mCompany m
				on e.wCompNo = m.wCompNo
	 where e.wCompNo = 10 or e.wCompNo = 16 or e.wCompNo = 40 or e.wCompNo = 50  or e.wCompNo = 0 
	
END