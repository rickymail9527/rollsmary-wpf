using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Model;
using RollsMary.Marketing.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartAchieveViewModel : ViewModelBase {
        public override void Cleanup() {

            if (_UcChartPieAreaVM != null) {
                _UcChartPieAreaVM.Cleanup();
            }

            if (_UcChartPieProductVM != null) {
                _UcChartPieProductVM.Cleanup();
            }

            if (_UcChartPieRollingCashVM != null) {
                _UcChartPieRollingCashVM.Cleanup();
            }

            if (_UcChartXYBarForeignTourVM != null) {
                _UcChartXYBarForeignTourVM.Cleanup();
            }

            if (_UcChartPieAreaMacauProductVM != null) {
                _UcChartPieAreaMacauProductVM.Cleanup();
            }

            if (_UcChartPieAreaManilaProductVM != null) {
                _UcChartPieAreaManilaProductVM.Cleanup();
            }

            if (_UcChartPieAreaForeignVM != null) {
                _UcChartPieAreaForeignVM.Cleanup();
            }

            if (_UcChartPieAreaForeignProductVM != null) {
                _UcChartPieAreaForeignProductVM.Cleanup();
            }


            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartAchieveViewModel>(TypeKey);

            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;

        private bool __visActive = false;
        public bool VisActive {
            get { return __visActive; }
            set { Set(() => VisActive, ref __visActive, value); }
        }

        private bool __visInactive = false;
        public bool VisInactive {
            get { return __visInactive; }
            set { Set(() => VisInactive, ref __visInactive, value); }
        }

        private List<GetMD_AgentDataAnalysisV2Result> __resultList;
        public List<GetMD_AgentDataAnalysisV2Result> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        private UcChartPieViewModel _UcChartPieAreaVM;
        public UcChartPieViewModel UcChartPieAreaVM {
            get {
                if (_UcChartPieAreaVM == null) {
                    _UcChartPieAreaVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_Area,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        //ChartWidth = 470,
                        // ChartHeight = 470,
                        ChartRotation = 45,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise

                    };

                }
                return _UcChartPieAreaVM;

            }
        }

        //1.2 產品分佈  Pie
        private UcChartPieViewModel _UcChartPieProductVM;
        public UcChartPieViewModel UcChartPieProductVM {
            get {
                if (_UcChartPieProductVM == null) {
                    _UcChartPieProductVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_Product,
                        // ChartWidth = 470,
                        // ChartHeight = 470,
                        ChartRotation = 45,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        ChartResolveOverlappingMode = DevExpress.Xpf.Charts.ResolveOverlappingMode.JustifyAllAroundPoint
                    };
                }
                return _UcChartPieProductVM;
            }
        }

        //1.3 現金及借貸業績比例  Pie
        private UcChartPieViewModel _UcChartPieRollingCashVM;
        public UcChartPieViewModel UcChartPieRollingCashVM {
            get {
                if (_UcChartPieRollingCashVM == null) {
                    _UcChartPieRollingCashVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_RollingCash,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor2,
                        // ChartWidth = 470,
                        // ChartHeight = 470,
                        ChartResolveOverlappingMode = DevExpress.Xpf.Charts.ResolveOverlappingMode.HideOverlapped
                    };
                }
                return _UcChartPieRollingCashVM;
            }
        }



        //1.4 海外團出團次數 Bar
        private UcChartXYBarViewModel _UcChartXYBarForeignTourVM;
        public UcChartXYBarViewModel UcChartXYBarForeignTourVM {
            get {
                if (_UcChartXYBarForeignTourVM == null) {
                    _UcChartXYBarForeignTourVM = new UcChartXYBarViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_ForeignTourCnt,
                        ChartWidth = 600,
                        ChartHeight = 400
                    };
                }
                return _UcChartXYBarForeignTourVM;
            }
        }

        //2.1 澳門產品分佈 pie
        private UcChartPieViewModel _UcChartPieAreaMacauProductVM;
        public UcChartPieViewModel UcChartPieAreaMacauProductVM {
            get {
                if (_UcChartPieAreaMacauProductVM == null) {
                    _UcChartPieAreaMacauProductVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AreaMacauProduct,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        //ChartWidth = 470,
                        //ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaMacauProductVM;

            }
        }

        //2.2 馬尼拉產品分佈 pie
        private UcChartPieViewModel _UcChartPieAreaManilaProductVM;
        public UcChartPieViewModel UcChartPieAreaManilaProductVM {
            get {
                if (_UcChartPieAreaManilaProductVM == null) {

                    _UcChartPieAreaManilaProductVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AreaManilaProduct,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        // ChartWidth = 470,
                        // ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaManilaProductVM;

            }
        }

        //2.3 海外廳轉碼分佈 pie 
        private UcChartPieViewModel _UcChartPieAreaForeignVM;
        public UcChartPieViewModel UcChartPieAreaForeignVM {
            get {
                if (_UcChartPieAreaForeignVM == null) {
                    _UcChartPieAreaForeignVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AreaForeign,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor3,
                        // ChartWidth = 470,
                        // ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaForeignVM;

            }
        }
        //2.4 海外廳產品分佈
        private UcChartPieViewModel _UcChartPieAreaForeignProductVM;
        public UcChartPieViewModel UcChartPieAreaForeignProductVM {
            get {
                if (_UcChartPieAreaForeignProductVM == null) {
                    _UcChartPieAreaForeignProductVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_AreaForeignProduct,
                        ColorOptList = MDChartAchieveColorOptLst.OptionsColor,
                        //  ChartWidth = 470,
                        // ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaForeignProductVM;

            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTACHIEVE;
            base.Set_ViewModel();
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID) {
            __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole,
                pTeamRID = pTeamRID
            };
        }

        public async void LoadData() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_AchieveRp _u = await __repository.GetMD_AgentDataAnalysis_V2_AchieveAsync(__request);
                ResultList = new List<GetMD_AgentDataAnalysisV2Result>();
                if (_u.msg == "OK" && _u.wLst != null) {
                    _u.wLst.ToList().ForEach(q => ResultList.Add(q.CastWithPropertyNames<GetMD_AgentDataAnalysisV2Result>()));
                    LoadChartPieData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadChartPieData() {
            if (ResultList != null) {
                // 地區
                List<ChartPieModel> _AreaDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.Area, MDChartGroupPercentBy.GroupAmt, true);
                UcChartPieAreaVM.PieDataList = _AreaDataList;

                // 產品
                List<ChartPieModel> _ProductDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.Product, MDChartGroupPercentBy.GroupAmt, true);
                UcChartPieProductVM.PieDataList = _ProductDataList;

                // 現金及借貸業比例
                List<ChartPieModel> _CashMarkerRatioDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.RollingCashAndMarker, MDChartGroupPercentBy.GroupAmt, true);
                UcChartPieRollingCashVM.PieDataList = _CashMarkerRatioDataList;

                // 澳門產品
                List<ChartPieModel> _MacauProductDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.AreaMacauProduct, MDChartGroupPercentBy.GroupAmt, true);
                UcChartPieAreaMacauProductVM.PieDataList = _MacauProductDataList;

                // 馬尼拉產品
                List<ChartPieModel> _ManilaProductDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.AreaManilaProduct, MDChartGroupPercentBy.GroupAmt, true);
                UcChartPieAreaManilaProductVM.PieDataList = _ManilaProductDataList;

                // 海外廳轉碼分佈
                List<ChartPieModel> _OvereasRollingDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.AreaOversea, MDChartGroupPercentBy.GroupAmt, true);
                UcChartPieAreaForeignVM.PieDataList = _OvereasRollingDataList;

                // 海外廳產品分佈
                List<ChartPieModel> _OverseasProductDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.AreaOverseaProduct, MDChartGroupPercentBy.GroupAmt, true);
                UcChartPieAreaForeignProductVM.PieDataList = _OverseasProductDataList;

                // 海外團出團次數
                List<ChartXYBarModel> _foreignTourDataList = ChartDbUtil.GetXYBarDataList(ResultList, MDChartGroupType.ForeignTourCnt);
                UcChartXYBarForeignTourVM.BarDataList = _foreignTourDataList;
            }
        }

    }
}
