--SELECT * FROM dbo.mFunction AS mf WHERE mf.wFunctionCd = 'MDAGENTINFOENQUIRYHISTORYRPT'
--SELECT * FROM dbo.mFunction AS mf WHERE mf.wFunctionCd = 'MDCOMMFOLLOWRPT'
--SELECT * FROM dbo.mFunction AS mf WHERE mf.wFunctionCd = 'RMDKPIRPT'
--SELECT * FROM dbo.mFunction AS mf WHERE mf.wFunctionCd = 'RMDMANAGEKPIRPT'
--SELECT * FROM dbo.mFunction AS mf WHERE mf.wFunctionCd = 'AGENTMDCONTACTNOTERPT'

UPDATE dbo.mFunction SET wChkStaffCard = 'Y' WHERE wFunctionCd = 'MDAGENTINFOENQUIRYHISTORYRPT' AND wActionType = 'EXPORT'
UPDATE dbo.mFunction SET wChkStaffCard = 'Y' WHERE wFunctionCd = 'MDCOMMFOLLOWRPT' AND wActionType = 'EXPORT'
UPDATE dbo.mFunction SET wChkStaffCard = 'Y' WHERE wFunctionCd = 'RMDKPIRPT' AND wActionType = 'EXPORT'
UPDATE dbo.mFunction SET wChkStaffCard = 'Y' WHERE wFunctionCd = 'RMDMANAGEKPIRPT' AND wActionType = 'EXPORT'
UPDATE dbo.mFunction SET wChkStaffCard = 'Y' WHERE wFunctionCd = 'AGENTMDCONTACTNOTERPT' AND wActionType = 'EXPORT'



