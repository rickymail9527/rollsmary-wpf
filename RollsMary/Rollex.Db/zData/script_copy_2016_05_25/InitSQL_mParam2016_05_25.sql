--2015.11.25 之前的InitSQL Copy to zData/InitSQL2015_11_25
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction_mParam_v2db_2015_11_25.sql
--信貸批額 -->信貸額況列表
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGENTSUMMARYCREDITINFORPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wSort]) 
		VALUES ('RAGENTSUMMARYCREDITINFORPT', 'pIncludeDownLine={0}', '', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', NULL, N'單一,下線', 2)


--報表-->上下數報表 加一個wAgentCode的參數
update mParam set wParamName='pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}&pAgentCode={3}' where wFunctionCd='RCUSTWINLOSSRPT' and wParamType='UC_AGENT'

--報表-->營運借貸報表-->借貸現況表 加一個wAgentCode的參數
update mParam set wIsNull='N' where wFunctionCd='RSPECIALMARKERRPT' and wParamType='UC_AGENT'

--AccTypeUpDn 會員每月升跌表  @2016-01-19 12:01:51
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RACCTYPEUPDNRPT', 'pFAgentCodeIn={0}&pTAgentCodeIn={0}', 'global_txtAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'戶口','Y')
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RACCTYPEUPDNRPT', 'pFDate={0}&pTDate={1}', '', 'UC_DATE_P', '', NULL, NULL, NULL, N'時間段','Y')
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RACCTYPEUPDNRPT', 'pStatus={0}', 'global_txtSearchType', 'LISTBOX', '', 'APP', 'RollsMary.Report.Helpers.RptOptionLst.AccTypeUpDnLst', NULL, N'搜尋類型','Y')

--報表-->上下數報表 加一個參數 pIsSummary的參數
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RCUSTWINLOSSRPT', 'pIsSummary={0}', 'txtSummaryLst', 'CHECKBOX', '', NULL, NULL , NULL, N'總表','N')

--報表-->戶口資料表-->戶口身份級別報表
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGENTLEVELINFORPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'txtUpperAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'上線','Y')
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGENTLEVELINFORPT', 'pIncludeAll={0}', 'txtIncludeTerminalAgent', 'CHECKBOX', '', NULL, NULL, NULL, N'包括已終止戶口','N')
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGENTLEVELINFORPT', 'pFDate={0}&pTDate={1}', 'wAgentCreateDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'開戶日期/至','N')

--報表-->戶口資料表-->可負數戶口報表
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGENTNAGSTORERPT', 'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}', 'txtUpperAgent', 'UC_AGENT', '', NULL, NULL, NULL, N'上線','Y')
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGENTNAGSTORERPT', 'pIncludeAll={0}', 'txtIncludeTerminalAgent', 'CHECKBOX', '', NULL, NULL, NULL, N'包括已終止戶口','N')
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark],[wIsNull]) 
		VALUES ('RAGENTNAGSTORERPT', 'pFDate={0}&pTDate={1}', 'wAgentCreateDate', 'UC_DATE_PT', '', NULL, NULL, NULL, N'開戶日期/至','N')

--報表-->上下數報表 加一個參數 pIsSummary的參數
INSERT [dbo].[mParam] ([wFunctionCd], [wParamName], [wLabelName], [wParamType], [wDesc], [wSourceType], [wSource], [wInputValidation], [wInternalRemark], [wIsNull], [wSort]) 
		VALUES ('RBPLAYCUSTWLRPT', 'pRollTranYearMth={0}', 'txtRollTranYearMth', 'TEXTBOX', N'格式如：201611', NULL, NULL, '^[\d]{6}$' , N'月結結算週期','Y',6)






