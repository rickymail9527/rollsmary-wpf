IF (SELECT COUNT(1) FROM dbo.mParam mP
WHERE mP.wFunctionCd= 'RMARKERRPT'
AND mP.wInternalRemark = N'連不活躍戶口'
AND mP.wParamType = 'CHECKBOX') = 0 
BEGIN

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
(   'RMARKERRPT',  -- wFunctionCd - varchar(40)
    'pIncludeInactiveAccount={0}',  -- wParamName - varchar(200)
    'txtIncludeInactiveAccount',  -- wLabelName - varchar(50)
    'CHECKBOX',  -- wParamType - varchar(10)
   '', -- wDesc - nvarchar(50)
    NULL,  -- wSourceType - varchar(10)
   NULL,  -- wSource - varchar(100)
    NULL,  -- wInputValidation - varchar(300)
    'N',  -- wIsNull - char(1)
    N'連不活躍戶口', -- wInternalRemark - nvarchar(30)
    'N',  -- wHasAllOption - char(1)
    2    -- wSort - int
    )
END