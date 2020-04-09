
IF (SELECT COUNT(1) FROM dbo.mParam WHERE wFunctionCd='POKERAGENTROLLANDWINLOSSRPT' AND wParamType='UC_COMP_D')=0 BEGIN      

	INSERT INTO dbo.mParam
		(
			wFunctionCd,
			wParamName,
			wLabelName,
			wParamType,
			wDesc,
			wSourceType,
			wSource,
			wInputValidation,
			wIsNull,
			wInternalRemark,
			wHasAllOption,
			wSort
		)     
		VALUES
		(  'POKERAGENTROLLANDWINLOSSRPT',  -- wFunctionCd - varchar(40)
			'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompNo={3}&pCageCodeIn={9}',  -- wParamName - varchar(200)
			'global_txtComp',  -- wLabelName - varchar(50)
			'UC_COMP_D',  -- wParamType - varchar(10)
			 '', -- wDesc - nvarchar(50)
			NULL,  -- wSourceType - varchar(10)
			NULL,  -- wSource - varchar(100)
			NULL,  -- wInputValidation - varchar(300)
			'N',  -- wIsNull - char(1)
			N'地區和公司', -- wInternalRemark - nvarchar(30)
			'N',  -- wHasAllOption - char(1)
			2    -- wSort - int	
			)   
END

IF (SELECT COUNT(1) FROM dbo.mParam WHERE wFunctionCd='POKERAGENTROLLANDWINLOSSRPT' AND wParamType='UC_DATE_PT')=0 BEGIN      

	INSERT INTO dbo.mParam
		(
			wFunctionCd,
			wParamName,
			wLabelName,
			wParamType,
			wDesc,
			wSourceType,
			wSource,
			wInputValidation,
			wIsNull,
			wInternalRemark,
			wHasAllOption,
			wSort
		)     
		VALUES
		 ('POKERAGENTROLLANDWINLOSSRPT',  -- wFunctionCd - varchar(40)
			'pFDate={0}&pTDate={1}',  -- wParamName - varchar(200)
			'wDate',  -- wLabelName - varchar(50)
			'UC_DATE_PT',  -- wParamType - varchar(10)
			 '', -- wDesc - nvarchar(50)
			 NULL,  -- wSourceType - varchar(10)
			NULL,  -- wSource - varchar(100)
			NULL,  -- wInputValidation - varchar(300)
			'N',  -- wIsNull - char(1)
			N'日期/至', -- wInternalRemark - nvarchar(30)
			'N',  -- wHasAllOption - char(1)
			3    -- wSort - int	
			)
END

IF (SELECT COUNT(1) FROM dbo.mParam WHERE wFunctionCd='POKERAGENTROLLANDWINLOSSRPT' AND wParamType='COMBOBOX')=0 BEGIN      

	INSERT INTO dbo.mParam
		(
			wFunctionCd,
			wParamName,
			wLabelName,
			wParamType,
			wDesc,
			wSourceType,
			wSource,
			wInputValidation,
			wIsNull,
			wInternalRemark,
			wHasAllOption,
			wSort
		)     
		VALUES
( 'POKERAGENTROLLANDWINLOSSRPT',  -- wFunctionCd - varchar(40)
			'pCurrCode={0}',  -- wParamName - varchar(200)
			'wCurrCode',  -- wLabelName - varchar(50)
			'COMBOBOX',  -- wParamType - varchar(10)
			 '', -- wDesc - nvarchar(50)
			 'APP',  -- wSourceType - varchar(10)
			'RollsMary.Report.Helpers.RptOptionLst.PokerCurrCodeLst',  -- wSource - varchar(100)
			NULL,  -- wInputValidation - varchar(300)
			'N',  -- wIsNull - char(1)
			N'貨幣', -- wInternalRemark - nvarchar(30)
			'N',  -- wHasAllOption - char(1)
			4    -- wSort - int	
			)
END

	


IF (SELECT COUNT(1) FROM dbo.mParam WHERE wFunctionCd='POKERAGENTROLLANDWINLOSSRPT' AND wParamType='UC_AGENT')=0 BEGIN              
		INSERT INTO dbo.mParam
		(
			wFunctionCd,
			wParamName,
			wLabelName,
			wParamType,
			wDesc,
			wSourceType,
			wSource,
			wInputValidation,
			wIsNull,
			wInternalRemark,
			wHasAllOption,
			wSort
		)
		VALUES
		(   'POKERAGENTROLLANDWINLOSSRPT',  -- wFunctionCd - varchar(40)
			'pAgentCodeIn={0}&pAgentID={1}&pAgentCName={2}',  -- wParamName - varchar(200)
			'global_txtAgent',  -- wLabelName - varchar(50)
			'UC_AGENT',  -- wParamType - varchar(10)
			 '', -- wDesc - nvarchar(50)
			 NULL,  -- wSourceType - varchar(10)
			 NULL,  -- wSource - varchar(100)
			 NULL,  -- wInputValidation - varchar(300)
			 'Y',  -- wIsNull - char(1)
			 N'戶口', -- wInternalRemark - nvarchar(30)
			'N',  -- wHasAllOption - char(1)
			1    -- wSort - int
			)
    END