SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetReportOperateCompOptLst_REPORT]
/*
版面:	報表-->營運公司上/下數報表
Remark:  用於獲取公司列表
*/
AS
BEGIN
	SET NOCOUNT ON;
	SELECT 'OPERATECOMP' AS wType, CAST(mc.RowID AS varchar(14)) AS wCode, 
			ROW_NUMBER() OVER(ORDER BY RowID) AS wSeqNo, mc.wCName AS wTitle, 
			'CHN_T' AS wLang 
	FROM mOperateComp mc 
	WHERE wStatus='O'
END
GO
