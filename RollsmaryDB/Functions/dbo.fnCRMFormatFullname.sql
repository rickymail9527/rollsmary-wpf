SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE function [dbo].[fnCRMFormatFullname](@FirstName nvarchar(100), @LastName nvarchar(100))
returns nvarchar(100)
begin
        declare @m_sReturn nvarchar(100);

        if @FirstName is null and @LastName is null
        begin
                set @m_sReturn = '';
        end
        else
        begin
                if @FirstName is null or @LastName is null
                begin
                        set @m_sReturn = isnull(@FirstName,'') + isnull(@LastName,'');
                end
                else
                begin
                        if @FirstName like '%[a-zA-Z]%'
                        begin
                                set @m_sReturn = upper(left(@FirstName,1)) + lower(substring(@FirstName,2, len(@FirstName))) + ' ' + 
                                upper(left(@LastName,1)) + lower(substring(@LastName,2, len(@LastName)));
                        end
                        else
                        begin
                                set @m_sReturn = @LastName + @FirstName;
                        end
                end
        end

        return @m_sReturn;
end


GO
