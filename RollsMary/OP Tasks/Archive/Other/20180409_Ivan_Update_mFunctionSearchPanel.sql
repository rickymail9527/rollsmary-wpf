
IF not exists(Select * from [dbo].[mFunctionSearchPanel] where wFunctionCd = 'UCMDAGENTLISTV2' and wFieldName ='UC_AGENT' )
Begin
INSERT INTO [dbo].[mFunctionSearchPanel]
           ([wFunctionCd]
           ,[wFieldName]
           ,[wFieldText]
           ,[wSeq]
           ,[wType]
           ,[wDefaultValue]
           ,[wVisDefault]
           ,[wCanHidden]
           ,[wHasCondition]
           ,[wCondition]
           ,[wListOpt]
           ,[wStatus])
     VALUES
           (
		   'UCMDAGENTLISTV2',
		   'UC_AGENT',
		   'wAgentCode',
		   1,
		   'UC_AGENT',
		   '',
		   'Y',
		   'N',
		   'N',
		   '',
		   '',
		   'A'
		  )
END
          



