[telb].[GetRptTelebetAgentWalletTran]

INSERT INTO dbo.mFunction
        ( wFunctionCd ,
          wParentCd ,
          wNamespace ,
          wActionType ,
          wStatus ,
          wDllName ,
          wSort ,
          wChkStaffCard ,
          wChkActionCode ,
          wChkAuthStaffCard ,
          wChkAuthActionCode ,
          wChkIVR ,
          wIsKeepLog ,
          wReqAgentLock ,
          wDesc
        )
VALUES  ( 'TELEBWALLETTRAN_SCMRPT' , -- wFunctionCd - varchar(40)
          'ETELEBETRPT' , -- wParentCd - varchar(40)
          'RollsMary.Report.View.ReportSummaryView' , -- wNamespace - varchar(100)
          'EXPORT' , -- wActionType - varchar(15)
          'A' , -- wStatus - char(1)
          'RollsMary.Report.dll' , -- wDllName - varchar(30)
          1 , -- wSort - int
          'Y' , -- wChkStaffCard - char(1)
          'N' , -- wChkActionCode - char(1)
          'N' , -- wChkAuthStaffCard - char(1)
          'N' , -- wChkAuthActionCode - char(1)
          'N' , -- wChkIVR - char(1)
          'Y' , -- wIsKeepLog - char(1)
          'N' , -- wReqAgentLock - char(1)
          NULL  -- wDesc - nvarchar(50)
        ),
VALUES  ( 'TELEBWALLETTRAN_SCMRPT' , -- wFunctionCd - varchar(40)
          'ETELEBETRPT' , -- wParentCd - varchar(40)
          'RollsMary.Report.View.ReportSummaryView' , -- wNamespace - varchar(100)
          'REPORT' , -- wActionType - varchar(15)
          'A' , -- wStatus - char(1)
          'RollsMary.Report.dll' , -- wDllName - varchar(30)
          1 , -- wSort - int
          'N' , -- wChkStaffCard - char(1)
          'N' , -- wChkActionCode - char(1)
          'N' , -- wChkAuthStaffCard - char(1)
          'N' , -- wChkAuthActionCode - char(1)
          'N' , -- wChkIVR - char(1)
          'Y' , -- wIsKeepLog - char(1)
          'N' , -- wReqAgentLock - char(1)
          NULL  -- wDesc - nvarchar(50)
        )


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
VALUES  ( 'TELEBWALLETTRAN_SCMRPT' , -- wFunctionCd - varchar(40)
          'pAgentCodeIn={0}&pAgentCode={1}' , -- wParamName - varchar(200)
          'txtAgentCode' , -- wLabelName - varchar(50)
          'UC_AGENT' , -- wParamType - varchar(10)
          N'' , -- wDesc - nvarchar(50)
          'NULL' , -- wSourceType - varchar(10)
          'NULL' , -- wSource - varchar(100)
          'NULL' , -- wInputValidation - varchar(300)
          'Y' , -- wIsNull - char(1)
          N'' , -- wInternalRemark - nvarchar(30)
          'N' , -- wHasAllOption - char(1)
          1  -- wSort - int
        ),
		 ( 'TELEBWALLETTRAN_SCMRPT' , -- wFunctionCd - varchar(40)
          'pCurrCode={0}' , -- wParamName - varchar(200)
          'wCurrCode' , -- wLabelName - varchar(50)
          'COMBOBOX' , -- wParamType - varchar(10)
          N'' , -- wDesc - nvarchar(50)
          'APP' , -- wSourceType - varchar(10)
          'RollsMary.Report.Helpers.RptOptionLst.CurrCodeLst' , -- wSource - varchar(100)
          'NULL' , -- wInputValidation - varchar(300)
          'Y' , -- wIsNull - char(1)
          N'貨幣' , -- wInternalRemark - nvarchar(30)
          'N' , -- wHasAllOption - char(1)
          2  -- wSort - int
        ),
		 ( 'TELEBWALLETTRAN_SCMRPT' , -- wFunctionCd - varchar(40)
          'pFDate={0}&pTDate={1}' , -- wParamName - varchar(200)
          'global_txtInputDate' , -- wLabelName - varchar(50)
          'UC_DATE_PT' , -- wParamType - varchar(10)
          N'' , -- wDesc - nvarchar(50)
          'NULL' , -- wSourceType - varchar(10)
          'NULL' , -- wSource - varchar(100)
          'NULL' , -- wInputValidation - varchar(300)
          'Y' , -- wIsNull - char(1)
          N'開始日期/至' , -- wInternalRemark - nvarchar(30)
          'N' , -- wHasAllOption - char(1)
          3  -- wSort - int
        )
