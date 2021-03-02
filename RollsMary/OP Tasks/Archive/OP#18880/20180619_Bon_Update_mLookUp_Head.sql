Select * 
--Update mlu Set wActive = 'T', wUpdDt=SYSDATETIME()  
FROM dbo.mLookUp mlu WHERE mlu.wType = 'AG_ID_DEVELOP' and wCode='HEAD';