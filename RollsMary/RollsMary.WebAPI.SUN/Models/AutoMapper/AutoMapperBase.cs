using AutoMapper;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl.Domain;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;
using RollsMary.WebAPI.SUN.Models.ApiPointApplication;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;
using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.AutoMapper {
    public class AutoMapperBase : IAutoMapper {
        public IMapper Mapper { get { return _mapper; } }
        private readonly IMapper _mapper;

        public AutoMapperBase() {
            var config = new MapperConfiguration(cfg => {
                cfg.CreateMap<GetAgentOtherContactsListResult, GetAgentOtherContactsRp>();
                cfg.CreateMap<GetAgentMDLstResult, GetEAgentMDLstRp>();
                cfg.CreateMap<GetAgentMDCompInfoResult, GetEAgentMDCompInfoRp>().ForMember(dest => dest.CountryDialCode,
                    opt => opt.MapFrom(src => src.CountryCode));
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
                    opt => opt.MapFrom(src => src.RecStatus)).ForMember(dest => dest.Total,
                    opt => opt.MapFrom(src => src.Total.Value)).ForMember(dest => dest.Key, src => src.Ignore());
                cfg.CreateMap<SUN_GetAgentApplicationTotalByStatusResult, GetAgentApplicationTotalItemRp>().ForMember(dest => dest.RecStatus,
                    opt => opt.MapFrom(src => src.RecStatus)).ForMember(dest => dest.Total,
                    opt => opt.MapFrom(src => src.Total.Value)).ForMember(dest => dest.Key, src => src.Ignore());
                cfg.CreateMap<SUN_GetAgentApplicationListByStatusResult, GetAgentApplicationListItemRp>().ForMember(dest => dest.AgentAccountTypeLabel,
                   opt => opt.MapFrom(src => ConvertAgentLabelToListFrom(src.AgentAccountTypeLabelTitleList, src.AgentAccountTypeLabelFontColorList, src.AgentAccountTypeLabelBackgroundColorList))).ForMember(dest => dest.AgentTypeLabel,
                   opt => opt.MapFrom(src => ConvertAgentLabelToListFrom(src.AgentTypeLabelTitleList, src.AgentTypeLabelFontColorList, src.AgentTypeLabelBackgroundColorList)));


                cfg.CreateMap<SetAccountApplicationCreatedDtlRt, AccountApplicationDtlDomainRt>();
                cfg.CreateMap<SetAccountApplicationDtlRt, AccountApplicationDtlDomainRt>().ForMember(dest => dest.RecordState,
                    opt => opt.MapFrom(src => (char)src.RecordState));
                cfg.CreateMap<SUN_GetAccountApplicationResult, GetAccountApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertAccountAppDtlToList(src.DtlRIDList, src.MainTypeList, src.SubTypeList))).ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));
                cfg.CreateMap<SUN_GetAgentLatestAccountApplicationResult, GetAgentLatestAccountApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertAccountAppDtlToList(src.DtlRIDList, src.MainTypeList, src.SubTypeList))).ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));

                cfg.CreateMap<SetCreditApplicationCreatedDtlRt, CreditApplicationDtlDomainRt>();
                cfg.CreateMap<SetCreditApplicationDtlRt, CreditApplicationDtlDomainRt>().ForMember(dest => dest.RecordState,
                    opt => opt.MapFrom(src => (char)src.RecordState));
                cfg.CreateMap<SUN_GetCreditApplicationResult, GetCreditApplicationResultRp>().ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));
                cfg.CreateMap<SUN_GetCreditApplicationPreloadDataResult, GetCreditApplicationPreloadDataResultRp>();
                cfg.CreateMap<SUN_GetAgentLatestCreditApplicationResult, GetAgentLatestCreditApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertCreditAppDtlToList(src.DtlRIDList, src.MainTypeList, src.SubTypeList))).ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));

                cfg.CreateMap<SetPenaltyApplicationCreatedDtlRt, PenaltyApplicationDtlDomainRt>();
                cfg.CreateMap<SetPenaltyApplicationDtlRt, PenaltyApplicationDtlDomainRt>().ForMember(dest => dest.RecordState,
                    opt => opt.MapFrom(src => (char)src.RecordState));
                cfg.CreateMap<SUN_GetPenaltyApplicationResult, GetPenaltyApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertPenaltyAppDtlToList(src.DtlRIDList, src.MainTypeList, src.AppliedAmtList, src.CurrCodeList))).ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));
                cfg.CreateMap<SUN_GetAgentLatestPenaltyApplicationResult, GetAgentLatestPenaltyApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertPenaltyAppDtlToList(src.DtlRIDList, src.MainTypeList, src.AppliedAmtList, src.CurrCodeList))).ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));

                cfg.CreateMap<SetPointApplicationCreatedDtlRt, PointApplicationDtlDomainRt>();
                cfg.CreateMap<SetPointApplicationDtlRt, PointApplicationDtlDomainRt>().ForMember(dest => dest.RecordState,
                    opt => opt.MapFrom(src => (char)src.RecordState));
                cfg.CreateMap<SUN_GetPointApplicationResult, GetPointApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertPointAppDtlToList(src.DtlRIDList, src.MainTypeList, src.SubTypeList, src.PeriodList))).ForMember(dest => dest.ApplicationGrp,
                                    opt => opt.MapFrom(src => src.NoticeGrp));
                cfg.CreateMap<SUN_GetAgentLatestPointApplicationResult, GetAgentLatestPointApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertPointAppDtlToList(src.DtlRIDList, src.MainTypeList, src.SubTypeList, src.PeriodList))).ForMember(dest => dest.ApplicationGrp,
                                    opt => opt.MapFrom(src => src.NoticeGrp));

                cfg.CreateMap<SetReturnedCommissionApplicationCreatedDtlRt, ReturnedCommissionApplicationDtlDomainRt>();
                cfg.CreateMap<SetReturnedCommissionApplicationDtlRt, ReturnedCommissionApplicationDtlDomainRt>().ForMember(dest => dest.RecordState,
                    opt => opt.MapFrom(src => (char)src.RecordState));
                cfg.CreateMap<SUN_GetReturnedCommissionApplicationResult, GetReturnedCommissionApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertReturnedCommissionAppDtlToList(src.DtlRIDList, src.AppliedAmtList, src.CurrCodeList))).ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));
                cfg.CreateMap<SUN_GetReturnedCommissionAndPenaltyApplicationPreloadDataResult, GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp>();
                cfg.CreateMap<SUN_GetAgentLatestReturnedCommissionApplicationResult, GetAgentLatestReturnedCommissionApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertReturnedCommissionAppDtlToList(src.DtlRIDList, src.AppliedAmtList, src.CurrCodeList))).ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));

                cfg.CreateMap<SetShareApplicationCreatedDtlRt, ShareApplicationDtlDomainRt>();
                cfg.CreateMap<SetShareApplicationDtlRt, ShareApplicationDtlDomainRt>().ForMember(dest => dest.RecordState,
                    opt => opt.MapFrom(src => (char)src.RecordState));
                cfg.CreateMap<SUN_GetShareApplicationResult, GetShareApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertShareAppDtlToList(src.DtlRIDList, src.MainTypeList, src.QuantityList))).ForMember(dest => dest.ApplicationGrp,
                                    opt => opt.MapFrom(src => src.NoticeGrp));
                cfg.CreateMap<SUN_GetShareApplicationPreloadDataResult, GetShareApplicationPreloadDataResultRp>();
                cfg.CreateMap<SUN_GetAgentLatestShareApplicationResult, GetAgentLatestShareApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertShareAppDtlToList(src.DtlRIDList, src.MainTypeList, src.QuantityList))).ForMember(dest => dest.ApplicationGrp,
                                    opt => opt.MapFrom(src => src.NoticeGrp));

                cfg.CreateMap<SetSpecificCommissionApplicationCreatedDtlRt, SpecificCommissionApplicationDtlDomainRt>();
                cfg.CreateMap<SetSpecificCommissionApplicationDtlRt, SpecificCommissionApplicationDtlDomainRt>().ForMember(dest => dest.RecordState,
                    opt => opt.MapFrom(src => (char)src.RecordState));
                cfg.CreateMap<SUN_GetSpecificCommissionApplicationResult, GetSpecificCommissionApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertSpecificCommissionAppDtlToList(src.DtlRIDList, src.MainTypeList, src.AppliedAmtList, src.CurrCodeList, src.ExtraPointList))).ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));
                cfg.CreateMap<SUN_GetAgentLatestSpecificCommissionApplicationResult, GetAgentLatestSpecificCommissionApplicationResultRp>().ForMember(dest => dest.Dtl,
                    opt => opt.MapFrom(src => ConvertSpecificCommissionAppDtlToList(src.DtlRIDList, src.MainTypeList, src.AppliedAmtList, src.CurrCodeList, src.ExtraPointList))).ForMember(dest => dest.ApplicationGrp,
                    opt => opt.MapFrom(src => src.NoticeGrp));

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
                cfg.CreateMap<GetCreditControlAsset_ByAgentCodeInResult, GetCreditControlAssetByAgentCodeInItemRp>();
                cfg.CreateMap<GetCreditControlResult, GetCreditControlItemRp>();
                cfg.CreateMap<GetAgentCreditHistoryResult, GetAgentCreditHistoryItemRp>();
                cfg.CreateMap<GetCreditControlContactPastSolutionResult, GetCreditControlContactPastSolutionItemRp>();
                cfg.CreateMap<GetCreditControlContactPastResponseResult, GetCreditControlContactPastResponseItemRp>();
                cfg.CreateMap<GetCreditControlAgentDocumentResult, GetCreditControlAgentDocumentItemRp>().ForMember(dest => dest.DocName,
                    opt => opt.MapFrom(src => string.Concat(src.DocName, ".", src.DocExt)));
            });
            _mapper = config.CreateMapper();
        }

        private List<GetAgentApplicationListItemAgentLabel> ConvertAgentLabelToListFrom(string pTitleListStr, string pFontColorListStr, string pBGColorListStr) {
            List<GetAgentApplicationListItemAgentLabel> labelList;
            var titeList = pTitleListStr.Split(ConstantString.RECORD_SEPERATOR);
            var fontColorList = pFontColorListStr.Split(ConstantString.RECORD_SEPERATOR);
            var bgColorList = pBGColorListStr.Split(ConstantString.RECORD_SEPERATOR);
            int total = titeList.Length;
            if (total > 0) {
                labelList = new List<GetAgentApplicationListItemAgentLabel>();
                for (int i = 0; i < total; i++) {
                    labelList.Add(new GetAgentApplicationListItemAgentLabel() { Title = titeList[i], FontColor = fontColorList[i], BackgroundColor = bgColorList[i] });
                }
            } else {
                labelList = null;
            }
            return labelList;
        }

        private List<GetAccountApplicationDtlResultRp> ConvertAccountAppDtlToList(string pDtlRIDListStr, string pDtlMainTypeListStr, string pDtlSubTypeListStr) {
            List<GetAccountApplicationDtlResultRp> result;
            var dtlRIDList = pDtlRIDListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlMainTypeList = pDtlMainTypeListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlSubTypeList = pDtlSubTypeListStr.Split(ConstantString.RECORD_SEPERATOR);
            int total = dtlRIDList.Length;
            long rowID;
            if (total > 0) {
                result = new List<GetAccountApplicationDtlResultRp>();
                for (int i = 0; i < total; i++) {
                    if (!long.TryParse(dtlRIDList[i], out rowID))
                        rowID = 0;
                    result.Add(new GetAccountApplicationDtlResultRp() { RowID = rowID, MainType = dtlMainTypeList[i], SubType = dtlSubTypeList[i] });
                }
            } else {
                result = null;
            }
            return result;
        }

        private List<GetCreditApplicationDtlResultRp> ConvertCreditAppDtlToList(string pDtlRIDListStr, string pDtlMainTypeListStr, string pDtlSubTypeListStr) {
            List<GetCreditApplicationDtlResultRp> result;
            var dtlRIDList = pDtlRIDListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlMainTypeList = pDtlMainTypeListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlSubTypeList = pDtlSubTypeListStr.Split(ConstantString.RECORD_SEPERATOR);
            int total = dtlRIDList.Length;
            long rowID;
            if (total > 0) {
                result = new List<GetCreditApplicationDtlResultRp>();
                for (int i = 0; i < total; i++) {
                    if (!long.TryParse(dtlRIDList[i], out rowID))
                        rowID = 0;
                    result.Add(new GetCreditApplicationDtlResultRp() { RowID = rowID, MainType = dtlMainTypeList[i], SubType = dtlSubTypeList[i] });
                }
            } else {
                result = null;
            }
            return result;
        }

        private List<GetPenaltyApplicationDtlResultRp> ConvertPenaltyAppDtlToList(string pDtlRIDListStr, string pDtlMainTypeListStr, string pDtlAppliedAmtListStr, string pDtlCurrCodeListStr) {
            List<GetPenaltyApplicationDtlResultRp> result;
            var dtlRIDList = pDtlRIDListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlMainTypeList = pDtlMainTypeListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlAppliedAmtList = pDtlAppliedAmtListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlCurrCodeList = pDtlCurrCodeListStr.Split(ConstantString.RECORD_SEPERATOR);
            int total = dtlRIDList.Length;
            long rowID;
            decimal appliedAmt;
            if (total > 0) {
                result = new List<GetPenaltyApplicationDtlResultRp>();
                for (int i = 0; i < total; i++) {
                    if (!long.TryParse(dtlRIDList[i], out rowID))
                        rowID = 0;
                    if (!decimal.TryParse(dtlAppliedAmtList[i], out appliedAmt))
                        appliedAmt = 0;
                    result.Add(new GetPenaltyApplicationDtlResultRp() { RowID = rowID, MainType = dtlMainTypeList[i], AppliedAmt = appliedAmt, CurrCode = dtlCurrCodeList[i] });
                }
            } else {
                result = null;
            }
            return result;
        }

        private List<GetPointApplicationDtlResultRp> ConvertPointAppDtlToList(string pDtlRIDListStr, string pDtlMainTypeListStr, string pDtlSubTypeListStr, string pDtlPeriodListStr) {
            List<GetPointApplicationDtlResultRp> result;
            var dtlRIDList = pDtlRIDListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlMainTypeList = pDtlMainTypeListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlSubTypeList = pDtlSubTypeListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlPeriodList = pDtlPeriodListStr.Split(ConstantString.RECORD_SEPERATOR);
            int total = dtlRIDList.Length;
            long rowID;
            if (total > 0) {
                result = new List<GetPointApplicationDtlResultRp>();
                for (int i = 0; i < total; i++) {
                    if (!long.TryParse(dtlRIDList[i], out rowID))
                        rowID = 0;
                    result.Add(new GetPointApplicationDtlResultRp() { RowID = rowID, MainType = dtlMainTypeList[i], SubType = dtlSubTypeList[i], Period = dtlPeriodList[i] });
                }
            } else {
                result = null;
            }
            return result;
        }

        private List<GetReturnedCommissionApplicationDtlResultRp> ConvertReturnedCommissionAppDtlToList(string pDtlRIDListStr, string pDtlAppliedAmtListStr, string pDtlCurrCodeListStr) {
            List<GetReturnedCommissionApplicationDtlResultRp> result;
            var dtlRIDList = pDtlRIDListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlAppliedAmtList = pDtlAppliedAmtListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlCurrCodeList = pDtlCurrCodeListStr.Split(ConstantString.RECORD_SEPERATOR);
            int total = dtlRIDList.Length;
            long rowID;
            decimal appliedAmt;
            if (total > 0) {
                result = new List<GetReturnedCommissionApplicationDtlResultRp>();
                for (int i = 0; i < total; i++) {
                    if (!long.TryParse(dtlRIDList[i], out rowID))
                        rowID = 0;
                    if (!decimal.TryParse(dtlAppliedAmtList[i], out appliedAmt))
                        appliedAmt = 0;
                    result.Add(new GetReturnedCommissionApplicationDtlResultRp() { RowID = rowID, AppliedAmt = appliedAmt, CurrCode = dtlCurrCodeList[i] });
                }
            } else {
                result = null;
            }
            return result;
        }

        private List<GetShareApplicationDtlResultRp> ConvertShareAppDtlToList(string pDtlRIDListStr, string pDtlMainTypeListStr, string pDtlQuantityListStr) {
            List<GetShareApplicationDtlResultRp> result;
            var dtlRIDList = pDtlRIDListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlMainTypeList = pDtlMainTypeListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlQuantityList = pDtlQuantityListStr.Split(ConstantString.RECORD_SEPERATOR);
            int total = dtlRIDList.Length;
            long rowID;
            int quantity;
            if (total > 0) {
                result = new List<GetShareApplicationDtlResultRp>();
                for (int i = 0; i < total; i++) {
                    if (!long.TryParse(dtlRIDList[i], out rowID))
                        rowID = 0;
                    if (!int.TryParse(dtlQuantityList[i], out quantity))
                        quantity = 0;
                    result.Add(new GetShareApplicationDtlResultRp() { RowID = rowID, MainType = dtlMainTypeList[i], Quantity = quantity });
                }
            } else {
                result = null;
            }
            return result;
        }

        private List<GetSpecificCommissionApplicationDtlResultRp> ConvertSpecificCommissionAppDtlToList(string pDtlRIDListStr, string pDtlMainTypeListStr, string pDtlAppliedAmtListStr, string pDtlCurrCodeListStr, string pDtlExtraPointListStr) {
            List<GetSpecificCommissionApplicationDtlResultRp> result;
            var dtlRIDList = pDtlRIDListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlMainTypeList = pDtlMainTypeListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlAppliedAmtList = pDtlAppliedAmtListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlCurrCodeList = pDtlCurrCodeListStr.Split(ConstantString.RECORD_SEPERATOR);
            var dtlExtraPointList = pDtlExtraPointListStr.Split(ConstantString.RECORD_SEPERATOR);
            int total = dtlRIDList.Length;
            long rowID;
            decimal? appliedAmtRef, extraPointRef;
            decimal appliedAmt, extraPoint;
            string currCode;
            if (total > 0) {
                result = new List<GetSpecificCommissionApplicationDtlResultRp>();
                for (int i = 0; i < total; i++) {
                    if (!long.TryParse(dtlRIDList[i], out rowID))
                        rowID = 0;
                    if (string.IsNullOrEmpty(dtlAppliedAmtList[i]) || !decimal.TryParse(dtlAppliedAmtList[i], out appliedAmt))
                        appliedAmtRef = null;
                    else
                        appliedAmtRef = appliedAmt;
                    if (string.IsNullOrEmpty(dtlCurrCodeList[i]))
                        currCode = null;
                    else
                        currCode = dtlCurrCodeList[i];
                    if (string.IsNullOrEmpty(dtlExtraPointList[i]) || !decimal.TryParse(dtlExtraPointList[i], out extraPoint))
                        extraPointRef = null;
                    else
                        extraPointRef = extraPoint;
                    result.Add(new GetSpecificCommissionApplicationDtlResultRp() { RowID = rowID, MainType = dtlMainTypeList[i], AppliedAmt = appliedAmtRef, CurrCode = currCode, ExtraPoint = extraPointRef });
                }
            } else {
                result = null;
            }
            return result;
        }
    }
}