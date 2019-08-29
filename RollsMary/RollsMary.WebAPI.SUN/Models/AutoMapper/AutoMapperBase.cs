using AutoMapper;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;

namespace RollsMary.WebAPI.SUN.Models.AutoMapper
{
    public class AutoMapperBase : IAutoMapper
    {
        public IMapper Mapper { get { return _mapper; } }
        private readonly IMapper _mapper;

        public AutoMapperBase()
        {
            var config = new MapperConfiguration(cfg => {
                cfg.CreateMap<GetEAgentMDLstResult, GetEAgentMDLstRp>();
                cfg.CreateMap<GetEAgentMDCompInfoResult, GetEAgentMDCompInfoRp>().ForMember(dest => dest.CountryDialCode,
                    opt => opt.MapFrom(src => src.wCountryCode));
                cfg.CreateMap<GetEAgentMDOtherInfoResult, GetEAgentMDOtherInfoRp>().ForMember(dest => dest.wFromMonth,
                    opt => opt.MapFrom(src => src.wStartDateTime.Value.Month)).ForMember(dest => dest.wFromYear,
                    opt => opt.MapFrom(src => src.wStartDateTime.Value.Year)).ForMember(dest => dest.wToMonth,
                    opt => opt.MapFrom(src => src.wEndDateTime.Value.Month)).ForMember(dest => dest.wToYear,
                    opt => opt.MapFrom(src => src.wEndDateTime.Value.Year));
                cfg.CreateMap<GetEAgentMDInfoResult, GetEAgentMDInfoRp>();
                cfg.CreateMap<SUN_GetCreditApplicationResult, GetCreditApplicationResultRp>();
                cfg.CreateMap<SUN_GetCreditApplicationTotalByStatusResult, GetCreditApplicationTotalItemRp>().ForMember(dest => dest.RecStatus, 
                    opt => opt.MapFrom(src => src.RecStatus.Value)).ForMember(dest => dest.Total,
                    opt => opt.MapFrom(src => src.Total.Value)).ForMember(dest => dest.Key, src => src.Ignore());
                cfg.CreateMap<GetDocumentByCategoryAndTypesResult, GetDocumentByCategoryTypeRp>().ForMember(dest => dest.wDocName,
                    opt => opt.MapFrom(src => string.Concat(src.wDocName, ".", src.wDocExt)));
                cfg.CreateMap<GetDocumentFileData, GetDocumentByRowIDRp>().ForMember(dest => dest.wFileData, 
                    opt => opt.MapFrom(src => src.wFileData == null ? null : Convert.ToBase64String(src.wFileData.ToArray(), Base64FormattingOptions.None)));
            });

            _mapper = config.CreateMapper();
        }
    }
}