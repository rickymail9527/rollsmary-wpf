



CREATE PROCEDURE [CRMspq].[GetCounterByDept]
    (
		/*
		exec CRMspq.GetCounterByDept '', 40, ''
		exec CRMspq.GetCounterByDept 'ROOM', 0 , ''
		*/
      @pDeptCode varchar(30)='',
	  @pDeptRID  bigint = 0,      
	  @pLineGrp NVARCHAR(10)      
    )
AS
    BEGIN
	    SET NOCOUNT ON;
		
		if isnull(@pDeptCode,'')<>''
		begin
			Select Top 1 
				@pDeptRID=RowID 
			from 
				mDepartment with (nolock)
			where 
				wCode=@pDeptCode 
				and wUserLineGrp=@pLineGrp
			order by 
				wActive
		end	

		;with cteDtl as (
			Select 
				wCounterRID 
			from 
				dbo.mCRMCounterDtl with (nolock)
			where
				wDepartmentRID=@pDeptRID
		)
	    SELECT  
			mc.RowID ,
            mc.wCompNo ,
            mc.wName ,
            mc.wRoomID ,
            mc.wCountryCode ,
            mc.wHotelRID ,
            mc.wCurrCode ,
            mc.wRemark ,
            mc.wSearchKey ,
            mc.wUpdBy ,
            mc.wStatus
        FROM    
			dbo.mCRMCounter mc with (nolock)
		WHERE
			mc.RowID in (Select wCounterRID from cteDtl )
			and (isnull(@pLineGrp,'')='' OR mc.wLineGrp = @pLineGrp)
			 
              
    END;