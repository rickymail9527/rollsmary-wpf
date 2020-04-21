SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetCRMContact]
	/*
		Remark: OP#17630 加新dataset:dating_dataset 20180330 branch: UAT_MDV2
		EXEC [apiGet].[SUNCRM_GetCRMContact] '1000010180'
	*/
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
        SET NOCOUNT ON;
	
		IF @@TRANCOUNT = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

		DECLARE @sResutl AS TABLE(
		     RowID    BIGINT,--2018-04-02 17:47 OP#17630  dating_dataset 加RowID 
			wType	VARCHAR(1),
			wTitle	nvarchar(200) ,
			wRefNo	varchar(30) ,
			wLocation	nvarchar(100) ,
			wCode	varchar(30) ,
			wDeptCName	nvarchar(50) ,
			wCategoryCd	varchar(100) ,
			wDateFrom	datetime2 ,
			wDateTo	datetime2 ,
			wContactStatus	varchar(20) ,
			wCategoryName	nvarchar(50),
			wRegionName		NVARCHAR(50),
			wUpdDt		  datetime2,
			wUpdByCName    nvarchar(30)
		)

		--SELECT * FROM @sResutl; RETURN;
	

		DECLARE @sCodeLst VARCHAR(30)

		SELECT TOP 1 @sCodeLst =  (SELECT t.wCode + ',' FROM (SELECT DISTINCT l.wCode FROM CRM.dbo.mLookUp l 
				WHERE  l.wType = lu.wType AND l.wLangCd = lu.wLangCd ) AS t FOR XML PATH(''))
		FROM CRM.dbo.mLookUp as lu 
		WHERE  lu.wType='CONTACT_CATEGORY' and wlangcd ='zh-tw'

		
		INSERT INTO @sResutl
		        ( wType ,
				  wCategoryCd,		         
		          wCategoryName
		        )
		SELECT 'O', lu.wCode,lu.wTitle AS wCategoryName 
		FROM crm.dbo.mLookUp AS lu 
		WHERE lu.wType='CONTACT_CATEGORY' and lu.wLangCd ='zh-tw'
		                                         		
		INSERT INTO @sResutl
				( 
				    RowID,
					wType,
					wTitle ,
					wRefNo ,
					wLocation ,
					wCode ,
					wDeptCName ,
					wCategoryCd ,
					wDateFrom ,
					wDateTo ,
					wContactStatus ,
					wRegionName,
					wUpdDt,
					wUpdByCName
				)
		SELECT ct.RowID, 'D' ,ct.wContactTypeName AS wTitle, ct.wRefNo,ct.wLocation,dp.wCode,dp.wCName AS wDeptCName,
				ct.wCategoryCd,ct.wDateFrom,ct.wDateTo,ct.wContactStatus,mlu.wTitle AS wRegionName,ct.wUpdDt, mu.wCName AS wUpdByCName
		FROM CRM.dbo.eContactTran AS ct 
		LEFT JOIN CRM.dbo.eContactTranParticipant AS ctp ON ct.RowID = ctp.wContactTranRid
		LEFT JOIN  [dbo].[mLookUp] AS map ON ct.wRegion = map.wCode AND map.wType = 'CRM_REGION_MAP' 	
		LEFT JOIN [dbo].mCompany mc ON mc.wLocationGrp = map.wTitle
		LEFT JOIN dbo.mLookUp AS mlu ON mlu.wType = 'COUNTRY' AND mlu.wCode = mc.wLocation
		LEFT JOIN dbo.mLookUp  AS lu ON lu.wCode = ct.wContactStatus  AND lu.wType = 'CONTACT_TRAN_STATUS'
		LEFT JOIN dbo.mUsr AS mu ON ct.wUpdBy = mu.RowID 
		LEFT JOIN dbo.mDepartment AS dp ON ct.wDeptCd = dp.wCode  AND mu.wLineGrp = dp.wUserLineGrp 
		WHERE ct.wStatus = 'A'
			AND (ISNULL(@pAgentCodeIn,'') = '' OR ctp.wAgentCodeIn = @pAgentCodeIn)
		GROUP BY ct.RowID,ct.wContactTypeName  , ct.wRefNo,ct.wLocation,dp.wCode,dp.wCName ,
				ct.wCategoryCd,ct.wDateFrom,ct.wDateTo,ct.wContactStatus,mlu.wTitle,ct.wUpdDt,mu.wCName
		
		SELECT RowID, wType, wTitle, wRefNo, wLocation, wCode, wDeptCName, wCategoryCd, wDateFrom, wDateTo, wContactStatus, wCategoryName,wRegionName, wUpdDt, wUpdByCName
	    FROM @sResutl;


       
    END;
GO
