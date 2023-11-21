SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[WriteSupportToolsLog_h1](
    /*
	  2019-04-25  戶口管理---編寫轉戶口number(CHANGE_AGENTNO)更新記錄插入到日誌表中
	*/
	@pSupportType VARCHAR(50),--CHANGE_AGENTLINE (戶口轉線 ) / CHANGE_TELBCUSTOMER_LINE (電投轉線) /DISABLE_AGENT (停用戶口)/CHANGE_AGENTNO (轉戶口number)									
	@pRecTable VARCHAR(50),--mAgent/mCustomer
	@pUpdBy BIGINT, --經手人
	@pDataXmlNew	xml, --SupportDesc
	@pDataXmlOrg	xml, --SupportDesc
	@pDataDtlXmlNew	xml,--SupportDetails, 有更新多個Record時才需要
	@pDataDtlXmlOrg	xml,--SupportDetails, 有更新多個Record時才需要
	@pErrCode1		int = 0 OUTPUT,  --避免Log出錯時外面運行不了，所有SupportToolsLog的Error 不返回
	@pErrMsg1		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	/*
	2019-04-25  插入轉戶口numbe更新記錄到日誌表中
	*/
    --定義SupportTools table
	DECLARE  @sRowID bigint, @sCompNo int, @sCageCodeIn VARCHAR(10) ,
	         @sCrtTimestamp datetime,@sRecYear varchar(4),@sRecMonth VARCHAR(2),
			 @sAgentCodeIn NVARCHAR(14),@sSupportType	NVARCHAR(50),@sRecRid VARCHAR(500),@sRecTable VARCHAR(50),
	         @sSupportDesc NVARCHAR(500),@sSupportDetails NVARCHAR(max),@sUpdBy bigint,@sUpdDT datetime
			 

    --實現CHANGE_AGENTNO (轉戶口number)功能
	IF @pSupportType='CHANGE_AGENTNO'
	BEGIN
	             
				DECLARE @sAgentCode_old NVARCHAR(500),--原戶口number
						@sAgentCode_new  NVARCHAR(50),--新戶口number
						--@sAgentCode_display NVARCHAR(50),
						@sIndex     int =1            ---當只需要有一行記錄更新到SupportTools時

 
			   SELECT @sCompNo = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCompNo''])[1]' , 'INT');
			   SELECT @sCageCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wCageCodeIn''])[1]' , 'VARCHAR(14)');
			   SELECT @sCrtTimestamp=GETDATE();
			   SELECT @sRecYear=Datename(year,GetDate());
			   SELECT @sRecMonth= RIGHT('00'+CAST(MONTH(GETDATE()) AS VARCHAR(2)),2);
			   SELECT @sAgentCodeIn = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCodeIn''])[1]' , 'VARCHAR(14)');
			  
			   /*2019-04-26 修改戶口號碼@sAgentCode_display改為@sAgentCode_old*/

			   ----戶口號碼更新前
			   --SELECT @sAgentCode_display = @pDataXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCode_Display''])[1]' , 'NVARCHAR(50)');
			   --修改前的戶口number
			   SELECT @sAgentCode_old=@pDataXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCode''])[1]' , 'NVARCHAR(14)');
			   --修改后的戶口number
			   SELECT @sAgentCode_new = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''wAgentCode''])[1]' , 'NVARCHAR(14)');
			   SELECT @sSupportType='CHANGE_AGENTNO';
			   SELECT @sRecRid = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'BIGINT');
			   SELECT @sRecTable=@pRecTable;
			   SELECT @sSupportDesc =N'戶口號碼:'+isnull(@sAgentCode_old,'')+N',戶口Number:'+isnull(@sAgentCode_old,'')+N'=> '+isnull(@sAgentCode_new,'');
			   SELECT @sSupportDetails='';
	           SELECT @sUpdBy =@pUpdBy;
			   SELECT @sUpdDT = GETDATE();
	   
	END

	--獲取SupportToolsLog表的中rowid
	DECLARE @sLogRowID   BIGINT;
		EXEC spa.GetRowId @sCompNo, 'SupportToolsLog', @sLogRowID OUTPUT

	INSERT INTO SUNERP_Log.[dbo].[SupportToolsLog](
			RowID ,
			CompNo ,
			CageCodeIn ,
			CrtTimestamp ,
			RecYear     ,
			RecMonth     ,
			AgentCodeIn,
			SupportType,
			RecRid    ,
			RecTable    ,
			SupportDesc ,
			SupportDetails ,
			UpdBy ,
			UpdDT   )
			VALUES(
			@sLogRowID , 
			ISNULL(@sCompNo,-1) , 
			ISNULL(@sCageCodeIn,''), 
			@sCrtTimestamp ,
			@sRecYear,
			@sRecMonth ,
			@sAgentCodeIn,
			@sSupportType,
			@sRecRid ,
			@sRecTable,
			@sSupportDesc ,
			@sSupportDetails ,
			@sUpdBy,
	        @sUpdDT )
END
GO
