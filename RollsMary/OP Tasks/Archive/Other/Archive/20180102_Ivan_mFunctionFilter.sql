SELECT * 
--Update mfsp set wVisDefault ='Y', wCanHidden ='N' 
FROM mFunctionSearchPanel mfsp WHERE wFunctionCD in('GetComplaintLst','GetAdviceLst') AND wFieldName = 'wYear'