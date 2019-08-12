if not exists(select * from mLookUp ml where ml.wCode = 'AU_CHECK_POINT' and ml.wTitle = N'查詢積分')
BEGIN
Insert into mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUserLinegrp,wCanEdit,wCanSelect) values('AG_AUTH_ACCESS','AU_CHECK_POINT',20,N'查詢積分','','Y',1,'','N','Y')
END