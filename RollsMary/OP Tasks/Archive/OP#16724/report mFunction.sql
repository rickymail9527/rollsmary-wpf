
insert into mfunction values('AGENTMDCONTACTNOTERPT','MDWINLOSSRPT','RollsMary.Report.View.ReportSummaryView','EXPORT','A','RollsMary.Report.dll','45','N','N','N','N','N','N','N',NULL)
insert into mfunction values('AGENTMDCONTACTNOTERPT','MDWINLOSSRPT','RollsMary.Report.View.ReportSummaryView','REPORT','A','RollsMary.Report.dll','45','N','N','N','N','N','N','N',NULL)

insert into mParam values('AGENTMDCONTACTNOTERPT','pYearMth={0}','wYearMth','UC_DATE','',NULL,NULL,NULL,'N',N'週期','N',1)
insert into mParam values('AGENTMDCONTACTNOTERPT','pDeptRID={0}','global_txtDept','COMBOBOX','','APP','RollsMary.Report.Helpers.RptOptionLst.DeptLst',null,'N','部門','N',2)
insert into mParam values('AGENTMDCONTACTNOTERPT','pTeamRID={0}','txtTeam','UC_DEPT_MD','',NULL,NULL,null,'N',N'小組','N',3)