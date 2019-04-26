if not exists(select * from mLookUp ml where ml.wCode = 'AU_WALLET' and ml.wTitle = N'錢包消費')
BEGIN
Insert into mLookUp(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUserLinegrp,wCanEdit,wCanSelect) values('AG_AUTH_ACCESS','AU_WALLET',19,N'錢包消費','','Y',1,'','N','Y')
END