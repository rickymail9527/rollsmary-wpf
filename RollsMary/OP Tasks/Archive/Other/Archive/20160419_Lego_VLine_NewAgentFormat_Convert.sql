/*
update m set m.wAgentCode_New=m.wAgentCode
--Select * 
from zImportVLineAcct m


*/

 --truncate table zImportVLineAcct
 select wLineGrp , wAgentCode, wAgentNo, wAgentCode_Old, wGroupNo, wShareGrp,wAgentCode_Src , wAgentCode_Display, wAgentLevel, *
	from mAgent where wLineGrp ='V' and wUpdDt >='2016-04-15'

 select wLineGrp , wAgentCode, wAgentNo, wAgentCode_Old, wGroupNo, wShareGrp,wAgentCode_Src , wAgentCode_Display, wAgentLevel, *
	from mAgent where wLineGrp ='V' and wAgentLevel=1

 select wLineGrp , wAgentCode, wAgentNo, wAgentCode_Old, wGroupNo, wShareGrp,wAgentCode_Src , wAgentCode_Display, wAgentLevel, *
	from mAgent where wLineGrp ='V' and wAgentLevel=2
 select wLineGrp , wAgentCode, wAgentNo, wAgentCode_Old, wGroupNo, wShareGrp,wAgentCode_Src , wAgentCode_Display, wAgentLevel, *
	from mAgent where wLineGrp ='V' and wAgentLevel>=3
	
	wAgentCode_Old=wAgentCode
	wAgentCode= wAgentCode_New
	wAgentCode_Display =wAgentCode_New
	 wAgentNo =wAgentCode_New
	  wShareGrp =wAgentCode_New


-- Checking
/*
update m set m.wAgentCode =replace(wAgentCode, ' ', '')
-- Select 'checking has space:' as wCheck, *
from zImportVLineAcct m
  where wAgentCode like '% %'

---- Duplicate Code:
select 'Duplicate Code:' as wCheck, 
	wAgentCode 
from zImportVLineAcct 
group by wAgentCode having count(*)>1

--	Code Not found in Agent Master
select 'Code Not found in Agent Master:', n.wAgentCode, n.wAgentName
from 
	zImportVLineAcct n
left join 
	mAgent m on m.wAgentCode=n.wAgentCode and m.wLineGrp ='V'
where  m.RowID  is null

--First bit should be numeric
Select 'Missing numeric in 1St bit' as wCheck, n.wAgentcode_New
from 
	zImportVLineAcct n
where patindex('%[0-9]%', n.wAgentCode_New)=0

--Should be contains alpha...
Select 'Missing a-z alp...' as wCheck, n.wAgentcode_New
from 
	zImportVLineAcct n
where patindex('%[A-Z]%', upper(right(n.wAgentCode_New, len(n.wAgentCode_New))))=0

*/

-- Assume Finish Checking
 select wLineGrp , wAgentNo, wGroupNo, wShareGrp, wAgentCode, wAgentCode_Old, wAgentCode_Display, wAgentLevel, wSort1, wSort2, wSort3,* 
	from mAgent where wLineGrp ='V' and wUpdDt >='2016-04-16'
	wGroupNo, wAgentNo, 

