CREATE TABLE [test].[zKeep_AgentLocation_Import180128_done]
(
[wAgentCode] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode_Old] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode_Display] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentName] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCountry] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wProvince] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCity] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCounty] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCountry_New] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wProvince_New] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCity_New] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCounty_New] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCountryCode_Org] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wProvinceCode_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCityCode_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCountyCode_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCountryCode_New] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wProvinceCode_New] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCityCode_New] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCountyCode_New] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
