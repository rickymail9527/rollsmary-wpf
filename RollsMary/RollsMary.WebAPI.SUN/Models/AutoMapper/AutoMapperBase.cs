using AutoMapper;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl.Domain;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using System;

namespace RollsMary.WebAPI.SUN.Models.AutoMapper {
    public class AutoMapperBase : IAutoMapper {
        public IMapper Mapper { get { return _mapper; } }
        private readonly IMapper _mapper;

        public AutoMapperBase() {
            var config = new MapperConfiguration(cfg => {
                cfg.CreateMap<GetAgentOtherContactsListResult, GetAgentOtherContactsRp>();
                cfg.CreateMap<GetAgentMDLstResult, GetEAgentMDLstRp>();
                cfg.CreateMap<GetAgentMDCompInfoWithTelListResult, GetEAgentMDCompInfoRp>().ForMember(dest => dest.CountryDialCode,
                    opt => opt.MapFrom(src => src.CountryCode));
                cfg.CreateMap<GetAgentMDTelResult, GetEAgentMDTelRp>();
                cfg.CreateMap<GetAgentMDOtherInfoResult, GetEAgentMDOtherInfoRp>().ForMember(dest => dest.FromMonth,
                    opt => opt.MapFrom(src => src.StartDateTime.Value.Month)).ForMember(dest => dest.FromYear,
                    opt => opt.MapFrom(src => src.StartDateTime.Value.Year)).ForMember(dest => dest.ToMonth,
                    opt => opt.MapFrom(src => src.EndDateTime.Value.Month)).ForMember(dest => dest.ToYear,
                    opt => opt.MapFrom(src => src.EndDateTime.Value.Year));
                cfg.CreateMap<GetAgentMDInfoResult, GetEAgentMDInfoRp>();
                cfg.CreateMap<SUN_GetCreditApplicationResult, GetCreditApplicationResultRp>().ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));
                cfg.CreateMap<SUN_GetCreditApplicationTotalByStatusResult, GetCreditApplicationTotalItemRp>().ForMember(dest => dest.RecStatus,
                    opt => opt.MapFrom(src => src.RecStatus.Value)).ForMember(dest => dest.Total,
                    opt => opt.MapFrom(src => src.Total.Value)).ForMember(dest => dest.Key, src => src.Ignore());
                cfg.CreateMap<GetDocumentByCategoryAndTypesResult, GetDocumentByCategoryTypeRp>().ForMember(dest => dest.wDocName,
                    opt => opt.MapFrom(src => string.Concat(src.wDocName, ".", src.wDocExt)));
                cfg.CreateMap<GetDocumentFileData, GetDocumentByRowIDRp>().ForMember(dest => dest.wFileData,
                    opt => opt.MapFrom(src => src.wFileData == null ? null : Convert.ToBase64String(src.wFileData.ToArray(), Base64FormattingOptions.None)));
                cfg.CreateMap<SUN_GetNonStandardLossNoticeResult, GetNonStandardLossNoticeBaseRp>();
                cfg.CreateMap<SUN_GetNonStandardLossNoticeTotalByStatusResult, GetNonStandardLossNoticeTotalItemRp>();
                cfg.CreateMap<SetCreditControlAsset, SetCreditControlAssetDomain>().ForMember(dest => dest.RecordState,
                    opt => opt.MapFrom(src => (char)src.RecordState));
                cfg.CreateMap<SetCreditControl, SetCreditControlDomain>().ForMember(dest => dest.RecordState,
                    opt => opt.MapFrom(src => (char)src.RecordState));
                cfg.CreateMap<GetCreditControlContactAsset_ByAgentCodeInResult, GetCreditControlAssetByAgentCodeInItemRp>();
                cfg.CreateMap<GetCreditControlResult, GetCreditControlItemRp>();
                cfg.CreateMap<GetAgentCreditHistoryResult, GetAgentCreditHistoryItemRp>();
                cfg.CreateMap<GetCreditControlContactPastSolutionResult, GetCreditControlContactPastSolutionItemRp>();
                cfg.CreateMap<GetCreditControlContactPastResponseResult, GetCreditControlContactPastResponseItemRp>();
                cfg.CreateMap<GetCreditControlAgentDocumentResult, GetCreditControlAgentDocumentItemRp>().ForMember(dest => dest.DocName,
                    opt => opt.MapFrom(src => string.Concat(src.DocName, ".", src.DocExt)));
            });
            _mapper = config.CreateMapper();
        }
    }
}