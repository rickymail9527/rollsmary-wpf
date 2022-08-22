-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
create PROCEDURE [apiGet].[LIMO_GetCustomerProfile_Tel]
    @pXML XML
AS
    BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
        SET NOCOUNT ON;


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
		WHERE eust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL')

		EXEC sp_xml_removedocument @sDocHandle

		IF object_id('tempdb..#sDataSet_AgentList') IS NOT NULL
			DROP TABLE #sDataSet_AgentList

    END;