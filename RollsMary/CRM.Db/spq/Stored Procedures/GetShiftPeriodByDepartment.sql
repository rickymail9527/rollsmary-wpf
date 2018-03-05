CREATE PROCEDURE [spq].[GetShiftPeriodByDepartment]   
@pwDepartment VARCHAR(30)
AS  
BEGIN  
SELECT 
ms.RowID,
ms.wDepartmentCd,
ms.wName
  FROM [dbo].[mShift] ms  
  where ms.wDepartmentCd=@pwDepartment
END