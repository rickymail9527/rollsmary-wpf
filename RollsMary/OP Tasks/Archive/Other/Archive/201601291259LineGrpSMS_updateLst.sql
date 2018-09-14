Table: 
eChipTran
eCapitalTran
zRecalAgentBalLog
mAgentBal > add wLineGrp nvarchar(10)> 

Update 
[treCapitalTranUpdate] ON [dbo].[eCapitalTran]
[treCapitalTranInsert] ON [dbo].[eCapitalTran]
[treChipTranInsert] ON [dbo].[eChipTran]
[spq].[GetSMSChip]
[dbo].[spqGetSMSChip]

Add
[util].[RecalAgentBalWithLineGrp]
[util].[RecalAgentBalWithLineGrp_Agent]
and run
EXEC [util].[RecalAgentBalWithLineGrp] 'Y'

sql > UpdateCompLineGrpName