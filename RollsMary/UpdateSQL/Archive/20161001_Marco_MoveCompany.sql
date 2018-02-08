-- OP#4501
-- (96) 菲律賓中央賬房太陽城, 菲律賓太陽城中央賬房 > 馬尼拉財務, 馬尼拉太陽城財務
 Select a.wCompNo, a.wCName, a.wEName, a.wShortName from mCompany a Where a.wCompNo=96
 SELECT * FROM dbo.mCage c WHERE c.wCompNo=96
 Select a.wAgentCode, a.wCName, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, a.wAgentCode_Display, a.wSort1, a.wSort2, a.wSort3 , a.wAgentCodeIn, a.wStatus
  from mAgent a Where a.wtype ='STOREC' and a.wCompNo=96
 SELECT c.wLineGrpCompCName, c.wLineGrpCompEName, * from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (96)  and rowid ='364'
 
 /*
  Update a Set wCName=N'馬尼拉財務', wEName=N'Manlia Finance', wShortName=N'馬尼拉財務' from mCompany a Where wCompNo=96
  Update c Set wCName=N'馬尼拉財務', wEName=N'Manlia Finance' FROM dbo.mCage c WHERE c.wCompNo=96
  Update a Set wAgentCode=N'菲財務1', wCName=N'馬尼拉太陽城財務過數咭', wGroupNo=N'', wAgentNo=N'菲財1', wAgentCode_Src=N'菲財務1', wAgentCode_Old=N'菲財務1', wAgentCode_Display=N'菲財務1',
      wSort1=N'菲財務', wSort2=N'0000000001', wSort3=N''
   from mAgent a Where a.wtype ='STOREC' and a.wCompNo=96
  ----
  Update c Set wLineGrpCompCName=N'馬尼拉太陽城財務',wLineGrpCompEName=N'Suncity Manlia Finance'
   from mCompanyLineGrp c Where c.wExpireYearMth='' And c.wCompNo In (96) And wLineGrp='' and rowid ='364'
 */