using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcCreditDescViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCreditDescViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        #region properties

        #endregion properties

        #region constructor
        public UcCreditDescViewModel() {
            SearchCommand = new RelayCommand(() => OnSearchData());
            ShowDtl_Command = new RelayCommand(() => OnShowDtl());
        }
        #endregion constructor

        #region getter and setter
        private Visibility _VisFoodDrinkV1 = Visibility.Collapsed;
        public Visibility VisFoodDrinkV1 {
            get { return _VisFoodDrinkV1; }
            set { Set(() => VisFoodDrinkV1, ref _VisFoodDrinkV1, value); }
        }

        private Visibility _VisFoodDrinkV2 = Visibility.Collapsed;
        public Visibility VisFoodDrinkV2 {
            get { return _VisFoodDrinkV2; }
            set { Set(() => VisFoodDrinkV2, ref _VisFoodDrinkV2, value); }
        }

        private Visibility _VisFoodDrinkV2Dtl = Visibility.Collapsed;
        public Visibility VisFoodDrinkV2Dtl {
            get { return _VisFoodDrinkV2Dtl; }
            set { Set(() => VisFoodDrinkV2Dtl, ref _VisFoodDrinkV2Dtl, value); }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.wYearMthText = Lang.wYearMth;
                }
                return _UcDateVM;
            }
        }

        private string _ToCurrCode = "";
        public string ToCurrCode {
            get { return _ToCurrCode; }
            set {
                Set(() => ToCurrCode, ref _ToCurrCode, value);
            }
        }

        private string __AgentCodeIn = "";
        public string AgentCodeIn {
            get { return __AgentCodeIn; }
            set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); }
        }

        private string __MthExpFxRateStr = "";
        public string MthExpFxRateStr {
            get { return __MthExpFxRateStr; }
            set { Set(() => MthExpFxRateStr, ref __MthExpFxRateStr, value); }
        }

        private string __MthAvgFxRateStr = "";
        public string MthAvgFxRateStr {
            get { return __MthAvgFxRateStr; }
            set { Set(() => MthAvgFxRateStr, ref __MthAvgFxRateStr, value); }
        }

        private List<GetFoodDrinkBalSummaryResult> _FoodDrinkBalSummaryResult;
        public List<GetFoodDrinkBalSummaryResult> FoodDrinkBalSummaryResult {
            get { return _FoodDrinkBalSummaryResult; }
            set {
                Set(() => FoodDrinkBalSummaryResult, ref _FoodDrinkBalSummaryResult, value);
                Raise_FoodDrinkBalSummaryInfo();
            }
        }

        private List<GetFoodDrinkBalSummary_V2Result> _FoodDrinkBalSummary_V2Result;
        public List<GetFoodDrinkBalSummary_V2Result> FoodDrinkBalSummary_V2Result {
            get { return _FoodDrinkBalSummary_V2Result; }
            set {
                Set(() => FoodDrinkBalSummary_V2Result, ref _FoodDrinkBalSummary_V2Result, value);
                Raise_FoodDrinkBalSummary_V2Info();
            }
        }

        private List<GetSettleTranDtlSumDeduct_BaseResult> _SettleTranDtlSumDeduct_BaseResult;
        public List<GetSettleTranDtlSumDeduct_BaseResult> SettleTranDtlSumDeduct_BaseResult {
            get { return _SettleTranDtlSumDeduct_BaseResult; }
            set {
                Set(() => SettleTranDtlSumDeduct_BaseResult, ref _SettleTranDtlSumDeduct_BaseResult, value);
            }
        }

        //private List<GetSettleTranDtlSumPointExpDtl_BaseResult> _SettleTranDtlSumPointExpDtl_BaseResult;
        //public List<GetSettleTranDtlSumPointExpDtl_BaseResult> SettleTranDtlSumPointExpDtl_BaseResult {
        //	get { return _SettleTranDtlSumPointExpDtl_BaseResult; }
        //	set {
        //		Set(() => SettleTranDtlSumPointExpDtl_BaseResult, ref _SettleTranDtlSumPointExpDtl_BaseResult, value);
        //		Raise_SettleTranDtlSumPointExpDtl_Info();
        //	}
        //}

        private List<GetBFPointSummary_ByAgentCodeInResult> _BFPointSummary_ByAgentCodeInResult;
        public List<GetBFPointSummary_ByAgentCodeInResult> BFPointSummary_ByAgentCodeInResult {
            get { return _BFPointSummary_ByAgentCodeInResult; }
            set {
                Set(() => BFPointSummary_ByAgentCodeInResult, ref _BFPointSummary_ByAgentCodeInResult, value);
            }
        }

        private List<GetMthEndCurrListResult> _GetMthEndCurrListResult;
        public List<GetMthEndCurrListResult> GetMthEndCurrListResult {
            get { return _GetMthEndCurrListResult; }
            set {
                Set(() => GetMthEndCurrListResult, ref _GetMthEndCurrListResult, value);
            }
        }

        private List<GetAgentPointAndCommByYearMthResult> _AgentPointAndCommByYearMthResult;
        public List<GetAgentPointAndCommByYearMthResult> AgentPointAndCommByYearMthResult {
            get { return _AgentPointAndCommByYearMthResult; }
            set {
                Set(() => AgentPointAndCommByYearMthResult, ref _AgentPointAndCommByYearMthResult, value);
            }
        }

        public bool IsNewLayOut {
            get {
                return SysInfo.mSysTable.Where(w => w.wItemCode == "IS_CREDITDESCVIEW_NEWLAYOUT").Select(g => g.wValue).FirstOrDefault() == "Y";
            }
        }

        //private List<GetSettleTranCommSummaryResult> _SettleTranCommSummaryResult;
        //public List<GetSettleTranCommSummaryResult> SettleTranCommSummaryResult {
        //	get { return _SettleTranCommSummaryResult; }
        //	set {
        //		Set(() => SettleTranCommSummaryResult, ref _SettleTranCommSummaryResult, value);
        //	}
        //}

        // 201511 或以前用
        public GetFoodDrinkBalSummaryResult FDBS_Bonus { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "Bonus").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_MthIntDrink { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "MthIntDrink").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_BFDrink { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "BFDrink").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_CurTotDrink { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "CurTotDrink").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_BFExp { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "BFExp").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_CurTotExp { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "CurTotExp").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_CurTotExp_Card { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "CurTotExp_Card").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_ExpRemain { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "ExpRemain").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_DrinkRemain { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "DrinkRemain").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_HPoint { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "HPoint").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_HComm { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "HComm").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummaryResult FDBS_Total { get { if (FoodDrinkBalSummaryResult != null) { return FoodDrinkBalSummaryResult.Where(q => q.wType == "Total").FirstOrDefault(); } else { return null; } } }
        // 201511 或以前用

        // 201512 或以後用
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_BONUS_POINT { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "BONUS_POINT").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_BF_TELB_POINT { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "BF_TELB_POINT").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_MTHINT_POINT { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "MTHINT_POINT").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_CUR_TELB_POINT { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "CUR_TELB_POINT").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_BF_POINT { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "BF_POINT").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_CURRENT_POINT { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "CURRENT_POINT").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_BF_EXP { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "BF_EXP").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_BF_EXP_CARD { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "BF_EXP_CARD").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_CUR_EXP { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "CUR_EXP").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_CUR_EXP_CARD { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "CUR_EXP_CARD").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_EXP_REMAIN { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "EXP_REMAIN").FirstOrDefault(); } else { return null; } } }
        public GetFoodDrinkBalSummary_V2Result FDBS_V2_POINT_REMAIN { get { if (FoodDrinkBalSummary_V2Result != null) { return FoodDrinkBalSummary_V2Result.Where(q => q.wProcessType == "POINT_REMAIN").FirstOrDefault(); } else { return null; } } }
        //public GetSettleTranDtlSumPointExpDtl_BaseResult STDSPED_GRANDTOTAL { get { if (SettleTranDtlSumPointExpDtl_BaseResult != null) { return SettleTranDtlSumPointExpDtl_BaseResult.Where(q => q.wDataType == "GrandTotal").FirstOrDefault(); } else { return null; } } }
        // 201512 或以後用

        //public decimal SharePoint_MP_HKD { get { if (STDSPED_GRANDTOTAL != null) { return (STDSPED_GRANDTOTAL.wMacau_HKD_Share + STDSPED_GRANDTOTAL.wPhilips_HKD + STDSPED_GRANDTOTAL.wVietnam_HKD) ?? 0; } else { return 0; } } }
        //public decimal SharePoint_MP_CNY { get { if (STDSPED_GRANDTOTAL != null) { return (STDSPED_GRANDTOTAL.wMacau_CNY_Share + STDSPED_GRANDTOTAL.wPhilips_CNY + STDSPED_GRANDTOTAL.wVietnam_CNY) ?? 0; } else { return 0; } } }
        //public decimal SharePoint_MP_PHP { get { if (STDSPED_GRANDTOTAL != null) { return (STDSPED_GRANDTOTAL.wPhilips_PHP) ?? 0; } else { return 0; } } }
        //public decimal NonSharePoint_MP_HKD { get { if (STDSPED_GRANDTOTAL != null) { return (STDSPED_GRANDTOTAL.wMacau_HKD_NonShare) ?? 0; } else { return 0; } } }
        //public decimal NonSharePoint_MP_CNY { get { if (STDSPED_GRANDTOTAL != null) { return (STDSPED_GRANDTOTAL.wMacau_CNY_NonShare) ?? 0; } else { return 0; } } }
        //public decimal SharePoint_AUST_AUD { get { if (STDSPED_GRANDTOTAL != null) { return (STDSPED_GRANDTOTAL.wAust_AUD) ?? 0; } else { return 0; } } }
        //public decimal SharePoint_AUST_HKD { get { if (STDSPED_GRANDTOTAL != null) { return (STDSPED_GRANDTOTAL.wAust_HKD) ?? 0; } else { return 0; } } }
        //public decimal SharePoint_AUST_CNY { get { if (STDSPED_GRANDTOTAL != null) { return (STDSPED_GRANDTOTAL.wAust_CNY) ?? 0; } else { return 0; } } }

        #region OP#6473
        #region 澳門 <> 馬尼拉 <> 越南 HKD
        private decimal _CurSharePoint_HKD;
        public decimal CurSharePoint_HKD { get { return _CurSharePoint_HKD; } set { Set(() => CurSharePoint_HKD, ref _CurSharePoint_HKD, value); } }

        private decimal _CurTelbPoint_HKD;
        public decimal CurTelbPoint_HKD { get { return _CurTelbPoint_HKD; } set { Set(() => CurTelbPoint_HKD, ref _CurTelbPoint_HKD, value); } }

        private decimal _CurMthPoint_HKD;
        public decimal CurMthPoint_HKD { get { return _CurMthPoint_HKD; } set { Set(() => CurMthPoint_HKD, ref _CurMthPoint_HKD, value); } }

        private decimal _CurNonSharePoint_HKD;
        public decimal CurNonSharePoint_HKD { get { return _CurNonSharePoint_HKD; } set { Set(() => CurNonSharePoint_HKD, ref _CurNonSharePoint_HKD, value); } }

        private decimal _SharePoint_HKD;
        public decimal SharePoint_HKD { get { return _SharePoint_HKD; } set { Set(() => SharePoint_HKD, ref _SharePoint_HKD, value); } }

        private decimal _TelbPoint_HKD;
        public decimal TelbPoint_HKD { get { return _TelbPoint_HKD; } set { Set(() => TelbPoint_HKD, ref _TelbPoint_HKD, value); } }

        private decimal _MthPoint_HKD;
        public decimal MthPoint_HKD { get { return _MthPoint_HKD; } set { Set(() => MthPoint_HKD, ref _MthPoint_HKD, value); } }

        private decimal _NonSharePoint_HKD;
        public decimal NonSharePoint_HKD { get { return _NonSharePoint_HKD; } set { Set(() => NonSharePoint_HKD, ref _NonSharePoint_HKD, value); } }

        private decimal _TotalSharePoint_HKD;
        public decimal TotalSharePoint_HKD { get { return _TotalSharePoint_HKD; } set { Set(() => TotalSharePoint_HKD, ref _TotalSharePoint_HKD, value); } }
        #endregion

        #region 澳門 <> 馬尼拉 <> 越南 CNY
        private decimal _CurSharePoint_CNY;
        public decimal CurSharePoint_CNY { get { return _CurSharePoint_CNY; } set { Set(() => CurSharePoint_CNY, ref _CurSharePoint_CNY, value); } }

        private decimal _CurTelbPoint_CNY;
        public decimal CurTelbPoint_CNY { get { return _CurTelbPoint_CNY; } set { Set(() => CurTelbPoint_CNY, ref _CurTelbPoint_CNY, value); } }

        private decimal _CurMthPoint_CNY;
        public decimal CurMthPoint_CNY { get { return _CurMthPoint_CNY; } set { Set(() => CurMthPoint_CNY, ref _CurMthPoint_CNY, value); } }

        private decimal _CurNonSharePoint_CNY;
        public decimal CurNonSharePoint_CNY { get { return _CurNonSharePoint_CNY; } set { Set(() => CurNonSharePoint_CNY, ref _CurNonSharePoint_CNY, value); } }

        private decimal _SharePoint_CNY;
        public decimal SharePoint_CNY { get { return _SharePoint_CNY; } set { Set(() => SharePoint_CNY, ref _SharePoint_CNY, value); } }

        private decimal _TelbPoint_CNY;
        public decimal TelbPoint_CNY { get { return _TelbPoint_CNY; } set { Set(() => TelbPoint_CNY, ref _TelbPoint_CNY, value); } }

        private decimal _MthPoint_CNY;
        public decimal MthPoint_CNY { get { return _MthPoint_CNY; } set { Set(() => MthPoint_CNY, ref _MthPoint_CNY, value); } }

        private decimal _NonSharePoint_CNY;
        public decimal NonSharePoint_CNY { get { return _NonSharePoint_CNY; } set { Set(() => NonSharePoint_CNY, ref _NonSharePoint_CNY, value); } }

        private decimal _TotalSharePoint_CNY;
        public decimal TotalSharePoint_CNY { get { return _TotalSharePoint_CNY; } set { Set(() => TotalSharePoint_CNY, ref _TotalSharePoint_CNY, value); } }
        #endregion

        #region 澳門 <> 馬尼拉 <> 越南 PHP
        private decimal _CurSharePoint_PHP;
        public decimal CurSharePoint_PHP { get { return _CurSharePoint_PHP; } set { Set(() => CurSharePoint_PHP, ref _CurSharePoint_PHP, value); } }

        private decimal _CurTelbPoint_PHP;
        public decimal CurTelbPoint_PHP { get { return _CurTelbPoint_PHP; } set { Set(() => CurTelbPoint_PHP, ref _CurTelbPoint_PHP, value); } }

        private decimal _CurMthPoint_PHP;
        public decimal CurMthPoint_PHP { get { return _CurMthPoint_PHP; } set { Set(() => CurMthPoint_PHP, ref _CurMthPoint_PHP, value); } }

        private decimal _CurNonSharePoint_PHP;
        public decimal CurNonSharePoint_PHP { get { return _CurNonSharePoint_PHP; } set { Set(() => CurNonSharePoint_PHP, ref _CurNonSharePoint_PHP, value); } }

        private decimal _SharePoint_PHP;
        public decimal SharePoint_PHP { get { return _SharePoint_PHP; } set { Set(() => SharePoint_PHP, ref _SharePoint_PHP, value); } }

        private decimal _TelbPoint_PHP;
        public decimal TelbPoint_PHP { get { return _TelbPoint_PHP; } set { Set(() => TelbPoint_PHP, ref _TelbPoint_PHP, value); } }

        private decimal _MthPoint_PHP;
        public decimal MthPoint_PHP { get { return _MthPoint_PHP; } set { Set(() => MthPoint_PHP, ref _MthPoint_PHP, value); } }

        private decimal _NonSharePoint_PHP;
        public decimal NonSharePoint_PHP { get { return _NonSharePoint_PHP; } set { Set(() => NonSharePoint_PHP, ref _NonSharePoint_PHP, value); } }

        private decimal _TotalSharePoint_PHP;
        public decimal TotalSharePoint_PHP { get { return _TotalSharePoint_PHP; } set { Set(() => TotalSharePoint_PHP, ref _TotalSharePoint_PHP, value); } }
        #endregion

        #region 澳門 <> 馬尼拉 <> 越南 TWD
        private decimal _CurSharePoint_TWD;
        public decimal CurSharePoint_TWD { get { return _CurSharePoint_TWD; } set { Set(() => CurSharePoint_TWD, ref _CurSharePoint_TWD, value); } }

        private decimal _CurTelbPoint_TWD;
        public decimal CurTelbPoint_TWD { get { return _CurTelbPoint_TWD; } set { Set(() => CurTelbPoint_TWD, ref _CurTelbPoint_TWD, value); } }

        private decimal _CurMthPoint_TWD;
        public decimal CurMthPoint_TWD { get { return _CurMthPoint_TWD; } set { Set(() => CurMthPoint_TWD, ref _CurMthPoint_TWD, value); } }

        private decimal _CurNonSharePoint_TWD;
        public decimal CurNonSharePoint_TWD { get { return _CurNonSharePoint_TWD; } set { Set(() => CurNonSharePoint_TWD, ref _CurNonSharePoint_TWD, value); } }

        private decimal _SharePoint_TWD;
        public decimal SharePoint_TWD { get { return _SharePoint_TWD; } set { Set(() => SharePoint_TWD, ref _SharePoint_TWD, value); } }

        private decimal _TelbPoint_TWD;
        public decimal TelbPoint_TWD { get { return _TelbPoint_TWD; } set { Set(() => TelbPoint_TWD, ref _TelbPoint_TWD, value); } }

        private decimal _MthPoint_TWD;
        public decimal MthPoint_TWD { get { return _MthPoint_TWD; } set { Set(() => MthPoint_TWD, ref _MthPoint_TWD, value); } }

        private decimal _NonSharePoint_TWD;
        public decimal NonSharePoint_TWD { get { return _NonSharePoint_TWD; } set { Set(() => NonSharePoint_TWD, ref _NonSharePoint_TWD, value); } }

        private decimal _TotalSharePoint_TWD;
        public decimal TotalSharePoint_TWD { get { return _TotalSharePoint_TWD; } set { Set(() => TotalSharePoint_TWD, ref _TotalSharePoint_TWD, value); } }
        #endregion

        #region 澳洲 AUD
        private decimal _CurSharePoint_AUST_AUD;
        public decimal CurSharePoint_AUST_AUD { get { return _CurSharePoint_AUST_AUD; } set { Set(() => CurSharePoint_AUST_AUD, ref _CurSharePoint_AUST_AUD, value); } }

        private decimal _CurTelbPoint_AUST_AUD;
        public decimal CurTelbPoint_AUST_AUD { get { return _CurTelbPoint_AUST_AUD; } set { Set(() => CurTelbPoint_AUST_AUD, ref _CurTelbPoint_AUST_AUD, value); } }

        private decimal _CurMthPoint_AUST_AUD;
        public decimal CurMthPoint_AUST_AUD { get { return _CurMthPoint_AUST_AUD; } set { Set(() => CurMthPoint_AUST_AUD, ref _CurMthPoint_AUST_AUD, value); } }

        private decimal _CurNonSharePoint_AUST_AUD;
        public decimal CurNonSharePoint_AUST_AUD { get { return _CurNonSharePoint_AUST_AUD; } set { Set(() => CurNonSharePoint_AUST_AUD, ref _CurNonSharePoint_AUST_AUD, value); } }

        private decimal _SharePoint_AUST_AUD;
        public decimal SharePoint_AUST_AUD { get { return _SharePoint_AUST_AUD; } set { Set(() => SharePoint_AUST_AUD, ref _SharePoint_AUST_AUD, value); } }

        private decimal _TelbPoint_AUST_AUD;
        public decimal TelbPoint_AUST_AUD { get { return _TelbPoint_AUST_AUD; } set { Set(() => TelbPoint_AUST_AUD, ref _TelbPoint_AUST_AUD, value); } }

        private decimal _MthPoint_AUST_AUD;
        public decimal MthPoint_AUST_AUD { get { return _MthPoint_AUST_AUD; } set { Set(() => MthPoint_AUST_AUD, ref _MthPoint_AUST_AUD, value); } }

        private decimal _NonSharePoint_AUST_AUD;
        public decimal NonSharePoint_AUST_AUD { get { return _NonSharePoint_AUST_AUD; } set { Set(() => NonSharePoint_AUST_AUD, ref _NonSharePoint_AUST_AUD, value); } }

        private decimal _TotalSharePoint_AUST_AUD;
        public decimal TotalSharePoint_AUST_AUD { get { return _TotalSharePoint_AUST_AUD; } set { Set(() => TotalSharePoint_AUST_AUD, ref _TotalSharePoint_AUST_AUD, value); } }
        #endregion

        #region 澳洲 HKD
        private decimal _CurSharePoint_AUST_HKD;
        public decimal CurSharePoint_AUST_HKD { get { return _CurSharePoint_AUST_HKD; } set { Set(() => CurSharePoint_AUST_HKD, ref _CurSharePoint_AUST_HKD, value); } }

        private decimal _CurTelbPoint_AUST_HKD;
        public decimal CurTelbPoint_AUST_HKD { get { return _CurTelbPoint_AUST_HKD; } set { Set(() => CurTelbPoint_AUST_HKD, ref _CurTelbPoint_AUST_HKD, value); } }

        private decimal _CurMthPoint_AUST_HKD;
        public decimal CurMthPoint_AUST_HKD { get { return _CurMthPoint_AUST_HKD; } set { Set(() => CurMthPoint_AUST_HKD, ref _CurMthPoint_AUST_HKD, value); } }

        private decimal _CurNonSharePoint_AUST_HKD;
        public decimal CurNonSharePoint_AUST_HKD { get { return _CurNonSharePoint_AUST_HKD; } set { Set(() => CurNonSharePoint_AUST_HKD, ref _CurNonSharePoint_AUST_HKD, value); } }

        private decimal _SharePoint_AUST_HKD;
        public decimal SharePoint_AUST_HKD { get { return _SharePoint_AUST_HKD; } set { Set(() => SharePoint_AUST_HKD, ref _SharePoint_AUST_HKD, value); } }

        private decimal _TelbPoint_AUST_HKD;
        public decimal TelbPoint_AUST_HKD { get { return _TelbPoint_AUST_HKD; } set { Set(() => TelbPoint_AUST_HKD, ref _TelbPoint_AUST_HKD, value); } }

        private decimal _MthPoint_AUST_HKD;
        public decimal MthPoint_AUST_HKD { get { return _MthPoint_AUST_HKD; } set { Set(() => MthPoint_AUST_HKD, ref _MthPoint_AUST_HKD, value); } }

        private decimal _NonSharePoint_AUST_HKD;
        public decimal NonSharePoint_AUST_HKD { get { return _NonSharePoint_AUST_HKD; } set { Set(() => NonSharePoint_AUST_HKD, ref _NonSharePoint_AUST_HKD, value); } }

        private decimal _TotalSharePoint_AUST_HKD;
        public decimal TotalSharePoint_AUST_HKD { get { return _TotalSharePoint_AUST_HKD; } set { Set(() => TotalSharePoint_AUST_HKD, ref _TotalSharePoint_AUST_HKD, value); } }
        #endregion

        #region 澳洲 CNY
        private decimal _CurSharePoint_AUST_CNY;
        public decimal CurSharePoint_AUST_CNY { get { return _CurSharePoint_AUST_CNY; } set { Set(() => CurSharePoint_AUST_CNY, ref _CurSharePoint_AUST_CNY, value); } }

        private decimal _CurTelbPoint_AUST_CNY;
        public decimal CurTelbPoint_AUST_CNY { get { return _CurTelbPoint_AUST_CNY; } set { Set(() => CurTelbPoint_AUST_CNY, ref _CurTelbPoint_AUST_CNY, value); } }

        private decimal _CurMthPoint_AUST_CNY;
        public decimal CurMthPoint_AUST_CNY { get { return _CurMthPoint_AUST_CNY; } set { Set(() => CurMthPoint_AUST_CNY, ref _CurMthPoint_AUST_CNY, value); } }

        private decimal _CurNonSharePoint_AUST_CNY;
        public decimal CurNonSharePoint_AUST_CNY { get { return _CurNonSharePoint_AUST_CNY; } set { Set(() => CurNonSharePoint_AUST_CNY, ref _CurNonSharePoint_AUST_CNY, value); } }

        private decimal _SharePoint_AUST_CNY;
        public decimal SharePoint_AUST_CNY { get { return _SharePoint_AUST_CNY; } set { Set(() => SharePoint_AUST_CNY, ref _SharePoint_AUST_CNY, value); } }

        private decimal _TelbPoint_AUST_CNY;
        public decimal TelbPoint_AUST_CNY { get { return _TelbPoint_AUST_CNY; } set { Set(() => TelbPoint_AUST_CNY, ref _TelbPoint_AUST_CNY, value); } }

        private decimal _MthPoint_AUST_CNY;
        public decimal MthPoint_AUST_CNY { get { return _MthPoint_AUST_CNY; } set { Set(() => MthPoint_AUST_CNY, ref _MthPoint_AUST_CNY, value); } }

        private decimal _NonSharePoint_AUST_CNY;
        public decimal NonSharePoint_AUST_CNY { get { return _NonSharePoint_AUST_CNY; } set { Set(() => NonSharePoint_AUST_CNY, ref _NonSharePoint_AUST_CNY, value); } }

        private decimal _TotalSharePoint_AUST_CNY;
        public decimal TotalSharePoint_AUST_CNY { get { return _TotalSharePoint_AUST_CNY; } set { Set(() => TotalSharePoint_AUST_CNY, ref _TotalSharePoint_AUST_CNY, value); } }
        #endregion

        #region 韓國 KRW
        private decimal _CurSharePoint_KOR_KRW;
        public decimal CurSharePoint_KOR_KRW { get { return _CurSharePoint_KOR_KRW; } set { Set(() => CurSharePoint_KOR_KRW, ref _CurSharePoint_KOR_KRW, value); } }

        private decimal _CurTelbPoint_KOR_KRW;
        public decimal CurTelbPoint_KOR_KRW { get { return _CurTelbPoint_KOR_KRW; } set { Set(() => CurTelbPoint_KOR_KRW, ref _CurTelbPoint_KOR_KRW, value); } }

        private decimal _CurMthPoint_KOR_KRW;
        public decimal CurMthPoint_KOR_KRW { get { return _CurMthPoint_KOR_KRW; } set { Set(() => CurMthPoint_KOR_KRW, ref _CurMthPoint_KOR_KRW, value); } }

        private decimal _CurNonSharePoint_KOR_KRW;
        public decimal CurNonSharePoint_KOR_KRW { get { return _CurNonSharePoint_KOR_KRW; } set { Set(() => CurNonSharePoint_KOR_KRW, ref _CurNonSharePoint_KOR_KRW, value); } }

        private decimal _SharePoint_KOR_KRW;
        public decimal SharePoint_KOR_KRW { get { return _SharePoint_KOR_KRW; } set { Set(() => SharePoint_KOR_KRW, ref _SharePoint_KOR_KRW, value); } }

        private decimal _TelbPoint_KOR_KRW;
        public decimal TelbPoint_KOR_KRW { get { return _TelbPoint_KOR_KRW; } set { Set(() => TelbPoint_KOR_KRW, ref _TelbPoint_KOR_KRW, value); } }

        private decimal _MthPoint_KOR_KRW;
        public decimal MthPoint_KOR_KRW { get { return _MthPoint_KOR_KRW; } set { Set(() => MthPoint_KOR_KRW, ref _MthPoint_KOR_KRW, value); } }

        private decimal _NonSharePoint_KOR_KRW;
        public decimal NonSharePoint_KOR_KRW { get { return _NonSharePoint_KOR_KRW; } set { Set(() => NonSharePoint_KOR_KRW, ref _NonSharePoint_KOR_KRW, value); } }

        private decimal _TotalSharePoint_KOR_KRW;
        public decimal TotalSharePoint_KOR_KRW { get { return _TotalSharePoint_KOR_KRW; } set { Set(() => TotalSharePoint_KOR_KRW, ref _TotalSharePoint_KOR_KRW, value); } }
        #endregion

        #region 韓國 CNY
        private decimal _CurSharePoint_KOR_CNY;
        public decimal CurSharePoint_KOR_CNY { get { return _CurSharePoint_KOR_CNY; } set { Set(() => CurSharePoint_KOR_CNY, ref _CurSharePoint_KOR_CNY, value); } }

        private decimal _CurTelbPoint_KOR_CNY;
        public decimal CurTelbPoint_KOR_CNY { get { return _CurTelbPoint_KOR_CNY; } set { Set(() => CurTelbPoint_KOR_CNY, ref _CurTelbPoint_KOR_CNY, value); } }

        private decimal _CurMthPoint_KOR_CNY;
        public decimal CurMthPoint_KOR_CNY { get { return _CurMthPoint_KOR_CNY; } set { Set(() => CurMthPoint_KOR_CNY, ref _CurMthPoint_KOR_CNY, value); } }

        private decimal _CurNonSharePoint_KOR_CNY;
        public decimal CurNonSharePoint_KOR_CNY { get { return _CurNonSharePoint_KOR_CNY; } set { Set(() => CurNonSharePoint_KOR_CNY, ref _CurNonSharePoint_KOR_CNY, value); } }

        private decimal _SharePoint_KOR_CNY;
        public decimal SharePoint_KOR_CNY { get { return _SharePoint_KOR_CNY; } set { Set(() => SharePoint_KOR_CNY, ref _SharePoint_KOR_CNY, value); } }

        private decimal _TelbPoint_KOR_CNY;
        public decimal TelbPoint_KOR_CNY { get { return _TelbPoint_KOR_CNY; } set { Set(() => TelbPoint_KOR_CNY, ref _TelbPoint_KOR_CNY, value); } }

        private decimal _MthPoint_KOR_CNY;
        public decimal MthPoint_KOR_CNY { get { return _MthPoint_KOR_CNY; } set { Set(() => MthPoint_KOR_CNY, ref _MthPoint_KOR_CNY, value); } }

        private decimal _NonSharePoint_KOR_CNY;
        public decimal NonSharePoint_KOR_CNY { get { return _NonSharePoint_KOR_CNY; } set { Set(() => NonSharePoint_KOR_CNY, ref _NonSharePoint_KOR_CNY, value); } }

        private decimal _TotalSharePoint_KOR_CNY;
        public decimal TotalSharePoint_KOR_CNY { get { return _TotalSharePoint_KOR_CNY; } set { Set(() => TotalSharePoint_KOR_CNY, ref _TotalSharePoint_KOR_CNY, value); } }
        #endregion

        #region 消費匯率 & 平均匯率
        private decimal __CNY_To_HKD_Rate;
        public decimal CNY_To_HKD_Rate {
            get { return __CNY_To_HKD_Rate; }
            set { Set(() => CNY_To_HKD_Rate, ref __CNY_To_HKD_Rate, value); }
        }

        private decimal __CNY_To_PHP_Rate;
        public decimal CNY_To_PHP_Rate {
            get { return __CNY_To_PHP_Rate; }
            set { Set(() => CNY_To_PHP_Rate, ref __CNY_To_PHP_Rate, value); }
        }

        private decimal __HKD_To_PHP_Rate;
        public decimal HKD_To_PHP_Rate {
            get { return __HKD_To_PHP_Rate; }
            set { Set(() => HKD_To_PHP_Rate, ref __HKD_To_PHP_Rate, value); }
        }

        private decimal __CNY_To_AUD_Rate;
        public decimal CNY_To_AUD_Rate {
            get { return __CNY_To_AUD_Rate; }
            set { Set(() => CNY_To_AUD_Rate, ref __CNY_To_AUD_Rate, value); }
        }

        private decimal __CNY_To_KRW_Rate;
        public decimal CNY_To_KRW_Rate {
            get { return __CNY_To_KRW_Rate; }
            set { Set(() => CNY_To_KRW_Rate, ref __CNY_To_KRW_Rate, value); }
        }

        private decimal __HKD_To_AUD_Rate;
        public decimal HKD_To_AUD_Rate {
            get { return __HKD_To_AUD_Rate; }
            set { Set(() => HKD_To_AUD_Rate, ref __HKD_To_AUD_Rate, value); }
        }

        private decimal __HKD_To_KRW_Rate;
        public decimal HKD_To_KRW_Rate {
            get { return __HKD_To_KRW_Rate; }
            set { Set(() => HKD_To_KRW_Rate, ref __HKD_To_KRW_Rate, value); }
        }

        private decimal __PHP_To_AUD_Rate;
        public decimal PHP_To_AUD_Rate {
            get { return __PHP_To_AUD_Rate; }
            set { Set(() => PHP_To_AUD_Rate, ref __PHP_To_AUD_Rate, value); }
        }

        private decimal __PHP_To_KRW_Rate;
        public decimal PHP_To_KRW_Rate {
            get { return __PHP_To_KRW_Rate; }
            set { Set(() => PHP_To_KRW_Rate, ref __PHP_To_KRW_Rate, value); }
        }

        private decimal __HKD_To_TWD_Rate;
        public decimal HKD_To_TWD_Rate {
            get { return __HKD_To_TWD_Rate; }
            set { Set(() => HKD_To_TWD_Rate, ref __HKD_To_TWD_Rate, value); }
        }

        private decimal __PHP_To_TWD_Rate;
        public decimal PHP_To_TWD_Rate {
            get { return __PHP_To_TWD_Rate; }
            set { Set(() => PHP_To_TWD_Rate, ref __PHP_To_TWD_Rate, value); }
        }

        private decimal __TWD_To_AUD_Rate;
        public decimal TWD_To_AUD_Rate {
            get { return __TWD_To_AUD_Rate; }
            set { Set(() => TWD_To_AUD_Rate, ref __TWD_To_AUD_Rate, value); }
        }

        private decimal __TWD_To_KRW_Rate;
        public decimal TWD_To_KRW_Rate {
            get { return __TWD_To_KRW_Rate; }
            set { Set(() => TWD_To_KRW_Rate, ref __TWD_To_KRW_Rate, value); }
        }
        #endregion
        #endregion

        private decimal __OutstandingPoints;
        public decimal OutstandingPoints {
            get { return __OutstandingPoints; }
            set { Set(() => OutstandingPoints, ref __OutstandingPoints, value); }
        }

        private string __pCurrCode;
        public string pCurrCode {
            get { return __pCurrCode; }
            set { Set(() => pCurrCode, ref __pCurrCode, value); }
        }

        private decimal __ExpAmount;
        public decimal ExpAmount {
            get { return __ExpAmount; }
            set { Set(() => ExpAmount, ref __ExpAmount, value); }
        }

        private Visibility _VisTick = Visibility.Collapsed;
        public Visibility VisTick {
            get { return _VisTick; }
            set { Set(() => VisTick, ref _VisTick, value); }
        }

        private Visibility _VisCross = Visibility.Collapsed;
        public Visibility VisCross {
            get { return _VisCross; }
            set { Set(() => VisCross, ref _VisCross, value); }
        }

        private bool __IsCommBusy;
        public bool IsCommBusy { get { return __IsCommBusy; } set { Set(() => IsCommBusy, ref __IsCommBusy, value); } }
        #endregion getter and setter

        public List<Share.Models.CurrencyModel> CurrList {
            get {
                return SysInfo.CurrencyList.OrderBy(p => p.wCurrCode).ToList();
            }
        }

        #region ICommand

        public RelayCommand SearchCommand { get; set; }

        private RelayCommand _calculateCommand;
        public RelayCommand CalculateCommand {
            get {
                if (_calculateCommand == null) {
                    _calculateCommand = new RelayCommand(OnCalculate);
                }
                return _calculateCommand;
            }
        }

        public RelayCommand ShowDtl_Command { get; set; }

        public RelayCommand<object> PopPageCommand { get; set; }

        #endregion ICommand

        #region functions
        public async void OnSearchData() {
            IsBusy = true;
            VisFoodDrinkV2 = VisFoodDrinkV2Dtl = VisFoodDrinkV1 = Visibility.Collapsed;
            int _newFormatPeriod = 201512;
            //int _newFormatPeriod = 201510;

            MthExpFxRateStr = string.Format(Lang.txtExpFxRate, UcDateVM.wMonth);
            MthAvgFxRateStr = string.Format(Lang.txtAvgFxRate, UcDateVM.wMonth);

            try {
                int _yearMthNum = Int32.Parse(UcDateVM.wYearMth);
                if (_yearMthNum < _newFormatPeriod && TypeKey.Equals("AGENT")) {
                    VisFoodDrinkV1 = Visibility.Visible;
                    GetFoodDrinkBalSummaryRp _fdbsRp = new GetFoodDrinkBalSummaryRp();
                    _fdbsRp = await __repository.GetFoodDrinkBalSummaryAsync(new GetFoodDrinkBalSummaryRt() {
                        pCompNo = LoginInfo.wCompNo,
                        pYearMth = UcDateVM.wYearMth,
                        pAgentCodeIn = AgentCodeIn,
                        pLineGrp = LoginInfo.wLineGrp,
                        pTranType = "H",
                        pIsSummary = "Y",
                        pCreateRec = "Y",
                        pTryRunMode = "1",
                        pLocationGrp = "ALL",
                        pGlobalPointFxRate = 1,
                        pFxRate_ForeignToHKD = 0,
                        pCurrFxRateLst = null,
                        pUpdBy = LoginInfo.wUserRid,
                    });
                    FoodDrinkBalSummaryResult = _fdbsRp.wLst.ToList();
                } else if (_yearMthNum >= _newFormatPeriod || new List<string> { "STORE", "STOREC" }.Contains(this.TypeKey)) {
                    VisFoodDrinkV2 = Visibility.Visible;
                    GetFoodDrinkBalSummary_V2Rp _fdbsRp = new GetFoodDrinkBalSummary_V2Rp();
                    _fdbsRp = await __repository.GetFoodDrinkBalSummary_V2Async(new GetFoodDrinkBalSummary_V2Rt() {
                        pCompNo = LoginInfo.wCompNo,
                        pYearMth = UcDateVM.wYearMth,
                        pAgentCodeIn = AgentCodeIn,
                        pLineGrp = LoginInfo.wLineGrp,
                        pTranType = "H",
                        pIsSummary = "Y",
                        pCreateRec = "Y",
                        pTryRunMode = "1",
                        pLocationGrp = "ALL",
                        pGlobalPointFxRate = 1,
                        pFxRate_ForeignToHKD = 0,
                        pCurrFxRateLst = null,
                        pUpdBy = LoginInfo.wUserRid,
                    });
                    FoodDrinkBalSummary_V2Result = _fdbsRp.wLst.ToList();

                    //Get deduct transaction data
                    GetSettleTranDtlSumDeduct_BaseRp _gstdsdRp = new GetSettleTranDtlSumDeduct_BaseRp();
                    _gstdsdRp = await __repository.GetSettleTranDtlSumDeduct_BaseAsync(new GetSettleTranDtlSumDeduct_BaseRt() {
                        pYearMth = UcDateVM.wYearMth,
                        pAgentCodeIn = AgentCodeIn,
                        pTryRunMode = "Y"
                    });
                    SettleTranDtlSumDeduct_BaseResult = _gstdsdRp.wLst.Where(w => w.wDataType == "POINT").ToList();

                    //Get grand total amount
                    //GetSettleTranDtlSumPointExpDtl_BaseRp _gstdspeRp = new GetSettleTranDtlSumPointExpDtl_BaseRp();
                    //_gstdspeRp = await __repository.GetSettleTranDtlSumPointExpDtl_BaseAsync(new GetSettleTranDtlSumPointExpDtl_BaseRt() {
                    //	pYearMth = UcDateVM.wYearMth,
                    //	pAgentCodeIn = AgentCodeIn,
                    //	pTryRunMode = "Y"
                    //});
                    //SettleTranDtlSumPointExpDtl_BaseResult = _gstdspeRp.wLst.ToList();

                    GetBFPointSummary_ByAgentCodeInRp _bfPointRp = new GetBFPointSummary_ByAgentCodeInRp();
                    _bfPointRp = await __repository.GetBFPointSummary_ByAgentCodeIn(new GetBFPointSummary_ByAgentCodeInRt() {
                        pAgentCodeIn = AgentCodeIn,
                        pYear = UcDateVM.wYear,
                        pMonth = UcDateVM.wMonth
                    });
                    BFPointSummary_ByAgentCodeInResult = _bfPointRp.wLst.ToList();
                    SetBFPointSummary_Info();

                    GetMthEndCurrListRp _mthCurrRp = new GetMthEndCurrListRp();
                    _mthCurrRp = await __repository.GetMthEndCurrList(new GetMthEndCurrListRt() {
                        pYearMth = UcDateVM.wYearMth
                    });
                    GetMthEndCurrListResult = _mthCurrRp.wLst.ToList();
                    SetMthEndCurrFxRate();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message ?? "");
            } finally {
                IsBusy = false;
            }

            IsCommBusy = true;
            try {
                GetAgentPointAndCommByYearMthRp _pointCommRp = new GetAgentPointAndCommByYearMthRp();
                _pointCommRp = await __repository.GetAgentPointAndCommByYearMthAsync(new GetAgentPointAndCommByYearMthRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pYearMth = UcDateVM.wYearMth
                });
                AgentPointAndCommByYearMthResult = _pointCommRp.wLst.ToList();

                //GetSettleTranCommSummaryRp _stcRp = new GetSettleTranCommSummaryRp();
                //_stcRp = await __repository.GetSettleTranCommSummaryAsync(new GetSettleTranCommSummaryRt() {
                //	pYearMth = UcDateVM.wYearMth,
                //	pAgentCodeIn = AgentCodeIn,
                //	pLineGrp = LoginInfo.wLineGrp,
                //});
                //SettleTranCommSummaryResult = _stcRp.wLst.ToList();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message ?? "");
            } finally {
                IsCommBusy = false;
            }
        }

        private void Raise_FoodDrinkBalSummaryInfo() {
            RaisePropertyChanged("FDBS_Bonus");
            RaisePropertyChanged("FDBS_MthIntDrink");
            RaisePropertyChanged("FDBS_BFDrink");
            RaisePropertyChanged("FDBS_CurTotDrink");
            RaisePropertyChanged("FDBS_BFExp");
            RaisePropertyChanged("FDBS_CurTotExp");
            RaisePropertyChanged("FDBS_CurTotExp_Card");
            RaisePropertyChanged("FDBS_ExpRemain");
            RaisePropertyChanged("FDBS_DrinkRemain");
            RaisePropertyChanged("FDBS_HPoint");
            RaisePropertyChanged("FDBS_HComm");
            RaisePropertyChanged("FDBS_Total");
        }

        private void Raise_FoodDrinkBalSummary_V2Info() {
            RaisePropertyChanged("FDBS_V2_BONUS_POINT");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT");
            RaisePropertyChanged("FDBS_V2_BF_POINT");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT");
            RaisePropertyChanged("FDBS_V2_BF_EXP");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD");
            RaisePropertyChanged("FDBS_V2_EXP_REMAIN");
            RaisePropertyChanged("FDBS_V2_POINT_REMAIN");

        }

        //private void Raise_SettleTranDtlSumPointExpDtl_Info() {
        //	RaisePropertyChanged("STDSPED_GRANDTOTAL");
        //	RaisePropertyChanged("SharePoint_MP_HKD");
        //	RaisePropertyChanged("SharePoint_MP_CNY");
        //	RaisePropertyChanged("SharePoint_MP_PHP");
        //	RaisePropertyChanged("NonSharePoint_MP_HKD");
        //	RaisePropertyChanged("NonSharePoint_MP_CNY");
        //	RaisePropertyChanged("SharePoint_AUST_AUD");
        //	RaisePropertyChanged("SharePoint_AUST_HKD");
        //	RaisePropertyChanged("SharePoint_AUST_CNY");
        //}

        private void SetBFPointSummary_Info() {
            if (BFPointSummary_ByAgentCodeInResult != null) {
                var _ShareList = new string[] { "NORMAL", "FREE_POINT", "CURRENT_POINT", "BF_POINT" };
                var _TelbList = new string[] { "TELEBET_POINT", "BF_TELB_POINT" };

                #region 澳門 <> 馬尼拉 <> 越南 HKD
                CurSharePoint_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wHKD_Point).GetValueOrDefault();
                CurTelbPoint_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wHKD_Point).GetValueOrDefault();
                CurMthPoint_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wHKD_Point).GetValueOrDefault();
                CurNonSharePoint_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wHKD_Point).GetValueOrDefault();
                SharePoint_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wHKD_Point).GetValueOrDefault();
                TelbPoint_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wHKD_Point).GetValueOrDefault();
                MthPoint_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wHKD_Point).GetValueOrDefault();
                NonSharePoint_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wHKD_Point).GetValueOrDefault();
                TotalSharePoint_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wDrinkGrp == 0).Sum(s => s.wHKD_Point).GetValueOrDefault();
                #endregion

                #region 澳門 <> 馬尼拉 <> 越南 CNY
                CurSharePoint_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wCNY_Point).GetValueOrDefault();
                CurTelbPoint_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wCNY_Point).GetValueOrDefault();
                CurMthPoint_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wCNY_Point).GetValueOrDefault();
                CurNonSharePoint_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wCNY_Point).GetValueOrDefault();
                SharePoint_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wCNY_Point).GetValueOrDefault();
                TelbPoint_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wCNY_Point).GetValueOrDefault();
                MthPoint_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wCNY_Point).GetValueOrDefault();
                NonSharePoint_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wCNY_Point).GetValueOrDefault();
                TotalSharePoint_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wDrinkGrp == 0).Sum(s => s.wCNY_Point).GetValueOrDefault();
                #endregion

                #region 澳門 <> 馬尼拉 <> 越南 PHP
                CurSharePoint_PHP = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wPHP_Point).GetValueOrDefault();
                CurTelbPoint_PHP = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wPHP_Point).GetValueOrDefault();
                CurMthPoint_PHP = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wPHP_Point).GetValueOrDefault();
                CurNonSharePoint_PHP = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wPHP_Point).GetValueOrDefault();
                SharePoint_PHP = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wPHP_Point).GetValueOrDefault();
                TelbPoint_PHP = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wPHP_Point).GetValueOrDefault();
                MthPoint_PHP = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wPHP_Point).GetValueOrDefault();
                NonSharePoint_PHP = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wPHP_Point).GetValueOrDefault();
                TotalSharePoint_PHP = BFPointSummary_ByAgentCodeInResult.Where(x => x.wDrinkGrp == 0).Sum(s => s.wPHP_Point).GetValueOrDefault();
                #endregion

                #region 澳門 <> 馬尼拉 <> 越南 TWD
                CurSharePoint_TWD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wTWD_Point).GetValueOrDefault();
                CurTelbPoint_TWD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wTWD_Point).GetValueOrDefault();
                CurMthPoint_TWD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wTWD_Point).GetValueOrDefault();
                CurNonSharePoint_TWD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wTWD_Point).GetValueOrDefault();
                SharePoint_TWD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wTWD_Point).GetValueOrDefault();
                TelbPoint_TWD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wTWD_Point).GetValueOrDefault();
                MthPoint_TWD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wTWD_Point).GetValueOrDefault();
                NonSharePoint_TWD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wTWD_Point).GetValueOrDefault();
                TotalSharePoint_TWD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wDrinkGrp == 0).Sum(s => s.wTWD_Point).GetValueOrDefault();
                #endregion

                #region 澳洲 AUD
                CurSharePoint_AUST_AUD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wAUD_AustPoint).GetValueOrDefault();
                CurTelbPoint_AUST_AUD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wAUD_AustPoint).GetValueOrDefault();
                CurMthPoint_AUST_AUD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wAUD_AustPoint).GetValueOrDefault();
                CurNonSharePoint_AUST_AUD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wAUD_AustPoint).GetValueOrDefault();
                SharePoint_AUST_AUD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wAUD_AustPoint).GetValueOrDefault();
                TelbPoint_AUST_AUD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wAUD_AustPoint).GetValueOrDefault();
                MthPoint_AUST_AUD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wAUD_AustPoint).GetValueOrDefault();
                NonSharePoint_AUST_AUD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wAUD_AustPoint).GetValueOrDefault();
                TotalSharePoint_AUST_AUD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wDrinkGrp == 0).Sum(s => s.wAUD_AustPoint).GetValueOrDefault();
                #endregion

                #region 澳洲 HKD
                CurSharePoint_AUST_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wHKD_AustPoint).GetValueOrDefault();
                CurTelbPoint_AUST_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wHKD_AustPoint).GetValueOrDefault();
                CurMthPoint_AUST_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wHKD_AustPoint).GetValueOrDefault();
                CurNonSharePoint_AUST_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wHKD_AustPoint).GetValueOrDefault();
                SharePoint_AUST_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wHKD_AustPoint).GetValueOrDefault();
                TelbPoint_AUST_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wHKD_AustPoint).GetValueOrDefault();
                MthPoint_AUST_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wHKD_AustPoint).GetValueOrDefault();
                NonSharePoint_AUST_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wHKD_AustPoint).GetValueOrDefault();
                TotalSharePoint_AUST_HKD = BFPointSummary_ByAgentCodeInResult.Where(x => x.wDrinkGrp == 0).Sum(s => s.wHKD_AustPoint).GetValueOrDefault();
                #endregion

                #region 澳洲 CNY
                CurSharePoint_AUST_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wCNY_AustPoint).GetValueOrDefault();
                CurTelbPoint_AUST_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wCNY_AustPoint).GetValueOrDefault();
                CurMthPoint_AUST_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wCNY_AustPoint).GetValueOrDefault();
                CurNonSharePoint_AUST_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wCNY_AustPoint).GetValueOrDefault();
                SharePoint_AUST_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wCNY_AustPoint).GetValueOrDefault();
                TelbPoint_AUST_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wCNY_AustPoint).GetValueOrDefault();
                MthPoint_AUST_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wCNY_AustPoint).GetValueOrDefault();
                NonSharePoint_AUST_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wCNY_AustPoint).GetValueOrDefault();
                TotalSharePoint_AUST_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wDrinkGrp == 0).Sum(s => s.wCNY_AustPoint).GetValueOrDefault();
                #endregion

                #region 韓國 KRW
                CurSharePoint_KOR_KRW = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wKRW_KorPoint).GetValueOrDefault();
                CurTelbPoint_KOR_KRW = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wKRW_KorPoint).GetValueOrDefault();
                CurMthPoint_KOR_KRW = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wKRW_KorPoint).GetValueOrDefault();
                CurNonSharePoint_KOR_KRW = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wKRW_KorPoint).GetValueOrDefault();
                SharePoint_KOR_KRW = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wKRW_KorPoint).GetValueOrDefault();
                TelbPoint_KOR_KRW = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wKRW_KorPoint).GetValueOrDefault();
                MthPoint_KOR_KRW = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wKRW_KorPoint).GetValueOrDefault();
                NonSharePoint_KOR_KRW = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wKRW_KorPoint).GetValueOrDefault();
                TotalSharePoint_KOR_KRW = BFPointSummary_ByAgentCodeInResult.Where(x => x.wDrinkGrp == 0).Sum(s => s.wKRW_KorPoint).GetValueOrDefault();
                #endregion

                #region 韓國 CNY
                CurSharePoint_KOR_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wCNY_KorPoint).GetValueOrDefault();
                CurTelbPoint_KOR_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wCNY_KorPoint).GetValueOrDefault();
                CurMthPoint_KOR_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wCNY_KorPoint).GetValueOrDefault();
                CurNonSharePoint_KOR_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod == UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wCNY_KorPoint).GetValueOrDefault();
                SharePoint_KOR_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _ShareList.Contains(x.wPointType)).Sum(s => s.wCNY_KorPoint).GetValueOrDefault();
                TelbPoint_KOR_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && _TelbList.Contains(x.wPointType)).Sum(s => s.wCNY_KorPoint).GetValueOrDefault();
                MthPoint_KOR_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 0 && x.wPointType == "MTHINT_POINT").Sum(s => s.wCNY_KorPoint).GetValueOrDefault();
                NonSharePoint_KOR_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wExpirePeriod != UcDateVM.wYearMth && x.wDrinkGrp == 1).Sum(s => s.wCNY_KorPoint).GetValueOrDefault();
                TotalSharePoint_KOR_CNY = BFPointSummary_ByAgentCodeInResult.Where(x => x.wDrinkGrp == 0).Sum(s => s.wCNY_KorPoint).GetValueOrDefault();
                #endregion
            }
        }

        private void SetMthEndCurrFxRate() {
            if (GetMthEndCurrListResult != null) {
                CNY_To_HKD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                CNY_To_PHP_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == "PHP").Select(s => s.wFxRateDivide).FirstOrDefault();
                HKD_To_PHP_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == "PHP").Select(s => s.wFxRateDivide).FirstOrDefault();

                CNY_To_AUD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == "AUD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                CNY_To_KRW_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == "KRW").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                HKD_To_AUD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == "AUD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                HKD_To_KRW_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == "KRW").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                PHP_To_AUD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == "AUD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                PHP_To_KRW_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == "KRW").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                HKD_To_TWD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == "TWD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                PHP_To_TWD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == "TWD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                TWD_To_AUD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "TWD" && x.wToCurrCode == "AUD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                TWD_To_KRW_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "TWD" && x.wToCurrCode == "KRW").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
            }
        }

        public void OnCalculate() {
            if (string.IsNullOrEmpty(pCurrCode)) {
                ShowMessage(DialogType.Information, Lang.global_msgMissSearchData);
            } else {
                if (GetMthEndCurrListResult != null) {
                    decimal pFxRate_HKD;
                    decimal pFxRate_CNY;
                    decimal pFxRate_PHP;
                    decimal pFxRate_AUD;
                    decimal pFxRate_KRW;

                    pFxRate_HKD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_CNY = GetMthEndCurrListResult.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_PHP = GetMthEndCurrListResult.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_AUD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "AUD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_KRW = GetMthEndCurrListResult.Where(x => x.wCurrCode == "KRW" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();

                    OutstandingPoints =
                    BFPointSummary_ByAgentCodeInResult.Sum(s => s.wHKD_Point + s.wHKD_AustPoint).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                    BFPointSummary_ByAgentCodeInResult.Sum(s => s.wCNY_Point + s.wCNY_AustPoint + s.wCNY_KorPoint).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                    BFPointSummary_ByAgentCodeInResult.Sum(s => s.wPHP_Point).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                    BFPointSummary_ByAgentCodeInResult.Sum(s => s.wAUD_AustPoint).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                    BFPointSummary_ByAgentCodeInResult.Sum(s => s.wKRW_KorPoint).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW)
                    -
                    (ExpAmount)
                    ;

                    if (OutstandingPoints >= 0) {
                        VisTick = Visibility.Visible;
                        VisCross = Visibility.Collapsed;
                    } else {
                        VisTick = Visibility.Collapsed;
                        VisCross = Visibility.Visible;
                    }

                }
            }
        }

        public void OnShowDtl() {
            VisFoodDrinkV2Dtl = VisFoodDrinkV2Dtl == Visibility.Visible ? Visibility.Collapsed : Visibility.Visible;
        }
        #endregion functions
    }
}
