

INSERT INTO [dbo].[mFlowSet]
           ([wFlowCd]
           ,[wSeq]
           ,[wFunctionCd]
           ,[wCheckField]
           ,[wCheckValue]
           ,[wQuery]
           ,[wDisplayModel]
           ,[wParamField]
           ,[wValueField]
           ,[wCanNew]
           ,[wParamInModel]
           ,[wParamInField]
           ,[wParamInDllName]
           ,[wQueryForNew]
           ,[wQueryForAlert]
           ,[wNextStep])
     VALUES
           ( 'EasyBetWallet'--<wFlowCd, varchar(40),>
           ,'1'--<wSeq, int,>
           ,'TELBAGENTWALLETTRANDTL'--<wFunctionCd, varchar(40),>
           ,NULL--<wCheckField, varchar(40),>
           ,NULL--<wCheckValue, varchar(20),>
           ,'SELECT bRowID = taw.RowID,wTelebetWalletRowID = taw.RowID,wAmount, wCurrCode, taw.wStatus  FROM telb.eTelebetAgentWalletTran taw
		  WHERE taw.RowID = @pTelebetWalletRowID'--<wQuery, nvarchar(1000),>
           ,'RollsMary.Base.Model.Flow.FlowEasyBetWalletModel'--<wDisplayModel, varchar(100),>
           ,'pTelebetWalletRowID,bCompNo,bCageCodeIn'--<wParamField, varchar(200),>
           ,'pTelebetWalletRowID,bCompNo,bCageCodeIn'--<wValueField, varchar(200),>
           ,'N'--<wCanNew, char(1),>
           ,'RollsMary.TeleBet.Model.EasyBetWalletModel'--<wParamInModel, varchar(100),>
           ,'pTelebetWalletRowID=wTelebetWalletRowID'--<wParamInField, varchar(500),>
           ,'RollsMary.TeleBet.dll'--<wParamInDllName, varchar(50),>
           ,NULL--<wQueryForNew, nvarchar(4000),>
           ,NULL--<wQueryForAlert, nvarchar(1000),>
           ,2--<wNextStep, int,>
		 )
GO



