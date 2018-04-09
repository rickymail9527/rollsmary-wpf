--Create new table mCompanyPublicIP
USE [RollsMary]
GO

/****** Object:  Table [dbo].[mCompanyPublicIP]    Script Date: 9/3/2018 17:31:13 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[mCompanyPublicIP](
	[RowID] [BIGINT] IDENTITY(1,1) NOT NULL,
	[wCompNo] [BIGINT] NOT NULL,
	[wSitePublicIP] [VARCHAR](50) NOT NULL,
	[wStatus] [CHAR](1) NOT NULL,
	[wUpdBy] [BIGINT] NOT NULL,
	[wUpdDt] [DATETIME2](7) NOT NULL,
	[wCurDateTime] [DATETIME2](7) NOT NULL,
 CONSTRAINT [PK_mCompanyPublicIP] PRIMARY KEY CLUSTERED 
(
	[RowID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_DFG]
) ON [OLTP_DFG]

GO




--New mFunction COMPANY_PUBLIC_IP
INSERT INTO dbo.mFunction
VALUES  ( 'COMPANY_PUBLIC_IP' , -- wFunctionCd - varchar(40)
          'SYSTEM' , -- wParentCd - varchar(40)
          'RollsMary.Master.View.CompanyPublicIPView' , -- wNamespace - varchar(100)
          'MENU' , -- wActionType - varchar(15)
          'A' ,'RollsMary.Master.dll' , 136 , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' ,  N''  
        )

INSERT INTO dbo.mFunction
VALUES  ( 'COMPANY_PUBLIC_IP' , -- wFunctionCd - varchar(40)
          'SYSTEM' , -- wParentCd - varchar(40)
          'RollsMary.Master.View.CompanyPublicIPView' , -- wNamespace - varchar(100)
          'EDIT' , -- wActionType - varchar(15)
          'A' ,'RollsMary.Master.dll' , 136 , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' ,  N''  
        )
		
		
INSERT INTO dbo.mFunction
VALUES  ( 'COMPANY_PUBLIC_IP' , -- wFunctionCd - varchar(40)
          'SYSTEM' , -- wParentCd - varchar(40)
          'RollsMary.Master.View.CompanyPublicIPView' , -- wNamespace - varchar(100)
          'INSERT' , -- wActionType - varchar(15)
          'A' ,'RollsMary.Master.dll' , 136 , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' ,  N''  
        )
		
INSERT INTO dbo.mFunction
VALUES  ( 'COMPANY_PUBLIC_IP' , -- wFunctionCd - varchar(40)
          'SYSTEM' , -- wParentCd - varchar(40)
          'RollsMary.Master.View.CompanyPublicIPView' , -- wNamespace - varchar(100)
          'RESET' , -- wActionType - varchar(15)
          'A' ,'RollsMary.Master.dll' , 136 , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' ,  N''  
        )

INSERT INTO dbo.mFunction
VALUES  ( 'COMPANY_PUBLIC_IP' , -- wFunctionCd - varchar(40)
          'SYSTEM' , -- wParentCd - varchar(40)
          'RollsMary.Master.View.CompanyPublicIPView' , -- wNamespace - varchar(100)
          'SEARCH' , -- wActionType - varchar(15)
          'A' ,'RollsMary.Master.dll' , 136 , 'Y' , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' ,  N''  
        )

INSERT INTO dbo.mFunction
VALUES  ( 'COMPANY_PUBLIC_IP' , -- wFunctionCd - varchar(40)
          'SYSTEM' , -- wParentCd - varchar(40)
          'RollsMary.Master.View.CompanyPublicIPView' , -- wNamespace - varchar(100)
          'UPDATE' , -- wActionType - varchar(15)
          'A' ,'RollsMary.Master.dll' , 136 , 'Y' , 'N' , 'N' , 'N' , 'N' , 'N' , 'N' ,  N''  
        )

		