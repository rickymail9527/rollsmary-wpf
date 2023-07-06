SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentSummaryUserExcludeAction]	 (     
	  @pUsrRID BIGINT,
	  @pAgentCodeIn VARCHAR(14),
	  @pStartDatetime DATETIME2(7),--=DATEADD(MINUTE,-15,(SELECT dbo.fnUTC8Now())),
	  @pCompNo int
)
AS
BEGIN
SET NOCOUNT ON
	DECLARE @sEndDateTime DATETIME2(7)=	DATEADD(MINUTE,10,@pStartDatetime)
	SET @pStartDatetime = DATEADD(MINUTE,-1,@pStartDatetime)
	DECLARE @sAgentEnquiry TABLE (
		UsrRID BIGINT,
		AgentCodeIn VARCHAR(14),
		StartDatetime DATETIME2(7),
		CompNo int
	)

	INSERT INTO @sAgentEnquiry
	(
	    UsrRID,
	    AgentCodeIn,
	    StartDatetime,
		CompNo
	)
	VALUES
	(   @pUsrRID,            -- UsrRID - bigint
	    @pAgentCodeIn,           -- AgentCodeIn - varchar(14)
	    @pStartDatetime, -- StartDatetime - datetime2(7)
		@pCompNo
	    )						 

			DECLARE @IsExclude VARCHAR(1)='N';

			--豁免用戶名單
			IF (SELECT  COUNT(1)  FROM dbo.ExcludeUser eu WHERE UserRID=@pUsrRID AND RecType='AgentSummaryUserExculde' AND eu.RecStatus = 'A')>0  BEGIN	   
				  SET 	 @IsExclude='Y'
			End

			--開ATA數
			IF(	SELECT  COUNT(1) FROM RollsMary.dbo.eRollTran rt
			WHERE rt.wUpdDt>@pStartDatetime AND rt.wUpdDt<@sEndDateTime AND rt.wUpdBy=@pUsrRID AND rt.wAgentCodeIn=@pAgentCodeIn)>0 BEGIN	   
				  SET 	 @IsExclude='Y'
			End
		
			--開BTA數
			IF(SELECT  COUNT(1) FROM RollsMary.dbo.eBPlayTran bpt
				WHERE bpt.wUpdBy=@pUsrRID AND bpt.wUpdDt>@pStartDatetime AND bpt.wUpdDt<@sEndDateTime AND bpt.wAgentCodeIn=@pAgentCodeIn
			)>0 BEGIN	   
				  SET 	 @IsExclude='Y'
			End

			--審批編輯戶口
			 IF (SELECT COUNT(1)
					FROM dbo.AccountInfoApplication AS aia
					INNER JOIN dbo.AgentApplication AS aa ON aa.AppRID = aia.RowID
					WHERE aia.AgentCodeIn=@pAgentCodeIn AND aa.CreatedBy=@pUsrRID AND aa.UpdDt>@pStartDatetime AND aa.UpdDt<@sEndDateTime)>0 BEGIN	   
				  SET 	 @IsExclude='Y'
			End

			
			--審批編輯授權人戶口
			 IF (SELECT COUNT(1)
					FROM dbo.AccountInfoApplication AS aia
					INNER JOIN dbo.AgentApplication AS aa ON aa.AppRID = aia.RowID
					INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn=aia.AgentCodeIn	AND ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH'
					WHERE  aa.CreatedBy=@pUsrRID AND aa.UpdDt>@pStartDatetime AND aa.UpdDt<@sEndDateTime)>0 BEGIN	   
				  SET 	 @IsExclude='Y'
			End

			--編輯戶口
			IF (SELECT  COUNT(1)
				FROM RollsMary.dbo.mAgent ma 
				WHERE ma.wUpdBy=@pUsrRID AND ma.wUpdDt>@pStartDatetime AND ma.wUpdDt<@sEndDateTime AND ma.wAgentCodeIn=@pAgentCodeIn)>0 BEGIN	   
				  SET 	 @IsExclude='Y'
			End



			--新增存卡,內部轉帳,新增存單  
				IF (SELECT  COUNT(1)
					 FROM RollsMary.dbo.eChipTran ct
					WHERE ct.wUpdDt>@pStartDatetime AND ct.wUpdDt<@sEndDateTime AND ct.wUpdBy=@pUsrRID AND ct.wAgentCodeIn=@pAgentCodeIn)>0 BEGIN	   
					 SET @IsExclude='Y'
				 END          
			

			--新增貸款
				IF (SELECT  COUNT(1)
					 FROM RollsMary.dbo.eIOUTran ct
				     WHERE ct.wUpdDt>@pStartDatetime AND ct.wUpdDt<@sEndDateTime AND ct.wUpdBy=@pUsrRID AND ct.wAgentCodeIn=@pAgentCodeIn)>0 BEGIN	   
					 SET @IsExclude='Y'

				END


			--編輯信貸額
				IF (SELECT  COUNT(1)
					FROM RollsMary.dbo.eCreditTran ect
					WHERE ect.wUpdDt>@pStartDatetime AND ect.wUpdDt<@sEndDateTime  AND ect.wUpdBy=@pUsrRID AND ect.wAgentCodeIn=@pAgentCodeIn)>0 BEGIN	   
					 SET @IsExclude='Y'

				END

			--修改授權人資料
			IF(	SELECT COUNT(1)
				FROM RollsMary.dbo.mAgent ma
				WHERE (ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH') 
				AND ma.wUpdDt>@pStartDatetime AND ma.wUpdDt<@sEndDateTime AND ma.wUpdBy=@pUsrRID)>0 BEGIN	   
				  SET 	 @IsExclude='Y'
			End

		  	--即出佣金
				IF(SELECT COUNT(1) FROM RollsMary.DBO.eSettleTranInstant esti
					WHERE esti.wUpdBy=@pUsrRID AND esti.wUpdDt>@pStartDatetime AND esti.wAgentCodeIn=@pAgentCodeIn)>0 BEGIN	   
				  SET 	 @IsExclude='Y'
				END
             
			  --出月結佣
			   	IF(SELECT COUNT(1) FROM RollsMary.dbo.eSettleTran est
					WHERE est.wUpdBy=@pUsrRID AND est.wUpdDt>@pStartDatetime AND est.wUpdDt<@sEndDateTime AND est.wAgentCodeIn=@pAgentCodeIn)>0 BEGIN	   
				  SET 	 @IsExclude='Y'
				END

				IF(SELECT COUNT(1) FROM RollsMary.dbo.eIVRSuccess AS eis 
				WHERE eis.wAgentCodeIn=@pAgentCodeIn AND eis.wUpdDt<@sEndDateTime AND  eis.wUpdDt>@pStartDatetime AND eis.wUpdBy=@pUsrRID )>0 BEGIN	   
				  SET 	 @IsExclude='Y'
				END

				 --IVR 電話
			 	IF(SELECT COUNT(1) FROM RollsMary.dbo.eTelRequest	etr 
				WHERE etr.wType='CLICK_TO_DIAL' AND etr.wAgentCodeIn=@pAgentCodeIn AND etr.wCrtDt<@sEndDateTime AND  etr.wCrtDt>@pStartDatetime AND etr.wUpdBy=@pUsrRID )>0 BEGIN	   
				  SET 	 @IsExclude='Y'
				END
					
				--IVR 授權人電話
				IF(SELECT COUNT(1) FROM RollsMary.dbo.eTelRequest	etr 
					INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn=etr.wAgentCodeIn	AND ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AUTH'
					WHERE etr.wType='CLICK_TO_DIAL' AND    etr.wCrtDt>@pStartDatetime AND etr.wCrtDt<@sEndDateTime AND etr.wUpdBy=@pUsrRID
					)>0 BEGIN	   
				  SET 	 @IsExclude='Y'
				END
					
				

				--IVR認証
				IF(SELECT COUNT(1) FROM RollsMary.dbo.eApiAuthTran eaat 
					INNER JOIN RollsMary.dbo.eTelRequest etr ON etr.wKey=eaat.wReferGuid
					WHERE etr.wUpdBy=@pUsrRID  AND etr.wAgentCodeIn=@pAgentCodeIn AND etr.wCrtDt>@pStartDatetime AND etr.wUpdDt<@sEndDateTime AND etr.wType='IVR_PARTIAL'
					)>0 BEGIN	   
					  SET 	 @IsExclude='Y'
				END

				 --新增二線股東 
				IF(SELECT  COUNT(1)
					FROM RollsMary.dbo.mAgentLevel al																											
					INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=al.wAgentCodeIn
					WHERE   wLvlAgentCodeIn=@pAgentCodeIn   AND ma.wShareGrp<>(SELECT wShareGrp FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn=@pAgentCodeIn) 
							AND ma.wIsShareGrp='Y' AND ma.wUpdBy=@pUsrRID
							AND ma.wUpdDt>@pStartDatetime AND ma.wUpdDt<@sEndDateTime)>0 BEGIN	   
					  SET 	 @IsExclude='Y'
				END

				--新增下線 
				IF(SELECT COUNT(1) FROM RollsMary.dbo.mAgentLevel mal
					INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=mal.wAgentCodeIn
					WHERE wLvlAgentCodeIn=@pAgentCodeIn	AND mal.wAgentCodeIn <>	 @pAgentCodeIn
							AND ma.wCrtby=@pUsrRID
							AND ma.wDtCrt>@pStartDatetime AND ma.wDtCrt<@sEndDateTime)>0 BEGIN	   
					  SET 	 @IsExclude='Y'
				END


				;WITH cteAgentSummaryEnquiryLog AS (   					
					SELECT ROW_NUMBER() OVER (PARTITION BY euel.wPageName ORDER by euel.wDateTime asc) RowNum,	 
						   euel.wCompNo,
						   euel.wAgentCodeIn,
						   euel.wComputerName,
						   euel.wUserRID,		 						 
						   euel.wPageName,
						   euel.wDateTime  						
					FROM RollsMary_Sync.dbo.eUserEnquiryLog euel
				--	INNER JOIN 	sunerp.dbo.LookUpItem lui ON lui.RecCode=euel.wPageName AND lui.RecType='AGENT_SUMMARY_TYPE'
					WHERE euel.wDateTime>@pStartDatetime AND euel.wDateTime<@sEndDateTime AND euel.wAgentCodeIn=@pAgentCodeIn AND euel.wUserRID=@pUsrRID	AND euel.wPage='AGENT_SUMMARY'	 				
				),cteAgentSummaryEnquiryLogResult AS(
					SELECT cte.RowNum,
                           cte.wCompNo,
                           cte.wAgentCodeIn,
                           cte.wComputerName,
                           cte.wUserRID,
                           cte.wPageName,
                           cte.wDateTime,
						   lui.Title EnquiryTitle ,
					       CAST(ROW_NUMBER() OVER ( ORDER BY cte.wDateTime ASc ) AS NVARCHAR(3)) +N'. 查數易 > ' + lui.Title EnquiryTitleString		
					FROM 	 cteAgentSummaryEnquiryLog cte 
					 INNER JOIN 	sunerp.dbo.LookUpItem lui ON lui.RecCode=cte.wPageName AND lui.RecType='AGENT_SUMMARY_TYPE'
					 WHERE cte.RowNum=1
				)
				SELECT ROW_NUMBER() OVER ( ORDER BY cte.wDateTime ASc ) SeqNo,
					   @pCompNo AS wCompNo,
					   ISNULL(mc.wCName,'')  CompName,
					  ISNULL( cte.wComputerName,'')  ComputerName,
					 ISNULL(   cte.wAgentCodeIn,'') AgentCodeIn,
					   ma.wCName AgentCName,
					   ma.wAgentCode_Old AgentCodeOld,
					   ma.wAgentCode_Display AgentCodeDisplay,
                        ISNULL(  cte.wPageName,'')  EnquiryType,
					     ISNULL( cte.EnquiryTitle,'') EnquiryTitle ,
					    ISNULL(  cte.EnquiryTitleString,'') EnquiryTitleString,							   
					   ISNULL(   cte.wDateTime,'')  EnquiryDateTime,
					   mu.RowID UsrRID,
					   mu.wCName AS UsrCName,
					   @IsExclude  IsExclude,
					   @pStartDatetime StartDatetime
				FROM @sAgentEnquiry	sae
				LEFT JOIN cteAgentSummaryEnquiryLogResult cte	ON sae.AgentCodeIn=cte.wAgentCodeIn AND sae.UsrRID=cte.wUserRID 
				LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=	sae.CompNo		   		
				INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=sae.AgentCodeIn								 
				INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID=sae.UsrRID
				
			
END
GO
