using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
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

        private List<GetAgentPointExp_V2Result> _AgentPointExp_V2Result;
        public List<GetAgentPointExp_V2Result> AgentPointExp_V2Result {
            get { return _AgentPointExp_V2Result; }
            set {
                Set(() => AgentPointExp_V2Result, ref _AgentPointExp_V2Result, value);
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
        //  get { return _SettleTranDtlSumPointExpDtl_BaseResult; }
        //  set {
        //      Set(() => SettleTranDtlSumPointExpDtl_BaseResult, ref _SettleTranDtlSumPointExpDtl_BaseResult, value);
        //      Raise_SettleTranDtlSumPointExpDtl_Info();
        //  }
        //}

        //private List<GetBFPointSummary_ByAgentCodeInResult> _BFPointSummary_ByAgentCodeInResult;
        //public List<GetBFPointSummary_ByAgentCodeInResult> BFPointSummary_ByAgentCodeInResult {
        //    get { return _BFPointSummary_ByAgentCodeInResult; }
        //    set {
        //        Set(() => BFPointSummary_ByAgentCodeInResult, ref _BFPointSummary_ByAgentCodeInResult, value);
        //    }
        //}

        private List<GetMthEndCurrListResult> _GetMthEndCurrListResult;
        public List<GetMthEndCurrListResult> GetMthEndCurrListResult {
            get { return _GetMthEndCurrListResult; }
            set {
                Set(() => GetMthEndCurrListResult, ref _GetMthEndCurrListResult, value);
                SetCurrencyConversionToolTipData();
                RaisePropertyChanged("PointCurrencyConversionModelLst");
            }
        }

        private List<GetAgentPointAndCommByYearMthResult> _AgentPointAndCommByYearMthResult;
        public List<GetAgentPointAndCommByYearMthResult> AgentPointAndCommByYearMthResult {
            get { return _AgentPointAndCommByYearMthResult; }
            set {
                Set(() => AgentPointAndCommByYearMthResult, ref _AgentPointAndCommByYearMthResult, value);
            }
        }

        private List<PointCurrencyConversionModel> __PointCurrencyConversionModelLst;
        public List<PointCurrencyConversionModel> PointCurrencyConversionModelLst {
            get { return __PointCurrencyConversionModelLst; }
            set {
                Set(() => PointCurrencyConversionModelLst, ref __PointCurrencyConversionModelLst, value);
            }
        }

        public bool IsNewLayOut {
            get {
                return SysInfo.mSysTable.Where(w => w.wItemCode == "IS_CREDITDESCVIEW_NEWLAYOUT").Select(g => g.wValue).FirstOrDefault() == "Y";
            }
        }

        //private List<GetSettleTranCommSummaryResult> _SettleTranCommSummaryResult;
        //public List<GetSettleTranCommSummaryResult> SettleTranCommSummaryResult {
        //  get { return _SettleTranCommSummaryResult; }
        //  set {
        //      Set(() => SettleTranCommSummaryResult, ref _SettleTranCommSummaryResult, value);
        //  }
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
        #region 贈送積分
        public GetAgentPointExp_V2Result FDBS_V2_BONUS_POINT_wHKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BONUS_POINT" && q.wCurrCode == "HKD").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BONUS_POINT_wCNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BONUS_POINT" && q.wCurrCode == "CNY").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BONUS_POINT_wPHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BONUS_POINT" && q.wCurrCode == "PHP").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BONUS_POINT_wAUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BONUS_POINT" && q.wCurrCode == "AUD").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BONUS_POINT_wKRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BONUS_POINT" && q.wCurrCode == "KRW").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BONUS_POINT_wUSD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BONUS_POINT" && q.wCurrCode == "USD").FirstOrDefault(); } else { return null; } } }
        //2023-03-02 新增VND
        public GetAgentPointExp_V2Result FDBS_V2_BONUS_POINT_wVND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BONUS_POINT" && q.wCurrCode == "VND").FirstOrDefault(); } else { return null; } } }
        #endregion

        #region 前累電投積分
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //新增VND
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2024-06-02 新增PHP
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wVietnam_PHP {
            get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } }
        }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_TELB_POINT_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_TELB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        #endregion

        #region 前累積分
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2024-06-05 新增 PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_POINT_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }

        #endregion

        #region 前累額外積分
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2024-06-05 新增 PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_MTB_POINT_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_MTB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }

        #endregion

        #region 月息積分
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2023-03-02 增加VND
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2024-06-05 新增PHP by Osbonr
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_MTHINT_POINT_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "MTHINT_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }

        #endregion

        #region 本月電投積分        
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2023-03-02 增加 VND
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2024-06-05 新增PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_TELB_POINT_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_TELB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }

        #endregion

        #region 本月額外積分        
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2023-03-02 增加 VND
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2024-06-05 新增 PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_MTB_POINT_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_MTB_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }

        #endregion


        #region 本月積分
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2023-03-02 增加 VND
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2024-06-05 新增 PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CURRENT_POINT_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CURRENT_POINT" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        #endregion

        #region 前累欠費
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2023-03-02 增加 VND
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        //2024-06-05 新增 PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        #endregion

        #region 前累卡欠費
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2023-03-02 增加 VND
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2024-06-05 增加 PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }

        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BF_EXP_CARD_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BF_EXP_CARD" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        #endregion

        #region 消費
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2023-03-02 增加 VND
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2024-06-05 增加 PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }

        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        #endregion

        #region 支付積分(B)
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2023-03-02 增加 VND
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2023-06-05 增加 PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }

        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_BPOINT_EXP_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "BPOINT_EXP" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        #endregion

        #region 卡消費
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wMacau_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "HKD" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wMacau_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "mac01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wPhilips_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "PHP" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wPhilips_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "CNY" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wPhilips_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "HKD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wPhilips_TWD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "TWD" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wPhilips_UDC { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "UDC" && (q.wLocationGrp == "philip01" || q.wLocationGrp == "philip02")).FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wAust_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "HKD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wAust_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wAust_AUD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "AUD" && q.wLocationGrp == "aust01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wKorea_KRW { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "KRW" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wKorea_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "kor01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wVietnam_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "USD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wVietnam_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "HKD" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wVietnam_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2023-03-02 增加 VND
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wVietnam_VND { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "VND" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }
        // 2024-06-05 增加 PHP by Osborn
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wVietnam_PHP { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "PHP" && q.wLocationGrp == "viet01").FirstOrDefault(); } else { return null; } } }

        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wCambo_USD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "USD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wCambo_CNY { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "CNY" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_CUR_EXP_CARD_wCambo_HKD { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "CUR_EXP_CARD" && q.wCurrCode == "HKD" && q.wLocationGrp == "camb01").FirstOrDefault(); } else { return null; } } }
        #endregion

        public GetAgentPointExp_V2Result FDBS_V2_EXP_REMAIN { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "EXP_REMAIN").FirstOrDefault(); } else { return null; } } }
        public GetAgentPointExp_V2Result FDBS_V2_POINT_REMAIN { get { if (AgentPointExp_V2Result != null) { return AgentPointExp_V2Result.Where(q => q.wType == "POINT_REMAIN").FirstOrDefault(); } else { return null; } } }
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

        #region HKD
        private decimal _CurSharePoint_HKD;
        public decimal CurSharePoint_HKD { get { return _CurSharePoint_HKD; } set { Set(() => CurSharePoint_HKD, ref _CurSharePoint_HKD, value); } }

        private decimal _CurTelbPoint_HKD;
        public decimal CurTelbPoint_HKD { get { return _CurTelbPoint_HKD; } set { Set(() => CurTelbPoint_HKD, ref _CurTelbPoint_HKD, value); } }

        private decimal _CurMthPoint_HKD;
        public decimal CurMthPoint_HKD { get { return _CurMthPoint_HKD; } set { Set(() => CurMthPoint_HKD, ref _CurMthPoint_HKD, value); } }

        private decimal _SharePoint_HKD;
        public decimal SharePoint_HKD { get { return _SharePoint_HKD; } set { Set(() => SharePoint_HKD, ref _SharePoint_HKD, value); } }

        private decimal _TelbPoint_HKD;
        public decimal TelbPoint_HKD { get { return _TelbPoint_HKD; } set { Set(() => TelbPoint_HKD, ref _TelbPoint_HKD, value); } }

        private decimal _MthPoint_HKD;
        public decimal MthPoint_HKD { get { return _MthPoint_HKD; } set { Set(() => MthPoint_HKD, ref _MthPoint_HKD, value); } }

        private decimal _TotalSharePoint_HKD;
        public decimal TotalSharePoint_HKD { get { return _TotalSharePoint_HKD; } set { Set(() => TotalSharePoint_HKD, ref _TotalSharePoint_HKD, value); } }

        private decimal _NonSharePoint_HKD;
        public decimal NonSharePoint_HKD { get { return _NonSharePoint_HKD; } set { Set(() => NonSharePoint_HKD, ref _NonSharePoint_HKD, value); } }
        #endregion

        #region CNY
        private decimal _CurSharePoint_CNY;
        public decimal CurSharePoint_CNY { get { return _CurSharePoint_CNY; } set { Set(() => CurSharePoint_CNY, ref _CurSharePoint_CNY, value); } }

        private decimal _CurTelbPoint_CNY;
        public decimal CurTelbPoint_CNY { get { return _CurTelbPoint_CNY; } set { Set(() => CurTelbPoint_CNY, ref _CurTelbPoint_CNY, value); } }

        private decimal _CurMthPoint_CNY;
        public decimal CurMthPoint_CNY { get { return _CurMthPoint_CNY; } set { Set(() => CurMthPoint_CNY, ref _CurMthPoint_CNY, value); } }


        private decimal _SharePoint_CNY;
        public decimal SharePoint_CNY { get { return _SharePoint_CNY; } set { Set(() => SharePoint_CNY, ref _SharePoint_CNY, value); } }

        private decimal _TelbPoint_CNY;
        public decimal TelbPoint_CNY { get { return _TelbPoint_CNY; } set { Set(() => TelbPoint_CNY, ref _TelbPoint_CNY, value); } }

        private decimal _MthPoint_CNY;
        public decimal MthPoint_CNY { get { return _MthPoint_CNY; } set { Set(() => MthPoint_CNY, ref _MthPoint_CNY, value); } }

        private decimal _TotalSharePoint_CNY;
        public decimal TotalSharePoint_CNY { get { return _TotalSharePoint_CNY; } set { Set(() => TotalSharePoint_CNY, ref _TotalSharePoint_CNY, value); } }

        private decimal _NonSharePoint_CNY;
        public decimal NonSharePoint_CNY { get { return _NonSharePoint_CNY; } set { Set(() => NonSharePoint_CNY, ref _NonSharePoint_CNY, value); } }
        #endregion

        #region PHP        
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

        private decimal _TotalSharePoint_PHP;
        public decimal TotalSharePoint_PHP { get { return _TotalSharePoint_PHP; } set { Set(() => TotalSharePoint_PHP, ref _TotalSharePoint_PHP, value); } }

        private decimal _NonSharePoint_PHP;
        public decimal NonSharePoint_PHP { get { return _NonSharePoint_PHP; } set { Set(() => NonSharePoint_PHP, ref _NonSharePoint_PHP, value); } }
        #endregion

        #region TWD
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

        private decimal _TotalSharePoint_TWD;
        public decimal TotalSharePoint_TWD { get { return _TotalSharePoint_TWD; } set { Set(() => TotalSharePoint_TWD, ref _TotalSharePoint_TWD, value); } }

        private decimal _NonSharePoint_TWD;
        public decimal NonSharePoint_TWD { get { return _NonSharePoint_TWD; } set { Set(() => NonSharePoint_TWD, ref _NonSharePoint_TWD, value); } }
        #endregion

        #region AUD
        private decimal _CurSharePoint_AUD;
        public decimal CurSharePoint_AUD { get { return _CurSharePoint_AUD; } set { Set(() => CurSharePoint_AUD, ref _CurSharePoint_AUD, value); } }

        private decimal _CurTelbPoint_AUD;
        public decimal CurTelbPoint_AUD { get { return _CurTelbPoint_AUD; } set { Set(() => CurTelbPoint_AUD, ref _CurTelbPoint_AUD, value); } }

        private decimal _CurMthPoint_AUD;
        public decimal CurMthPoint_AUD { get { return _CurMthPoint_AUD; } set { Set(() => CurMthPoint_AUD, ref _CurMthPoint_AUD, value); } }

        private decimal _CurNonSharePoint_AUD;
        public decimal CurNonSharePoint_AUD { get { return _CurNonSharePoint_AUD; } set { Set(() => CurNonSharePoint_AUD, ref _CurNonSharePoint_AUD, value); } }

        private decimal _SharePoint_AUD;
        public decimal SharePoint_AUD { get { return _SharePoint_AUD; } set { Set(() => SharePoint_AUD, ref _SharePoint_AUD, value); } }

        private decimal _TelbPoint_AUD;
        public decimal TelbPoint_AUD { get { return _TelbPoint_AUD; } set { Set(() => TelbPoint_AUD, ref _TelbPoint_AUD, value); } }

        private decimal _MthPoint_AUD;
        public decimal MthPoint_AUD { get { return _MthPoint_AUD; } set { Set(() => MthPoint_AUD, ref _MthPoint_AUD, value); } }

        private decimal _TotalSharePoint_AUD;
        public decimal TotalSharePoint_AUD { get { return _TotalSharePoint_AUD; } set { Set(() => TotalSharePoint_AUD, ref _TotalSharePoint_AUD, value); } }

        private decimal _NonSharePoint_AUD;
        public decimal NonSharePoint_AUD { get { return _NonSharePoint_AUD; } set { Set(() => NonSharePoint_AUD, ref _NonSharePoint_AUD, value); } }
        #endregion

        #region KRW
        private decimal _CurSharePoint_KRW;
        public decimal CurSharePoint_KRW { get { return _CurSharePoint_KRW; } set { Set(() => CurSharePoint_KRW, ref _CurSharePoint_KRW, value); } }

        private decimal _CurTelbPoint_KRW;
        public decimal CurTelbPoint_KRW { get { return _CurTelbPoint_KRW; } set { Set(() => CurTelbPoint_KRW, ref _CurTelbPoint_KRW, value); } }

        private decimal _CurMthPoint_KRW;
        public decimal CurMthPoint_KRW { get { return _CurMthPoint_KRW; } set { Set(() => CurMthPoint_KRW, ref _CurMthPoint_KRW, value); } }

        private decimal _CurNonSharePoint_KRW;
        public decimal CurNonSharePoint_KRW { get { return _CurNonSharePoint_KRW; } set { Set(() => CurNonSharePoint_KRW, ref _CurNonSharePoint_KRW, value); } }

        private decimal _SharePoint_KRW;
        public decimal SharePoint_KRW { get { return _SharePoint_KRW; } set { Set(() => SharePoint_KRW, ref _SharePoint_KRW, value); } }

        private decimal _TelbPoint_KRW;
        public decimal TelbPoint_KRW { get { return _TelbPoint_KRW; } set { Set(() => TelbPoint_KRW, ref _TelbPoint_KRW, value); } }

        private decimal _MthPoint_KRW;
        public decimal MthPoint_KRW { get { return _MthPoint_KRW; } set { Set(() => MthPoint_KRW, ref _MthPoint_KRW, value); } }

        private decimal _TotalSharePoint_KRW;
        public decimal TotalSharePoint_KRW { get { return _TotalSharePoint_KRW; } set { Set(() => TotalSharePoint_KRW, ref _TotalSharePoint_KRW, value); } }

        private decimal _NonSharePoint_KRW;
        public decimal NonSharePoint_KRW { get { return _NonSharePoint_KRW; } set { Set(() => NonSharePoint_KRW, ref _NonSharePoint_KRW, value); } }

        #endregion

        #region USD
        private decimal _CurSharePoint_USD;
        public decimal CurSharePoint_USD { get { return _CurSharePoint_USD; } set { Set(() => CurSharePoint_USD, ref _CurSharePoint_USD, value); } }

        private decimal _CurTelbPoint_USD;
        public decimal CurTelbPoint_USD { get { return _CurTelbPoint_USD; } set { Set(() => CurTelbPoint_USD, ref _CurTelbPoint_USD, value); } }

        private decimal _CurMthPoint_USD;
        public decimal CurMthPoint_USD { get { return _CurMthPoint_USD; } set { Set(() => CurMthPoint_USD, ref _CurMthPoint_USD, value); } }

        private decimal _CurNonSharePoint_USD;
        public decimal CurNonSharePoint_USD { get { return _CurNonSharePoint_USD; } set { Set(() => CurNonSharePoint_USD, ref _CurNonSharePoint_USD, value); } }

        private decimal _SharePoint_USD;
        public decimal SharePoint_USD { get { return _SharePoint_USD; } set { Set(() => SharePoint_USD, ref _SharePoint_USD, value); } }

        private decimal _TelbPoint_USD;
        public decimal TelbPoint_USD { get { return _TelbPoint_USD; } set { Set(() => TelbPoint_USD, ref _TelbPoint_USD, value); } }

        private decimal _MthPoint_USD;
        public decimal MthPoint_USD { get { return _MthPoint_USD; } set { Set(() => MthPoint_USD, ref _MthPoint_USD, value); } }

        private decimal _TotalSharePoint_USD;
        public decimal TotalSharePoint_USD { get { return _TotalSharePoint_USD; } set { Set(() => TotalSharePoint_USD, ref _TotalSharePoint_USD, value); } }

        private decimal _NonSharePoint_USD;
        public decimal NonSharePoint_USD { get { return _NonSharePoint_USD; } set { Set(() => NonSharePoint_USD, ref _NonSharePoint_USD, value); } }

        #endregion

        // 2023-03-02 增加 VND
        #region VND
        private decimal _CurSharePoint_VND;
        public decimal CurSharePoint_VND { get { return _CurSharePoint_VND; } set { Set(() => CurSharePoint_VND, ref _CurSharePoint_VND, value); } }

        private decimal _CurTelbPoint_VND;
        public decimal CurTelbPoint_VND { get { return _CurTelbPoint_VND; } set { Set(() => CurTelbPoint_VND, ref _CurTelbPoint_VND, value); } }

        private decimal _CurMthPoint_VND;
        public decimal CurMthPoint_VND { get { return _CurMthPoint_VND; } set { Set(() => CurMthPoint_VND, ref _CurMthPoint_VND, value); } }

        private decimal _CurNonSharePoint_VND;
        public decimal CurNonSharePoint_VND { get { return _CurNonSharePoint_VND; } set { Set(() => CurNonSharePoint_VND, ref _CurNonSharePoint_VND, value); } }

        private decimal _SharePoint_VND;
        public decimal SharePoint_VND { get { return _SharePoint_VND; } set { Set(() => SharePoint_VND, ref _SharePoint_VND, value); } }

        private decimal _TelbPoint_VND;
        public decimal TelbPoint_VND { get { return _TelbPoint_VND; } set { Set(() => TelbPoint_VND, ref _TelbPoint_VND, value); } }

        private decimal _MthPoint_VND;
        public decimal MthPoint_VND { get { return _MthPoint_VND; } set { Set(() => MthPoint_VND, ref _MthPoint_VND, value); } }

        private decimal _TotalSharePoint_VND;
        public decimal TotalSharePoint_VND { get { return _TotalSharePoint_VND; } set { Set(() => TotalSharePoint_VND, ref _TotalSharePoint_VND, value); } }

        private decimal _NonSharePoint_VND;
        public decimal NonSharePoint_VND { get { return _NonSharePoint_VND; } set { Set(() => NonSharePoint_VND, ref _NonSharePoint_VND, value); } }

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

        private decimal __USD_To_CNY_Rate;
        public decimal USD_To_CNY_Rate {
            get { return __USD_To_CNY_Rate; }
            set { Set(() => USD_To_CNY_Rate, ref __USD_To_CNY_Rate, value); }
        }

        private decimal __USD_To_HKD_Rate;
        public decimal USD_To_HKD_Rate {
            get { return __USD_To_HKD_Rate; }
            set { Set(() => USD_To_HKD_Rate, ref __USD_To_HKD_Rate, value); }
        }

        // 2023-03-02 增加 VND
        private decimal __USD_To_VND_Rate;
        public decimal USD_To_VND_Rate {
            get { return __USD_To_VND_Rate; }
            set { Set(() => USD_To_VND_Rate, ref __USD_To_VND_Rate, value); }
        }

        private decimal __HKD_To_VND_Rate;
        public decimal HKD_To_VND_Rate {
            get { return __HKD_To_VND_Rate; }
            set { Set(() => HKD_To_VND_Rate, ref __HKD_To_VND_Rate, value); }
        }

        private decimal __KRW_To_VND_Rate;
        public decimal KRW_To_VND_Rate {
            get { return __KRW_To_VND_Rate; }
            set { Set(() => KRW_To_VND_Rate, ref __KRW_To_VND_Rate, value); }
        }

        private decimal __CNY_To_VND_Rate;
        public decimal CNY_To_VND_Rate {
            get { return __CNY_To_VND_Rate; }
            set { Set(() => CNY_To_VND_Rate, ref __CNY_To_VND_Rate, value); }
        }
        //2024-06-05 新增 PHP by Osborn
        private decimal __PHP_To_VND_Rate;
        public decimal PHP_To_VND_Rate {
            get { return __PHP_To_VND_Rate; }
            set { Set(() => PHP_To_VND_Rate, ref __PHP_To_VND_Rate, value); }
        }

        //20180326
        private decimal __PHP_To_USD_Rate;
        public decimal PHP_To_USD_Rate {
            get { return __PHP_To_USD_Rate; }
            set { Set(() => PHP_To_USD_Rate, ref __PHP_To_USD_Rate, value); }
        }

        private decimal __TWD_To_HKD_Rate;
        public decimal TWD_To_HKD_Rate {
            get { return __TWD_To_HKD_Rate; }
            set { Set(() => TWD_To_HKD_Rate, ref __TWD_To_HKD_Rate, value); }
        }

        private decimal __TWD_To_CNY_Rate;
        public decimal TWD_To_CNY_Rate {
            get { return __TWD_To_CNY_Rate; }
            set { Set(() => TWD_To_CNY_Rate, ref __TWD_To_CNY_Rate, value); }
        }

        private decimal __USD_To_AUD_Rate;
        public decimal USD_To_AUD_Rate {
            get { return __USD_To_AUD_Rate; }
            set { Set(() => USD_To_AUD_Rate, ref __USD_To_AUD_Rate, value); }
        }


        private decimal __USD_To_KRW_Rate;
        public decimal USD_To_KRW_Rate {
            get { return __USD_To_KRW_Rate; }
            set { Set(() => USD_To_KRW_Rate, ref __USD_To_KRW_Rate, value); }
        }

        #endregion

        #endregion

        private decimal __OutstandingPoints;
        public decimal OutstandingPoints {
            get { return __OutstandingPoints; }
            set { Set(() => OutstandingPoints, ref __OutstandingPoints, value); }
        }

        //2018-08-06 OP#18807, 優化消費計算機功能(增加積分和購物餘額)
        private decimal __OutstandingShoping;
        public decimal OutstandingShoping {
            get { return __OutstandingShoping; }
            set { Set(() => OutstandingShoping, ref __OutstandingShoping, value); }
        }

        private decimal __Points;
        public decimal Points {
            get { return __Points; }
            set { Set(() => Points, ref __Points, value); }
        }

        //OP#42165行程積分-可訂務額
        private decimal __ReqBookingAmt;
        public decimal ReqBookingAmt {
            get { return __ReqBookingAmt; }
            set { Set(() => ReqBookingAmt, ref __ReqBookingAmt, value); }
        }

        //OP#42165行程積分-可購物額
        private decimal __AuShoppingAmt;
        public decimal AuShoppingAmt {
            get { return __AuShoppingAmt; }
            set { Set(() => AuShoppingAmt, ref __AuShoppingAmt, value); }
        }

        //OP#42456,月結加入額外支出
        private decimal __AdditionalFeeAmt;
        public decimal AdditionalFeeAmt {
            get { return __AdditionalFeeAmt; }
            set { Set(() => AdditionalFeeAmt, ref __AdditionalFeeAmt, value); }
        }

        private List<GeteSettleTranAdditionalFeeResult> _GeteSettleTranAdditionalFeeResult;
        public List<GeteSettleTranAdditionalFeeResult> GeteSettleTranAdditionalFeeResult {
            get { return _GeteSettleTranAdditionalFeeResult; }
            set {
                Set(() => GeteSettleTranAdditionalFeeResult, ref _GeteSettleTranAdditionalFeeResult, value);
            }
        }

        private string __pCurrCode;
        public string pCurrCode {
            get { return __pCurrCode; }
            set {
                Set(() => pCurrCode, ref __pCurrCode, value);
                SetCurrencyConversionToolTipData();
                RaisePropertyChanged("PointCurrencyConversionModelLst");
            }
        }

        private decimal __ExpAmount;
        public decimal ExpAmount {
            get { return __ExpAmount; }
            set {
                Set(() => ExpAmount, ref __ExpAmount, value);
                Points = IsNonCardExpense ? ExpAmount * 1.25m : ExpAmount;
                SetCurrencyConversionToolTipData();
            }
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

        private bool __IsNonCardExpense = false;
        public bool IsNonCardExpense {
            get {
                return __IsNonCardExpense;
            }
            set {
                Set(() => IsNonCardExpense, ref __IsNonCardExpense, value);
                if (value)
                    Points *= 1.25m;
                else
                    Points /= 1.25m;
            }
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

        public RelayCommand<string[]> SearchLabelCommand { get; set; }
        #endregion ICommand

        #region functions
        public async void OnSearchData() {
            IsBusy = true;

            //2019-05-29 OP#28413,月結按XXX，轉移到積分概況顯示
            SearchLabelCommand.Execute(new string[] { AgentCodeIn, UcDateVM.wYearMth });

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
                    GetAgentPointExp_V2Rp _fdbsRp = new GetAgentPointExp_V2Rp();
                    _fdbsRp = await __repository.GetAgentPointExp_V2Async(new GetAgentPointExp_V2Rt() {
                        pYearMth = UcDateVM.wYearMth,
                        pAgentCodeIn = AgentCodeIn,
                        pLineGrp = LoginInfo.wLineGrp
                    });
                    AgentPointExp_V2Result = _fdbsRp.wLst.ToList();

                    //Get deduct transaction data
                    //GetSettleTranDtlSumDeduct_BaseRp _gstdsdRp = new GetSettleTranDtlSumDeduct_BaseRp();
                    //_gstdsdRp = await __repository.GetSettleTranDtlSumDeduct_BaseAsync(new GetSettleTranDtlSumDeduct_BaseRt() {
                    //    pYearMth = UcDateVM.wYearMth,
                    //    pAgentCodeIn = AgentCodeIn,
                    //    pTryRunMode = "Y"
                    //});
                    //SettleTranDtlSumDeduct_BaseResult = _gstdsdRp.wLst.Where(w => w.wDataType == "POINT").ToList();

                    //Get grand total amount
                    //GetSettleTranDtlSumPointExpDtl_BaseRp _gstdspeRp = new GetSettleTranDtlSumPointExpDtl_BaseRp();
                    //_gstdspeRp = await __repository.GetSettleTranDtlSumPointExpDtl_BaseAsync(new GetSettleTranDtlSumPointExpDtl_BaseRt() {
                    //  pYearMth = UcDateVM.wYearMth,
                    //  pAgentCodeIn = AgentCodeIn,
                    //  pTryRunMode = "Y"
                    //});
                    //SettleTranDtlSumPointExpDtl_BaseResult = _gstdspeRp.wLst.ToList();

                    //GetBFPointSummary_ByAgentCodeInRp _bfPointRp = new GetBFPointSummary_ByAgentCodeInRp();
                    //_bfPointRp = await __repository.GetBFPointSummary_ByAgentCodeIn(new GetBFPointSummary_ByAgentCodeInRt() {
                    //    pAgentCodeIn = AgentCodeIn,
                    //    pYear = UcDateVM.wYear,
                    //    pMonth = UcDateVM.wMonth
                    //});
                    //BFPointSummary_ByAgentCodeInResult = _bfPointRp.wLst.ToList();

                    SetBFPointSummary_Info();

                    GetMthEndCurrListRp _mthCurrRp = new GetMthEndCurrListRp();
                    _mthCurrRp = await __repository.GetMthEndCurrList(new GetMthEndCurrListRt() {
                        pYearMth = UcDateVM.wYearMth
                    });
                    GetMthEndCurrListResult = _mthCurrRp.wLst.ToList();
                    SetMthEndCurrFxRate();
                    GetTripPointAmt();
                }

                /* OP#42456,月結加入額外支出 */
                GeteSettleTranAdditionalFeeRp _adRp = new GeteSettleTranAdditionalFeeRp();
                _adRp = await __repository.GeteSettleTranAdditionalFee(new GeteSettleTranAdditionalFeeRt() {
                    pRowID = 0,
                    pYearMth = UcDateVM.wYearMth,
                    pCurrCode = "",
                    pAgentCodeIn = AgentCodeIn,
                    pTop = 1,
                    bPageNum = 1,
                    bPageSize = 1
                });

                if (_adRp != null && _adRp.wLst != null && _adRp.wLst.ToList().Count > 0) {
                    AdditionalFeeAmt = (decimal)_adRp.wLst.ToList().FirstOrDefault().wTotAdditionalFee / (decimal)10000;
                }
                /* OP#42456,月結加入額外支出 End */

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
                if (_pointCommRp.wLst != null) {
                    AgentPointAndCommByYearMthResult = _pointCommRp.wLst.ToList();
                }

                //GetSettleTranCommSummaryRp _stcRp = new GetSettleTranCommSummaryRp();
                //_stcRp = await __repository.GetSettleTranCommSummaryAsync(new GetSettleTranCommSummaryRt() {
                //  pYearMth = UcDateVM.wYearMth,
                //  pAgentCodeIn = AgentCodeIn,
                //  pLineGrp = LoginInfo.wLineGrp,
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
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wVietnam_CNY");
            //2023-03-02 新增VND
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wVietnam_VND");
            //2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_BONUS_POINT_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wVietnam_CNY");
            // 2023-03-02 新增VND
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_BF_TELB_POINT_wCambo_HKD");


            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wVietnam_CNY");
            // 2023-03-02 新增VND
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_BF_MTB_POINT_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wVietnam_CNY");
            // 2023-03-02 新增VND
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_MTHINT_POINT_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wVietnam_CNY");
            // 203-03-02 新增VND
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wVietnam_PHP");


            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_TELB_POINT_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wVietnam_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wCambo_HKD");

            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wVietnam_VND");
            RaisePropertyChanged("FDBS_V2_CUR_MTB_POINT_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_BF_POINT_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wVietnam_CNY");
            // 2023-03-02 新增 VND
            RaisePropertyChanged("FDBS_V2_BF_POINT_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_BF_POINT_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_BF_POINT_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_BF_POINT_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wVietnam_CNY");
            // 2023-03-02 新增 VND
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_CURRENT_POINT_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_BF_EXP_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wVietnam_CNY");
            // 2023-03-02 新增 VND
            RaisePropertyChanged("FDBS_V2_BF_EXP_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_BF_EXP_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_BF_EXP_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_wCambo_HKD");


            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wVietnam_CNY");
            // 2023-03-02 新增 VND
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_BF_EXP_CARD_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_CUR_EXP_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wVietnam_CNY");
            // 2023-03-02 新增 VND
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_CUR_EXP_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wVietnam_CNY");
            // 2023-03-02 新增 VND
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_BPOINT_EXP_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wMacau_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wMacau_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wPhilips_PHP");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wPhilips_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wPhilips_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wPhilips_TWD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wAust_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wAust_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wAust_AUD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wKorea_KRW");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wKorea_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wVietnam_USD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wVietnam_HKD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wVietnam_CNY");
            // 2023-03-02 新增 VND
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wVietnam_VND");
            // 2024-06-05 新增 PHP by Osborn
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wVietnam_PHP");

            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wCambo_USD");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wCambo_CNY");
            RaisePropertyChanged("FDBS_V2_CUR_EXP_CARD_wCambo_HKD");

            RaisePropertyChanged("FDBS_V2_EXP_REMAIN");
            RaisePropertyChanged("FDBS_V2_POINT_REMAIN");

        }

        //private void Raise_SettleTranDtlSumPointExpDtl_Info() {
        //  RaisePropertyChanged("STDSPED_GRANDTOTAL");
        //  RaisePropertyChanged("SharePoint_MP_HKD");
        //  RaisePropertyChanged("SharePoint_MP_CNY");
        //  RaisePropertyChanged("SharePoint_MP_PHP");
        //  RaisePropertyChanged("NonSharePoint_MP_HKD");
        //  RaisePropertyChanged("NonSharePoint_MP_CNY");
        //  RaisePropertyChanged("SharePoint_AUST_AUD");
        //  RaisePropertyChanged("SharePoint_AUST_HKD");
        //  RaisePropertyChanged("SharePoint_AUST_CNY");
        //}

        private void SetBFPointSummary_Info() {
            if (AgentPointExp_V2Result != null) {
                #region HKD
                CurSharePoint_HKD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_SHARE_REMAIN" && x.wCurrCode == "HKD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurTelbPoint_HKD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_TELB_REMAIN" && x.wCurrCode == "HKD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurMthPoint_HKD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_MONTH_REMAIN" && x.wCurrCode == "HKD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                SharePoint_HKD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_SHARE_REMAIN" && x.wCurrCode == "HKD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TelbPoint_HKD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_TELB_REMAIN" && x.wCurrCode == "HKD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                MthPoint_HKD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_MONTH_REMAIN" && x.wCurrCode == "HKD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TotalSharePoint_HKD = AgentPointExp_V2Result.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "HKD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                NonSharePoint_HKD = AgentPointExp_V2Result.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "HKD").Sum(s => s.wAmount_NonShare).GetValueOrDefault();
                #endregion

                #region CNY
                CurSharePoint_CNY = AgentPointExp_V2Result.Where(x => x.wType == "CUR_SHARE_REMAIN" && x.wCurrCode == "CNY").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurTelbPoint_CNY = AgentPointExp_V2Result.Where(x => x.wType == "CUR_TELB_REMAIN" && x.wCurrCode == "CNY").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurMthPoint_CNY = AgentPointExp_V2Result.Where(x => x.wType == "CUR_MONTH_REMAIN" && x.wCurrCode == "CNY").Sum(s => s.wAmount_Share).GetValueOrDefault();
                SharePoint_CNY = AgentPointExp_V2Result.Where(x => x.wType == "ACT_SHARE_REMAIN" && x.wCurrCode == "CNY").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TelbPoint_CNY = AgentPointExp_V2Result.Where(x => x.wType == "ACT_TELB_REMAIN" && x.wCurrCode == "CNY").Sum(s => s.wAmount_Share).GetValueOrDefault();
                MthPoint_CNY = AgentPointExp_V2Result.Where(x => x.wType == "ACT_MONTH_REMAIN" && x.wCurrCode == "CNY").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TotalSharePoint_CNY = AgentPointExp_V2Result.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "CNY").Sum(s => s.wAmount_Share).GetValueOrDefault();
                NonSharePoint_CNY = AgentPointExp_V2Result.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "CNY").Sum(s => s.wAmount_NonShare).GetValueOrDefault();
                #endregion

                #region PHP
                CurSharePoint_PHP = AgentPointExp_V2Result.Where(x => x.wType == "CUR_SHARE_REMAIN" && x.wCurrCode == "PHP").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurTelbPoint_PHP = AgentPointExp_V2Result.Where(x => x.wType == "CUR_TELB_REMAIN" && x.wCurrCode == "PHP").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurMthPoint_PHP = AgentPointExp_V2Result.Where(x => x.wType == "CUR_MONTH_REMAIN" && x.wCurrCode == "PHP").Sum(s => s.wAmount_Share).GetValueOrDefault();
                SharePoint_PHP = AgentPointExp_V2Result.Where(x => x.wType == "ACT_SHARE_REMAIN" && x.wCurrCode == "PHP").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TelbPoint_PHP = AgentPointExp_V2Result.Where(x => x.wType == "ACT_TELB_REMAIN" && x.wCurrCode == "PHP").Sum(s => s.wAmount_Share).GetValueOrDefault();
                MthPoint_PHP = AgentPointExp_V2Result.Where(x => x.wType == "ACT_MONTH_REMAIN" && x.wCurrCode == "PHP").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TotalSharePoint_PHP = AgentPointExp_V2Result.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "PHP").Sum(s => s.wAmount_Share).GetValueOrDefault();
                NonSharePoint_PHP = AgentPointExp_V2Result.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "PHP").Sum(s => s.wAmount_NonShare).GetValueOrDefault();
                #endregion

                #region TWD
                CurSharePoint_TWD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_SHARE_REMAIN" && x.wCurrCode == "TWD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurTelbPoint_TWD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_TELB_REMAIN" && x.wCurrCode == "TWD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurMthPoint_TWD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_MONTH_REMAIN" && x.wCurrCode == "TWD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                SharePoint_TWD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_SHARE_REMAIN" && x.wCurrCode == "TWD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TelbPoint_TWD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_TELB_REMAIN" && x.wCurrCode == "TWD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                MthPoint_TWD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_MONTH_REMAIN" && x.wCurrCode == "TWD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TotalSharePoint_TWD = AgentPointExp_V2Result.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "TWD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                NonSharePoint_TWD = AgentPointExp_V2Result.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "TWD").Sum(s => s.wAmount_NonShare).GetValueOrDefault();
                #endregion

                #region AUD
                CurSharePoint_AUD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_SHARE_REMAIN" && x.wCurrCode == "AUD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurTelbPoint_AUD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_TELB_REMAIN" && x.wCurrCode == "AUD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurMthPoint_AUD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_MONTH_REMAIN" && x.wCurrCode == "AUD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                SharePoint_AUD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_SHARE_REMAIN" && x.wCurrCode == "AUD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TelbPoint_AUD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_TELB_REMAIN" && x.wCurrCode == "AUD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                MthPoint_AUD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_MONTH_REMAIN" && x.wCurrCode == "AUD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TotalSharePoint_AUD = AgentPointExp_V2Result.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "AUD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                NonSharePoint_AUD = AgentPointExp_V2Result.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "AUD").Sum(s => s.wAmount_NonShare).GetValueOrDefault();
                #endregion

                #region KRW
                CurSharePoint_KRW = AgentPointExp_V2Result.Where(x => x.wType == "CUR_SHARE_REMAIN" && x.wCurrCode == "KRW").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurTelbPoint_KRW = AgentPointExp_V2Result.Where(x => x.wType == "CUR_TELB_REMAIN" && x.wCurrCode == "KRW").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurMthPoint_KRW = AgentPointExp_V2Result.Where(x => x.wType == "CUR_MONTH_REMAIN" && x.wCurrCode == "KRW").Sum(s => s.wAmount_Share).GetValueOrDefault();
                SharePoint_KRW = AgentPointExp_V2Result.Where(x => x.wType == "ACT_SHARE_REMAIN" && x.wCurrCode == "KRW").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TelbPoint_KRW = AgentPointExp_V2Result.Where(x => x.wType == "ACT_TELB_REMAIN" && x.wCurrCode == "KRW").Sum(s => s.wAmount_Share).GetValueOrDefault();
                MthPoint_KRW = AgentPointExp_V2Result.Where(x => x.wType == "ACT_MONTH_REMAIN" && x.wCurrCode == "KRW").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TotalSharePoint_KRW = AgentPointExp_V2Result.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "KRW").Sum(s => s.wAmount_Share).GetValueOrDefault();
                NonSharePoint_KRW = AgentPointExp_V2Result.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "KRW").Sum(s => s.wAmount_NonShare).GetValueOrDefault();
                #endregion

                #region USD
                CurSharePoint_USD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_SHARE_REMAIN" && x.wCurrCode == "USD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurTelbPoint_USD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_TELB_REMAIN" && x.wCurrCode == "USD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurMthPoint_USD = AgentPointExp_V2Result.Where(x => x.wType == "CUR_MONTH_REMAIN" && x.wCurrCode == "USD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                SharePoint_USD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_SHARE_REMAIN" && x.wCurrCode == "USD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TelbPoint_USD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_TELB_REMAIN" && x.wCurrCode == "USD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                MthPoint_USD = AgentPointExp_V2Result.Where(x => x.wType == "ACT_MONTH_REMAIN" && x.wCurrCode == "USD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TotalSharePoint_USD = AgentPointExp_V2Result.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "USD").Sum(s => s.wAmount_Share).GetValueOrDefault();
                NonSharePoint_USD = AgentPointExp_V2Result.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "USD").Sum(s => s.wAmount_NonShare).GetValueOrDefault();
                #endregion

                #region VND
                CurSharePoint_VND = AgentPointExp_V2Result.Where(x => x.wType == "CUR_SHARE_REMAIN" && x.wCurrCode == "VND").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurTelbPoint_VND = AgentPointExp_V2Result.Where(x => x.wType == "CUR_TELB_REMAIN" && x.wCurrCode == "VND").Sum(s => s.wAmount_Share).GetValueOrDefault();
                CurMthPoint_VND = AgentPointExp_V2Result.Where(x => x.wType == "CUR_MONTH_REMAIN" && x.wCurrCode == "VND").Sum(s => s.wAmount_Share).GetValueOrDefault();
                SharePoint_VND = AgentPointExp_V2Result.Where(x => x.wType == "ACT_SHARE_REMAIN" && x.wCurrCode == "VND").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TelbPoint_VND = AgentPointExp_V2Result.Where(x => x.wType == "ACT_TELB_REMAIN" && x.wCurrCode == "VND").Sum(s => s.wAmount_Share).GetValueOrDefault();
                MthPoint_VND = AgentPointExp_V2Result.Where(x => x.wType == "ACT_MONTH_REMAIN" && x.wCurrCode == "VND").Sum(s => s.wAmount_Share).GetValueOrDefault();
                TotalSharePoint_VND = AgentPointExp_V2Result.Where(x => x.wType == "SHARE_POINT_REMAIN" && x.wCurrCode == "VND").Sum(s => s.wAmount_Share).GetValueOrDefault();
                NonSharePoint_VND = AgentPointExp_V2Result.Where(x => x.wType == "NON_SHARE_REMAIN" && x.wCurrCode == "VND").Sum(s => s.wAmount_NonShare).GetValueOrDefault();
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

                USD_To_CNY_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == "CNY").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                USD_To_HKD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();

                //20180326
                PHP_To_USD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == "USD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                TWD_To_HKD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "TWD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                TWD_To_CNY_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "TWD" && x.wToCurrCode == "CNY").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                USD_To_AUD_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == "AUD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                USD_To_KRW_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == "KRW").Select(s => s.wFxRateDivideDaily).FirstOrDefault();

                //2023-03-02 新增VND
                HKD_To_VND_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == "VND").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                USD_To_VND_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == "VND").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                KRW_To_VND_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "KRW" && x.wToCurrCode == "VND").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                CNY_To_VND_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == "VND").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                //2024-06-05 新增 PHP by Osborn
                PHP_To_VND_Rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == "VND").Select(s => s.wFxRateDivideDaily).FirstOrDefault();

            }
        }

        private void GetTripPointAmt(string pCurrCode = "HKD") {
            if (AgentPointExp_V2Result != null) {
                /* OP#42165, [新會籍] 行程積分 */

                decimal pFxRate_HKD = 0;
                decimal pFxRate_CNY = 0;
                decimal pFxRate_PHP = 0;
                decimal pFxRate_AUD = 0;
                decimal pFxRate_KRW = 0;
                decimal pFxRate_USD = 0;
                decimal pFxRate_TWD = 0;
                decimal pFxRate_VND = 0;

                if (GetMthEndCurrListResult != null) {
                    pFxRate_HKD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_CNY = GetMthEndCurrListResult.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_PHP = GetMthEndCurrListResult.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_AUD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "AUD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_KRW = GetMthEndCurrListResult.Where(x => x.wCurrCode == "KRW" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_USD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_TWD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "TWD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    // 2023-03-02 新增 VND
                    pFxRate_VND = GetMthEndCurrListResult.Where(x => x.wCurrCode == "VND" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                }



                //行程
                //2023-03-02 新增 VND
                decimal _totalTripAmt = AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "TRIP_POINT").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                                        AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "TRIP_POINT").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                                        AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "TRIP_POINT").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                                        AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "TRIP_POINT").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                                        AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "TRIP_POINT").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                                        AgentPointExp_V2Result.Where(x => x.wCurrCode == "TWD" && x.wType == "TRIP_POINT").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_TWD == 0) ? 1 : pFxRate_TWD) +
                                        AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "TRIP_POINT").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD)+
                AgentPointExp_V2Result.Where(x => x.wCurrCode == "VND" && x.wType == "TRIP_POINT").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_VND == 0) ? 1 : pFxRate_VND);


                ////前累欠費
                //decimal _totalBFEXPAmt = AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "BF_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "BF_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "BF_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "BF_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "BF_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "TWD" && x.wType == "BF_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_TWD == 0) ? 1 : pFxRate_TWD) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "BF_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD);

                ////消費
                //decimal _totalCUREXPAmt = AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "CUR_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "CUR_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "CUR_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "CUR_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "CUR_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "TWD" && x.wType == "CUR_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_TWD == 0) ? 1 : pFxRate_TWD) +
                //                       AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "CUR_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD);

                ////支付積分(B)
                //decimal _totalBPOINTEXPAmt = AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "BPOINT_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "BPOINT_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "BPOINT_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "BPOINT_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "BPOINT_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "TWD" && x.wType == "BPOINT_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_TWD == 0) ? 1 : pFxRate_TWD) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "BPOINT_EXP").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD);

                //通用積分
                //2023-03-02 新增 VND
                decimal _totalSHAREPOINTAmt =
                                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD) +
                                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "TWD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_TWD == 0) ? 1 : pFxRate_TWD) +
                                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "VND" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_VND == 0) ? 1 : pFxRate_VND);


                ////卡消費
                //decimal _totalCUREXPCARDAmt =
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "CUR_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "CUR_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "CUR_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "CUR_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "CUR_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "CUR_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "TWD" && x.wType == "CUR_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_TWD == 0) ? 1 : pFxRate_TWD);

                ////前累卡欠費
                //decimal _totalBFEXPCARDAmt =
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "BF_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "BF_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "BF_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "BF_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "BF_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "BF_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD) +
                //                            AgentPointExp_V2Result.Where(x => x.wCurrCode == "TWD" && x.wType == "BF_EXP_CARD").Sum(s => s.wAmount_NonShare + s.wAmount_Share + s.wAmount_WynnShare).GetValueOrDefault() / ((pFxRate_TWD == 0) ? 1 : pFxRate_TWD);


                //可訂務額 
                //(行程積分 - ( [負的]前累欠費 + 消費 + 支付積分(B)) + (通用積分 - (卡消費 +  前累卡欠費 )* 1.25)
                //如果,   (通用積分 - 卡消費 * 1.25) <= 0 , 就 = 0

                //decimal _totalReqBookingAmt = (_totalTripAmt - (_totalBFEXPAmt + _totalCUREXPAmt + _totalBPOINTEXPAmt)) +
                //    ((_totalSHAREPOINTAmt - ((_totalCUREXPCARDAmt + _totalBFEXPCARDAmt) * (decimal)1.25)) <= 0 ? 0 : (_totalSHAREPOINTAmt - ((_totalCUREXPCARDAmt + _totalBFEXPCARDAmt) * (decimal)1.25)));

                //ReqBookingAmt = _totalReqBookingAmt <= 0 ? 0 : _totalReqBookingAmt;


                ReqBookingAmt = _totalTripAmt + _totalSHAREPOINTAmt;


                //可購物額
                //((行程積分 - ( [負的]前累欠費 +  消費 + 支付積分(B)) + (通用積分 - (卡消費 +  前累卡欠費 ) * 1.25))) * 0.8
                // 如果, (行程積分 - ( [負的]前累欠費 + 前累卡欠費 + 消費 + 支付積分(B))  >= 0 , = 0

                //decimal _totalAuShoppingAmt =
                //   (((_totalTripAmt - (_totalBFEXPAmt + _totalBPOINTEXPAmt)) >= 0 ? 0 : (_totalTripAmt - (_totalBFEXPAmt + _totalCUREXPAmt + _totalBPOINTEXPAmt))) +
                //   (_totalSHAREPOINTAmt - ((_totalCUREXPCARDAmt + _totalBFEXPCARDAmt) * (decimal)1.25))) * (decimal)0.8;

                //AuShoppingAmt = _totalAuShoppingAmt <= 0 ? 0 : _totalAuShoppingAmt;

                AuShoppingAmt = (_totalTripAmt + _totalSHAREPOINTAmt) * (decimal)0.8;

                /* OP#42165, [新會籍] 行程積分 END */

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
                    decimal pFxRate_USD;
                    decimal pFxRate_TWD;
                    decimal pFxRate_VND;

                    pFxRate_HKD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_CNY = GetMthEndCurrListResult.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_PHP = GetMthEndCurrListResult.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_AUD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "AUD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_KRW = GetMthEndCurrListResult.Where(x => x.wCurrCode == "KRW" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_USD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    pFxRate_TWD = GetMthEndCurrListResult.Where(x => x.wCurrCode == "TWD" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                    //2023-03-02 新增 VND
                    pFxRate_VND = GetMthEndCurrListResult.Where(x => x.wCurrCode == "VND" && x.wToCurrCode == pCurrCode).Select(s => s.wFxRateDivideDaily).FirstOrDefault();

                    OutstandingPoints =
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "TWD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_TWD == 0) ? 1 : pFxRate_TWD) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "VND" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_VND == 0) ? 1 : pFxRate_VND)
                    -
                    (Points)
                    ;

                    decimal _totalNonSharePoint =
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "TWD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_TWD == 0) ? 1 : pFxRate_TWD) +
                    AgentPointExp_V2Result.Where(x => x.wCurrCode == "VND" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_VND == 0) ? 1 : pFxRate_VND);

                    //OP#23539,消費計算機的問題，如果永利分Column的總數為負數，才需要加到餘額，否則不需要加
                    if (_totalNonSharePoint < 0) {
                        OutstandingPoints = OutstandingPoints + _totalNonSharePoint;
                    }

                    //OP#23539,消費計算機的問題,積分餘額為負數的時候，不需要改變積分餘額的數，改的是購物餘額，詳情看OP#18807
                    if (OutstandingPoints < 0 && IsNonCardExpense)
                        OutstandingPoints *= 0.8m;   //2018-08-29 OP#18807,當有剔卡外消費且積分餘額為負數時，需 *0.8

                    if (OutstandingPoints >= 0) {
                        OutstandingShoping = OutstandingPoints * 0.8m;   //2018-08-29 OP#18807,當積分餘額為正數時，需 *0.8
                        VisTick = Visibility.Visible;
                        VisCross = Visibility.Collapsed;
                    } else {
                        OutstandingShoping = OutstandingPoints;
                        VisTick = Visibility.Collapsed;
                        VisCross = Visibility.Visible;
                    }

                }

                //OP#42165, [新會籍] 行程積分
                GetTripPointAmt(pCurrCode);
            }
        }


        public void OnShowDtl() {
            VisFoodDrinkV2Dtl = VisFoodDrinkV2Dtl == Visibility.Visible ? Visibility.Collapsed : Visibility.Visible;
        }

        void SetCurrencyConversionToolTipData() {
            PointCurrencyConversionModelLst = new List<PointCurrencyConversionModel>();
            //decimal baseCurrAmt = CurrList.Where(x => x.wCurrCode == pCurrCode).Select(x => x.wFxRate ?? 1).FirstOrDefault() * ExpAmount;
            //2018-08-29 OP#18807,改為使用消費匯率計算
            decimal baseCurrAmt = ExpAmount;
            if (GetMthEndCurrListResult != null && pCurrCode != "HKD") {
                baseCurrAmt = GetMthEndCurrListResult.Where(x => x.wCurrCode == pCurrCode && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() * ExpAmount;
            }
            decimal rate = 0;
            foreach (var item in CurrList) {
                if (pCurrCode == item.wCurrCode)
                    continue;
                rate = 0;
                if (GetMthEndCurrListResult != null) {
                    rate = GetMthEndCurrListResult.Where(x => x.wCurrCode == item.wCurrCode && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault();
                }
                PointCurrencyConversionModelLst.Add(new PointCurrencyConversionModel() {
                    wCurrCode = item.wCName,
                    //wAmount = item.wFxRateDivide.Value * baseCurrAmt
                    wAmount = rate * baseCurrAmt
                });
            }
        }
        #endregion functions
    }
}
