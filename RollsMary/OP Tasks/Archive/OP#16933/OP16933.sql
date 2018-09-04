INSERT INTO mParam
VALUES
( 'RMDWINLOSSRPTV2', 
'pLocation={0}&pLocationName={1}&pLocationGrp={2}&pCompanies={3}&pCageCodeIn={9}', 
'global_txtComp', 'UC_DISTIC', N'', NULL, NULL, NULL, 'N', N'地區', 'N', 1 )


INSERT INTO dbo.mParam
        ( wFunctionCd ,
          wParamName ,
          wLabelName ,
          wParamType ,
          wDesc ,
          wSourceType ,
          wSource ,
          wInputValidation ,
          wIsNull ,
          wInternalRemark ,
          wHasAllOption ,
          wSort
        )
VALUES  ( 'RMDWINLOSSRPTV2' , -- wFunctionCd - varchar(40)
          'pIncludeDecimal={0}' , -- wParamName - varchar(200)
          'txtIncludeDecimal' , -- wLabelName - varchar(50)
          'CHECKBOX' , -- wParamType - varchar(10)
          N'' , -- wDesc - nvarchar(50)
          NULL , -- wSourceType - varchar(10)
          NULL , -- wSource - varchar(100)
          NULL , -- wInputValidation - varchar(300)
          'N' , -- wIsNull - char(1)
          N'包括小數' , -- wInternalRemark - nvarchar(30)
          'N' , -- wHasAllOption - char(1)
          1  -- wSort - int
        )