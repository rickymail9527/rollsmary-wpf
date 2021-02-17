--Insert All Role to mRoleFunction

INSERT INTO [dbo].[mRoleFunction]([wRoleRid],[wCompNo],[wCageCodeIn] ,[wRoleCd],[wFunctionCd],[wActionType],[wStatus],[wCrtBy],[wCrtDt],[wUpdBy],[wUpdDt])
  SELECT 1000000001,10,'1000000001','Administrator',f.wFunctionCd,f.wActionType,'A',NULL,GETDATE(),null,null FROM mFunction AS f
  LEFT OUTER JOIN(SELECT * FROM mRoleFunction WHERE wCompNo = 10 AND wCageCodeIn = '1000000001' AND wRoleCd = 'Administrator') as r ON f.wFunctionCd = r.wFunctionCd AND f.wActionType = r.wActionType
  WHERE r.wRoleCd IS NULL ;-- AND f.wActionType <> 'MENU';
  