INSERT INTO [dbo].[mFlowSet]
           ([wFlowCd]
           ,[wSeq]
           ,[wFunctionCd]
           ,[wCheckField]
           ,[wCheckValue]
           ,[wQuery]
           ,[wDisplayModel]
           ,[wParamField]
           ,[wValueField]
           ,[wCanNew]
           ,[wParamInModel]
           ,[wParamInField]
           ,[wParamInDllName]
           ,[wQueryForNew]
           ,[wQueryForAlert]
           ,[wNextStep])
     VALUES
           ( 'EasyBetWallet'--<wFlowCd, varchar(40),>
           ,'2'--<wSeq, int,>
           ,'MARKERDTLV2'--<wFunctionCd, varchar(40),>
           ,NULL--<wCheckField, varchar(40),>
           ,NULL--<wCheckValue, varchar(20),>
           ,N'SELECT bFunctionCd = ''MARKERDTLV2'',
	bRowID = eit.RowID,
	eit.wRefNo,
	eit.wCurrCode,
	eit.wAmount
FROM telb.eTelebetAgentWalletTran taw
INNER JOIN dbo.eIOUTran eit
	ON taw.wIOUGuid = eit.wGuid
WHERE taw.RowID = @pTelebetWalletRowID
	AND taw.wStatus IN(''O'',''C'')
	AND eit.wStatus = ''O''
	AND eit.wTranType IN (''CIO'', ''IO'', ''SO'')
	AND eit.wIOUType = ''IOU'''--<wQuery, nvarchar(1000),>
           ,'RollsMary.Base.Model.Flow.FlowMarkerModel'--<wDisplayModel, varchar(100),>
           ,'pTelebetWalletRowID'--<wParamField, varchar(200),>
           ,'pTelebetWalletRowID'--<wValueField, varchar(200),>
           ,'Y'--<wCanNew, char(1),>
           ,'RollsMary.Marker.Model.MarkerModel'--<wParamInModel, varchar(100),>
           ,'bRowID=bRowID,bFunctionCd=bFunctionCd,wAmount=wAmount,wCurrCode=wCurrCode,bAgentCodeIn=bAgentCodeIn,wTelebetWalletRowID=wTelebetWalletRowID,wSessionID=wSessionID,wSessionIDStr=wSessionIDStr,wHoldAmt=wHoldAmt,wRollSource=wRollSource,wMaxIOUHoldAmt=wMaxIOUHoldAmt'--<wParamInField, varchar(500),>
           ,'RollsMary.Marker.dll'--<wParamInDllName, varchar(50),>
           ,'SELECT TOP 1 wFunctionCd = ''MARKERDTLV2'',
	bAgentCodeIn = taw.wAgentCodeIn,
	taw.wCurrCode,
	taw.wAmount,
	taw.RowID,
	taw.wAmount  AS wHoldAmt
FROM telb.eTelebetAgentWalletTran taw
WHERE taw.RowID = @pTelebetWalletRowID'--<wQueryForNew, nvarchar(4000),>
           ,NULL--<wQueryForAlert, nvarchar(1000),>
           ,3--<wNextStep, int,>
		 )
GO


INSERT INTO [dbo].[mFlowSet]
           ([wFlowCd]
           ,[wSeq]
           ,[wFunctionCd]
           ,[wCheckField]
           ,[wCheckValue]
           ,[wQuery]
           ,[wDisplayModel]
           ,[wParamField]
           ,[wValueField]
           ,[wCanNew]
           ,[wParamInModel]
           ,[wParamInField]
           ,[wParamInDllName]
           ,[wQueryForNew]
           ,[wQueryForAlert]
           ,[wNextStep])
     VALUES
           ( 'EasyBetWallet'--<wFlowCd, varchar(40),>
           ,'3'--<wSeq, int,>
           ,'FINANCIAL_CENTRE'--<wFunctionCd, varchar(40),>
           ,NULL--<wCheckField, varchar(40),>
           ,NULL--<wCheckValue, varchar(20),>
           ,'SELECT bFunctionCd = ''FINANCIAL_CENTRE'',
	bRowID = ect.RowID,
	ma.wAgentCode_Display,
	ect.wCurrCode,
	ect.wCashChip,
	ect.wTranType
FROM telb.eTelebetAgentWalletTran taw
LEFT JOIN dbo.eChipTran ect
	ON ect.wGuid = taw.wChipGuid
LEFT JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = ect.wAgentCodeIn
WHERE taw.RowID = @pTelebetWalletRowID
	AND taw.wStatus = ''O''
	AND taw.wChipGuid <> ''''
	AND ect.wIsInternal = ''N'''--<wQuery, nvarchar(1000),>
           ,'RollsMary.Base.Model.Flow.FlowFinancialCentreModel'--<wDisplayModel, varchar(100),>
           ,'pTelebetWalletRowID'--<wParamField, varchar(200),>
           ,'pTelebetWalletRowID'--<wValueField, varchar(200),>
           ,'Y'--<wCanNew, char(1),>
           ,'RollsMary.Base.Model.FinancialCentreModel'--<wParamInModel, varchar(100),>
           ,'pTelebetWalletRowID=pTelebetWalletRowID,bRowID=bRowID,bFunctionCd=bFunctionCd,wAmount=wAmount,wCurrCode=wCurrCode,bAgentCodeIn=bAgentCodeIn,wSessionID=wSessionID,wSessionIDStr=wSessionIDStr,wFinancialServiceType=wFinancialServiceType,wPropsChipAgentCodeIn=wPropsChipAgentCodeIn,wRemark=wRemark'--<wParamInField, varchar(500),>
           ,'RollsMary.Base.dll'--<wParamInDllName, varchar(50),>
           ,N'SELECT TOP 1 wFunctionCd = ''FINANCIAL_CENTRE'',
	bAgentCodeIn = (CASE WHEN (taw.wIOUGuid = '') THEN taw.wAgentCodeIn ELSE @sAgentCodeIn END),
	 @sAgentCodeIn  AS wPropsChipAgentCodeIn,
	taw.wAmount ,
	taw.wCurrCode,
	taw.wCompNo,
	taw.RowID AS wTelebetTranDtlRowID,
	(CASE WHEN (taw.wIOUGuid = '''') THEN ''TRANSFER'' ELSE ''DEPOSIT'' END) AS wFinancialServiceType,
	taw.RowID + N''好易投存入'' AS wRemark
FROM telb.eTelebetAgentWalletTran taw
WHERE taw.RowID = @pTelebetWalletRowID'--<wQueryForNew, nvarchar(4000),>
           ,NULL--<wQueryForAlert, nvarchar(1000),>
           ,999--<wNextStep, int,>
		 )
GO


