SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[LIMO_GetCustomerProfile_Tel]
    @pXML XML
AS
    BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
        SET NOCOUNT ON;

		--DBML
		DECLARE @result AS TABLE(
			wAgentCodeIn varchar(14),
			wDialCode varchar(5),
			wTel varchar(20),
			wSMSGrp VARCHAR(50),
			wSeq int
		)
		--SELECT * FROM @result; RETURN;

		DECLARE @sDocHandle INT

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

		SELECT
	        *
	    INTO
	    	#sDataSet_AgentList
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wAgentCodeIn VARCHAR(14)
	    )

		SELECT
		eust.wAgentCodeIn
		,eust.wDialCode
		,eust.wTel
		,eust.wSMSGrp
		,eust.wSeq
		FROM dbo.eUsrSMSTel eust 
		INNER JOIN #sDataSet_AgentList al
		ON al.wAgentCodeIn = eust.wAgentCodeIn
		WHERE eust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL', 'SMS_GRP_EXPENSE')
		AND eust.wStatus <> 'T'

		EXEC sp_xml_removedocument @sDocHandle

		IF object_id('tempdb..#sDataSet_AgentList') IS NOT NULL
			DROP TABLE #sDataSet_AgentList

    END;
GO
