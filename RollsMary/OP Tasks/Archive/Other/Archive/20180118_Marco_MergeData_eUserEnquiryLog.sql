-- Checking (Before)
	select top 10 * from RollsMary_Sync.dbo.eUserEnquiryLog_Import order by wDateTime desc
	select top 10 * from RollsMary_Sync.dbo.eUserEnquiryLog where wDateTime>'2017-12-10 23:59:59.6956000' order by wDateTime
	Select count(*) from RollsMary.dbo.eUserEnquiryLog
	SELECT count(*), min(wDateTime), max(wDatetime) from RollsMary_Sync.dbo.eUserEnquiryLog
	SELECT count(*) from RollsMary_Sync.dbo.eUserEnquiryLog_Import

-- Process
/*
	EXEC sp_rename 'eUserEnquiryLog', 'eUserEnquiryLog_Old'
	EXEC sp_rename 'eUserEnquiryLog_Import', 'eUserEnquiryLog'
	--
	Insert into RollsMary_Sync.dbo.eUserEnquiryLog WITH (TABLOCK)
		(wRecordType, wComputerName, wAgentCodeIn, wPage, wPageName, wAction, wImgType, wCompNo, wUserRID, wDateTime, wMacAddress, wActionDesc)
	Select wRecordType, wComputerName, wAgentCodeIn, wPage, wPageName, wAction, wImgType, wCompNo, wUserRID, wDateTime, wMacAddress, wActionDesc
		From RollsMary_Sync.dbo.eUserEnquiryLog_Old WITH (NOLOCK)
		Where
		wDateTime>'2017-12-10 23:59:59.6956000'
		Order by wDateTime 
*/

-- Checking (After)
	SELECT count(*), min(wDateTime), max(wDatetime) from RollsMary_Sync.dbo.eUserEnquiryLog
	SELECT count(*) from RollsMary_Sync.dbo.eUserEnquiryLog_Old